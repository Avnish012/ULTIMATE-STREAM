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
    return [{
      url: new URL(stream.url).toString(),
      title: String(stream.title || data.title || "").slice(0, 300),
      quality: String(stream.quality || "").slice(0, 40),
      language: String(stream.language || "").slice(0, 40),
      format: String(stream.format || "").slice(0, 20)
    }];
  });
}
