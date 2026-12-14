import test from "node:test";
import assert from "node:assert/strict";
import { normalizeStremioManifest, normalizeStremioStreams, normalizeStremioCatalog, buildStremioCatalogUrl, stremioCatalogSupportsGenre } from "../source-engine/stremio-adapter.mjs";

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
    { url: "https://cdn.example.com/movie.m3u8", title: "1080p", quality: "1080p",
      behaviorHints: { proxyHeaders: { request: { "User-Agent": "UltimateStream/1.0", Referer: "https://provider.example/", Host: "evil.example", "X-Token": "abc", "X-Bad": "line\r\nbreak" } } } },
    { url: "http://cdn.example.com/movie.mp4" },
    { url: "https://user:pass@cdn.example.com/movie.mp4" },
    { infoHash: "deadbeef" }
  ] });
  assert.equal(result.length, 1);
  assert.equal(result[0].quality, "1080p");
  assert.deepEqual(result[0].headers, { "User-Agent": "UltimateStream/1.0", Referer: "https://provider.example/", "X-Token": "abc" });
});

test("limits returned Stremio streams", () => {
  const streams = Array.from({ length: 12 }, (_, index) => ({ url: `https://cdn.example.com/${index}.mp4` }));
  assert.equal(normalizeStremioStreams({ streams }).length, 8);
});

test("accepts HooFoot-style sports catalogs and custom id prefixes", () => {
  const result = normalizeStremioManifest({
    id: "org.fayallc.hoofoot", name: "Hoofoot", version: "0.2.11",
    resources: ["catalog", "meta", "stream"], types: ["sports"], idPrefixes: ["hft"],
    catalogs: [
      { type: "sports", id: "live-and-upcoming", name: "Live and Upcoming", extraSupported: ["skip", "search"] },
      { type: "sports", id: "league_Premier League", name: "Premier League", extraSupported: ["skip", "genre"] }
    ]
  }, "https://hoofoot.stravo.site/d/manifest.json");
  assert.equal(result.baseUrl, "https://hoofoot.stravo.site/d");
  assert.deepEqual(result.types, ["sports"]);
  assert.equal(result.catalogs.length, 2);
  assert.deepEqual(result.idPrefixes, ["hft"]);
});

test("accepts Nuvio-style tv, series and channel catalogs without IMDb identifiers", () => {
  const result = normalizeStremioManifest({
    id: "community.nuvio.live-sports", name: "Nuvio Live Sports", version: "3.1.3",
    resources: ["catalog", "meta", "stream"], types: ["tv", "series", "channel"],
    idPrefixes: ["nuvio_sport_"],
    catalogs: [{ type: "tv", id: "nuvio_sports_live", name: "Live Sports", extraSupported: ["genre", "search"] }]
  }, "https://nuviosports.xyz/manifest.json");
  assert.equal(result.baseUrl, "https://nuviosports.xyz");
  assert.deepEqual(result.types, ["tv", "series", "channel"]);
  assert.equal(result.catalogs[0].id, "nuvio_sports_live");
});

test("builds Stremio catalog URLs with supported extra parameters", () => {
  const url = buildStremioCatalogUrl("https://addon.example/path/", {
    type: "sports", id: "league_Premier League", extraSupported: ["genre", "skip"]
  }, { genre: "Premier League", skip: 40, search: "ignored" });
  assert.equal(url.toString(), "https://addon.example/path/catalog/sports/league_Premier%20League/genre=Premier%20League/skip=40.json");
});

test("normalizes Stremio meta cards and rejects non-HTTPS artwork", () => {
  const items = normalizeStremioCatalog({ metas: [
    { id: "hft123", type: "sports", name: "Match", poster: "https://cdn.example/match.jpg", background: "http://cdn.example/bg.jpg", description: "Résumé" },
    { id: "missing-title", type: "sports" }
  ] }, { source_id: "stremio-hoofoot", name: "Hoofoot" }, { id: "live", type: "sports", name: "Live" });
  assert.equal(items.length, 1);
  assert.equal(items[0].posterUrl, "https://cdn.example/match.jpg");
  assert.equal(items[0].backdropUrl, "");
  assert.equal(items[0].sourceItemId, "hft123");
});

test("routes sport and league filters only to catalogs that advertise or match them", () => {
  const hoofootHighlights = {
    id: "highlights_filter", name: "Highlights",
    extra: [{ name: "genre", options: ["Premier League", "LaLiga", "Bundesliga"] }]
  };
  const hoofootLeague = { id: "league_Premier League", name: "Premier League", extra: [] };
  const nuvioLive = {
    id: "nuvio_sports_live", name: "Live Sports",
    extra: [{ name: "genre", options: ["Football", "Cricket", "Basketball"] }]
  };
  const nuvioFootball = { id: "nuvio_sports_football", name: "Football", extra: [] };
  assert.equal(stremioCatalogSupportsGenre(hoofootHighlights, "Premier League"), true);
  assert.equal(stremioCatalogSupportsGenre(hoofootHighlights, "Football"), false);
  assert.equal(stremioCatalogSupportsGenre(hoofootLeague, "Premier League"), true);
  assert.equal(stremioCatalogSupportsGenre(hoofootLeague, "LaLiga"), false);
  assert.equal(stremioCatalogSupportsGenre(nuvioLive, "Cricket"), true);
  assert.equal(stremioCatalogSupportsGenre(nuvioLive, "Premier League"), false);
  assert.equal(stremioCatalogSupportsGenre(nuvioFootball, "Football"), true);
  assert.equal(stremioCatalogSupportsGenre(nuvioFootball, "Tennis"), false);
});
