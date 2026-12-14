# Ultimate Stream

Application de streaming personnelle et multiplateforme, avec un catalogue de films et séries, un espace sportif, des extensions compatibles et un lecteur vidéo intégré.

## Plateformes

- **Android Mobile** : téléphones et tablettes.
- **Android TV / Google TV** : interface prévue pour une utilisation sur téléviseur et à la télécommande.
- **Windows** : application de bureau.

Les variantes Android sont construites séparément avec les flavors `mobile` et `tv`. La compilation utilise Android API 36 ; cela ne change pas à lui seul les versions Android minimales prises en charge ni le comportement runtime ciblé.

## Fonctionnalités disponibles

### Catalogue et découverte
- Accueil avec contenus mis en avant, rangées de découverte et collections saisonnières disponibles selon la période.
- Catalogues Films et Séries alimentés par TMDB pour les métadonnées, affiches, fiches, distributions, saisons et épisodes.
- Recherche et consultation des fiches de contenu.
- Saisons et épisodes pour les séries lorsque les métadonnées TMDB sont disponibles.
- « Ma liste » pour ajouter et retirer des films et séries favoris.

**Important :** TMDB fournit les métadonnées et les visuels, pas les fichiers vidéo ni les flux de lecture.

### Extensions (add-ons)
- Installation et gestion des extensions depuis le panneau d’administration.
- Activation et désactivation des extensions dans « Paramètres et Add-ons ».
- Réglage indépendant du délai de masquage des commandes du lecteur dans « Paramètres ».
- Agrégation des catalogues déclarés par les extensions compatibles.
- Connecteurs Stremio HTTP pour les catalogues et les flux Films/Séries ou sportifs, selon les capacités annoncées par chaque manifeste.
- Les extensions ne sont pas préinstallées : l’administrateur doit ajouter les manifestes des fournisseurs qu’il est autorisé à utiliser.

Les extensions suivent le protocole décrit dans [docs/SOURCE_ENGINE_ARCHITECTURE.md](docs/SOURCE_ENGINE_ARCHITECTURE.md). Aucun code exécutable tiers n’est chargé dans l’application.

### Langues
- Choix persistant entre Français, English et Kreol Morisien (`mfe`).
- Les sections principales, les menus, les paramètres, les playlists, l’historique et les commandes principales du lecteur sont traduits ; la traduction complète des écrans secondaires reste à poursuivre.

### Profils, favoris et historique
- Jusqu’à six profils d’appareil, avec création, sélection, renommage et suppression.
- Les favoris et préférences d’add-ons (catalogues, sports et lecture) sont séparés selon le profil sélectionné.
- Historique Films/Séries avec progression enregistrée pendant la lecture et reprise à la dernière position connue.
- **Limite importante :** ces profils sont liés à une installation, pas à une identité de compte. Ils ne synchronisent pas encore les données entre appareils et ne remplacent pas une authentification individuelle.

### Playlists IPTV
- Import local de fichiers `.m3u` et `.m3u8` sur Android et Windows.
- Recherche de chaînes, filtre par groupe et ouverture dans le lecteur intégré.
- Les playlists sont conservées localement ; limite de 5 Mo par fichier et 5 000 chaînes par import.
- Les adresses locales et les schémas réseau non autorisés sont ignorés.

### Ultimate Sports
- Espace Sports distinct des catalogues Films et Séries.
- Sections En direct, Résumés et Découvrir.
- Filtres par sport ou compétition lorsque les catalogues des extensions les prennent en charge.
- Ouverture des flux sportifs compatibles dans le lecteur intégré.

La disponibilité des événements, rediffusions et flux dépend des extensions installées, de leurs catalogues et des droits/conditions des fournisseurs.

### Lecteur vidéo
- Lecteur intégré basé sur Media Kit, affiché en plein écran immersif avec masquage des barres système sur Android.
- Commandes superposées à la vidéo : lecture/pause au centre, sauts de 10 secondes, audio, sous-titres, vitesse et rechargement ; les commandes peuvent se masquer pendant la lecture et réapparaître au toucher.
- Ouverture de source avec écoute préalable de l’état de lecture pour éviter les événements manqués, remontée immédiate des erreurs Media Kit et transmission sécurisée des en-têtes HTTP requis par certains add-ons.
- La source sélectionnée est validée dans une variable locale finale avant son utilisation par le lecteur, afin de respecter la nullabilité Dart dans les fonctions de construction.
- Timeline avec curseur et zone de manipulation agrandie pour les sources VOD qui exposent une durée et prennent en charge la recherche temporelle.
- Sélection des pistes audio et des sous-titres lorsqu’elles sont fournies par le flux.
- Détection indicative de formats et protocoles courants : HLS/M3U8, MPEG-TS, MPEG-DASH, MP4, MKV, MOV, WebM, FLV, AVI, RTMP(S), RTSP, UDP/RTP, SRT et RIST, sous réserve du support de la compilation native et de la source.
- Contrôle des URL et des hôtes côté serveur avant de proposer les sources de lecture.
- Reconnexion plus propre : arrêt de la session précédente avant une nouvelle tentative, abandon des tentatives obsolètes et délai maximal de 35 secondes pour l'ouverture d'un flux.
- Indicateur central de mise en mémoire tampon/reconnexion, en complément de la barre de progression.
- Le contrôle de l’état du widget avant la mise à jour de l’interface utilise des blocs explicites pour respecter les règles d’analyse Dart.

La compatibilité réelle dépend du codec, du conteneur, du protocole, du serveur distant et de la compilation FFmpeg/Media Kit. Une playlist M3U n’est pas elle-même un flux vidéo direct ; son importation est une fonction distincte.

### Présentation de l’accueil
- Bandeau éditorial immersif et responsive, inspiré des interfaces de streaming, avec priorité aux images de fond paysage et repli sur l’affiche si nécessaire.
- Les actions du bandeau réutilisent les fiches et catalogues existants ; cette première étape est purement visuelle et ne modifie pas les sources ni le moteur de lecture.


Les commandes du lecteur répondent aussi au clavier et à la télécommande : Entrée/Espace pour lecture-pause, gauche/droite pour un saut de 10 secondes, haut/bas pour afficher les commandes et Échap pour revenir.

La timeline du lecteur affiche le temps écoulé et la durée totale. Elle permet de déplacer la lecture au toucher sur Android et à la souris sur Windows lorsque la source prend en charge la recherche temporelle.

## Architecture

- `/` : application Flutter.
- `/admin-web` : serveur Node.js et panneau privé d’administration, destiné à Render.
- `admin-web/source-engine` : validation des manifestes, transport sécurisé et intégrations des connecteurs.
- **Supabase** : registre des extensions, profils d’appareil, favoris et historique de lecture ; les tables applicatives sont accessibles au serveur uniquement.
- **TMDB** : métadonnées, affiches, distribution, saisons et épisodes.
- **Render** : hébergement du serveur d’administration et de l’API.

Pour la configuration du service web, consulter [admin-web/README.md](admin-web/README.md).

## Configuration et compilation

Prérequis : Flutter stable, le SDK Android pour les APK, et Node.js/npm pour le serveur d’administration.

### Application Flutter

Configurer l’URL de l’API et sa clé au moment de la compilation avec les paramètres Dart :

```bash
flutter pub get
flutter analyze
flutter test

# Android Mobile
flutter build apk --release --flavor mobile \
  --dart-define=ULTIMATE_STREAM_API_URL=https://VOTRE-SERVICE.onrender.com \
  --dart-define=ULTIMATE_STREAM_API_KEY=VOTRE_CLE_API

# Android TV / Google TV
flutter build apk --release --flavor tv \
  --dart-define=ULTIMATE_STREAM_API_URL=https://VOTRE-SERVICE.onrender.com \
  --dart-define=ULTIMATE_STREAM_API_KEY=VOTRE_CLE_API

# Windows
flutter build windows --release \
  --dart-define=ULTIMATE_STREAM_API_URL=https://VOTRE-SERVICE.onrender.com \
  --dart-define=ULTIMATE_STREAM_API_KEY=VOTRE_CLE_API
```

Ne publiez jamais de clé API, de mot de passe, de keystore ou de secret dans le dépôt. La clé intégrée à une application distribuée peut être extraite ; elle ne remplace donc pas une authentification individuelle.

### Intégration continue

Le workflow [Flutter builds](.github/workflows/flutter-build.yml) s’exécute sur les push vers `main`, les pull requests vers `main` et les lancements manuels. Il vérifie la syntaxe Node.js, exécute les tests unitaires du serveur d’administration, analyse le code Flutter et exécute les tests widget ; les builds Android de release sont prévus hors pull request, tandis que les pull requests produisent des APK debug. Le workflow construit également la version Windows release. Les APK et la version Windows sont publiés comme artefacts lorsque les étapes correspondantes réussissent.

## État et limites connues

- Le catalogue, les extensions, l’espace Sports, les favoris et le lecteur intégré sont présents dans le code.
- Les profils d’appareil et la séparation des favoris/préférences/historique par profil sont présents ; l’authentification utilisateur et la synchronisation multi-appareils restent à développer.
- L’historique de lecture est enregistré côté serveur dans Supabase et séparé par installation et profil ; il ne se synchronise pas entre appareils, car les profils ne sont pas encore des comptes utilisateurs.
- Aucun fournisseur de flux n’est préinstallé ; les résultats de lecture dépendent des extensions installées et activées.
- La disponibilité et la qualité des flux ne sont pas garanties par Ultimate Stream et dépendent des fournisseurs.
- Les vérifications, builds et déploiements doivent être confirmés par leurs journaux respectifs ; la présence d’une fonction dans le code ne signifie pas qu’un déploiement récent est déjà opérationnel.

## Historique

Voir [CHANGELOG.md](CHANGELOG.md) pour le détail chronologique des ajouts, corrections, améliorations et suppressions.
