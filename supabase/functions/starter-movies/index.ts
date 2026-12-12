const items = [
  { id: "movie-27205", type: "movie", title: "Inception", year: "2010", tmdbId: 27205, summary: "Un voleur spécialisé dans l'extraction de secrets infiltre les rêves." },
  { id: "movie-157336", type: "movie", title: "Interstellar", year: "2014", tmdbId: 157336, summary: "Une équipe part chercher un nouvel avenir pour l'humanité au-delà de la Terre." },
  { id: "movie-155", type: "movie", title: "The Dark Knight", year: "2008", tmdbId: 155, summary: "Batman affronte un criminel qui plonge Gotham dans le chaos." },
  { id: "movie-550", type: "movie", title: "Fight Club", year: "1999", tmdbId: 550, summary: "Un employé insomniaque rencontre un homme qui bouleverse sa vie." },
  { id: "movie-13", type: "movie", title: "Forrest Gump", year: "1994", tmdbId: 13, summary: "La vie extraordinaire d'un homme au grand cœur traverse plusieurs décennies." },
  { id: "movie-603", type: "movie", title: "The Matrix", year: "1999", tmdbId: 603, summary: "Un programmeur découvre que la réalité qu'il connaît n'est qu'une simulation." },
  { id: "movie-680", type: "movie", title: "Pulp Fiction", year: "1994", tmdbId: 680, summary: "Plusieurs histoires criminelles s'entrecroisent à Los Angeles." },
  { id: "movie-278", type: "movie", title: "The Shawshank Redemption", year: "1994", tmdbId: 278, summary: "Un banquier condamné à tort trouve l'espoir derrière les murs d'une prison." },
  { id: "movie-11", type: "movie", title: "Star Wars: A New Hope", year: "1977", tmdbId: 11, summary: "Un jeune héros rejoint la lutte contre un empire galactique." },
  { id: "movie-238", type: "movie", title: "The Godfather", year: "1972", tmdbId: 238, summary: "La famille Corleone lutte pour conserver son pouvoir." }
];

Deno.serve((req) => {
  if (req.method !== "GET") {
    return new Response(JSON.stringify({ error: "Méthode non autorisée." }), {
      status: 405,
      headers: { "content-type": "application/json; charset=utf-8", "allow": "GET" }
    });
  }
  const url = new URL(req.url);
  if (!url.pathname.endsWith("/catalog")) {
    return new Response(JSON.stringify({ error: "Route inconnue." }), {
      status: 404,
      headers: { "content-type": "application/json; charset=utf-8" }
    });
  }
  const type = url.searchParams.get("type") || "movie";
  if (type !== "movie" && type !== "series") {
    return new Response(JSON.stringify({ items: [] }), {
      headers: { "content-type": "application/json; charset=utf-8", "cache-control": "public, max-age=300" }
    });
  }
  return new Response(JSON.stringify({ items: type === "movie" ? items : [] }), {
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "public, max-age=300" }
  });
});
