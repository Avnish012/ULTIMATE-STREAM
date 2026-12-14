import { validateSourceUrlSyntax } from "./secure-transport.mjs";

/**
 * Normalize a connector's playback response into bounded, safe URL candidates.
 * DNS/public-IP validation remains mandatory in the caller before returning a URL.
 */
export function normalizePlaybackStreams(data, limit = 8) {
  if (!data || typeof data !== "object" || Array.isArray(data)) return [];
  const candidates = Array.isArray(data.streams)
    ? data.streams
    : (typeof data.url === "string" ? [data] : []);
  const boundedLimit = Number.isInteger(limit) ? Math.min(8, Math.max(1, limit)) : 8;
  return candidates.slice(0, boundedLimit).flatMap(stream => {
    if (!stream || typeof stream !== "object" || Array.isArray(stream) ||
        typeof stream.url !== "string" || !validateSourceUrlSyntax(stream.url)) return [];
    const rawHeaders = stream.headers && typeof stream.headers === "object" && !Array.isArray(stream.headers) ? stream.headers : {};
    const headers = {};
    const allowedHeaders = new Set(["user-agent", "referer", "origin", "cookie", "authorization", "accept", "accept-language", "range"]);
    for (const [name, value] of Object.entries(rawHeaders).slice(0, 16)) {
      const lower = String(name).toLowerCase();
      if (/^[a-z0-9-]{1,64}$/i.test(name) && (allowedHeaders.has(lower) || lower.startsWith("x-")) &&
          typeof value === "string" && value.length <= 4096 && !/[\r\n]/.test(value)) headers[name] = value;
    }
    return [{
      url: new URL(stream.url).toString(),
      headers,
      title: String(stream.title || data.title || "").slice(0, 300),
      quality: String(stream.quality || "").slice(0, 40),
      language: String(stream.language || "").slice(0, 40),
      format: String(stream.format || "").slice(0, 20)
    }];
  });
}
