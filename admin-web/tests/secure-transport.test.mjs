import test from "node:test";
import assert from "node:assert/strict";
import { isPublicIp, resolvePublicHost, validateSourceUrlSyntax } from "../source-engine/secure-transport.mjs";

test("allows public IPv4 and IPv6 addresses", () => {
  assert.equal(isPublicIp("1.1.1.1"), true);
  assert.equal(isPublicIp("2606:4700:4700::1111"), true);
});

test("blocks private, loopback, link-local, documentation and reserved IPv4", () => {
  for (const ip of ["10.0.0.1", "172.16.0.1", "192.168.1.1", "127.0.0.1", "169.254.1.1", "100.64.0.1", "192.0.2.10", "198.51.100.1", "203.0.113.1", "224.0.0.1", "0.1.2.3"]) {
    assert.equal(isPublicIp(ip), false, ip);
  }
});

test("blocks non-global IPv6 and mapped private IPv4", () => {
  for (const ip of ["::1", "::", "fe80::1", "fc00::1", "2001:db8::1", "::ffff:192.168.1.2"]) {
    assert.equal(isPublicIp(ip), false, ip);
  }
});

test("rejects local names, non-HTTPS, credentials and nonstandard ports", () => {
  for (const url of [
    "http://media.example",
    "https://localhost/api",
    "https://printer.local/",
    "https://user:pass@media.example/",
    "https://media.example:8443/"
  ]) assert.equal(validateSourceUrlSyntax(url), false, url);
  assert.equal(validateSourceUrlSyntax("https://media.example.com/api"), true);
});

test("rejects DNS answers containing any private address", async () => {
  const mixedResolver = async () => [
    { address: "1.1.1.1", family: 4 },
    { address: "192.168.1.10", family: 4 }
  ];
  await assert.rejects(resolvePublicHost("source.example", mixedResolver), /privée ou réservée/);
});

test("accepts only public DNS answers", async () => {
  const publicResolver = async () => [{ address: "1.1.1.1", family: 4 }];
  assert.deepEqual(await resolvePublicHost("source.example", publicResolver), [{ address: "1.1.1.1", family: 4 }]);
});

test("returns a readable error when DNS provides a missing IP address", async () => {
  const brokenResolver = async () => [{ family: 4 }];
  await assert.rejects(
    resolvePublicHost("source.example", brokenResolver),
    /adresse IP absente ou invalide/
  );
});
