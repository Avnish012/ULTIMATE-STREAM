# Ultimate Stream

Application de streaming personnelle et multiplateforme, connectée à un serveur Plex.

## Plateformes ciblées

- Android (téléphones et tablettes)
- Windows (application de bureau)
- Android TV / Google TV (navigation à la télécommande)

## Objectif

Proposer une interface de découverte et de lecture pour les bibliothèques Plex de l'utilisateur : films, séries, saisons, épisodes, recherche, favoris et reprise de lecture.

Ultimate Stream est un projet indépendant. Il ne réutilise pas le code de MOVIES-PLUS.

## Choix techniques initiaux

- **Flutter / Dart** : base de code partagée pour Android et Windows.
- **Interface TV dédiée** : navigation au focus et à la télécommande, grandes zones sélectionnables et mise en page adaptée au téléviseur.
- **Plex** : authentification officielle, découverte du serveur et accès aux bibliothèques via les API Plex.
- **Lecture vidéo** : intégration à sélectionner après un prototype de compatibilité Android, Windows et Android TV. Le direct play et le transcodage devront être testés selon les codecs et les appareils.

> La compatibilité Android TV/Google TV devra être validée sur un appareil réel. Une interface Flutter Android classique ne suffit pas à garantir une bonne expérience TV.

## Principes de sécurité

- Ne jamais intégrer de jeton Plex, mot de passe ou clé privée dans le code source.
- Utiliser le flux d'authentification Plex adapté aux appareils et stocker les identifiants dans un stockage sécurisé.
- Ne pas exposer le serveur Plex directement à Internet sans configuration réseau sécurisée.
- Ne pas contourner les contrôles d'accès Plex.

## Feuille de route

1. Initialiser le projet Flutter et les conventions de code.
2. Construire l'interface de base et la navigation adaptative mobile / PC / TV.
3. Implémenter la connexion Plex et la sélection du serveur.
4. Afficher les bibliothèques, films, séries et détails.
5. Ajouter la lecture vidéo et les commandes audio / sous-titres.
6. Ajouter les profils, favoris et reprise de lecture.
7. Tester les versions Android, Windows et Android TV / Google TV.

## Journal du projet

Voir [CHANGELOG.md](CHANGELOG.md) pour les créations, modifications et retours arrière.
