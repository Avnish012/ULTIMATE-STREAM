import { createCipheriv, createDecipheriv, createHash, createHmac, randomBytes, scrypt as scryptCallback, timingSafeEqual } from "node:crypto";
import { promisify } from "node:util";
import { createServer } from "node:http";
import { Readable } from "node:stream";
import { mkdir, readFile, rename, unlink, writeFile } from "node:fs/promises";
import { extname, join, normalize } from "node:path";
import { fileURLToPath } from "node:url";
import { getTmdbDetails, getTmdbSeasonEpisodes, searchTmdb } from "./source-engine/tmdb-client.mjs";
import { validateSourceManifest } from "./source-engine/manifest.mjs";
import { requestSourceJson, resolvePublicHost, validateSourceUrlSyntax } from "./source-engine/secure-transport.mjs";

const scrypt = promisify(scryptCallback);
const root = fileURLToPath(new URL(".", import.meta.url));
const port = Number(process.env.PORT || 3000);
const secret = process.env.SESSION_SECRET || "";
const passwordHash = process.env.ADMIN_PASSWORD_HASH || "";
const adminUsername = process.env.ADMIN_USERNAME || "";
const tmdbReadAccessToken = process.env.TMDB_READ_ACCESS_TOKEN || "";
const production = process.env.NODE_ENV === "production";
const cookieName = "us_admin_session";
const ttl = 8 * 60 * 60;
const attempts = new Map();
const plexClientIdentifier = process.env.PLEX_CLIENT_IDENTIFIER || "f2f5e9b2-3f0d-4a3a-9f65-6b3b1c8a7d42";
const plexDataDir = process.env.PLEX_DATA_DIR || join(root, "data");
const plexTokenFile = join(plexDataDir, "plex-token.enc");
const artworkCacheDir = join(plexDataDir, "artwork-cache");
const artworkCacheMaxAgeSeconds = 60 * 60 * 24 * 365;
const supabaseUrl = (process.env.SUPABASE_URL || "").replace(/\/+$/, "");
const supabaseServiceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY || "";
const supabaseArtworkBucket = process.env.SUPABASE_ARTWORK_BUCKET || "plex-artwork";
let supabaseBucketReady = false;
let supabaseBucketPending = null;

function supabaseStorageHeaders(extra = {}) {
  return { apikey: supabaseServiceRoleKey, Authorization: "Bearer " + supabaseServiceRoleKey, ...extra };
}
function supabaseObjectUrl(imagePath) {
  const key = createHash("sha256").update(imagePath).digest("hex") + ".bin";
  return supabaseUrl + "/storage/v1/object/" + encodeURIComponent(supabaseArtworkBucket) + "/" + key;
}
async function ensureSupabaseArtworkBucket() {
  if (!supabaseUrl || !supabaseServiceRoleKey) return false;
  if (supabaseBucketReady) return true;
  if (supabaseBucketPending) return supabaseBucketPending;
  const pending = (async () => {
    const response = await fetch(supabaseUrl + "/storage/v1/bucket", {
      method: "POST",
      headers: supabaseStorageHeaders({ "Content-Type": "application/json" }),
      body: JSON.stringify({ id: supabaseArtworkBucket, name: supabaseArtworkBucket, public: false, file_size_limit: 10485760 })
    });
    if (!response.ok && response.status !== 409) {
      const detail = await response.text().catch(() => "");
      throw new Error("Création du bucket Supabase impossible (HTTP " + response.status + "): " + detail.slice(0, 200));
    }
    supabaseBucketReady = true;
    return true;
  })();
  supabaseBucketPending = pending;
  try { return await pending; }
  finally { if (supabaseBucketPending === pending) supabaseBucketPending = null; }
}
async function readSupabaseArtwork(imagePath) {
  try {
    if (!(await ensureSupabaseArtworkBucket())) return null;
    const response = await fetch(supabaseObjectUrl(imagePath), { headers: supabaseStorageHeaders(), signal: AbortSignal.timeout(8000) });
    if (response.status === 404) return null;
    if (!response.ok) throw new Error("Lecture Supabase Storage HTTP " + response.status);
    return { body: Buffer.from(await response.arrayBuffer()), contentType: response.headers.get("content-type") || "image/jpeg" };
  } catch (error) {
    console.warn("Cache Supabase indisponible, utilisation du cache local:", error.message);
    return null;
  }
}
async function writeSupabaseArtwork(imagePath, artwork) {
  try {
    if (!(await ensureSupabaseArtworkBucket())) return false;
    const response = await fetch(supabaseObjectUrl(imagePath), {
      method: "POST",
      headers: supabaseStorageHeaders({ "Content-Type": artwork.contentType, "x-upsert": "true", "Cache-Control": "31536000" }),
      body: artwork.body,
      signal: AbortSignal.timeout(15000)
    });
    if (!response.ok) throw new Error("Écriture Supabase Storage HTTP " + response.status + ": " + (await response.text().catch(() => "")).slice(0, 200));
    return true;
  } catch (error) {
    console.warn("Enregistrement du cache Supabase impossible:", error.message);
    return false;
  }
}

function sourceRegistryUrl(table, params = {}) {
  const url = new URL(supabaseUrl + "/rest/v1/" + table);
  for (const [key, value] of Object.entries(params)) url.searchParams.set(key, value);
  return url;
}
async function sourceRegistryRequest(table, method, params = {}, payload = null, prefer = "return=representation") {
  if (!supabaseUrl || !supabaseServiceRoleKey) throw new Error("Le registre des add-ons Supabase n’est pas configuré.");
  const response = await fetch(sourceRegistryUrl(table, params), {
    method,
    headers: supabaseStorageHeaders({ "Content-Type": "application/json", Accept: "application/json", Prefer: prefer }),
    body: payload ? JSON.stringify(payload) : undefined,
    signal: AbortSignal.timeout(10000)
  });
  if (!response.ok) throw new Error("Registre des add-ons indisponible (HTTP " + response.status + ").");
  return response.status === 204 ? [] : response.json();
}
function sourceManifestFromRow(row) {
  return { sourceId: row.source_id, name: row.name, version: row.version, manifest: row.manifest, status: row.status, installedAt: row.installed_at };
}
function normalizeConnectorItem(item, source) {
  if (!item || typeof item !== "object" || Array.isArray(item)) return null;
  const itemId = String(item.id || item.itemId || "").slice(0, 180);
  const title = String(item.title || item.name || "").trim().slice(0, 300);
  const mediaType = String(item.type || item.mediaType || "").toLowerCase();
  if (!itemId || !title || !["movie", "show", "series", "anime"].includes(mediaType)) return null;
  const type = mediaType === "movie" ? "movie" : "show";
  const posterUrl = typeof item.posterUrl === "string" && item.posterUrl.startsWith("https://") ? item.posterUrl.slice(0, 2000) : "";
  const metadataId = typeof item.tmdbId === "number" && Number.isSafeInteger(item.tmdbId) ? item.tmdbId : null;
  return {
    id: source.source_id + ":" + itemId,
    sourceId: source.source_id,
    sourceName: source.name,
    sourceItemId: itemId,
    type,
    title,
    summary: String(item.summary || item.overview || "").slice(0, 4000),
    year: String(item.year || "").slice(0, 8),
    posterUrl,
    backdropUrl: typeof item.backdropUrl === "string" && item.backdropUrl.startsWith("https://") ? item.backdropUrl.slice(0, 2000) : "",
    tmdbId: metadataId,
    mediaType: mediaType
  };
}
async function loadConnectorCatalog(source, type) {
  const base = source.manifest.transport.baseUrl.replace(/\/+$/, "");
  const url = new URL(base + "/catalog");
  url.searchParams.set("type", type === "movie" ? "movie" : "series");
  const data = await requestSourceJson(url.toString(), {
    timeoutMs: source.manifest.limits?.requestTimeoutMs || 8000,
    maxResponseBytes: source.manifest.limits?.maxResponseBytes || 1048576
  });
  const raw = Array.isArray(data) ? data : data.items;
  if (!Array.isArray(raw)) return [];
  return raw.slice(0, 100).map(item => normalizeConnectorItem(item, source)).filter(Boolean);
}

function validInstallationId(value) {
  return typeof value === "string" && /^[a-f0-9-]{36}$/i.test(value);
}
async function supabaseFavoritesRequest(method, installationId, payload = null) {
  if (!supabaseUrl || !supabaseServiceRoleKey) throw new Error("Le stockage Supabase des favoris n'est pas configuré.");
  const endpoint = supabaseUrl + "/rest/v1/app_favorites";
  const headers = { ...supabaseStorageHeaders({ "Content-Type": "application/json", Accept: "application/json" }), Prefer: "return=representation" };
  const url = new URL(endpoint);
  if (method === "GET" || method === "DELETE") {
    url.searchParams.set("installation_id", "eq." + installationId);
    url.searchParams.set("select", "item_key,item_type,rating_key,title,summary,year,poster_url,created_at");
    if (method === "GET") url.searchParams.set("order", "created_at.desc");
  }
  if (method === "POST") { url.searchParams.set("on_conflict", "installation_id,item_key"); url.searchParams.set("select", "item_key,item_type,rating_key,title,summary,year,poster_url,created_at"); headers.Prefer = "resolution=merge-duplicates,return=representation"; }
  const response = await fetch(url, { method, headers, body: payload ? JSON.stringify(payload) : undefined, signal: AbortSignal.timeout(10000) });
  if (!response.ok) throw new Error("Stockage des favoris indisponible (HTTP " + response.status + ").");
  return response.status === 204 ? [] : await response.json();
}
const plexEncryptionKey = createHmac("sha256", secret).update("ultimate-stream-plex-token-v1").digest();
const plexProduct = "Ultimate Stream Admin";

// Cache en mémoire des adresses Plex : évite une découverte Plex.tv pour chaque affiche.
const plexConnectionCacheTtlMs = 5 * 60 * 1000;
const plexCatalogCacheTtlMs = 60 * 1000;
let plexConnectionCache = null;
let plexConnectionPending = null;
const plexCatalogCache = new Map();
const plexCatalogPending = new Map();
const artworkPending = new Map();
function invalidatePlexConnectionCache() {
  plexConnectionCache = null;
  plexConnectionPending = null;
  plexCatalogCache.clear();
  plexCatalogPending.clear();
}

if (secret.length < 32) throw new Error("SESSION_SECRET doit contenir au moins 32 caractères.");
if (!/^[a-f0-9]{32}:[a-f0-9]{128}$/i.test(passwordHash)) throw new Error("ADMIN_PASSWORD_HASH absent ou invalide.");
if (!adminUsername || adminUsername.length > 64) throw new Error("ADMIN_USERNAME absent ou invalide.");

function encryptPlexToken(token) {
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", plexEncryptionKey, iv);
  const ciphertext = Buffer.concat([cipher.update(token, "utf8"), cipher.final()]);
  return JSON.stringify({ version: 1, iv: iv.toString("base64"), tag: cipher.getAuthTag().toString("base64"), data: ciphertext.toString("base64") });
}
function decryptPlexToken(payload) {
  const record = JSON.parse(payload);
  if (record.version !== 1) throw new Error("Format de stockage Plex inconnu.");
  const decipher = createDecipheriv("aes-256-gcm", plexEncryptionKey, Buffer.from(record.iv, "base64"));
  decipher.setAuthTag(Buffer.from(record.tag, "base64"));
  return Buffer.concat([decipher.update(Buffer.from(record.data, "base64")), decipher.final()]).toString("utf8");
}
async function savePlexToken(token) {
  invalidatePlexConnectionCache();
  await mkdir(plexDataDir, { recursive: true });
  const temp = plexTokenFile + ".tmp";
  await writeFile(temp, encryptPlexToken(token), { mode: 0o600 });
  await rename(temp, plexTokenFile);
}
async function readPlexToken() {
  try { return decryptPlexToken(await readFile(plexTokenFile, "utf8")); }
  catch (error) { if (error.code === "ENOENT") return null; throw error; }
}
async function getPlexServers(token) {
  const response = await fetch("https://clients.plex.tv/api/v2/resources?includeHttps=1&includeRelay=1&includeIPv6=1", {
    headers: { Accept: "application/json", "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier, "X-Plex-Token": token }
  });
  if (!response.ok) throw new Error("Plex n'a pas pu fournir la liste des serveurs (HTTP " + response.status + ").");
  const resources = await response.json();
  return (Array.isArray(resources) ? resources : []).filter(item => item.product === "Plex Media Server").map(item => ({
    name: item.name || item.clientIdentifier || "Serveur Plex",
    clientIdentifier: item.clientIdentifier || "",
    owned: Boolean(item.owned),
    connections: (item.connections || []).map(connection => ({ uri: connection.uri, local: Boolean(connection.local), relay: Boolean(connection.relay), protocol: connection.protocol || "" }))
  }));
}
async function getPlexLibraries(token) {
  const servers = await getPlexServers(token);
  const selected = servers.find(item => item.name.toLowerCase() === "tv") || servers[0];
  if (!selected) throw new Error("Aucun serveur Plex Media Server n'est disponible sur ce compte.");
  const connections = [...selected.connections].filter(item => /^https?:\/\//i.test(item.uri))
    .sort((a, b) => Number(b.local) - Number(a.local) || Number(a.relay) - Number(b.relay));
  if (!connections.length) throw new Error("Aucune adresse de connexion disponible pour le serveur " + selected.name + ".");
  let lastError;
  for (const connection of connections) {
    try {
      const endpoint = connection.uri.replace(/\/+$/, "") + "/library/sections";
      const response = await fetch(endpoint, {
        headers: { Accept: "application/json", "X-Plex-Token": token, "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier },
        signal: AbortSignal.timeout(10000)
      });
      if (!response.ok) throw new Error("Le serveur Plex a répondu HTTP " + response.status + ".");
      const payload = await response.json();
      const directory = payload?.MediaContainer?.Directory;
      const entries = Array.isArray(directory) ? directory : directory ? [directory] : [];
      return {
        server: selected.name,
        libraries: entries.map(item => ({
          key: String(item.key || ""),
          title: String(item.title || "Bibliothèque"),
          type: String(item.type || "unknown"),
          count: Number.isFinite(Number(item.size)) ? Number(item.size) : null
        }))
      };
    } catch (error) { lastError = error; }
  }
  throw new Error(lastError?.message || "Impossible de joindre le serveur Plex.");
}

async function getPlexConnection(token, { forceRefresh = false } = {}) {
  // Ne conserve qu'une empreinte HMAC du jeton comme clé de cache.
  const tokenFingerprint = createHmac("sha256", secret).update(token).digest("hex");
  if (!forceRefresh && plexConnectionCache?.tokenFingerprint === tokenFingerprint && plexConnectionCache.expiresAt > Date.now()) {
    return plexConnectionCache.value;
  }
  // Mutualise aussi les découvertes simultanées déclenchées par plusieurs affiches.
  if (!forceRefresh && plexConnectionPending?.tokenFingerprint === tokenFingerprint) {
    return plexConnectionPending.promise;
  }

  const promise = (async () => {
    const servers = await getPlexServers(token);
    const selected = servers.find(item => item.name.toLowerCase() === "tv") || servers[0];
    if (!selected) throw new Error("Aucun serveur Plex Media Server n'est disponible.");
    const connections = [...selected.connections].filter(item => /^https?:\/\//i.test(item.uri))
      .sort((a, b) => Number(b.local) - Number(a.local) || Number(a.relay) - Number(b.relay));
    if (!connections.length) throw new Error("Aucune adresse de connexion disponible pour " + selected.name + ".");
    const value = { server: selected.name, connections };
    plexConnectionCache = { tokenFingerprint, value, expiresAt: Date.now() + plexConnectionCacheTtlMs };
    return value;
  })();

  plexConnectionPending = { tokenFingerprint, promise };
  try {
    return await promise;
  } finally {
    if (plexConnectionPending?.promise === promise) plexConnectionPending = null;
  }
}

const tmdbLookupCache = new Map();
const tmdbLookupPending = new Map();
const tmdbLookupTtlMs = 6 * 60 * 60 * 1000;
function normalizeMediaTitle(value) {
  return String(value || "").normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase().replace(/[^a-z0-9]+/g, " ").trim();
}
async function getTmdbPoster(item) {
  const apiKey = process.env.TMDB_API_KEY || "";
  if (!apiKey) return null;
  const title = String(item.title || "").trim();
  if (!title) return null;
  const cacheKey = [item.type, normalizeMediaTitle(title), item.year || ""].join("|");
  const cached = tmdbLookupCache.get(cacheKey);
  if (cached && cached.expiresAt > Date.now()) return cached.posterUrl;
  if (tmdbLookupPending.has(cacheKey)) return tmdbLookupPending.get(cacheKey);
  const promise = (async () => {
    try {
      const endpoint = item.type === "show" ? "tv" : "movie";
      const params = new URLSearchParams({ api_key: apiKey, query: title, include_adult: "false" });
      if (item.year) params.set(item.type === "show" ? "first_air_date_year" : "year", String(item.year));
      const response = await fetch("https://api.themoviedb.org/3/search/" + endpoint + "?" + params.toString(), {
        headers: { Accept: "application/json" },
        signal: AbortSignal.timeout(5000)
      });
      if (!response.ok) return null;
      const payload = await response.json();
      const results = Array.isArray(payload.results) ? payload.results : [];
      const exactTitle = normalizeMediaTitle(title);
      const match = results.find(result => {
        const candidate = normalizeMediaTitle(item.type === "show" ? result.name : result.title);
        if (!candidate || candidate !== exactTitle || !result.poster_path) return false;
        const date = item.type === "show" ? result.first_air_date : result.release_date;
        const resultYear = date && /^\d{4}/.test(date) ? Number(date.slice(0, 4)) : null;
        return !item.year || !resultYear || Math.abs(Number(item.year) - resultYear) <= 1;
      });
      return match?.poster_path ? "https://image.tmdb.org/t/p/w500" + match.poster_path : null;
    } catch {
      return null;
    }
  })();
  tmdbLookupPending.set(cacheKey, promise);
  try {
    const posterUrl = await promise;
    tmdbLookupCache.set(cacheKey, { posterUrl, expiresAt: Date.now() + tmdbLookupTtlMs });
    return posterUrl;
  } finally {
    tmdbLookupPending.delete(cacheKey);
  }
}
async function addTmdbPosters(items) {
  if (!process.env.TMDB_API_KEY) return items;
  let cursor = 0;
  const workers = Array.from({ length: Math.min(5, items.length) }, async () => {
    while (cursor < items.length) {
      const index = cursor++;
      items[index].posterUrl = await getTmdbPoster(items[index]);
    }
  });
  await Promise.all(workers);
  return items;
}

async function getPlexCatalog(token, requestedType) {
  const tokenFingerprint = createHash("sha256").update(token).digest("hex");
  const cacheKey = tokenFingerprint + ":" + requestedType;
  const cached = plexCatalogCache.get(cacheKey);
  if (cached && cached.expiresAt > Date.now()) return cached.value;
  const pending = plexCatalogPending.get(cacheKey);
  if (pending) return pending;

  const promise = fetchPlexCatalog(token, requestedType);
  plexCatalogPending.set(cacheKey, promise);
  try {
    const value = await promise;
    plexCatalogCache.set(cacheKey, { value, expiresAt: Date.now() + plexCatalogCacheTtlMs });
    return value;
  } finally {
    if (plexCatalogPending.get(cacheKey) === promise) plexCatalogPending.delete(cacheKey);
  }
}

async function fetchPlexCatalog(token, requestedType) {
  const { server, connections } = await getPlexConnection(token);
  let lastError;
  for (const connection of connections) {
    try {
      const base = connection.uri.replace(/\/+$/, "");
      const headers = { Accept: "application/json", "X-Plex-Token": token, "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier };
      const sectionsResponse = await fetch(base + "/library/sections", { headers, signal: AbortSignal.timeout(12000) });
      if (!sectionsResponse.ok) throw new Error("Plex a répondu HTTP " + sectionsResponse.status + ".");
      const sectionsPayload = await sectionsResponse.json();
      const rawSections = sectionsPayload?.MediaContainer?.Directory;
      const sections = Array.isArray(rawSections) ? rawSections : rawSections ? [rawSections] : [];
      const wanted = requestedType === "movie" ? "movie" : "show";
      const items = [];
      for (const section of sections.filter(item => item.type === wanted)) {
        const pageSize = 200;
        let start = 0;
        let totalSize = 0;
        do {
          const endpoint = base + "/library/sections/" + encodeURIComponent(String(section.key)) + "/all?sort=addedAt:desc&X-Plex-Container-Start=" + start + "&X-Plex-Container-Size=" + pageSize;
          const response = await fetch(endpoint, { headers, signal: AbortSignal.timeout(20000) });
          if (!response.ok) throw new Error("Impossible de lire la bibliothèque " + section.title + " (HTTP " + response.status + ").");
          const payload = await response.json();
          const container = payload?.MediaContainer || {};
          const raw = container.Metadata;
          const records = Array.isArray(raw) ? raw : raw ? [raw] : [];
          totalSize = Number(container.totalSize || 0);
          for (const item of records) {
            items.push({
              ratingKey: String(item.ratingKey || ""), title: String(item.title || "Sans titre"),
              year: Number.isFinite(Number(item.year)) ? Number(item.year) : null, summary: String(item.summary || ""),
              type: wanted, thumb: typeof item.thumb === "string" ? item.thumb : "",
              art: typeof item.art === "string" ? item.art : "", library: String(section.title || ""),
              childCount: Number(item.childCount || 0), leafCount: Number(item.leafCount || 0),
              grandparentTitle: String(item.grandparentTitle || ""), parentIndex: Number(item.parentIndex || 0),
              index: Number(item.index || 0)
            });
          }
          start += records.length;
          if (records.length === 0 || (totalSize > 0 && start >= totalSize)) break;
        } while (start < 100000);
      }
      await addTmdbPosters(items.slice(0, 40));
      return { server, type: wanted, count: items.length, items };
    } catch (error) { lastError = error; }
  }
  throw new Error(lastError?.message || "Impossible de joindre le serveur Plex.");
}
async function fetchPlexMetadata(token, ratingKey, suffix = "") {
  const { connections } = await getPlexConnection(token);
  let lastError;
  for (const connection of connections) {
    try {
      const endpoint = connection.uri.replace(/\/+$/, "") + "/library/metadata/" + encodeURIComponent(ratingKey) + suffix;
      const response = await fetch(endpoint, {
        headers: { Accept: "application/json", "X-Plex-Token": token, "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier },
        signal: AbortSignal.timeout(15000)
      });
      if (!response.ok) throw new Error("Plex a répondu HTTP " + response.status + ".");
      const payload = await response.json();
      const raw = payload?.MediaContainer?.Metadata;
      return Array.isArray(raw) ? raw : raw ? [raw] : [];
    } catch (error) { lastError = error; }
  }
  throw new Error(lastError?.message || "Impossible de lire les détails Plex.");
}
function plexPerson(item) {
  return { name: String(item.tag || item.name || "Acteur"), role: String(item.role || ""), thumb: typeof item.thumb === "string" ? item.thumb : "" };
}
function plexEpisode(item) {
  return {
    ratingKey: String(item.ratingKey || ""), title: String(item.title || "Épisode sans titre"),
    summary: String(item.summary || ""), thumb: typeof item.thumb === "string" ? item.thumb : "",
    year: Number.isFinite(Number(item.year)) ? Number(item.year) : null,
    index: Number(item.index || 0), duration: Number(item.duration || 0), parentIndex: Number(item.parentIndex || 0)
  };
}
async function getPlexItemDetails(token, ratingKey) {
  const records = await fetchPlexMetadata(token, ratingKey, "?includeGuids=1");
  const item = records[0];
  if (!item) throw new Error("Ce contenu Plex est introuvable.");
  const type = String(item.type || "");
  const cast = Array.isArray(item.Role) ? item.Role.slice(0, 30).map(plexPerson) : [];
  let seasons = [];
  if (type === "show") {
    const children = await fetchPlexMetadata(token, ratingKey, "/children");
    seasons = children.filter(child => child.type === "season").map(child => ({
      ratingKey: String(child.ratingKey || ""), title: String(child.title || "Saison"),
      summary: String(child.summary || ""), thumb: typeof child.thumb === "string" ? child.thumb : "",
      index: Number(child.index || 0), episodeCount: Number(child.leafCount || child.childCount || 0)
    }));
  }
  return {
    ratingKey: String(item.ratingKey || ratingKey), type, title: String(item.title || "Sans titre"),
    year: Number.isFinite(Number(item.year)) ? Number(item.year) : null, summary: String(item.summary || ""),
    thumb: typeof item.thumb === "string" ? item.thumb : "", art: typeof item.art === "string" ? item.art : "",
    duration: Number(item.duration || 0), contentRating: String(item.contentRating || ""), studio: String(item.studio || ""),
    genres: Array.isArray(item.Genre) ? item.Genre.map(value => String(value.tag || "")).filter(Boolean) : [],
    cast, seasons
  };
}
async function getPlexSeasonEpisodes(token, ratingKey) {
  const records = await fetchPlexMetadata(token, ratingKey, "/children");
  return records.filter(item => item.type === "episode").map(plexEpisode);
}

// Diffuse le fichier Plex en conservant les requêtes Range (reprise et seek).
// Le jeton Plex n'est utilisé que dans cette fonction côté serveur.
async function proxyPlexStream(token, ratingKey, rangeHeader, res) {
  const records = await fetchPlexMetadata(token, ratingKey);
  const item = records[0];
  const media = Array.isArray(item?.Media) ? item.Media : [];
  const parts = media.flatMap(entry => Array.isArray(entry.Part) ? entry.Part : []);
  const partKey = parts.find(part => typeof part.key === "string" && /^\/library\/parts\/\d+\//.test(part.key))?.key;
  if (!partKey) throw new Error("Aucun fichier vidéo lisible n'est associé à ce contenu Plex.");

  const { connections } = await getPlexConnection(token);
  let lastError;
  for (const connection of connections) {
    try {
      const target = new URL(partKey, connection.uri);
      if (target.origin !== new URL(connection.uri).origin) throw new Error("Origine Plex refusée.");
      target.searchParams.set("download", "1");
      const headers = {
        Accept: "*/*",
        "X-Plex-Token": token,
        "X-Plex-Product": plexProduct,
        "X-Plex-Client-Identifier": plexClientIdentifier
      };
      if (rangeHeader && /^bytes=\d*-\d*$/.test(rangeHeader)) headers.Range = rangeHeader;
      const upstream = await fetch(target, { headers });
      if (!upstream.ok && upstream.status !== 206) {
        await upstream.body?.cancel();
        throw new Error("Plex a refusé la lecture (HTTP " + upstream.status + ").");
      }
      const responseHeaders = {
        "Content-Type": upstream.headers.get("content-type") || "application/octet-stream",
        "Accept-Ranges": upstream.headers.get("accept-ranges") || "bytes",
        "Cache-Control": "private, no-store",
        "X-Content-Type-Options": "nosniff"
      };
      for (const name of ["content-length", "content-range"]) {
        const value = upstream.headers.get(name);
        if (value) responseHeaders[name] = value;
      }
      res.writeHead(upstream.status, responseHeaders);
      if (upstream.body) Readable.fromWeb(upstream.body).pipe(res);
      else res.end();
      return;
    } catch (error) { lastError = error; }
  }
  throw new Error(lastError?.message || "Impossible de lire le fichier Plex.");
}
function artworkCacheFile(imagePath) {
  const digest = createHash("sha256").update(imagePath).digest("hex");
  return join(artworkCacheDir, digest + ".json");
}
async function readCachedArtwork(imagePath) {
  try {
    const payload = JSON.parse(await readFile(artworkCacheFile(imagePath), "utf8"));
    if (payload.version !== 1 || typeof payload.contentType !== "string" || typeof payload.body !== "string") return null;
    return { body: Buffer.from(payload.body, "base64"), contentType: payload.contentType };
  } catch (error) {
    if (error.code !== "ENOENT" && !(error instanceof SyntaxError)) console.warn("Lecture du cache d'affiche impossible:", error.message);
    return null;
  }
}
async function writeCachedArtwork(imagePath, artwork) {
  await mkdir(artworkCacheDir, { recursive: true });
  const file = artworkCacheFile(imagePath);
  const temp = file + "." + randomBytes(6).toString("hex") + ".tmp";
  const payload = JSON.stringify({ version: 1, contentType: artwork.contentType, body: artwork.body.toString("base64") });
  try {
    await writeFile(temp, payload, { mode: 0o600 });
    await rename(temp, file);
  } finally {
    try { await unlink(temp); } catch {}
  }
}
async function getPlexArtwork(token, imagePath) {
  const remoteCached = await readSupabaseArtwork(imagePath);
  if (remoteCached) {
    await writeCachedArtwork(imagePath, remoteCached).catch(() => {});
    return remoteCached;
  }
  const localCached = await readCachedArtwork(imagePath);
  if (localCached) {
    await writeSupabaseArtwork(imagePath, localCached);
    return localCached;
  }
  const pending = artworkPending.get(imagePath);
  if (pending) return pending;

  const promise = (async () => {
    const artwork = await fetchPlexArtwork(token, imagePath);
    await writeSupabaseArtwork(imagePath, artwork);
    return artwork;
  })();
  artworkPending.set(imagePath, promise);
  try {
    return await promise;
  } finally {
    if (artworkPending.get(imagePath) === promise) artworkPending.delete(imagePath);
  }
}

async function fetchPlexArtwork(token, imagePath) {
  if (!/^\/library\/(?:metadata\/\d+\/(?:thumb|art)\/\d+|people\/\d+\/thumb\/\d+)$/.test(imagePath)) throw new Error("Chemin d'image Plex refusé.");
  const { connections } = await getPlexConnection(token);
  let lastError;
  for (const connection of connections) {
    try {
      const endpoint = connection.uri.replace(/\/+$/, "") + imagePath;
      const response = await fetch(endpoint, {
        headers: { "X-Plex-Token": token, "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier },
        signal: AbortSignal.timeout(12000)
      });
      if (!response.ok) throw new Error("Image Plex indisponible (HTTP " + response.status + ").");
      const artwork = { body: Buffer.from(await response.arrayBuffer()), contentType: response.headers.get("content-type") || "image/jpeg" };
      await writeCachedArtwork(imagePath, artwork);
      return artwork;
    } catch (error) { lastError = error; }
  }
  throw new Error(lastError?.message || "Impossible de charger l'affiche Plex.");
}
function requireAppKey(req, res) {
  const configured = process.env.PLEX_APP_API_KEY || "";
  const supplied = (req.headers.authorization || "").replace(/^Bearer\s+/i, "");
  if (configured.length < 32) { sendJson(res, 503, { error: "L'API de l'application n'est pas encore configurée sur le serveur." }); return false; }
  const a = Buffer.from(configured), b = Buffer.from(supplied);
  if (a.length !== b.length || !timingSafeEqual(a, b)) { sendJson(res, 401, { error: "Clé d'accès de l'application invalide." }); return false; }
  return true;
}
function requireAdmin(req, res) {
  if (isAuthenticated(req)) return true;
  sendJson(res, 401, { error: "Connexion administrateur requise." });
  return false;
}
function sign(value) {
  return createHmac("sha256", secret).update(value).digest("base64url");
}
function makeSession() {
  const payload = Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + ttl, nonce: randomBytes(16).toString("hex") })).toString("base64url");
  return payload + "." + sign(payload);
}
function isAuthenticated(req) {
  const item = (req.headers.cookie || "").split(";").map(v => v.trim()).find(v => v.startsWith(cookieName + "="));
  if (!item) return false;
  const [payload, signature] = item.slice(cookieName.length + 1).split(".");
  if (!payload || !signature) return false;
  const expected = Buffer.from(sign(payload));
  const actual = Buffer.from(signature);
  if (actual.length !== expected.length || !timingSafeEqual(actual, expected)) return false;
  try {
    const data = JSON.parse(Buffer.from(payload, "base64url").toString("utf8"));
    return Number.isInteger(data.exp) && data.exp > Math.floor(Date.now() / 1000);
  } catch { return false; }
}
function cookie(value, age) {
  return cookieName + "=" + value + "; HttpOnly; SameSite=Strict; Path=/; Max-Age=" + age + (production ? "; Secure" : "");
}
function sendJson(res, status, data, headers = {}) {
  res.writeHead(status, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store", ...headers });
  res.end(JSON.stringify(data));
}
function body(req) {
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", chunk => {
      raw += chunk;
      if (raw.length > 16384) { reject(new Error("Requête trop volumineuse")); req.destroy(); }
    });
    req.on("end", () => { try { resolve(JSON.parse(raw || "{}")); } catch { reject(new Error("JSON invalide")); } });
    req.on("error", reject);
  });
}
function sameOrigin(req) {
  if (!req.headers.origin) return true;
  try { return new URL(req.headers.origin).host === req.headers.host; } catch { return false; }
}
async function verifyPassword(password) {
  const [salt, hash] = passwordHash.split(":");
  const candidate = await scrypt(password, salt, 64);
  const expected = Buffer.from(hash, "hex");
  return candidate.length === expected.length && timingSafeEqual(candidate, expected);
}
async function serveStatic(pathname, res) {
  let relative;
  try { relative = pathname === "/" ? "index.html" : decodeURIComponent(pathname).replace(/^\/+/, ""); }
  catch { res.writeHead(400); res.end("Chemin invalide"); return; }
  const safe = normalize(relative);
  if (safe.startsWith("..") || safe.includes("\\")) { res.writeHead(403); res.end("Interdit"); return; }
  try {
    const file = join(root, "public", safe);
    const data = await readFile(file);
    res.writeHead(200, {
      "Content-Type": extname(file) === ".html" ? "text/html; charset=utf-8" : "application/octet-stream",
      "Cache-Control": "no-cache", "X-Content-Type-Options": "nosniff",
      "X-Frame-Options": "DENY", "Referrer-Policy": "no-referrer",
      "Content-Security-Policy": "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'; connect-src 'self'; img-src 'self' data:"
    });
    res.end(data);
  } catch { res.writeHead(404); res.end("Introuvable"); }
}
const server = createServer(async (req, res) => {
  const url = new URL(req.url || "/", "http://" + (req.headers.host || "localhost"));
  if (req.method === "GET" && url.pathname === "/api/health") return sendJson(res, 200, { status: "ok", service: "ultimate-stream-admin" });

  if (url.pathname.startsWith("/api/app/") && !requireAppKey(req, res)) return;
  if (url.pathname.startsWith("/api/app/favorites")) {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      if (req.method === "GET" && url.pathname === "/api/app/favorites") {
        const items = await supabaseFavoritesRequest("GET", installationId);
        return sendJson(res, 200, { items });
      }
      if (req.method === "POST" && url.pathname === "/api/app/favorites") {
        const input = await body(req);
        const ratingKey = String(input.ratingKey || "");
        const type = input.type === "show" ? "show" : input.type === "movie" ? "movie" : "";
        const title = String(input.title || "").trim().slice(0, 300);
        if (!/^\d{1,20}$/.test(ratingKey) || !type || !title) return sendJson(res, 400, { error: "Informations du favori invalides." });
        const item = { installation_id: installationId, item_key: type + ":" + ratingKey, item_type: type, rating_key: ratingKey, title, summary: String(input.summary || "").slice(0, 4000), year: String(input.year || "").slice(0, 8), poster_url: String(input.posterUrl || "").slice(0, 2000) };
        const saved = await supabaseFavoritesRequest("POST", installationId, item);
        return sendJson(res, 200, { item: saved[0] || item });
      }
      if (req.method === "DELETE" && url.pathname === "/api/app/favorites") {
        const ratingKey = url.searchParams.get("ratingKey") || "";
        const type = url.searchParams.get("type") || "";
        if (!/^\d{1,20}$/.test(ratingKey) || !["movie", "show"].includes(type)) return sendJson(res, 400, { error: "Favori invalide." });
        const endpoint = new URL(supabaseUrl + "/rest/v1/app_favorites");
        endpoint.searchParams.set("installation_id", "eq." + installationId);
        endpoint.searchParams.set("item_key", "eq." + type + ":" + ratingKey);
        const response = await fetch(endpoint, { method: "DELETE", headers: supabaseStorageHeaders({ Prefer: "return=minimal" }), signal: AbortSignal.timeout(10000) });
        if (!response.ok) throw new Error("Suppression du favori impossible (HTTP " + response.status + ").");
        return sendJson(res, 200, { removed: true });
      }
      return sendJson(res, 405, { error: "Méthode non autorisée." });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Stockage des favoris indisponible." }); }
  }
  if (url.pathname === "/api/sources" && req.method === "GET") {
    if (!requireAdmin(req, res)) return;
    try {
      const sources = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,version,manifest,status,installed_at", order: "name.asc" });
      return sendJson(res, 200, { sources: sources.map(sourceManifestFromRow) });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Liste des add-ons indisponible." }); }
  }
  if (url.pathname === "/api/sources/install" && req.method === "POST") {
    if (!requireAdmin(req, res)) return;
    try {
      const input = await body(req);
      const manifestUrl = String(input.manifestUrl || "");
      const manifest = await requestSourceJson(manifestUrl, { timeoutMs: 8000, maxResponseBytes: 128 * 1024 });
      const validation = validateSourceManifest(manifest);
      if (!validation.valid) return sendJson(res, 400, { error: "Manifeste invalide.", details: validation.errors });
      const saved = await sourceRegistryRequest("source_connectors", "POST", { on_conflict: "source_id", select: "source_id,name,version,manifest,status,installed_at" }, {
        source_id: manifest.sourceId, name: manifest.name, version: manifest.version,
        manifest, status: "installed", updated_at: new Date().toISOString()
      }, "resolution=merge-duplicates,return=representation");
      return sendJson(res, 200, { source: sourceManifestFromRow(saved[0]) });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Installation de l’add-on impossible." }); }
  }
  if (url.pathname.startsWith("/api/sources/") && req.method === "DELETE") {
    if (!requireAdmin(req, res)) return;
    try {
      const sourceId = decodeURIComponent(url.pathname.slice("/api/sources/".length));
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId)) return sendJson(res, 400, { error: "Identifiant d’add-on invalide." });
      await sourceRegistryRequest("source_connectors", "DELETE", { source_id: "eq." + sourceId }, null, "return=minimal");
      return sendJson(res, 200, { removed: true });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Suppression impossible." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/sources") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const sources = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,version,manifest,status,installed_at", status: "neq.blocked", order: "name.asc" });
      const preferences = await sourceRegistryRequest("profile_source_preferences", "GET", { select: "source_id,enabled,sort_order", installation_id: "eq." + installationId, profile_key: "eq.default" });
      const prefMap = new Map(preferences.map(item => [item.source_id, item]));
      return sendJson(res, 200, { sources: sources.map(row => ({ ...sourceManifestFromRow(row), enabled: prefMap.has(row.source_id) ? prefMap.get(row.source_id).enabled : row.status === "installed" })) });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Chargement des add-ons impossible." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/app/sources/preferences") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const input = await body(req);
      const sourceId = String(input.sourceId || "");
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId) || typeof input.enabled !== "boolean") return sendJson(res, 400, { error: "Préférence d’add-on invalide." });
      const installed = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,status", source_id: "eq." + sourceId, limit: "1" });
      if (!installed.length || installed[0].status !== "installed") return sendJson(res, 404, { error: "Cet add-on n’est pas installé." });
      await sourceRegistryRequest("profile_source_preferences", "POST", { on_conflict: "installation_id,profile_key,source_id" }, {
        installation_id: installationId, profile_key: "default", source_id: sourceId, enabled: input.enabled, updated_at: new Date().toISOString()
      }, "resolution=merge-duplicates,return=minimal");
      return sendJson(res, 200, { sourceId, enabled: input.enabled });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Enregistrement de la préférence impossible." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/unified-catalog") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const type = url.searchParams.get("type") || "movie";
    if (!["movie", "show", "all"].includes(type)) return sendJson(res, 400, { error: "Type de catalogue invalide." });
    try {
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", status: "eq.installed" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "source_id,enabled,sort_order", installation_id: "eq." + installationId, profile_key: "eq.default", order: "sort_order.asc" })
      ]);
      const prefMap = new Map(preferences.map(item => [item.source_id, item.enabled]));
      const active = sources.filter(source => prefMap.has(source.source_id) ? prefMap.get(source.source_id) === true : true);
      const results = await Promise.allSettled(active.filter(source => source.manifest.capabilities.includes("catalog")).map(source => loadConnectorCatalog(source, type)));
      const items = results.flatMap(result => result.status === "fulfilled" ? result.value : []);
      const unique = new Map();
      for (const item of items) {
        const key = item.tmdbId ? "tmdb:" + item.tmdbId : item.title.toLowerCase() + ":" + item.year;
        if (!unique.has(key)) unique.set(key, item);
      }
      return sendJson(res, 200, { items: [...unique.values()], sources: active.length, failedSources: results.filter(item => item.status === "rejected").length });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Catalogue des add-ons indisponible." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/source-playback") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const sourceId = url.searchParams.get("sourceId") || "";
      const itemId = url.searchParams.get("itemId") || "";
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId) || !itemId || itemId.length > 180) return sendJson(res, 400, { error: "Référence de lecture invalide." });
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", source_id: "eq." + sourceId, status: "eq.installed", limit: "1" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "enabled", installation_id: "eq." + installationId, profile_key: "eq.default", source_id: "eq." + sourceId, limit: "1" })
      ]);
      if (!sources.length || (preferences.length && preferences[0].enabled !== true)) return sendJson(res, 404, { error: "Cette source n’est pas activée." });
      const source = sources[0];
      if (!source.manifest.capabilities.includes("playback")) return sendJson(res, 409, { error: "Cette source ne prend pas en charge la lecture." });
      const endpoint = new URL(source.manifest.transport.baseUrl.replace(/\/+$/, "") + "/playback");
      endpoint.searchParams.set("id", itemId);
      const season = url.searchParams.get("season");
      const episode = url.searchParams.get("episode");
      if (season !== null || episode !== null) {
        if (!/^\\d{1,3}$/.test(season || "") || !/^\\d{1,3}$/.test(episode || "")) return sendJson(res, 400, { error: "Référence d’épisode invalide." });
        endpoint.searchParams.set("season", season);
        endpoint.searchParams.set("episode", episode);
      }
      const data = await requestSourceJson(endpoint.toString(), { timeoutMs: source.manifest.limits?.requestTimeoutMs || 8000, maxResponseBytes: 256 * 1024 });
      if (typeof data.url !== "string" || !validateSourceUrlSyntax(data.url)) return sendJson(res, 502, { error: "Le connecteur n’a pas fourni d’URL HTTPS valide." });
      const mediaUrl = new URL(data.url);
      await resolvePublicHost(mediaUrl.hostname.replace(/^\[|\]$/g, ""));
      return sendJson(res, 200, { url: mediaUrl.toString(), title: String(data.title || "").slice(0, 300), subtitles: Array.isArray(data.subtitles) ? data.subtitles.slice(0, 10) : [] });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Résolution de lecture impossible." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/metadata/search") {
    try {
      const query = url.searchParams.get("query") || "";
      const page = url.searchParams.get("page") || "1";
      return sendJson(res, 200, await searchTmdb(query, tmdbReadAccessToken, { page, language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Recherche TMDB impossible." });
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/metadata/season") {
    try {
      const id = url.searchParams.get("id") || "";
      const season = url.searchParams.get("season") || "";
      return sendJson(res, 200, await getTmdbSeasonEpisodes(id, season, tmdbReadAccessToken, { language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Épisodes TMDB indisponibles." });
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/metadata/details") {
    try {
      const id = url.searchParams.get("id") || "";
      const type = url.searchParams.get("type") || "";
      return sendJson(res, 200, await getTmdbDetails(id, type, tmdbReadAccessToken, { language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Détails TMDB indisponibles." });
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/catalog") {
    try {
      const type = url.searchParams.get("type");
      if (type !== "movie" && type !== "show") return sendJson(res, 400, { error: "Le type doit être movie ou show." });
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Le compte Plex n'est pas connecté dans l'administration." });
      return sendJson(res, 200, await getPlexCatalog(token, type));
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de charger le catalogue Plex." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/details") {
    try {
      const ratingKey = url.searchParams.get("ratingKey") || "";
      if (!/^\d{1,20}$/.test(ratingKey)) return sendJson(res, 400, { error: "Identifiant Plex invalide." });
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Le compte Plex n'est pas connecté dans l'administration." });
      return sendJson(res, 200, await getPlexItemDetails(token, ratingKey));
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de charger les détails Plex." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/season") {
    try {
      const ratingKey = url.searchParams.get("ratingKey") || "";
      if (!/^\d{1,20}$/.test(ratingKey)) return sendJson(res, 400, { error: "Identifiant de saison invalide." });
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Le compte Plex n'est pas connecté dans l'administration." });
      const episodes = await getPlexSeasonEpisodes(token, ratingKey);
      return sendJson(res, 200, { count: episodes.length, episodes });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de charger les épisodes Plex." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/stream") {
    try {
      const ratingKey = url.searchParams.get("ratingKey") || "";
      if (!/^\d{1,20}$/.test(ratingKey)) return sendJson(res, 400, { error: "Identifiant Plex invalide." });
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Le compte Plex n'est pas connecté." });
      return await proxyPlexStream(token, ratingKey, req.headers.range || "", res);
    } catch (error) {
      if (!res.headersSent) return sendJson(res, 502, { error: error.message || "Impossible de démarrer la lecture Plex." });
      res.destroy(error);
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/image") {
    try {
      const imagePath = url.searchParams.get("path") || "";
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Le compte Plex n'est pas connecté." });
      const artwork = await getPlexArtwork(token, imagePath);
      res.writeHead(200, { "Content-Type": artwork.contentType, "Cache-Control": "public, max-age=" + artworkCacheMaxAgeSeconds + ", immutable", "X-Content-Type-Options": "nosniff" });
      return res.end(artwork.body);
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de charger l'affiche." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/session") return sendJson(res, 200, { authenticated: isAuthenticated(req) });
  if (req.method === "POST" && url.pathname === "/api/login") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    const key = req.socket.remoteAddress || "unknown";
    const state = attempts.get(key) || { count: 0, until: 0 };
    if (state.until > Date.now()) return sendJson(res, 429, { error: "Trop de tentatives. Réessayez plus tard." });
    try {
      const input = await body(req);
      const username = typeof input.username === "string" ? input.username : "";
      const password = typeof input.password === "string" ? input.password : "";
      if (username !== adminUsername || !password || password.length > 1024 || !(await verifyPassword(password))) {
        state.count += 1;
        if (state.count >= 5) state.until = Date.now() + 5 * 60 * 1000;
        attempts.set(key, state);
        return sendJson(res, 401, { error: "Mot de passe incorrect." });
      }
      attempts.delete(key);
      return sendJson(res, 200, { authenticated: true }, { "Set-Cookie": cookie(makeSession(), ttl) });
    } catch { return sendJson(res, 400, { error: "Requête invalide." }); }
  }
  if (url.pathname.startsWith("/api/plex/") && !requireAdmin(req, res)) return;
  if (req.method === "GET" && url.pathname === "/api/plex/status") {
    try {
      const token = await readPlexToken();
      if (!token) return sendJson(res, 200, { connected: false, servers: [] });
      const servers = await getPlexServers(token);
      return sendJson(res, 200, { connected: true, servers });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de vérifier Plex." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/plex/libraries") {
    try {
      const token = await readPlexToken();
      if (!token) return sendJson(res, 409, { error: "Connectez d'abord votre compte Plex." });
      const result = await getPlexLibraries(token);
      return sendJson(res, 200, result);
    } catch (error) { return sendJson(res, 502, { error: error.message || "Impossible de charger les bibliothèques Plex." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/plex/connect") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    try {
      const response = await fetch("https://plex.tv/api/v2/pins?strong=true", {
        method: "POST",
        headers: { Accept: "application/json", "X-Plex-Product": plexProduct, "X-Plex-Client-Identifier": plexClientIdentifier }
      });
      if (!response.ok) return sendJson(res, 502, { error: "Plex n'a pas pu créer la demande d'autorisation." });
      const pin = await response.json();
      if (!pin.id || !pin.code) return sendJson(res, 502, { error: "Réponse d'autorisation Plex incomplète." });
      const authParams = new URLSearchParams({ clientID: plexClientIdentifier, code: pin.code, "context[device][product]": plexProduct });
      return sendJson(res, 200, { pinId: pin.id, code: pin.code, authUrl: "https://app.plex.tv/auth#?" + authParams.toString() });
    } catch { return sendJson(res, 502, { error: "Impossible de contacter Plex pour commencer la connexion." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/plex/poll") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    try {
      const input = await body(req);
      const pinId = String(input.pinId || "");
      const code = typeof input.code === "string" ? input.code : "";
      if (!/^\d{1,20}$/.test(pinId) || !/^[a-z0-9]{8,80}$/i.test(code)) return sendJson(res, 400, { error: "Demande Plex invalide." });
      const pollUrl = "https://plex.tv/api/v2/pins/" + encodeURIComponent(pinId) + "?" + new URLSearchParams({ code }).toString();
      const response = await fetch(pollUrl, { headers: { Accept: "application/json", "X-Plex-Client-Identifier": plexClientIdentifier, "X-Plex-Product": plexProduct } });
      if (!response.ok) return sendJson(res, 502, { error: "La vérification auprès de Plex a échoué." });
      const pin = await response.json();
      if (!pin.authToken) return sendJson(res, 200, { authorized: false });
      await savePlexToken(pin.authToken);
      const servers = await getPlexServers(pin.authToken);
      return sendJson(res, 200, { authorized: true, connected: true, servers });
    } catch (error) { return sendJson(res, 502, { error: error.message || "La connexion Plex n'a pas pu être enregistrée." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/plex/disconnect") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    invalidatePlexConnectionCache();
    try { await unlink(plexTokenFile); } catch (error) { if (error.code !== "ENOENT") return sendJson(res, 500, { error: "Impossible de supprimer les informations Plex." }); }
    return sendJson(res, 200, { connected: false });
  }
  if (req.method === "POST" && url.pathname === "/api/logout") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    return sendJson(res, 200, { authenticated: false }, { "Set-Cookie": cookie("", 0) });
  }
  if (url.pathname.startsWith("/api/")) return sendJson(res, 404, { error: "Route inconnue." });
  if (req.method !== "GET" && req.method !== "HEAD") { res.writeHead(405, { Allow: "GET, HEAD" }); res.end(); return; }
  return serveStatic(url.pathname, res);
});
server.listen(port, "0.0.0.0", () => console.log("Ultimate Stream Admin prêt sur le port " + port));
