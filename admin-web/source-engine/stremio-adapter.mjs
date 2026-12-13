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
  // Stremio uses IMDb IDs by default when idProperty is omitted.
  const idProperties = manifest.idProperty === undefined
    ? ["imdb_id"]
    : (Array.isArray(manifest.idProperty) ? manifest.idProperty : [manifest.idProperty]);
  if (!idProperties.includes("imdb_id")) throw new Error("Cet add-on utilise un identifiant incompatible : Ultimate Stream a besoin de imdb_id pour la correspondance TMDB.");
  const types = Array.isArray(manifest.types) ? manifest.types.filter(type => ["movie", "series"].includes(type)) : [];
  if (!types.length) throw new Error("Cet add-on ne prend pas en charge les films ou séries.");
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
    types
  };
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
      format: url.pathname.split(".").pop()?.slice(0, 12) || ""
    }];
  });
}
