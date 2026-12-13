# Ultimate Stream — Architecture du moteur de sources

## Vision produit

Ultimate Stream possède son propre moteur de sources, son propre contrat d’intégration et son propre modèle de données. Le code, les noms, les interfaces et la documentation de ce moteur sont développés pour Ultimate Stream.

L’application est un lecteur multimédia extensible. Elle découvre les catalogues et les options de lecture auprès de connecteurs installés par l’utilisateur. Elle ne distribue pas elle-même de films ou de séries : les sources doivent être autorisées et respecter leurs conditions d’utilisation.

## Composants propriétaires

- **Source Hub** : interface de découverte, installation, activation, actualisation et suppression des connecteurs.
- **Source Manifest** : contrat JSON versionné décrivant l’identité, les capacités, les catalogues et les fonctions d’un connecteur.
- **Catalog Engine** : agrégation, pagination, recherche et déduplication des films, séries, saisons et épisodes.
- **Metadata Engine** : normalisation des titres, résumés, genres, années, images, personnes et identifiants externes.
- **Playback Resolver** : résolution des options de lecture, choix de la source, transmission au lecteur intégré et gestion des sous-titres.
- **Source Security Layer** : validation des manifestes et des réponses, HTTPS, délais d’attente, limites de taille, contrôle des redirections et blocage des destinations locales/privées.
- **Profile Sync** : préférences de sources, favoris et historique associés au profil, sans dépendance à un identifiant fournisseur.

## Contrat d’intégration

Le contrat sera défini dans le dépôt et versionné indépendamment de l’interface. Il comprendra au minimum :
- un manifeste de connecteur avec identifiant stable, nom, version, description et capacités ;
- des opérations normalisées pour les catalogues et la recherche ;
- une opération de métadonnées pour les fiches et épisodes ;
- une opération de résolution de lecture qui retourne des options structurées, sans exécuter de code arbitraire dans l’application ;
- une opération facultative pour les sous-titres ;
- des codes d’erreur normalisés et des délais d’expiration.

Les schémas JSON, exemples, validations et tests de compatibilité sont écrits spécifiquement pour Ultimate Stream. Aucun code tiers ne sera copié en bloc. Les intégrations avec des fournisseurs externes respecteront leurs protocoles et licences, et seront isolées derrière nos adaptateurs.

### Protocole HTTPS JSON v1 actuellement pris en charge

Le champ transport.baseUrl désigne une base HTTPS publique. Le connecteur expose :
- GET {baseUrl}/catalog?type=movie ou type=series, réponse { items: [...] } (ou un tableau JSON). Chaque item fournit id, title, type, et facultativement summary, year, posterUrl, backdropUrl, tmdbId.
- GET {baseUrl}/playback?id={itemId}, réponse { url: https://..., title: ... } ou { streams: [{ url, title, quality, language, format }] }. Chaque flux est validé séparément. Pour un épisode, les paramètres season et episode sont ajoutés. L’URL doit être un flux HTTPS autorisé et accessible au lecteur. Les en-têtes d’authentification privés ne sont pas transférés au client dans cette première version.
- Les réponses sont limitées en taille et en durée. Les redirections et les adresses DNS sont revalidées ; les hôtes privés/locaux sont bloqués.

L’installation est déclenchée depuis le panneau d’administration à partir de l’URL HTTPS d’un manifeste JSON. Le manifeste est validé avant enregistrement. Flutter permet ensuite d’activer ou désactiver les connecteurs disponibles. Le catalogue fusionne leurs résultats et déduplique par identifiant TMDB lorsqu’il est présent.

TMDB est utilisé séparément comme fournisseur de métadonnées : recherche, fiches, distribution, saisons et images. Il ne fournit pas les flux vidéo. Le jeton TMDB est conservé côté serveur dans TMDB_READ_ACCESS_TOKEN.

## Modèle de contenu

Chaque élément utilise une clé stable et qualifiée par connecteur, par exemple `sourceId:contentId`. Le modèle interne ne dépend pas des identifiants propres à un fournisseur. Les favoris et l’historique référencent cette clé interne, avec conservation des anciennes données pendant la migration.

## Étapes de développement

1. Définir les schémas JSON versionnés, les modèles Dart et les validations serveur.
2. Créer le registre des connecteurs et le stockage des sources par profil.
3. Développer le moteur de catalogue, de recherche et de métadonnées.
4. Développer le résolveur de lecture et l’adapter au lecteur `media_kit`.
5. Ajouter Source Hub dans l’application et l’administration.
6. Migrer les favoris, l’historique et les images vers des identifiants indépendants des fournisseurs.
7. Cette migration a désormais retiré les routes, secrets, stockage de jetons, cache et interfaces de l'ancien fournisseur.
8. Exécuter les tests unitaires et widget, `node --check`, puis les builds Android et Windows.

## État technique constaté avant migration

- Flutter appelle désormais les routes génériques du catalogue unifié, des métadonnées et de la lecture par connecteur.
- Les favoris utilisent `item_id` et `item_type`, indépendamment de tout fournisseur.
- Le serveur Node ne conserve aucune connexion à un serveur média tiers ; il utilise exclusivement les adaptateurs déclaratifs d’Ultimate Stream.
- L’administration et les tests ont été nettoyés des références à l'ancien fournisseur.

## Règle de migration

L'ancien fournisseur a été retiré. Le parcours catalogue et lecture repose désormais sur les extensions installées. Aucun connecteur tiers n’est activé par défaut. L’administration ne devient pas un formulaire d’ajout manuel de liens vidéo.


## Catalogue TMDB et add-ons vidéo uniquement
- L'API `/api/app/unified-catalog` sert désormais les tendances TMDB comme catalogue de présentation unique : titres, identifiants TMDB et visuels proviennent de TMDB.
- Les add-ons ne doivent pas créer de fiches/affiches dans ce parcours. Au clic sur Play, `/api/app/source-playback-options?tmdbId=...&type=movie|series` interroge uniquement les add-ons activés qui déclarent `playback`.
- Un add-on playback-only reçoit `GET /playback?id={tmdbId}&tmdbId={tmdbId}&type=movie|series` et répond avec `{ "url": "https://..." }`. Les connecteurs combinés catalogue+lecture existants peuvent encore être résolus en associant leur élément au `tmdbId`.
- Si plusieurs add-ons autorisés proposent un flux, l'application affiche un choix de source. Les fiches TMDB restent uniques et indépendantes du nombre d'add-ons.
- Les flux sont limités à HTTPS et les destinations sont vérifiées contre les plages IP privées/réservées. Cette interface ne contourne ni DRM, ni connexion, ni paywall.

## Adaptateur de compatibilité Stremio
- L'administration propose un lien vers le répertoire communautaire Stremio Addons et un importateur par URL de manifeste officielle. Le répertoire externe n'est pas copié ni répliqué dans Ultimate Stream.
- L'importateur n'accepte que les manifestes Stremio qui déclarent la ressource `stream`, les types `movie` et/ou `series`, et l'identifiant externe `imdb_id` nécessaire au rapprochement avec TMDB.
- Le manifeste Stremio est conservé dans le registre des connecteurs sous un transport `stremio-http-v1`. Au clic sur Lecture, l'adaptateur demande les flux `/stream/movie/{imdbId}.json` ou `/stream/series/{imdbId}:{season}:{episode}.json`.
- Seuls les objets qui fournissent une URL directe HTTPS sont retenus. Les réponses torrent/infoHash sans URL directe, les URL HTTP et les URL contenant des identifiants sont ignorées. Les destinations sont soumises au contrôle DNS/IP du transport sécurisé.
- La recherche de flux est à la demande : les add-ons Stremio ne créent aucune fiche ni affiche dans le catalogue TMDB.
- L'API publique de stremio-addons.net est expérimentale et ses conditions interdisent l'usage des données pour créer un service concurrent sans autorisation. Ultimate Stream ouvre le répertoire externe mais n'en réutilise pas le catalogue API.
