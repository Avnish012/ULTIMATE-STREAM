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

test("accepts manifests that omit idProperty using the Stremio IMDb default", () => {
  const result = normalizeStremioManifest({
    id: "org.example.defaultids", name: "Default IDs", version: "1.0.0",
    resources: ["stream"], types: ["movie"]
  }, "https://addons.example.com/manifest.json");
  assert.equal(result.sourceId.startsWith("stremio-"), true);
});

test("rejects add-ons that explicitly use an incompatible identifier", () => {
  assert.throws(() => normalizeStremioManifest({
    id: "org.example.kitsu", name: "Kitsu IDs", version: "1.0.0",
    resources: ["stream"], types: ["movie"], idProperty: "kitsu_id"
  }, "https://addons.example.com/manifest.json"), /identifiant incompatible/);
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
