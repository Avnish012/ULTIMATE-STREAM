const SOURCE_ID = /^[a-z][a-z0-9-]{2,47}$/;
const SEMVER = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-[0-9A-Za-z.-]+)?$/;
const CAPABILITIES = new Set(["catalog", "search", "metadata", "playback", "subtitles"]);
const MEDIA_TYPES = new Set(["movie", "series", "anime", "live"]);

function isPlainObject(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function isHttpsUrl(value) {
  if (typeof value !== "string") return false;
  try {
    const url = new URL(value);
    return url.protocol === "https:" && Boolean(url.hostname) && !url.username && !url.password;
  } catch {
    return false;
  }
}

/**
 * Performs dependency-free structural validation. Network destination checks
 * must still run immediately before every outbound request (DNS/IP included).
 */
export function validateSourceManifest(manifest) {
  const errors = [];
  const add = (path, message) => errors.push({ path, message });
  if (!isPlainObject(manifest)) return { valid: false, errors: [{ path: "$", message: "Un objet JSON est requis." }] };

  const allowed = new Set(["manifestVersion", "sourceId", "name", "version", "description", "website", "capabilities", "transport", "catalogs", "limits"]);
  for (const key of Object.keys(manifest)) if (!allowed.has(key)) add(key, "Propriété non autorisée.");
  if (manifest.manifestVersion !== 1) add("manifestVersion", "Version de manifeste non prise en charge.");
  if (typeof manifest.sourceId !== "string" || !SOURCE_ID.test(manifest.sourceId)) add("sourceId", "Identifiant de source invalide.");
  if (typeof manifest.name !== "string" || manifest.name.trim().length < 2 || manifest.name.length > 80) add("name", "Le nom doit contenir de 2 à 80 caractères.");
  if (typeof manifest.version !== "string" || !SEMVER.test(manifest.version)) add("version", "Version semver invalide.");
  if (typeof manifest.description !== "string" || manifest.description.length > 500) add("description", "Description invalide (500 caractères maximum).");
  if (manifest.website !== undefined && !isHttpsUrl(manifest.website)) add("website", "L'adresse du site doit utiliser HTTPS.");
  if (!Array.isArray(manifest.capabilities) || manifest.capabilities.length === 0) add("capabilities", "Au moins une capacité est requise.");
  else {
    if (new Set(manifest.capabilities).size !== manifest.capabilities.length) add("capabilities", "Les capacités ne doivent pas être dupliquées.");
    manifest.capabilities.forEach((item, index) => { if (!CAPABILITIES.has(item)) add(`capabilities[${index}]`, "Capacité inconnue."); });
  }
  if (!isPlainObject(manifest.transport)) add("transport", "Configuration de transport requise.");
  else {
    for (const key of Object.keys(manifest.transport)) if (!["protocol", "baseUrl", "catalogPath", "playbackPath"].includes(key)) add(`transport.${key}`, "Propriété non autorisée.");
    if (manifest.transport.protocol !== "https-json-v1") add("transport.protocol", "Protocole non pris en charge.");
    if (!isHttpsUrl(manifest.transport.baseUrl)) add("transport.baseUrl", "L'adresse du connecteur doit utiliser HTTPS.");
    if (manifest.transport.catalogPath !== undefined && (typeof manifest.transport.catalogPath !== "string" || !manifest.transport.catalogPath.startsWith("/") || manifest.transport.catalogPath.length > 300 || /[?#\\]/.test(manifest.transport.catalogPath))) add("transport.catalogPath", "Chemin de catalogue invalide.");
    if (manifest.transport.playbackPath !== undefined && (typeof manifest.transport.playbackPath !== "string" || !manifest.transport.playbackPath.startsWith("/") || manifest.transport.playbackPath.length > 300 || /[?#\\\\]/.test(manifest.transport.playbackPath))) add("transport.playbackPath", "Chemin de lecture invalide.");
  }
  if (manifest.catalogs !== undefined) {
    if (!Array.isArray(manifest.catalogs)) add("catalogs", "Un tableau est requis.");
    else manifest.catalogs.forEach((catalog, index) => {
      const path = `catalogs[${index}]`;
      if (!isPlainObject(catalog)) { add(path, "Un objet catalogue est requis."); return; }
      for (const key of Object.keys(catalog)) if (!["catalogId", "title", "mediaTypes"].includes(key)) add(`${path}.${key}`, "Propriété non autorisée.");
      if (typeof catalog.catalogId !== "string" || !/^[a-z][a-z0-9-]{1,47}$/.test(catalog.catalogId)) add(`${path}.catalogId`, "Identifiant de catalogue invalide.");
      if (!Array.isArray(catalog.mediaTypes) || catalog.mediaTypes.length === 0 || catalog.mediaTypes.some(type => !MEDIA_TYPES.has(type))) add(`${path}.mediaTypes`, "Types de médias invalides.");
      if (catalog.title !== undefined && (typeof catalog.title !== "string" || catalog.title.length > 80)) add(`${path}.title`, "Titre de catalogue invalide.");
    });
  }
  if (manifest.limits !== undefined) {
    if (!isPlainObject(manifest.limits)) add("limits", "Un objet de limites est requis.");
    else {
      for (const [key, value] of Object.entries(manifest.limits)) {
        if (key === "requestTimeoutMs" && (!Number.isInteger(value) || value < 1000 || value > 30000)) add("limits.requestTimeoutMs", "La valeur doit être comprise entre 1000 et 30000 ms.");
        else if (key === "maxResponseBytes" && (!Number.isInteger(value) || value < 1024 || value > 5242880)) add("limits.maxResponseBytes", "La valeur doit être comprise entre 1024 et 5242880 octets.");
        else if (!["requestTimeoutMs", "maxResponseBytes"].includes(key)) add(`limits.${key}`, "Limite inconnue.");
      }
    }
  }
  return { valid: errors.length === 0, errors };
}

export function isAllowedSourceUrl(value) {
  return isHttpsUrl(value);
}
