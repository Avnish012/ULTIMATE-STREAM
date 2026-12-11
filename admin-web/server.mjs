import { createHmac, randomBytes, scrypt as scryptCallback, timingSafeEqual } from "node:crypto";
import { promisify } from "node:util";
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { extname, join, normalize } from "node:path";
import { fileURLToPath } from "node:url";

const scrypt = promisify(scryptCallback);
const root = fileURLToPath(new URL(".", import.meta.url));
const port = Number(process.env.PORT || 3000);
const secret = process.env.SESSION_SECRET || "";
const passwordHash = process.env.ADMIN_PASSWORD_HASH || "";
const adminUsername = process.env.ADMIN_USERNAME || "";
const production = process.env.NODE_ENV === "production";
const cookieName = "us_admin_session";
const ttl = 8 * 60 * 60;
const attempts = new Map();

if (secret.length < 32) throw new Error("SESSION_SECRET doit contenir au moins 32 caractères.");
if (!/^[a-f0-9]{32}:[a-f0-9]{128}$/i.test(passwordHash)) throw new Error("ADMIN_PASSWORD_HASH absent ou invalide.");
if (!adminUsername || adminUsername.length > 64) throw new Error("ADMIN_USERNAME absent ou invalide.");

function sign(value) {
  return createHmac("sha256", secret).update(value).digest("base64url");
}
function makeSession() {
  const payload = Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + ttl, nonce: randomBytes(16).toString("hex") })).toString("base64url");
  return payload + "." + sign(payload);
}
function isAuthenticated(req) {
  const item = (req.headers.cookie || "").split(";").map(v => v.trim()).find(v => v.startsWith(cookieName + "="));
  if (!item) return false;
  const [payload, signature] = item.slice(cookieName.length + 1).split(".");
  if (!payload || !signature) return false;
  const expected = Buffer.from(sign(payload));
  const actual = Buffer.from(signature);
  if (actual.length !== expected.length || !timingSafeEqual(actual, expected)) return false;
  try {
    const data = JSON.parse(Buffer.from(payload, "base64url").toString("utf8"));
    return Number.isInteger(data.exp) && data.exp > Math.floor(Date.now() / 1000);
  } catch { return false; }
}
function cookie(value, age) {
  return cookieName + "=" + value + "; HttpOnly; SameSite=Strict; Path=/; Max-Age=" + age + (production ? "; Secure" : "");
}
function sendJson(res, status, data, headers = {}) {
  res.writeHead(status, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store", ...headers });
  res.end(JSON.stringify(data));
}
function body(req) {
  return new Promise((resolve, reject) => {
    let raw = "";
    req.on("data", chunk => {
      raw += chunk;
      if (raw.length > 4096) { reject(new Error("Requête trop volumineuse")); req.destroy(); }
    });
    req.on("end", () => { try { resolve(JSON.parse(raw || "{}")); } catch { reject(new Error("JSON invalide")); } });
    req.on("error", reject);
  });
}
function sameOrigin(req) {
  if (!req.headers.origin) return true;
  try { return new URL(req.headers.origin).host === req.headers.host; } catch { return false; }
}
async function verifyPassword(password) {
  const [salt, hash] = passwordHash.split(":");
  const candidate = await scrypt(password, salt, 64);
  const expected = Buffer.from(hash, "hex");
  return candidate.length === expected.length && timingSafeEqual(candidate, expected);
}
async function serveStatic(pathname, res) {
  let relative;
  try { relative = pathname === "/" ? "index.html" : decodeURIComponent(pathname).replace(/^\/+/, ""); }
  catch { res.writeHead(400); res.end("Chemin invalide"); return; }
  const safe = normalize(relative);
  if (safe.startsWith("..") || safe.includes("\\")) { res.writeHead(403); res.end("Interdit"); return; }
  try {
    const file = join(root, "public", safe);
    const data = await readFile(file);
    res.writeHead(200, {
      "Content-Type": extname(file) === ".html" ? "text/html; charset=utf-8" : "application/octet-stream",
      "Cache-Control": "no-cache", "X-Content-Type-Options": "nosniff",
      "X-Frame-Options": "DENY", "Referrer-Policy": "no-referrer",
      "Content-Security-Policy": "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'; connect-src 'self'; img-src 'self' data:"
    });
    res.end(data);
  } catch { res.writeHead(404); res.end("Introuvable"); }
}
const server = createServer(async (req, res) => {
  const url = new URL(req.url || "/", "http://" + (req.headers.host || "localhost"));
  if (req.method === "GET" && url.pathname === "/api/health") return sendJson(res, 200, { status: "ok", service: "ultimate-stream-admin" });
  if (req.method === "GET" && url.pathname === "/api/session") return sendJson(res, 200, { authenticated: isAuthenticated(req) });
  if (req.method === "POST" && url.pathname === "/api/login") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    const key = req.socket.remoteAddress || "unknown";
    const state = attempts.get(key) || { count: 0, until: 0 };
    if (state.until > Date.now()) return sendJson(res, 429, { error: "Trop de tentatives. Réessayez plus tard." });
    try {
      const input = await body(req);
      const username = typeof input.username === "string" ? input.username : "";
      const password = typeof input.password === "string" ? input.password : "";
      if (username !== adminUsername || !password || password.length > 1024 || !(await verifyPassword(password))) {
        state.count += 1;
        if (state.count >= 5) state.until = Date.now() + 5 * 60 * 1000;
        attempts.set(key, state);
        return sendJson(res, 401, { error: "Mot de passe incorrect." });
      }
      attempts.delete(key);
      return sendJson(res, 200, { authenticated: true }, { "Set-Cookie": cookie(makeSession(), ttl) });
    } catch { return sendJson(res, 400, { error: "Requête invalide." }); }
  }
  if (req.method === "POST" && url.pathname === "/api/logout") {
    if (!sameOrigin(req)) return sendJson(res, 403, { error: "Origine refusée." });
    return sendJson(res, 200, { authenticated: false }, { "Set-Cookie": cookie("", 0) });
  }
  if (url.pathname.startsWith("/api/")) return sendJson(res, 404, { error: "Route inconnue." });
  if (req.method !== "GET" && req.method !== "HEAD") { res.writeHead(405, { Allow: "GET, HEAD" }); res.end(); return; }
  return serveStatic(url.pathname, res);
});
server.listen(port, "0.0.0.0", () => console.log("Ultimate Stream Admin prêt sur le port " + port));
