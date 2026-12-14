# Ultimate Stream — site d'administration

Site web privé indépendant de l'application Flutter. Le dossier `admin-web` est destiné à être déployé comme service Render.

## Configuration Render
- Root Directory : `admin-web`
- Runtime : Node
- Build Command : `npm install`
- Start Command : `npm start`

## Variables d'environnement
Dans Render → Environment, configurer :
- `NODE_ENV=production`
- `SESSION_SECRET` : chaîne aléatoire d'au moins 32 caractères.
- `ADMIN_USERNAME` : identifiant administrateur.
- `ADMIN_PASSWORD_HASH` : hash généré avec `npm run create-admin-hash` depuis `admin-web`.
- `ULTIMATE_STREAM_APP_API_KEY` : clé aléatoire d'au moins 32 caractères utilisée par l'application Flutter.
- `SUPABASE_URL` et `SUPABASE_SERVICE_ROLE_KEY` (ou `SUPABASE_SECRET_KEY`) : accès serveur au registre d'extensions, aux profils d'appareil, aux favoris et à l'historique. Ne jamais exposer cette clé à Flutter.
- `TMDB_API_KEY` : clé API v3 TMDB (32 caractères hexadécimaux), acceptée pour le catalogue et les fiches publiques. Elle est envoyée comme paramètre `api_key` par le serveur.
- `TMDB_READ_ACCESS_TOKEN` : **API Read Access Token (v4)**, facultatif si la clé v3 est déjà configurée. Lorsqu'il est présent, il est prioritaire et envoyé comme `Authorization: Bearer`. Les deux secrets restent côté serveur ; ne les placez jamais dans Flutter ni dans GitHub.

Générer une clé d'API :
```bash
node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"
```

Générer le hash administrateur depuis `admin-web` :
```bash
printf '%s' 'VOTRE_MOT_DE_PASSE_LONG_ET_UNIQUE' | npm run create-admin-hash
```
Utiliser un mot de passe unique d'au moins 12 caractères. Ne jamais publier le mot de passe, le hash ou les clés dans GitHub.

## Configuration Flutter
Compiler avec l'URL Render et la même clé API :
```bash
flutter build apk --release --dart-define=ULTIMATE_STREAM_API_URL=https://VOTRE-SERVICE.onrender.com --dart-define=ULTIMATE_STREAM_API_KEY=VOTRE_CLE_API
```
Pour Windows, utiliser `flutter build windows --release` avec les mêmes paramètres.

La clé incluse dans une application distribuée peut être extraite ; elle ne remplace donc pas une authentification individuelle. Les profils sécurisés restent à implémenter.

## Fonctionnalités présentes
- Connexion administrateur avec mot de passe vérifié par scrypt.
- Session signée, cookie HttpOnly, SameSite=Strict et Secure en production.
- Limitation des tentatives de connexion.
- Installation et suppression d'extensions par URL HTTPS de manifeste.
- Registre Supabase des extensions et préférences d'activation.
- Agrégation des catalogues JSON des extensions actives.
- Résolution de lecture par connecteur et contrôle des URL HTTPS.
- Métadonnées TMDB : recherche, fiches, distribution, saisons et épisodes.
- Tests du manifeste, du transport sécurisé, du normaliseur de lecture, de l’adaptateur Stremio et de l’authentification TMDB.
- Ces tests sont exécutés automatiquement dans le workflow GitHub Actions.

## Limites actuelles
- Aucun fournisseur de catalogue n'est préinstallé : l'administrateur doit ajouter des connecteurs autorisés et compatibles.
- Les profils sont liés à l’identifiant d’installation ; ils ne constituent pas encore des comptes Supabase Auth et ne synchronisent pas entre appareils.
- La migration `supabase/migrations/20261214055959_add_device_profiles_favorites_watch_history.sql` crée les tables de profils, favoris et progression ; les tables utilisent RLS et n’accordent l’accès qu’au rôle serveur.
- Les flux nécessitent une autorisation du fournisseur et une compatibilité avec le lecteur intégré.
