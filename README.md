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
- Ultimate Stream est un projet indépendant. Il ne réutilise pas le code de MOVIES-PLUS.

## Technologies

- Flutter / Dart et Material UI pour l'application native.
- Node.js pour le serveur du site d'administration.
- Render pour l'hébergement du site web.
- Autorisation Plex par PIN côté serveur, jeton chiffré AES-256-GCM et découverte des bibliothèques Plex depuis l'administration.

## Interface de l’application

L'application adopte une identité visuelle inspirée des plateformes de streaming : fond noir, accents rouges, grande zone de présentation, navigation par sections et cartes horizontales.

- Sur téléphone : navigation inférieure adaptée au tactile.
- Sur les grands écrans et la télévision : navigation supérieure et mise en page élargie.
- Les sections Accueil, Films, Séries et Ma liste sont présentes.
- La recherche ouvre une fenêtre de saisie.
- Les contenus réels ne sont pas simulés : les pages Films et Séries indiquent clairement que le catalogue doit encore être relié.

## Site d'administration

Consulter [admin-web/README.md](admin-web/README.md) pour la configuration Render, les variables d'environnement et la création du hash du mot de passe administrateur.

La connexion Plex et la découverte des bibliothèques se font depuis le tableau de bord web. Le jeton Plex reste côté serveur et n'est jamais intégré dans Flutter.

## Sécurité

- Aucun jeton Plex ou mot de passe ne doit être intégré au dépôt ou à l'application Flutter.
- Le jeton Plex est conservé uniquement côté serveur sous forme chiffrée.
- Ne pas exposer le serveur Plex directement à Internet sans configuration réseau sécurisée.
- La configuration du serveur reste réservée à l'administrateur.

## État et prochaines étapes

L'interface Flutter adaptative est en place. Restent à développer : l'API sécurisée entre l'application et le site d'administration, le chargement réel du catalogue Plex, les détails des films et épisodes, les profils, la liste personnelle persistante et le lecteur vidéo multiplateforme.

La prise en charge réelle de la télécommande et les tests sur Android TV / Google TV doivent être validés sur appareil.

## Journal

Voir [CHANGELOG.md](CHANGELOG.md) pour les ajouts, modifications et suppressions.
