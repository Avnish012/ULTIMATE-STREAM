import test from "node:test";
import assert from "node:assert/strict";
import { isAllowedSourceUrl, validateSourceManifest } from "../source-engine/manifest.mjs";

const validManifest = {
  manifestVersion: 1,
  sourceId: "studio-catalog",
  name: "Studio Catalog",
  version: "1.2.0",
  description: "Connecteur de catalogue de démonstration.",
  capabilities: ["catalog", "search", "metadata"],
  transport: { protocol: "https-json-v1", baseUrl: "https://connector.example/api" },
  catalogs: [{ catalogId: "films", mediaTypes: ["movie"] }],
  limits: { requestTimeoutMs: 8000, maxResponseBytes: 1048576 }
};

test("accepts a valid Ultimate Stream source manifest", () => {
  assert.deepEqual(validateSourceManifest(validManifest), { valid: true, errors: [] });
});

test("rejects unsupported versions and unknown properties", () => {
  const result = validateSourceManifest({ ...validManifest, manifestVersion: 2, executable: "run()" });
  assert.equal(result.valid, false);
  assert.ok(result.errors.some(error => error.path === "manifestVersion"));
  assert.ok(result.errors.some(error => error.path === "executable"));
});

test("rejects non-HTTPS connector endpoints", () => {
  const result = validateSourceManifest({
    ...validManifest,
    transport: { protocol: "https-json-v1", baseUrl: "http://connector.example/api" }
  });
  assert.ok(result.errors.some(error => error.path === "transport.baseUrl"));
});

test("rejects malformed capabilities and unsafe limits", () => {
  const result = validateSourceManifest({
    ...validManifest,
    capabilities: ["catalog", "unknown"],
    limits: { requestTimeoutMs: 90000 }
  });
  assert.ok(result.errors.some(error => error.path.startsWith("capabilities")));
  assert.ok(result.errors.some(error => error.path === "limits.requestTimeoutMs"));
});

test("URL helper accepts HTTPS only", () => {
  assert.equal(isAllowedSourceUrl("https://connector.example"), true);
  assert.equal(isAllowedSourceUrl("http://connector.example"), false);
  assert.equal(isAllowedSourceUrl("file:///etc/passwd"), false);
  assert.equal(isAllowedSourceUrl("https://user:pass@connector.example"), false);
});
