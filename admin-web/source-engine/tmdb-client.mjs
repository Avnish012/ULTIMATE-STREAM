import { requestSourceJson } from "./secure-transport.mjs";

const TMDB_API = "https://api.themoviedb.org/3";
const IMAGE_BASE = "https://image.tmdb.org/t/p";

function requiredCredential(credential) {
  const value = typeof credential === "string" ? credential.trim() : "";
  if (/^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/.test(value)) {
    return { type: "bearer", value };
  }
  if (/^[a-f0-9]{32}$/i.test(value)) {
    return { type: "api-key", value };
  }
  throw new Error("Identifiant TMDB absent ou invalide : configurez la clé API v3 ou le jeton Read Access v4 sur le serveur.");
}

export function createTmdbAuth(credential, params = {}) {
  const auth = requiredCredential(credential);
  if (auth.type === "bearer") {
    return { params, headers: { Authorization: "Bearer " + auth.value } };
  }
  return { params: { ...params, api_key: auth.value }, headers: {} };
}

function safeLanguage(value) {
  return typeof value === "string" && /^[a-z]{2}-[A-Z]{2}$/.test(value) ? value : "fr-FR";
}

function yearOf(date) {
  return typeof date === "string" && /^\d{4}/.test(date) ? date.slice(0, 4) : "";
}

function normalizeResult(item) {
  const type = item.media_type === "tv" || item.first_air_date !== undefined ? "series" : "movie";
  return {
    metadataId: "tmdb:" + type + ":" + String(item.id),
    imdbId: item.imdb_id || null,
    tmdbId: Number(item.id),
    mediaType: type,
    title: String(item.title || item.name || ""),
    originalTitle: String(item.original_title || item.original_name || ""),
    overview: String(item.overview || ""),
    releaseDate: String(item.release_date || item.first_air_date || ""),
    year: yearOf(item.release_date || item.first_air_date),
    posterUrl: item.poster_path ? IMAGE_BASE + "/w500" + item.poster_path : null,
    backdropUrl: item.backdrop_path ? IMAGE_BASE + "/w1280" + item.backdrop_path : null,
    rating: Number.isFinite(item.vote_average) ? item.vote_average : null,
    genres: Array.isArray(item.genre_ids) ? item.genre_ids : []
  };
}

async function tmdbRequest(path, token, params = {}) {
  const auth = createTmdbAuth(token, params);
  const url = new URL(TMDB_API + path);
  for (const [key, value] of Object.entries(auth.params)) {
    if (value !== undefined && value !== null && value !== "") url.searchParams.set(key, String(value));
  }
  return requestSourceJson(url.toString(), {
    timeoutMs: 10000,
    maxResponseBytes: 3 * 1024 * 1024,
    headers: auth.headers
  });
}

export async function searchTmdb(query, token, options = {}) {
  const term = String(query || "").trim().slice(0, 120);
  if (term.length < 2) return { results: [] };
  const language = safeLanguage(options.language);
  const page = Math.min(500, Math.max(1, Number.parseInt(options.page, 10) || 1));
  const data = await tmdbRequest("/search/multi", token, { query: term, language, page, include_adult: "false" });
  const results = (Array.isArray(data.results) ? data.results : [])
    .filter(item => item.media_type === "movie" || item.media_type === "tv")
    .map(normalizeResult);
  return { page: data.page || page, totalPages: data.total_pages || 0, results };
}

export async function getTmdbDetails(id, mediaType, token, options = {}) {
  const numericId = Number(id);
  if (!Number.isSafeInteger(numericId) || numericId <= 0) throw new Error("Identifiant TMDB invalide.");
  if (!["movie", "tv"].includes(mediaType)) throw new Error("Type de média TMDB invalide.");
  const language = safeLanguage(options.language);
  const data = await tmdbRequest("/" + mediaType + "/" + numericId, token, {
    language,
    append_to_response: mediaType === "movie" ? "credits,videos,external_ids" : "aggregate_credits,videos,external_ids"
  });
  const base = normalizeResult({ ...data, media_type: mediaType });
  const credits = data.credits || data.aggregate_credits || {};
  return {
    ...base,
    imdbId: data.external_ids?.imdb_id || null,
    runtime: data.runtime || null,
    status: data.status || "",
    genres: Array.isArray(data.genres) ? data.genres.map(item => item.name) : [],
    cast: (Array.isArray(credits.cast) ? credits.cast : []).slice(0, 30).map(person => ({
      id: person.id,
      name: person.name || "",
      character: person.character || (Array.isArray(person.roles) ? person.roles[0]?.character : "") || "",
      profileUrl: person.profile_path ? IMAGE_BASE + "/w185" + person.profile_path : null
    })),
    seasons: mediaType === "tv" && Array.isArray(data.seasons) ? data.seasons.map(season => ({
      id: season.id, seasonNumber: season.season_number, name: season.name,
      episodeCount: season.episode_count, overview: season.overview || "",
      posterUrl: season.poster_path ? IMAGE_BASE + "/w500" + season.poster_path : null
    })) : [],
    videos: (Array.isArray(data.videos?.results) ? data.videos.results : [])
      .filter(video => video.site === "YouTube" && ["Trailer", "Teaser"].includes(video.type))
      .slice(0, 10).map(video => ({ name: video.name, key: video.key, type: video.type }))
  };
}

export async function getTmdbSeasonEpisodes(id, seasonNumber, token, options = {}) {
  const numericId = Number(id);
  const numericSeason = Number(seasonNumber);
  if (!Number.isSafeInteger(numericId) || numericId <= 0 || !Number.isSafeInteger(numericSeason) || numericSeason < 0 || numericSeason > 100) {
    throw new Error("Référence de saison TMDB invalide.");
  }
  const data = await tmdbRequest("/tv/" + numericId + "/season/" + numericSeason, token, {
    language: safeLanguage(options.language)
  });
  return {
    seasonNumber: numericSeason,
    episodes: (Array.isArray(data.episodes) ? data.episodes : []).slice(0, 100).map(episode => ({
      id: episode.id,
      episodeNumber: episode.episode_number,
      title: episode.name || "",
      overview: episode.overview || "",
      airDate: episode.air_date || "",
      runtime: episode.runtime || null,
      stillUrl: episode.still_path ? IMAGE_BASE + "/w500" + episode.still_path : null
    }))
  };
}

/**
 * TMDB remains the only presentation catalogue. Add-ons are queried later,
 * at playback time, and never contribute posters or duplicate title cards.
 */
export async function getTmdbCatalog(type, token, options = {}) {
  if (!["movie", "show", "all"].includes(type)) throw new Error("Type de catalogue TMDB invalide.");
  const language = safeLanguage(options.language);
  const page = Math.min(500, Math.max(1, Number.parseInt(options.page, 10) || 1));
  const kinds = type === "all" ? ["movie", "tv"] : [type === "show" ? "tv" : "movie"];
  const pages = await Promise.all(kinds.map(async kind => {
    const data = await tmdbRequest("/discover/" + kind, token, { language, page, sort_by: "popularity.desc", include_adult: "false", "vote_count.gte": 5 });
    return {
      totalPages: Number(data.total_pages) || 1,
      items: (Array.isArray(data.results) ? data.results : [])
        .filter(item => item && Number.isSafeInteger(Number(item.id)))
        .map(item => ({ ...normalizeResult({ ...item, media_type: kind }), type: kind === "movie" ? "movie" : "show" }))
    };
  }));
  const unique = new Map();
  for (const item of pages.flatMap(result => result.items)) unique.set(item.metadataId, item);
  return { items: [...unique.values()], page, totalPages: Math.max(...pages.map(result => result.totalPages)) };
}

export async function getTmdbSeasonalCatalog(season, token, options = {}) {
  const queries = { christmas: "Christmas", halloween: "Halloween", valentines: "Valentine" };
  const query = queries[season];
  if (!query) return { items: [], season: null };
  const data = await tmdbRequest("/search/multi", token, {
    query, language: safeLanguage(options.language), page: 1, include_adult: "false"
  });
  const items = (Array.isArray(data.results) ? data.results : [])
    .filter(item => item && ["movie", "tv"].includes(item.media_type) && Number.isSafeInteger(Number(item.id)))
    .map(item => ({ ...normalizeResult(item), type: item.media_type === "movie" ? "movie" : "show" }));
  const unique = new Map();
  for (const item of items) unique.set(item.metadataId, item);
  return { season, items: [...unique.values()].slice(0, 20) };
}
