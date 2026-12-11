# Ultimate Stream

Application de streaming personnelle et multiplateforme, connectée à un serveur Plex via un site d'administration web séparé.

## Plateformes ciblées

- Android (téléphones et tablettes)
- Windows (application de bureau)
- Android TV / Google TV (navigation à la télécommande)

## Architecture

- `/` : application native Flutter.
- `/admin-web` : site web privé d'administration, destiné à être déployé séparément sur Render.
- La connexion Plex est gérée depuis le site web d'administration, jamais depuis l'application Flutter.

Ultimate Stream est un projet indépendant. Il ne réutilise pas le code de MOVIES-PLUS.

## Technologies

- Flutter / Dart pour l'application native.
- Node.js pour le serveur du site d'administration.
- Render pour l'hébergement prévu du site web.
- Plex OAuth officiel à intégrer côté serveur.

## Site d'administration

Consulter [admin-web/README.md](admin-web/README.md) pour la configuration Render, les variables d'environnement et la création du hash du mot de passe administrateur.

Le premier socle comprend une page de connexion et un tableau de bord initial. Plex OAuth, le stockage chiffré du jeton et l'API sécurisée pour Flutter restent à développer.

## Sécurité

- Aucun jeton Plex ou mot de passe ne doit être intégré au dépôt ou à l'application Flutter.
- Le jeton Plex sera conservé uniquement côté serveur.
- L'API Flutter ne devra exposer que les données et opérations autorisées.
- Ne pas exposer le serveur Plex directement à Internet sans configuration réseau sécurisée.

## État Flutter

Le dépôt contient le premier socle Flutter dans `lib/main.dart`. Les pages Films, Séries et Ma liste, la connexion au backend et la lecture vidéo restent à implémenter.

## Journal

Voir [CHANGELOG.md](CHANGELOG.md) pour les ajouts, modifications et suppressions.
