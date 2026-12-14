import { createHash } from "node:crypto";

const ID = /^[a-zA-Z0-9._-]{3,120}$/;

export function normalizeStremioManifest(manifest, manifestUrl) {
  if (!manifest || typeof manifest !== "object" || Array.isArray(manifest)) throw new Error("Manifeste Stremio invalide.");
  const required = ["id", "name", "version", "resources", "types"];
  for (const key of required) if (manifest[key] === undefined) throw new Error("Manifeste Stremio incomplet : " + key + ".");
  if (typeof manifest.id !== "string" || !ID.test(manifest.id)) throw new Error("Identifiant Stremio invalide.");
  if (typeof manifest.name !== "string" || !manifest.name.trim() || manifest.name.length > 100) throw new Error("Nom Stremio invalide.");
  if (typeof manifest.version !== "string" || !/^\d+\.\d+\.\d+/.test(manifest.version)) throw new Error("Version Stremio invalide.");
  const resources = (Array.isArray(manifest.resources) ? manifest.resources : []).map(item => typeof item === "string" ? item : item?.name);
  if (!resources.includes("stream")) throw new Error("Cet add-on ne fournit pas de flux vidéo (ressource stream).");
  const rawTypes = Array.isArray(manifest.types) ? manifest.types : [];
  const types = rawTypes.filter(type => ["movie", "series", "sports", "tv", "channel"].includes(type));
  if (!types.length) throw new Error("Cet add-on ne prend pas en charge les types vidéo ou sportifs reconnus.");
  const hasSportsTypes = types.some(type => ["sports", "tv", "channel"].includes(type));
  const idProperties = manifest.idProperty === undefined ? ["imdb_id"] : (Array.isArray(manifest.idProperty) ? manifest.idProperty : [manifest.idProperty]);
  if (!hasSportsTypes && !idProperties.includes("imdb_id")) throw new Error("Cet add-on utilise un identifiant incompatible pour les films et séries : imdb_id est requis.");
  const catalogs = (Array.isArray(manifest.catalogs) ? manifest.catalogs : []).slice(0, 100).flatMap(item => {
    if (!item || typeof item !== "object" || typeof item.id !== "string" || !/^[a-zA-Z0-9._ -]{1,100}$/.test(item.id)) return [];
    const type = String(item.type || "").toLowerCase();
    if (!types.includes(type)) return [];
    const extraSupported = Array.isArray(item.extraSupported) ? item.extraSupported.filter(key => typeof key === "string" && /^[a-zA-Z][a-zA-Z0-9_-]{0,40}$/.test(key)).slice(0, 20) : [];
    return [{
      id: item.id,
      type,
      name: String(item.name || item.id).slice(0, 100),
      extraSupported,
      extra: Array.isArray(item.extra) ? item.extra.slice(0, 30).filter(value => value && typeof value.name === "string").map(value => ({ name: value.name.slice(0, 40), options: Array.isArray(value.options) ? value.options.slice(0, 80).map(option => String(option).slice(0, 80)) : [] })) : []
    }];
  });
  if (hasSportsTypes && (!resources.includes("catalog") || catalogs.length === 0)) throw new Error("Cet add-on sportif doit exposer au moins un catalogue Stremio.");
  const url = new URL(manifestUrl);
  const suffix = createHash("sha256").update(manifest.id).digest("hex").slice(0, 8);
  const sourceId = "stremio-" + manifest.id.toLowerCase().replace(/[^a-z0-9-]+/g, "-").replace(/^-|-$/g, "").slice(0, 31) + "-" + suffix;
  return {
    sourceId: sourceId.slice(0, 48),
    name: manifest.name.trim().slice(0, 80),
    version: manifest.version,
    description: String(manifest.description || "Add-on Stremio importé par l’administrateur.").slice(0, 500),
    manifestUrl: url.toString(),
    baseUrl: url.origin + url.pathname.replace(/\/manifest\.json$/i, "").replace(/\/$/, ""),
    types,
    catalogs,
    idPrefixes: Array.isArray(manifest.idPrefixes) ? manifest.idPrefixes.filter(value => typeof value === "string").slice(0, 30) : [],
    resources,
    logo: typeof manifest.logo === "string" ? manifest.logo.slice(0, 2000) : "",
    background: typeof manifest.background === "string" ? manifest.background.slice(0, 2000) : ""
  };
}

export function normalizeStremioCatalog(data, source, catalog) {
  const rows = Array.isArray(data?.metas) ? data.metas : [];
  return rows.slice(0, 100).flatMap(item => {
    if (!item || typeof item !== "object" || typeof item.id !== "string" || !item.id || item.id.length > 180) return [];
    const title = String(item.name || item.title || "").trim().slice(0, 240);
    if (!title) return [];
    const https = value => {
      if (typeof value !== "string") return "";
      try { const url = new URL(value); return url.protocol === "https:" && !url.username && !url.password ? url.toString().slice(0, 2000) : ""; } catch { return ""; }
    };
    return [{
      id: source.source_id + ":" + item.id,
      sourceId: source.source_id,
      sourceName: source.name,
      sourceItemId: item.id,
      mediaType: String(item.type || catalog.type).toLowerCase(),
      title,
      summary: String(item.description || item.overview || "").slice(0, 2000),
      posterUrl: https(item.poster),
      backdropUrl: https(item.background || item.poster),
      logoUrl: https(item.logo),
      year: String(item.releaseInfo || "").slice(0, 20),
      genres: Array.isArray(item.genres) ? item.genres.slice(0, 12).map(value => String(value).slice(0, 60)) : [],
      catalogId: catalog.id,
      catalogName: catalog.name
    }];
  });
}

export function buildStremioCatalogUrl(baseUrl, catalog, { genre = "", search = "", skip = 0 } = {}) {
  const base = baseUrl.replace(/\/+$/, "");
  const url = new URL(base + "/catalog/" + encodeURIComponent(catalog.type) + "/" + encodeURIComponent(catalog.id) + ".json");
  const supported = new Set(catalog.extraSupported || []);
  const extras = [];
  if (genre && supported.has("genre")) extras.push(["genre", genre]);
  if (search && supported.has("search")) extras.push(["search", search]);
  if (skip > 0 && supported.has("skip")) extras.push(["skip", String(skip)]);
  if (extras.length) {
    const path = extras.map(([key, value]) => encodeURIComponent(key) + "=" + encodeURIComponent(value)).join("/");
    url.pathname = url.pathname.replace(/\.json$/, "/" + path + ".json");
  }
  return url;
}

export function stremioCatalogSupportsGenre(catalog, genre) {
  if (!genre) return true;
  const genreExtra = Array.isArray(catalog.extra) ? catalog.extra.find(item => item?.name === "genre") : null;
  const options = Array.isArray(genreExtra?.options) ? genreExtra.options : [];
  if (options.length) return options.includes(genre);
  const id = String(catalog.id || "").toLowerCase();
  const name = String(catalog.name || "").toLowerCase();
  const normalized = genre.toLowerCase();
  if (id.includes("league_") || /football|basketball|cricket|motorsport|tennis|baseball|hockey|rugby|mma|golf|darts|american.?football/.test(id + " " + name)) {
    return id.includes(normalized) || name.includes(normalized) ||
      id.includes(normalized.replace(/\s+/g, "_")) ||
      name.includes(normalized.replace(/\s+/g, "_"));
  }
  return true;
}

function normalizePlaybackHeaders(value) {
  if (!value || typeof value !== "object" || Array.isArray(value)) return {};
  const allowed = new Set(["user-agent", "referer", "origin", "cookie", "authorization", "accept", "accept-language", "range"]);
  const headers = {};
  for (const [rawName, rawValue] of Object.entries(value).slice(0, 16)) {
    const name = String(rawName).trim();
    const lower = name.toLowerCase();
    if (!/^[a-z0-9-]{1,64}$/i.test(name) || (!allowed.has(lower) && !lower.startsWith("x-")) ||
        typeof rawValue !== "string" || rawValue.length > 4096 || /[\r\n]/.test(rawValue)) continue;
    headers[name] = rawValue;
  }
  return headers;
}

export function normalizeStremioStreams(data, limit = 8) {
  const rows = Array.isArray(data?.streams) ? data.streams : [];
  return rows.slice(0, limit).flatMap((item, index) => {
    if (!item || typeof item !== "object" || typeof item.url !== "string") return [];
    let url;
    try { url = new URL(item.url); } catch { return []; }
    if (url.protocol !== "https:" || url.username || url.password) return [];
    return [{
      url: url.toString(),
      title: String(item.title || item.name || item.behaviorHints?.filename || "Flux " + (index + 1)).slice(0, 180),
      quality: String(item.quality || "").slice(0, 40),
      language: String(item.language || "").slice(0, 24),
      format: url.pathname.split(".").pop()?.slice(0, 12) || "",
      headers: normalizePlaybackHeaders(item.behaviorHints?.proxyHeaders?.request || item.headers)
    }];
  });
}
