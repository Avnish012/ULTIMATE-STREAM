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
- `ADMIN_USERNAME` = `Avnish0125` (identifiant administrateur).
- `ADMIN_PASSWORD_HASH` = hash généré par la commande ci-dessous.

Pour créer le hash, depuis `admin-web` :

```bash
printf '%s' 'VOTRE_MOT_DE_PASSE_LONG_ET_UNIQUE' | npm run create-admin-hash
```

Utiliser un mot de passe unique d'au moins 12 caractères. Copier uniquement la sortie du hash dans Render. Ne jamais enregistrer le mot de passe ou ces secrets dans GitHub ni les envoyer dans une conversation.

## Ce qui est présent

- Page de connexion administrateur avec identifiant et mot de passe.
- Vérification du mot de passe avec scrypt.
- Cookie de session signé, HttpOnly, SameSite=Strict et Secure en production.
- Limitation temporaire des tentatives de connexion par adresse IP.
- Tableau de bord initial et route de santé `/api/health`.

## Ce qui reste à développer

- Connexion officielle Plex OAuth et sélection du serveur.
- Stockage persistant et chiffré du jeton Plex côté serveur.
- API authentifiée et limitée pour l'application Flutter.
- Protection de connexion persistante/partagée avant un déploiement multi-instance.

Le statut Plex affiché est explicitement « pas encore configuré » : aucune connexion Plex fictive n'est effectuée dans cette version.
