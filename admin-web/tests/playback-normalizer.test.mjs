import test from "node:test";
import assert from "node:assert/strict";
import { normalizePlaybackStreams } from "../source-engine/playback-normalizer.mjs";

test("normalizes a legacy single-url playback response", () => {
  const result = normalizePlaybackStreams({ url: "https://cdn.example.com/video.m3u8", title: "Film" });
  assert.equal(result.length, 1);
  assert.equal(result[0].url, "https://cdn.example.com/video.m3u8");
  assert.equal(result[0].title, "Film");
});

test("normalizes multiple streams and preserves safe display metadata", () => {
  const result = normalizePlaybackStreams({ streams: [
    { url: "https://cdn.example.com/1080.m3u8", quality: "1080p", language: "fr", format: "hls",
      headers: { "User-Agent": "Player/1.0", Cookie: "session=abc", Host: "blocked.example", "X-Key": "abc", "X-Bad": "bad\r\nvalue" } },
    { url: "https://cdn.example.com/720.mpd", quality: "720p", format: "dash" }
  ] });
  assert.equal(result.length, 2);
  assert.equal(result[0].quality, "1080p");
  assert.equal(result[1].format, "dash");
  assert.deepEqual(result[0].headers, { "User-Agent": "Player/1.0", Cookie: "session=abc", "X-Key": "abc" });
});

test("rejects insecure or malformed stream URLs", () => {
  const result = normalizePlaybackStreams({ streams: [
    { url: "http://cdn.example.com/video.mp4" },
    { url: "https://user:pass@cdn.example.com/video.mp4" },
    { url: "not-a-url" },
    null
  ] });
  assert.deepEqual(result, []);
});

test("limits each connector to at most eight streams", () => {
  const streams = Array.from({ length: 12 }, (_, index) => ({ url: `https://cdn.example.com/${index}.mp4` }));
  assert.equal(normalizePlaybackStreams({ streams }).length, 8);
});
