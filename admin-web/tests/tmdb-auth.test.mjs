import test from "node:test";
import assert from "node:assert/strict";
import { createTmdbAuth } from "../source-engine/tmdb-client.mjs";

const v3Key = "0123456789abcdef0123456789abcdef";
const v4Token = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJ0ZXN0In0.signature";

test("TMDB v3 key is sent as api_key query parameter", () => {
  const auth = createTmdbAuth(v3Key, { query: "Dune", page: 2 });
  assert.deepEqual(auth.params, { query: "Dune", page: 2, api_key: v3Key });
  assert.deepEqual(auth.headers, {});
});

test("TMDB v4 read token is sent as Bearer header", () => {
  const auth = createTmdbAuth(v4Token, { query: "Dune" });
  assert.deepEqual(auth.params, { query: "Dune" });
  assert.equal(auth.headers.Authorization, "Bearer " + v4Token);
});

test("TMDB credentials with invalid formats are rejected", () => {
  assert.throws(() => createTmdbAuth("not-a-valid-key"), /absent ou invalide/);
});
