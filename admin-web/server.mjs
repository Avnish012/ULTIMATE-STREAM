import { createHash, createHmac, randomBytes, randomUUID, scrypt as scryptCallback, timingSafeEqual } from "node:crypto";
import { promisify } from "node:util";
import { createServer } from "node:http";
import { extname, join, normalize } from "node:path";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { getTmdbCatalog, getTmdbSeasonalCatalog, getTmdbDetails, getTmdbSeasonEpisodes, searchTmdb } from "./source-engine/tmdb-client.mjs";
import { validateSourceManifest } from "./source-engine/manifest.mjs";
import { requestSourceJson, resolvePublicHost, validateSourceUrlSyntax } from "./source-engine/secure-transport.mjs";
import { normalizePlaybackStreams } from "./source-engine/playback-normalizer.mjs";
import { normalizeStremioManifest, normalizeStremioStreams, normalizeStremioCatalog, buildStremioCatalogUrl, stremioCatalogSupportsGenre } from "./source-engine/stremio-adapter.mjs";

const scrypt = promisify(scryptCallback);
const root = fileURLToPath(new URL(".", import.meta.url));
const port = Number(process.env.PORT || 3000);
const secret = process.env.SESSION_SECRET || "";
const passwordHash = process.env.ADMIN_PASSWORD_HASH || "";
const adminUsername = process.env.ADMIN_USERNAME || "";
const tmdbCredential = process.env.TMDB_READ_ACCESS_TOKEN || process.env.TMDB_API_KEY || "";
const production = process.env.NODE_ENV === "production";
const cookieName = "us_admin_session";
const ttl = 8 * 60 * 60;
const attempts = new Map();
const supabaseUrl = (process.env.SUPABASE_URL || "").replace(/\/+$/, "");
// Prefer the current Supabase secret key; retain the legacy service_role variable for older deployments.
const supabaseServiceRoleKey = process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY || "";
function supabaseStorageHeaders(extra = {}) {
  const headers = { apikey: supabaseServiceRoleKey, ...extra };
  // New sb_secret keys are opaque API keys, not JWTs: they must not be sent as Bearer tokens.
  if (!supabaseServiceRoleKey.startsWith("sb_secret_")) {
    headers.Authorization = "Bearer " + supabaseServiceRoleKey;
  }
  return headers;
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
  const mediaType = String(item.type || item.mediaType || source.manifest.catalogs?.[0]?.mediaTypes?.[0] || "").toLowerCase();
  if (!itemId || !title || !["movie", "movies", "film", "films", "show", "series", "anime"].includes(mediaType)) return null;
  const type = ["movie", "movies", "film", "films"].includes(mediaType) ? "movie" : "show";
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
    mediaType
  };
}
async function loadConnectorCatalog(source, type) {
  const base = source.manifest.transport.baseUrl.replace(/\/+$/, "");
  const url = new URL(base + (source.manifest.transport.catalogPath || "/catalog"));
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
function validProfileKey(value) {
  return value === "default" || (typeof value === "string" && /^[a-f0-9-]{36}$/i.test(value));
}
function requestProfileKey(req) {
  const value = req.headers["x-profile-key"] || "default";
  return validProfileKey(value) ? value : "default";
}

async function supabaseFavoritesRequest(method, installationId, profileKey, payload = null, itemKey = null) {
  if (!supabaseUrl || !supabaseServiceRoleKey) throw new Error("Le stockage Supabase des favoris n'est pas configuré.");
  const endpoint = supabaseUrl + "/rest/v1/app_favorites";
  const headers = { ...supabaseStorageHeaders({ "Content-Type": "application/json", Accept: "application/json" }), Prefer: "return=representation" };
  const url = new URL(endpoint);
  if (method === "GET" || method === "DELETE") {
    url.searchParams.set("installation_id", "eq." + installationId);
    url.searchParams.set("profile_key", "eq." + profileKey);
    url.searchParams.set("select", "item_key,item_type,item_id,title,summary,year,poster_url,created_at");
    if (itemKey) url.searchParams.set("item_key", "eq." + itemKey);
    if (method === "GET") url.searchParams.set("order", "created_at.desc");
  }
  if (method === "POST") {
    url.searchParams.set("on_conflict", "installation_id,profile_key,item_key");
    url.searchParams.set("select", "item_key,item_type,item_id,title,summary,year,poster_url,created_at");
    headers.Prefer = "resolution=merge-duplicates,return=representation";
  }
  const response = await fetch(url, { method, headers, body: payload ? JSON.stringify(payload) : undefined, signal: AbortSignal.timeout(10000) });
  if (!response.ok) throw new Error("Stockage des favoris indisponible (HTTP " + response.status + ").");
  return response.status === 204 ? [] : await response.json();
}

async function supabaseWatchStateRequest(method, installationId, profileKey, payload = null, itemKey = null) {
  if (!supabaseUrl || !supabaseServiceRoleKey) throw new Error("Le stockage de l'historique n'est pas configuré.");
  const url = new URL(supabaseUrl + "/rest/v1/app_watch_state");
  const headers = supabaseStorageHeaders({ "Content-Type": "application/json", Accept: "application/json", Prefer: "return=representation" });
  if (method === "GET" || method === "DELETE") {
    url.searchParams.set("installation_id", "eq." + installationId);
    url.searchParams.set("profile_key", "eq." + profileKey);
    url.searchParams.set("select", "item_key,item_type,item_id,title,summary,year,poster_url,position_ms,duration_ms,completed,updated_at");
    if (method === "GET") url.searchParams.set("order", "updated_at.desc");
    if (itemKey) url.searchParams.set("item_key", "eq." + itemKey);
  }
  if (method === "POST") {
    url.searchParams.set("on_conflict", "installation_id,profile_key,item_key");
    headers.Prefer = "resolution=merge-duplicates,return=representation";
  }
  const response = await fetch(url, { method, headers, body: payload ? JSON.stringify(payload) : undefined, signal: AbortSignal.timeout(10000) });
  if (!response.ok) throw new Error("Stockage de l'historique indisponible (HTTP " + response.status + ").");
  return response.status === 204 ? [] : response.json();
}
function requireAppKey(req, res) {
  const configured = process.env.ULTIMATE_STREAM_APP_API_KEY || process.env.ULTIMATE_STREAM_API_KEY || "";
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
  if (url.pathname.startsWith("/api/app/profiles")) {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      if (req.method === "GET" && url.pathname === "/api/app/profiles") {
        let profiles = await sourceRegistryRequest("app_profiles", "GET", {
          select: "profile_key,display_name,avatar_key,is_default,created_at",
          installation_id: "eq." + installationId, order: "created_at.asc"
        });
        if (!profiles.some(profile => profile.profile_key === "default")) {
          await sourceRegistryRequest("app_profiles", "POST", { on_conflict: "installation_id,profile_key" }, {
            installation_id: installationId, profile_key: "default", display_name: "Principal",
            avatar_key: "person", is_default: true
          }, "resolution=merge-duplicates,return=minimal");
          profiles = await sourceRegistryRequest("app_profiles", "GET", {
            select: "profile_key,display_name,avatar_key,is_default,created_at",
            installation_id: "eq." + installationId, order: "created_at.asc"
          });
        }
        return sendJson(res, 200, { profiles, maxProfiles: 6 });
      }
      if (req.method === "POST" && url.pathname === "/api/app/profiles") {
        const input = await body(req);
        const displayName = String(input.displayName || "").trim().slice(0, 32);
        if (!displayName) return sendJson(res, 400, { error: "Donnez un nom au profil." });
        const profiles = await sourceRegistryRequest("app_profiles", "GET", {
          select: "profile_key", installation_id: "eq." + installationId
        });
        if (profiles.length >= 6) return sendJson(res, 409, { error: "La limite de six profils par appareil est atteinte." });
        const profile = {
          installation_id: installationId, profile_key: randomUUID(), display_name: displayName,
          avatar_key: ["person", "face", "child", "star", "pets", "robot"].includes(input.avatarKey) ? input.avatarKey : "person",
          is_default: false
        };
        const created = await sourceRegistryRequest("app_profiles", "POST", {}, profile);
        return sendJson(res, 201, { profile: created[0] || profile });
      }
      const profileKey = decodeURIComponent(url.pathname.slice("/api/app/profiles/".length));
      if (!validProfileKey(profileKey)) return sendJson(res, 400, { error: "Profil invalide." });
      if (req.method === "PATCH" && profileKey) {
        const input = await body(req);
        const displayName = String(input.displayName || "").trim().slice(0, 32);
        if (!displayName) return sendJson(res, 400, { error: "Le nom du profil est obligatoire." });
        const updated = await sourceRegistryRequest("app_profiles", "PATCH", {
          installation_id: "eq." + installationId, profile_key: "eq." + profileKey,
          select: "profile_key,display_name,avatar_key,is_default,created_at"
        }, { display_name: displayName, updated_at: new Date().toISOString() });
        if (!updated.length) return sendJson(res, 404, { error: "Profil introuvable." });
        return sendJson(res, 200, { profile: updated[0] });
      }
      if (req.method === "DELETE" && profileKey) {
        if (profileKey === "default") return sendJson(res, 409, { error: "Le profil principal ne peut pas être supprimé." });
        const profiles = await sourceRegistryRequest("app_profiles", "GET", {
          select: "profile_key", installation_id: "eq." + installationId
        });
        if (profiles.length <= 1) return sendJson(res, 409, { error: "Conservez au moins un profil." });
        await supabaseFavoritesRequest("DELETE", installationId, profileKey);
        await supabaseWatchStateRequest("DELETE", installationId, profileKey);
        await sourceRegistryRequest("profile_source_preferences", "DELETE", {
          installation_id: "eq." + installationId, profile_key: "eq." + profileKey
        }, null, "return=minimal");
        const removed = await sourceRegistryRequest("app_profiles", "DELETE", {
          installation_id: "eq." + installationId, profile_key: "eq." + profileKey
        }, null, "return=minimal");
        return sendJson(res, 200, { removed: true, profileKey });
      }
      return sendJson(res, 405, { error: "Méthode non autorisée." });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Gestion des profils indisponible." }); }
  }
  if (url.pathname === "/api/app/favorites") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      if (req.method === "GET") {
        const items = await supabaseFavoritesRequest("GET", installationId, profileKey);
        return sendJson(res, 200, { profileKey, items });
      }
      if (req.method === "POST") {
        const input = await body(req);
        const itemId = String(input.itemId || "");
        const type = input.type === "show" ? "show" : input.type === "movie" ? "movie" : "";
        const title = String(input.title || "").trim().slice(0, 300);
        if (!/^\d{1,20}$/.test(itemId) || !type || !title) return sendJson(res, 400, { error: "Informations du favori invalides." });
        const item = { installation_id: installationId, profile_key: profileKey, item_key: type + ":" + itemId, item_type: type, item_id: itemId, title, summary: String(input.summary || "").slice(0, 4000), year: String(input.year || "").slice(0, 8), poster_url: String(input.posterUrl || "").slice(0, 2000) };
        const saved = await supabaseFavoritesRequest("POST", installationId, profileKey, item);
        return sendJson(res, 200, { item: saved[0] || item });
      }
      if (req.method === "DELETE") {
        const itemId = url.searchParams.get("itemId") || "";
        const type = url.searchParams.get("type") || "";
        if (!/^\d{1,20}$/.test(itemId) || !["movie", "show"].includes(type)) return sendJson(res, 400, { error: "Favori invalide." });
        await supabaseFavoritesRequest("DELETE", installationId, profileKey, null, type + ":" + itemId);
        return sendJson(res, 200, { removed: true });
      }
      return sendJson(res, 405, { error: "Méthode non autorisée." });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Stockage des favoris indisponible." }); }
  }
  if (url.pathname === "/api/app/watch-state") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      if (req.method === "GET") {
        const items = await supabaseWatchStateRequest("GET", installationId, profileKey);
        return sendJson(res, 200, { profileKey, items: items.slice(0, 100) });
      }
      if (req.method === "POST") {
        const input = await body(req);
        const itemId = String(input.itemId || "");
        const type = ["movie", "show"].includes(input.type) ? input.type : "";
        const title = String(input.title || "").trim().slice(0, 300);
        const positionMs = Math.max(0, Math.min(7 * 24 * 60 * 60 * 1000, Number(input.positionMs) || 0));
        const durationMs = Math.max(0, Math.min(7 * 24 * 60 * 60 * 1000, Number(input.durationMs) || 0));
        if (!/^\d{1,20}$/.test(itemId) || !type || !title) return sendJson(res, 400, { error: "Informations de lecture invalides." });
        const item = {
          installation_id: installationId, profile_key: profileKey, item_key: type + ":" + itemId,
          item_type: type, item_id: itemId, title, summary: String(input.summary || "").slice(0, 4000),
          year: String(input.year || "").slice(0, 8), poster_url: String(input.posterUrl || "").slice(0, 2000),
          position_ms: Math.floor(positionMs), duration_ms: Math.floor(durationMs),
          completed: durationMs > 0 && positionMs >= durationMs - 30000, updated_at: new Date().toISOString()
        };
        const saved = await supabaseWatchStateRequest("POST", installationId, profileKey, item);
        return sendJson(res, 200, { item: saved[0] || item });
      }
      if (req.method === "DELETE") {
        const itemId = url.searchParams.get("itemId") || "";
        const type = url.searchParams.get("type") || "";
        if (!/^\d{1,20}$/.test(itemId) || !["movie", "show"].includes(type)) return sendJson(res, 400, { error: "Référence d’historique invalide." });
        await supabaseWatchStateRequest("DELETE", installationId, profileKey, null, type + ":" + itemId);
        return sendJson(res, 200, { removed: true });
      }
      return sendJson(res, 405, { error: "Méthode non autorisée." });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Historique indisponible." }); }
  }
  if (url.pathname === "/api/sources/generate" && req.method === "POST") {
    if (!requireAdmin(req, res)) return;
    try {
      const input = await body(req);
      const websiteUrl = String(input.websiteUrl || "").trim();
      if (!websiteUrl || !validateSourceUrlSyntax(websiteUrl)) return sendJson(res, 400, { error: "Saisissez une adresse HTTPS publique valide." });
      const site = new URL(websiteUrl);
      const candidates = [
        "/.well-known/ultimate-stream/catalog.json", "/catalog", "/api/catalog", "/api/v1/catalog",
        "/api/movies", "/api/films", "/api/series", "/api/shows", "/api/anime", "/api/animes",
        "/api/v1/movies", "/api/v1/films", "/api/v1/series", "/api/v1/shows",
        "/api/v1/anime", "/api/v1/animes", "/api/titles"
      ];
      let detected = null;
      let lastError = "Aucune API de catalogue JSON publique compatible n’a été détectée sur les chemins standards.";
      let notFoundCount = 0;
      const probeErrors = [];
      for (const path of candidates) {
        const endpoint = new URL(path, site.origin);
        try {
          const data = await requestSourceJson(endpoint.toString(), { timeoutMs: 5000, maxResponseBytes: 1048576 });
          const items = Array.isArray(data) ? data : data && Array.isArray(data.items) ? data.items : null;
          if (!items || !items.length) { lastError = "Une API JSON existe, mais elle ne fournit aucun élément de catalogue exploitable."; continue; }
          const sample = items.find(item => item && typeof item === "object" && !Array.isArray(item) &&
            String(item.id || item.itemId || "").trim() &&
            String(item.title || item.name || "").trim());
          if (!sample) { lastError = "Le catalogue JSON ne contient pas d’identifiant et de titre reconnus."; continue; }
          const declaredType = String(sample.type || sample.mediaType || "").toLowerCase();
          const pathType = path.toLowerCase();
          const inferredType = ["movie", "film", "movies", "films"].includes(declaredType) || /movie|film/.test(pathType)
            ? "movie" : /anime/.test(declaredType + " " + pathType) ? "anime" : "series";
          const sourceProbe = { source_id: "site-probe", name: site.hostname, manifest: { catalogs: [{ mediaTypes: [inferredType] }] } };
          const usableCount = items.slice(0, 100).map(item => normalizeConnectorItem(item, sourceProbe)).filter(Boolean).length;
          if (!usableCount) { lastError = "Des données JSON ont été trouvées, mais aucun élément ne peut être normalisé par Ultimate Stream."; continue; }
          detected = { endpoint, items, inferredType, usableCount }; break;
        } catch (error) {
          lastError = error.message || lastError;
          if (/HTTP 404\b/.test(lastError)) notFoundCount += 1;
          if (probeErrors.length < 4) probeErrors.push(path + " : " + lastError);
        }
      }
      if (!detected) {
        const noApiFound = notFoundCount === candidates.length;
        const message = noApiFound
          ? "Le site répond, mais aucun des chemins d’API de catalogue testés n’existe (HTTP 404). Il ne publie probablement pas d’API JSON compatible avec Ultimate Stream."
          : lastError;
        return sendJson(res, 422, {
          generated: false,
          error: message,
          hint: "Le générateur ne peut créer un add-on de catalogue qu’à partir d’une API HTTPS JSON publique autorisée, avec des éléments contenant id (ou itemId) et title (ou name). Un site web ou une page de téléchargement seule ne suffit pas.",
          diagnostics: probeErrors
        });
      }
      const hostSlug = site.hostname.toLowerCase().replace(/^www\./, "").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 34) || "website";
      const suffix = createHash("sha256").update(site.origin).digest("hex").slice(0, 8);
      const sourceId = ("site-" + hostSlug + "-" + suffix).slice(0, 48);
      const inferredType = detected.inferredType;
      const manifest = { manifestVersion: 1, sourceId, name: site.hostname.replace(/^www\./, "").slice(0, 80), version: "1.0.0", description: "Connecteur généré automatiquement par Ultimate Stream à partir du catalogue JSON public du site.", website: site.origin, capabilities: ["catalog"], transport: { protocol: "https-json-v1", baseUrl: site.origin, catalogPath: detected.endpoint.pathname }, catalogs: [{ catalogId: "main", title: "Catalogue", mediaTypes: [inferredType] }], limits: { requestTimeoutMs: 8000, maxResponseBytes: 1048576 } };
      const validation = validateSourceManifest(manifest);
      if (!validation.valid) return sendJson(res, 422, { generated: false, error: "Le connecteur généré n’a pas passé la validation.", details: validation.errors });
      const saved = await sourceRegistryRequest("source_connectors", "POST", { on_conflict: "source_id", select: "source_id,name,version,manifest,status,installed_at" }, { source_id: manifest.sourceId, name: manifest.name, version: manifest.version, manifest, status: "installed", updated_at: new Date().toISOString() }, "resolution=merge-duplicates,return=representation");
      return sendJson(res, 200, { generated: true, installed: true, source: sourceManifestFromRow(saved[0]), detected: { catalogPath: detected.endpoint.pathname, sampleCount: detected.usableCount, mediaType: inferredType } });
    } catch (error) { return sendJson(res, 400, { generated: false, error: error.message || "Génération de l’add-on impossible." }); }
  }
  if (url.pathname === "/api/sources/analyze" && req.method === "POST") {
    if (!requireAdmin(req, res)) return;
    try {
      const input = await body(req);
      let websiteUrl = String(input.websiteUrl || "").trim();
      if (!websiteUrl || !validateSourceUrlSyntax(websiteUrl)) {
        return sendJson(res, 400, { error: "Saisissez une adresse HTTPS publique valide." });
      }
      const parsed = new URL(websiteUrl);
      const candidates = /\.json$/i.test(parsed.pathname)
        ? [parsed.toString()]
        : [
            new URL("/.well-known/ultimate-stream.json", parsed.origin).toString(),
            new URL("/ultimate-stream.json", parsed.origin).toString(),
            new URL("/manifest.json", parsed.origin).toString()
          ];
      let lastError = "Aucun manifeste Ultimate Stream détecté sur ce site.";
      for (const manifestUrl of [...new Set(candidates)]) {
        try {
          const manifest = await requestSourceJson(manifestUrl, { timeoutMs: 6000, maxResponseBytes: 128 * 1024 });
          const validation = validateSourceManifest(manifest);
          if (!validation.valid) {
            lastError = "Un fichier JSON a été trouvé, mais il ne respecte pas le format Ultimate Stream.";
            continue;
          }
          return sendJson(res, 200, {
            compatible: true,
            manifestUrl,
            manifest: {
              sourceId: manifest.sourceId, name: manifest.name, version: manifest.version,
              description: manifest.description, capabilities: manifest.capabilities
            }
          });
        } catch (error) { lastError = error.message || lastError; }
      }
      return sendJson(res, 200, { compatible: false, message: lastError });
    } catch (error) {
      return sendJson(res, 400, { error: error.message || "Analyse du site impossible." });
    }
  }
  if (url.pathname === "/api/sources" && req.method === "GET") {
    if (!requireAdmin(req, res)) return;
    try {
      const sources = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,version,manifest,status,installed_at", order: "name.asc" });
      return sendJson(res, 200, { sources: sources.map(sourceManifestFromRow) });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Liste des add-ons indisponible." }); }
  }
  if (url.pathname === "/api/sources/stremio/install" && req.method === "POST") {
    if (!requireAdmin(req, res)) return;
    try {
      const input = await body(req);
      const manifestUrl = String(input.manifestUrl || "").trim();
      if (!validateSourceUrlSyntax(manifestUrl)) return sendJson(res, 400, { error: "L’URL du manifeste doit être une adresse HTTPS publique." });
      const manifest = await requestSourceJson(manifestUrl, { timeoutMs: 8000, maxResponseBytes: 128 * 1024 });
      const addon = normalizeStremioManifest(manifest, manifestUrl);
      await resolvePublicHost(new URL(manifestUrl).hostname);
      const storedManifest = {
        manifestVersion: 1, sourceId: addon.sourceId, name: addon.name, version: addon.version,
        description: addon.description, capabilities: [...new Set([...(addon.resources.includes("catalog") ? ["catalog"] : []), "playback"])],
        transport: { protocol: "stremio-http-v1", baseUrl: addon.baseUrl },
        stremio: { manifestUrl: addon.manifestUrl, manifestId: manifest.id, idProperty: manifest.idProperty || "imdb_id", types: addon.types, catalogs: addon.catalogs, idPrefixes: addon.idPrefixes, resources: addon.resources, logo: addon.logo, background: addon.background }
      };
      const saved = await sourceRegistryRequest("source_connectors", "POST", { on_conflict: "source_id", select: "source_id,name,version,manifest,status,installed_at" }, {
        source_id: addon.sourceId, name: addon.name, version: addon.version,
        manifest: storedManifest, status: "installed", updated_at: new Date().toISOString()
      }, "resolution=merge-duplicates,return=representation");
      return sendJson(res, 200, { installed: true, source: sourceManifestFromRow(saved[0]), protocol: "stremio" });
    } catch (error) { return sendJson(res, 422, { installed: false, error: error.message || "Import Stremio impossible." }); }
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
  if (url.pathname.startsWith("/api/sources/") && req.method === "PATCH" && url.pathname.endsWith("/status")) {
    if (!requireAdmin(req, res)) return;
    try {
      const sourceId = decodeURIComponent(url.pathname.slice("/api/sources/".length, -"/status".length));
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId)) return sendJson(res, 400, { error: "Identifiant d’add-on invalide." });
      const input = await body(req);
      if (typeof input.enabled !== "boolean") return sendJson(res, 400, { error: "État d’activation invalide." });
      const updated = await sourceRegistryRequest("source_connectors", "PATCH", {
        source_id: "eq." + sourceId, select: "source_id,name,status"
      }, { status: input.enabled ? "installed" : "disabled", updated_at: new Date().toISOString() });
      if (!updated.length) return sendJson(res, 404, { error: "Add-on introuvable." });
      return sendJson(res, 200, { sourceId, status: updated[0].status, enabled: updated[0].status === "installed" });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Modification de l’état impossible." }); }
  }
  if (url.pathname.startsWith("/api/sources/") && req.method === "DELETE") {
    if (!requireAdmin(req, res)) return;
    try {
      const sourceId = decodeURIComponent(url.pathname.slice("/api/sources/".length));
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId)) return sendJson(res, 400, { error: "Identifiant d’add-on invalide." });
      const removed = await sourceRegistryRequest("source_connectors", "DELETE", {
        source_id: "eq." + sourceId, select: "source_id"
      }, null, "return=representation");
      if (!removed.length) return sendJson(res, 404, { error: "Add-on introuvable ou déjà désinstallé." });
      return sendJson(res, 200, { removed: true, sourceId });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Suppression impossible." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/sources") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const sources = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,version,manifest,status,installed_at", status: "neq.blocked", order: "name.asc" });
      const preferences = await sourceRegistryRequest("profile_source_preferences", "GET", { select: "source_id,enabled,sort_order", installation_id: "eq." + installationId, profile_key: "eq." + profileKey });
      const prefMap = new Map(preferences.map(item => [item.source_id, item]));
      return sendJson(res, 200, { sources: sources.map(row => ({ ...sourceManifestFromRow(row), enabled: row.status === "installed" && (prefMap.has(row.source_id) ? prefMap.get(row.source_id).enabled === true : true) })) });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Chargement des add-ons impossible." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/app/sources/preferences") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const input = await body(req);
      const sourceId = String(input.sourceId || "");
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId) || typeof input.enabled !== "boolean") return sendJson(res, 400, { error: "Préférence d’add-on invalide." });
      const installed = await sourceRegistryRequest("source_connectors", "GET", { select: "source_id,status", source_id: "eq." + sourceId, limit: "1" });
      if (!installed.length || installed[0].status !== "installed") return sendJson(res, 404, { error: "Cet add-on n’est pas installé." });
      await sourceRegistryRequest("profile_source_preferences", "POST", { on_conflict: "installation_id,profile_key,source_id" }, {
        installation_id: installationId, profile_key: profileKey, source_id: sourceId, enabled: input.enabled, updated_at: new Date().toISOString()
      }, "resolution=merge-duplicates,return=minimal");
      return sendJson(res, 200, { sourceId, enabled: input.enabled });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Enregistrement de la préférence impossible." }); }
  }
  if (req.method === "GET" && url.pathname === "/api/app/sports/catalog") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const section = url.searchParams.get("section") || "live";
    if (!["live", "highlights", "discover"].includes(section)) return sendJson(res, 400, { error: "Section sportive invalide." });
    const genre = String(url.searchParams.get("genre") || "").slice(0, 80);
    const search = String(url.searchParams.get("search") || "").slice(0, 120);
    const skip = Math.min(500, Math.max(0, Number.parseInt(url.searchParams.get("skip") || "0", 10) || 0));
    try {
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", status: "eq.installed" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "source_id,enabled", installation_id: "eq." + installationId, profile_key: "eq." + profileKey })
      ]);
      const prefMap = new Map(preferences.map(item => [item.source_id, item.enabled]));
      const active = sources.filter(source => (prefMap.has(source.source_id) ? prefMap.get(source.source_id) === true : true) &&
        source.manifest?.transport?.protocol === "stremio-http-v1" &&
        source.manifest?.stremio?.resources?.includes("catalog"));
      const results = await Promise.allSettled(active.flatMap(source => {
        const catalogs = (source.manifest.stremio.catalogs || []).filter(catalog => {
          if (!stremioCatalogSupportsGenre(catalog, genre)) return false;
          const isHighlights = /highlight|replay|résumé|resume/i.test(catalog.id + " " + catalog.name);
          const isLive = /live|upcoming|network|channel/i.test(catalog.id + " " + catalog.name);
          if (section === "live") return isLive;
          if (section === "highlights") return isHighlights;
          return !isLive && !isHighlights || /sport|league|football|basket|cricket|motorsport|tennis/i.test(catalog.id + " " + catalog.name);
        });
        return catalogs.map(async catalog => {
          const endpoint = buildStremioCatalogUrl(source.manifest.transport.baseUrl, catalog, { genre, search, skip });
          const data = await requestSourceJson(endpoint.toString(), { timeoutMs: source.manifest.limits?.requestTimeoutMs || 10000, maxResponseBytes: source.manifest.limits?.maxResponseBytes || 1048576 });
          const items = normalizeStremioCatalog(data, source, catalog);
          return items.map(item => ({ ...item, section, sourceLogoUrl: source.manifest.stremio.logo || "" }));
        });
      }));
      const items = results.flatMap(result => result.status === "fulfilled" && Array.isArray(result.value) ? result.value : []).slice(0, 250);
      return sendJson(res, 200, { section, items, checkedSources: active.length, failedCatalogs: results.filter(result => result.status === "rejected").length });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Catalogue sportif indisponible." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/sports/streams") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const sourceId = url.searchParams.get("sourceId") || "";
    const itemId = url.searchParams.get("itemId") || "";
    const mediaType = url.searchParams.get("type") || "";
    if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId) || !/^[a-zA-Z0-9._:-]{1,180}$/.test(itemId) || !/^[a-zA-Z0-9_-]{1,40}$/.test(mediaType)) return sendJson(res, 400, { error: "Référence sportive invalide." });
    try {
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", source_id: "eq." + sourceId, status: "eq.installed", limit: "1" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "enabled", installation_id: "eq." + installationId, profile_key: "eq." + profileKey, source_id: "eq." + sourceId, limit: "1" })
      ]);
      if (!sources.length || (preferences.length && preferences[0].enabled !== true)) return sendJson(res, 404, { error: "Cette source sportive n’est pas activée." });
      const source = sources[0];
      const stremio = source.manifest?.stremio;
      if (source.manifest?.transport?.protocol !== "stremio-http-v1" || !stremio?.resources?.includes("stream") || !stremio.types?.includes(mediaType)) return sendJson(res, 409, { error: "Cet add-on ne prend pas en charge ce type de flux." });
      if (stremio.idPrefixes?.length && !stremio.idPrefixes.some(prefix => itemId.startsWith(prefix))) return sendJson(res, 400, { error: "Identifiant de contenu non reconnu par cet add-on." });
          const endpoint = new URL(source.manifest.transport.baseUrl.replace(/\/+$/, "") + "/stream/" + encodeURIComponent(mediaType) + "/" + encodeURIComponent(itemId) + ".json");
      const data = await requestSourceJson(endpoint.toString(), { timeoutMs: source.manifest.limits?.requestTimeoutMs || 10000, maxResponseBytes: 256 * 1024 });
      const streams = [];
      for (const stream of normalizeStremioStreams(data, 20)) {
        const mediaUrl = new URL(stream.url);
        await resolvePublicHost(mediaUrl.hostname.replace(/^\\[|\\]$/g, ""));
        streams.push({ sourceId, sourceName: source.name, ...stream });
      }
      return sendJson(res, 200, { sourceId, itemId, streams });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Flux sportif indisponible." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/unified-catalog") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const type = url.searchParams.get("type") || "movie";
    if (!["movie", "show", "all"].includes(type)) return sendJson(res, 400, { error: "Type de catalogue invalide." });
    try {
      const page = Math.min(500, Math.max(1, Number.parseInt(url.searchParams.get("page") || "1", 10) || 1));
      const catalog = await getTmdbCatalog(type, tmdbCredential, { language: "fr-FR", page });
      return sendJson(res, 200, { ...catalog, catalogProvider: "tmdb", playbackSources: "on-demand" });
    } catch (error) { return sendJson(res, 502, { error: error.message || "Catalogue TMDB indisponible." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/seasonal-catalog") {
    const installationId = req.headers["x-installation-id"] || "";
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const mauritiusNow = new Date(Date.now() + 4 * 60 * 60 * 1000);
    const month = mauritiusNow.getUTCMonth() + 1;
    const day = mauritiusNow.getUTCDate();
    const season = month === 12 ? "christmas" : month === 10 ? "halloween" : month === 2 && day <= 14 ? "valentines" : null;
    if (!season) return sendJson(res, 200, { season: null, items: [] });
    try {
      const catalog = await getTmdbSeasonalCatalog(season, tmdbCredential, { language: "fr-FR" });
      return sendJson(res, 200, catalog);
    } catch (error) { return sendJson(res, 502, { error: error.message || "Collections saisonnières indisponibles." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/source-playback-options") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    const tmdbId = Number(url.searchParams.get("tmdbId"));
    const mediaType = url.searchParams.get("type") || "";
    const season = url.searchParams.get("season");
    const episode = url.searchParams.get("episode");
    if (!Number.isSafeInteger(tmdbId) || tmdbId <= 0 || !["movie", "series"].includes(mediaType)) {
      return sendJson(res, 400, { error: "Référence TMDB ou type de média invalide." });
    }
    if ((season !== null || episode !== null) &&
        (mediaType !== "series" || !/^\d{1,3}$/.test(season || "") || !/^\d{1,3}$/.test(episode || ""))) {
      return sendJson(res, 400, { error: "Référence d’épisode invalide." });
    }
    try {
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", status: "eq.installed" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "source_id,enabled", installation_id: "eq." + installationId, profile_key: "eq." + profileKey })
      ]);
      const prefMap = new Map(preferences.map(item => [item.source_id, item.enabled]));
      const active = sources.filter(source =>
        (prefMap.has(source.source_id) ? prefMap.get(source.source_id) === true : true) &&
        source.manifest?.capabilities?.includes("playback")
      );
      const attempts = await Promise.allSettled(active.map(async source => {
        if (source.manifest.transport?.protocol === "stremio-http-v1") {
          const details = await getTmdbDetails(tmdbId, mediaType === "movie" ? "movie" : "tv", tmdbCredential, { language: "en-US" });
          const imdbId = details.imdbId;
          if (!imdbId || !/^tt\d{5,12}$/.test(imdbId)) return null;
          if (mediaType === "series" && !source.manifest.stremio?.types?.includes("series")) return null;
          if (mediaType === "movie" && !source.manifest.stremio?.types?.includes("movie")) return null;
          const videoId = mediaType === "series" && season !== null && episode !== null
            ? imdbId + ":" + season + ":" + episode : imdbId;
      const endpoint = new URL(source.manifest.transport.baseUrl.replace(/\/+$/, "") + "/stream/" + encodeURIComponent(mediaType) + "/" + encodeURIComponent(videoId) + ".json");
          const data = await requestSourceJson(endpoint.toString(), { timeoutMs: 10000, maxResponseBytes: 256 * 1024 });
          const streams = [];
          for (const stream of normalizeStremioStreams(data)) {
            const mediaUrl = new URL(stream.url);
            await resolvePublicHost(mediaUrl.hostname.replace(/^\[|\]$/g, ""));
            streams.push({ sourceId: source.source_id, sourceName: source.name, ...stream });
          }
          return streams.length ? streams : null;
        }
        let sourceItemId = String(tmdbId);
        if (source.manifest.capabilities.includes("catalog")) {
          const catalog = await loadConnectorCatalog(source, mediaType === "movie" ? "movie" : "show");
          const match = catalog.find(item => Number(item.tmdbId) === tmdbId);
          if (!match) return null;
          sourceItemId = match.sourceItemId;
        }
        const playbackPath = source.manifest.transport.playbackPath || "/playback";
        const endpoint = new URL(source.manifest.transport.baseUrl.replace(/\/+$/, "") + playbackPath);
        endpoint.searchParams.set("id", sourceItemId);
        endpoint.searchParams.set("tmdbId", String(tmdbId));
        endpoint.searchParams.set("type", mediaType);
        if (season !== null && episode !== null) {
          endpoint.searchParams.set("season", season);
          endpoint.searchParams.set("episode", episode);
        }
        const data = await requestSourceJson(endpoint.toString(), {
          timeoutMs: source.manifest.limits?.requestTimeoutMs || 8000,
          maxResponseBytes: 256 * 1024
        });
        const streams = [];
        for (const stream of normalizePlaybackStreams(data)) {
          const mediaUrl = new URL(stream.url);
          await resolvePublicHost(mediaUrl.hostname.replace(/^\\[|\\]$/g, ""));
          streams.push({
            sourceId: source.source_id,
            sourceName: source.name,
            ...stream
          });
        }
        if (streams.length === 0) throw new Error("Aucun flux HTTPS public valide n’a été fourni.");
        return streams;
      }));
      const options = attempts.flatMap(result => result.status === "fulfilled" && Array.isArray(result.value) ? result.value : []).slice(0, 50);
      return sendJson(res, 200, {
        tmdbId, type: mediaType, options,
        checkedSources: active.length,
        failedSources: attempts.filter(result => result.status === "rejected").length
      });
    } catch (error) { return sendJson(res, 503, { error: error.message || "Recherche des sources vidéo impossible." }); }
  }

  if (req.method === "GET" && url.pathname === "/api/app/source-playback") {
    const installationId = req.headers["x-installation-id"] || "";
    const profileKey = requestProfileKey(req);
    if (!validInstallationId(installationId)) return sendJson(res, 400, { error: "Identifiant d’installation invalide." });
    try {
      const sourceId = url.searchParams.get("sourceId") || "";
      const itemId = url.searchParams.get("itemId") || "";
      if (!/^[a-z][a-z0-9-]{2,47}$/.test(sourceId) || !itemId || itemId.length > 180) return sendJson(res, 400, { error: "Référence de lecture invalide." });
      const [sources, preferences] = await Promise.all([
        sourceRegistryRequest("source_connectors", "GET", { select: "source_id,name,manifest,status", source_id: "eq." + sourceId, status: "eq.installed", limit: "1" }),
        sourceRegistryRequest("profile_source_preferences", "GET", { select: "enabled", installation_id: "eq." + installationId, profile_key: "eq." + profileKey, source_id: "eq." + sourceId, limit: "1" })
      ]);
      if (!sources.length || (preferences.length && preferences[0].enabled !== true)) return sendJson(res, 404, { error: "Cette source n’est pas activée." });
      const source = sources[0];
      if (!source.manifest.capabilities.includes("playback")) return sendJson(res, 409, { error: "Cette source ne prend pas en charge la lecture." });
      const endpoint = new URL(source.manifest.transport.baseUrl.replace(/\/+$/, "") + "/playback");
      endpoint.searchParams.set("id", itemId);
      const season = url.searchParams.get("season");
      const episode = url.searchParams.get("episode");
      if (season !== null || episode !== null) {
        if (!/^\d{1,3}$/.test(season || "") || !/^\d{1,3}$/.test(episode || "")) return sendJson(res, 400, { error: "Référence d’épisode invalide." });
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
      return sendJson(res, 200, await searchTmdb(query, tmdbCredential, { page, language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Recherche TMDB impossible." });
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/metadata/season") {
    try {
      const id = url.searchParams.get("id") || "";
      const season = url.searchParams.get("season") || "";
      return sendJson(res, 200, await getTmdbSeasonEpisodes(id, season, tmdbCredential, { language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Épisodes TMDB indisponibles." });
    }
  }
  if (req.method === "GET" && url.pathname === "/api/app/metadata/details") {
    try {
      const id = url.searchParams.get("id") || "";
      const type = url.searchParams.get("type") || "";
      return sendJson(res, 200, await getTmdbDetails(id, type, tmdbCredential, { language: "fr-FR" }));
    } catch (error) {
      return sendJson(res, 502, { error: error.message || "Détails TMDB indisponibles." });
    }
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
  if (req.method === "POST" && url.pathname === "/api/logout") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    return sendJson(res, 200, { authenticated: false }, { "Set-Cookie": cookie("", 0) });
  }
  if (url.pathname.startsWith("/api/")) return sendJson(res, 404, { error: "Route inconnue." });
  if (req.method !== "GET" && req.method !== "HEAD") { res.writeHead(405, { Allow: "GET, HEAD" }); res.end(); return; }
  return serveStatic(url.pathname, res);
});
server.listen(port, "0.0.0.0", () => console.log("Ultimate Stream Admin prêt sur le port " + port));
