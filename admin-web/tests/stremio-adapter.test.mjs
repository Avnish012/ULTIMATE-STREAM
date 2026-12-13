import test from "node:test";
import assert from "node:assert/strict";
import { normalizeStremioManifest, normalizeStremioStreams } from "../source-engine/stremio-adapter.mjs";

test("accepts a Stremio stream manifest and derives its endpoint base", () => {
  const result = normalizeStremioManifest({
    id: "org.example.streams", name: "Example Streams", version: "1.2.0",
    resources: ["stream"], types: ["movie", "series"], idProperty: "imdb_id"
  }, "https://addons.example.com/stremio/manifest.json");
  assert.equal(result.baseUrl, "https://addons.example.com/stremio");
  assert.deepEqual(result.types, ["movie", "series"]);
});

test("rejects add-ons without the stream resource", () => {
  assert.throws(() => normalizeStremioManifest({
    id: "org.example.catalog", name: "Catalog", version: "1.0.0",
    resources: ["catalog"], types: ["movie"]
  }, "https://addons.example.com/manifest.json"), /ne fournit pas de flux vidéo/);
});

test("normalizes only direct HTTPS streams", () => {
  const result = normalizeStremioStreams({ streams: [
    { url: "https://cdn.example.com/movie.m3u8", title: "1080p", quality: "1080p" },
    { url: "http://cdn.example.com/movie.mp4" },
    { url: "https://user:pass@cdn.example.com/movie.mp4" },
    { infoHash: "deadbeef" }
  ] });
  assert.equal(result.length, 1);
  assert.equal(result[0].quality, "1080p");
});

test("limits returned Stremio streams", () => {
  const streams = Array.from({ length: 12 }, (_, index) => ({ url: `https://cdn.example.com/${index}.mp4` }));
  assert.equal(normalizeStremioStreams({ streams }).length, 8);
});
