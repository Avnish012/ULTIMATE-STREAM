import https from "node:https";
import dns from "node:dns/promises";
import net from "node:net";

const REDIRECT_STATUSES = new Set([301, 302, 303, 307, 308]);
const FORBIDDEN_HOST_SUFFIXES = [".localhost", ".local", ".internal", ".test", ".invalid", ".example"];

function ipv4Number(address) {
  const parts = address.split(".");
  if (parts.length !== 4 || parts.some(part => !/^\d{1,3}$/.test(part) || Number(part) > 255)) return null;
  return parts.reduce((value, part) => (value * 256) + Number(part), 0) >>> 0;
}

function inV4Range(ip, base, bits) {
  const value = ipv4Number(ip);
  const start = ipv4Number(base);
  if (value === null || start === null) return false;
  const mask = bits === 0 ? 0 : (0xffffffff << (32 - bits)) >>> 0;
  return (value & mask) === (start & mask);
}

function isPublicIpv4(ip) {
  if (net.isIP(ip) !== 4) return false;
  const blocked = [
    ["0.0.0.0", 8], ["10.0.0.0", 8], ["100.64.0.0", 10],
    ["127.0.0.0", 8], ["169.254.0.0", 16], ["172.16.0.0", 12],
    ["192.0.0.0", 24], ["192.0.2.0", 24], ["192.88.99.0", 24],
    ["192.168.0.0", 16], ["198.18.0.0", 15], ["198.51.100.0", 24],
    ["203.0.113.0", 24], ["224.0.0.0", 4], ["240.0.0.0", 4]
  ];
  return !blocked.some(([base, bits]) => inV4Range(ip, base, bits));
}

function ipv6Words(ip) {
  let input = ip.toLowerCase().split("%")[0];
  if (input.includes(".")) {
    const lastColon = input.lastIndexOf(":");
    const v4 = input.slice(lastColon + 1);
    const n = ipv4Number(v4);
    if (n === null) return null;
    input = input.slice(0, lastColon + 1) + ((n >>> 16).toString(16)) + ":" + ((n & 0xffff).toString(16));
  }
  const halves = input.split("::");
  if (halves.length > 2) return null;
  const left = halves[0] ? halves[0].split(":") : [];
  const right = halves.length === 2 && halves[1] ? halves[1].split(":") : [];
  const missing = 8 - left.length - right.length;
  if ((halves.length === 1 && missing !== 0) || (halves.length === 2 && missing < 1)) return null;
  const words = [...left, ...Array(missing).fill("0"), ...right].map(part => Number.parseInt(part, 16));
  return words.length === 8 && words.every(word => Number.isInteger(word) && word >= 0 && word <= 0xffff) ? words : null;
}

function isPublicIpv6(ip) {
  if (net.isIP(ip) !== 6 || ip.includes("%")) return false;
  const words = ipv6Words(ip);
  if (!words) return false;
  // IPv4-mapped IPv6 inherits the embedded IPv4 address policy.
  if (words.slice(0, 5).every(word => word === 0) && words[5] === 0xffff) {
    return isPublicIpv4([words[6] >> 8, words[6] & 255, words[7] >> 8, words[7] & 255].join("."));
  }
  // Permit global unicast only (2000::/3), excluding special/documentation ranges.
  if ((words[0] & 0xe000) !== 0x2000) return false;
  // IANA special-purpose ranges, documentation space and deprecated 6to4.
  if (words[0] === 0x2001 && (words[1] <= 0x01ff || words[1] === 0x0db8)) return false;
  if (words[0] === 0x2002) return false;
  if (words[0] === 0x3fff) return false;
  return true;
}

export function isPublicIp(address) {
  return net.isIP(address) === 4 ? isPublicIpv4(address) : isPublicIpv6(address);
}

function parseHttpsUrl(value) {
  let url;
  try { url = new URL(value); } catch { throw new Error("URL de source invalide."); }
  if (url.protocol !== "https:" || !url.hostname || url.username || url.password) {
    throw new Error("Une adresse HTTPS publique sans identifiants est obligatoire.");
  }
  if (url.port && url.port !== "443") throw new Error("Seul le port HTTPS standard 443 est autorisé.");
  if (url.hash) url.hash = "";
  const hostname = url.hostname.replace(/^\[|\]$/g, "").toLowerCase();
  if (FORBIDDEN_HOST_SUFFIXES.some(suffix => hostname.endsWith(suffix)) || hostname === "localhost") {
    throw new Error("Les noms d’hôte locaux ou réservés sont interdits.");
  }
  if (net.isIP(hostname) && !isPublicIp(hostname)) throw new Error("Les adresses IP privées ou réservées sont interdites.");
  return { url, hostname };
}

async function lookupAllPublicCandidates(hostname) {
  const records = await dns.lookup(hostname, { all: true, verbatim: true });
  if (Array.isArray(records) && records.length > 0 &&
      records.every(record => record && typeof record.address === "string" && net.isIP(record.address) !== 0)) {
    return records;
  }

  // Some hosting DNS shims return an incomplete lookup result. Retry using
  // explicit A/AAAA queries; never accept a result without a concrete IP.
  const answers = await Promise.allSettled([dns.resolve4(hostname), dns.resolve6(hostname)]);
  const fallback = [];
  for (let index = 0; index < answers.length; index += 1) {
    const answer = answers[index];
    if (answer.status !== "fulfilled" || !Array.isArray(answer.value)) continue;
    for (const address of answer.value) {
      if (typeof address === "string" && net.isIP(address) !== 0) {
        fallback.push({ address, family: index === 0 ? 4 : 6 });
      }
    }
  }
  return fallback;
}

export async function resolvePublicHost(hostname, resolver = lookupAllPublicCandidates) {
  if (typeof hostname !== "string" || !hostname.trim()) {
    throw new Error("Nom d’hôte manquant pour la vérification DNS.");
  }
  const normalizedHost = hostname.replace(/^\[|\]$/g, "").toLowerCase();
  if (net.isIP(normalizedHost)) {
    if (!isPublicIp(normalizedHost)) throw new Error("Adresse IP privée ou réservée interdite.");
    return [{ address: normalizedHost, family: net.isIP(normalizedHost) }];
  }
  const records = await resolver(normalizedHost, { all: true, verbatim: true });
  if (!Array.isArray(records) || records.length === 0) {
    throw new Error("Le DNS n’a renvoyé aucune adresse IP exploitable pour ce site.");
  }
  if (records.some(record => !record || typeof record.address !== "string" || net.isIP(record.address) === 0)) {
    throw new Error("Le DNS du site a renvoyé une adresse IP absente ou invalide. Réessayez ou vérifiez le domaine.");
  }
  // Reject the entire hostname if even one answer is non-public (DNS rebinding/mixed answers).
  if (records.some(record => !isPublicIp(record.address))) throw new Error("Le DNS de la source renvoie une adresse privée ou réservée.");
  return records;
}

function requestPinned(url, hostname, address, { timeoutMs, maxResponseBytes, headers }) {
  return new Promise((resolve, reject) => {
    const options = {
      protocol: "https:",
      hostname,
      port: 443,
      method: "GET",
      path: url.pathname + url.search,
      headers,
      servername: net.isIP(hostname) ? undefined : hostname,
      rejectUnauthorized: true,
      agent: false,
      lookup: (_host, lookupOptions, callback) => {
        // Node.js can request all DNS records from the custom lookup callback.
        // In that mode it requires an array of { address, family } records.
        if (lookupOptions && lookupOptions.all) {
          callback(null, [{ address: address.address, family: address.family }]);
          return;
        }
        callback(null, address.address, address.family);
      }
    };
    const request = https.request(options, response => {
      const chunks = [];
      let size = 0;
      const declared = Number(response.headers["content-length"] || 0);
      if (declared > maxResponseBytes) {
        response.destroy(new Error("La réponse du connecteur dépasse la taille autorisée."));
        return;
      }
      response.on("data", chunk => {
        size += chunk.length;
        if (size > maxResponseBytes) {
          response.destroy(new Error("La réponse du connecteur dépasse la taille autorisée."));
          return;
        }
        chunks.push(chunk);
      });
      response.on("end", () => resolve({
        statusCode: response.statusCode || 0,
        headers: response.headers,
        body: Buffer.concat(chunks)
      }));
      response.on("error", reject);
    });
    request.setTimeout(timeoutMs, () => request.destroy(new Error("Délai de réponse du connecteur dépassé.")));
    request.on("error", reject);
    request.end();
  });
}

/**
 * GET JSON with DNS validation, a pinned validated IP, manual redirect checks,
 * strict response-size limits and a bounded timeout.
 */
export async function requestSourceJson(value, options = {}) {
  const timeoutMs = Math.min(30000, Math.max(1000, Number(options.timeoutMs) || 8000));
  const maxResponseBytes = Math.min(5 * 1024 * 1024, Math.max(1024, Number(options.maxResponseBytes) || 1024 * 1024));
  const resolver = options.resolver || lookupAllPublicCandidates;
  let current = value;
  const requestHeaders = { Accept: "application/json", "User-Agent": "UltimateStream-SourceEngine/1" };
  for (const [name, headerValue] of Object.entries(options.headers || {})) {
    if (!/^[A-Za-z0-9-]+$/.test(name) || typeof headerValue !== "string" || /[\\r\\n]/.test(headerValue)) {
      throw new Error("En-tête HTTP du connecteur invalide.");
    }
    requestHeaders[name] = headerValue;
  }

  for (let redirects = 0; redirects <= 3; redirects += 1) {
    const { url, hostname } = parseHttpsUrl(current);
    const addresses = await resolvePublicHost(hostname, resolver);
    const response = await requestPinned(url, hostname, addresses[0], { timeoutMs, maxResponseBytes, headers: requestHeaders });

    if (REDIRECT_STATUSES.has(response.statusCode)) {
      if (redirects === 3) throw new Error("Trop de redirections du connecteur.");
      const location = response.headers.location;
      if (!location) throw new Error("Redirection du connecteur sans destination.");
      const next = new URL(location, url);
      if (next.origin !== url.origin) {
        delete requestHeaders.Authorization;
        delete requestHeaders.authorization;
        delete requestHeaders.Cookie;
        delete requestHeaders.cookie;
      }
      current = next.toString();
      continue;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw new Error("Le connecteur a répondu HTTP " + response.statusCode + ".");
    }
    const contentType = String(response.headers["content-type"] || "").toLowerCase();
    if (!contentType.includes("application/json") && !contentType.includes("+json")) {
      throw new Error("Le connecteur n’a pas renvoyé de contenu JSON.");
    }
    try { return JSON.parse(response.body.toString("utf8")); }
    catch { throw new Error("Le connecteur a renvoyé un JSON invalide."); }
  }
  throw new Error("La requête du connecteur a échoué.");
}

export function validateSourceUrlSyntax(value) {
  try { parseHttpsUrl(value); return true; } catch { return false; }
}
