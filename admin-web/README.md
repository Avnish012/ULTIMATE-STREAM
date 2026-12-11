# Ultimate Stream — site d'administration

Site web privé indépendant de l'application Flutter. Le dossier `admin-web` est destiné à devenir la racine d'un service Render séparé.

## Configuration Render

Créer un **Web Service** relié au dépôt `Avnish012/ULTIMATE-STREAM` :

- Root Directory : `admin-web`
- Runtime : Node
- Build Command : `npm install`
- Start Command : `npm start`

## Variables d'environnement

Dans Render → Environment, ajouter :

- `NODE_ENV` = `production`
- `SESSION_SECRET` = chaîne aléatoire d'au moins 32 caractères, idéalement générée avec Node :
  `node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"`
- `ADMIN_USERNAME` = `Avnish` (identifiant administrateur ; utiliser exactement la même valeur dans le formulaire de connexion).
- `ADMIN_PASSWORD_HASH` = hash généré par la commande ci-dessous.
- `PLEX_DATA_DIR` = `/var/data` (chemin du disque persistant Render).
- `PLEX_CLIENT_IDENTIFIER` = identifiant stable du client Ultimate Stream (facultatif ; une valeur par défaut est fournie).
- `TMDB_API_KEY` = clé API v3 TMDB (facultative, utilisée côté serveur pour rechercher les affiches ; ne pas la mettre dans Flutter ni dans GitHub).\n- `PLEX_APP_API_KEY` = clé aléatoire d'au moins 32 caractères pour autoriser l'application Flutter. Générer avec `node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"`. Ne jamais la publier dans GitHub ni la partager.

Pour créer le hash, depuis `admin-web` :

```bash
printf '%s' 'VOTRE_MOT_DE_PASSE_LONG_ET_UNIQUE' | npm run create-admin-hash
```

Utiliser un mot de passe nouveau, unique et d'au moins 12 caractères. `ADMIN_PASSWORD_HASH` doit contenir uniquement la sortie au format `32 caractères hexadécimaux:128 caractères hexadécimaux` ; ne jamais y mettre le mot de passe en clair. Copier uniquement cette sortie dans Render → Environment, puis enregistrer et redéployer le service.

Sous Windows PowerShell, générer le hash sans inscrire le mot de passe dans l'historique des commandes :

```powershell
$secure = Read-Host "Nouveau mot de passe (12 caractères minimum)" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
  $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
  $password | npm run create-admin-hash
} finally {
  [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  Remove-Variable password -ErrorAction SilentlyContinue
}
```

Si la connexion a été bloquée après plusieurs essais, attendre cinq minutes avant de réessayer. Ne jamais enregistrer le mot de passe ou le hash dans GitHub ni les envoyer dans une conversation.

## Stockage persistant Plex sur Render

Pour conserver la connexion Plex après un redéploiement, attacher un disque persistant Render au service avec le chemin de montage `/var/data`, puis définir `PLEX_DATA_DIR=/var/data`. Sans disque persistant, le stockage local du service peut être perdu lors d’un redéploiement ou d’un remplacement d’instance. Le jeton est chiffré avec AES-256-GCM ; la clé de chiffrement est dérivée de `SESSION_SECRET`. Ne changez pas `SESSION_SECRET` après la connexion Plex, sauf si vous prévoyez de reconnecter Plex.

## Configuration de l'application Flutter

L'API de catalogue est protégée par `PLEX_APP_API_KEY`. Compiler l'application avec les deux paramètres suivants (remplacer les valeurs par l'URL Render réelle et la même clé que dans Render) :

```bash
flutter build apk --release --dart-define=ULTIMATE_STREAM_API_URL=https://VOTRE-SERVICE.onrender.com --dart-define=ULTIMATE_STREAM_API_KEY=VOTRE_CLE_API
```

Pour Windows, remplacer `flutter build apk --release` par `flutter build windows --release`. La clé incluse dans une application distribuée peut être extraite ; elle ne doit donc jamais être considérée comme un secret utilisateur ni remplacer une authentification individuelle. Elle autorise uniquement les API de catalogue, de détails, de saisons, d'épisodes et d'images, jamais l'accès direct au jeton Plex.

## Ce qui est présent

- Page de connexion administrateur avec identifiant et mot de passe.
- Vérification du mot de passe avec scrypt.
- Cookie de session signé, HttpOnly, SameSite=Strict et Secure en production.
- Limitation temporaire des tentatives de connexion par adresse IP.
- Tableau de bord initial et route de santé `/api/health`.
- Connexion Plex via le flux officiel d’autorisation par PIN Plex, lancée depuis le site d’administration.
- Vérification de la session administrateur sur les routes Plex, récupération des serveurs accessibles et déconnexion Plex.
- Lecture côté serveur des sections de bibliothèque du serveur nommé « TV » (ou du premier serveur disponible), des éléments films/séries et de leurs affiches ; le jeton Plex reste exclusivement côté serveur.
- Catalogue Plex paginé par blocs de 200 éléments, sans limite fixe aux 100 premiers résultats.
- Routes d'application pour les détails des films et séries, les saisons et les épisodes ; les portraits Plex passent aussi par le relais d'images authentifié.
- Les épisodes sont chargés à la demande lors de l'ouverture d'une saison pour limiter le chargement initial.
- API de catalogue, détails, saisons, épisodes et images pour Flutter, protégée par `PLEX_APP_API_KEY`.
- Relais vidéo `/api/app/stream` protégé par la même clé, avec transmission des requêtes HTTP Range et du flux Plex sans renvoyer le jeton Plex au client.
- Affiches TMDB prioritaires pour les films et séries, avec repli automatique sur les affiches Plex si aucune correspondance TMDB exacte n'est trouvée ; la clé TMDB reste côté serveur.
- Chiffrement AES-256-GCM du jeton Plex stocké côté serveur ; le jeton n’est jamais renvoyé au navigateur.

## Ce qui reste à développer

- Sélection manuelle du serveur Plex à utiliser par Ultimate Stream.
- Transcodage adaptatif Plex pour les fichiers ou codecs non compatibles avec la lecture directe. Le lecteur actuel utilise le flux direct Plex avec prise en charge HTTP Range.
- Authentification individuelle des utilisateurs de l'application et limitation de débit avancée.
- Protection de connexion persistante/partagée avant un déploiement multi-instance.

Le statut Plex affiché est explicitement « pas encore configuré » : aucune connexion Plex fictive n'est effectuée dans cette version.
