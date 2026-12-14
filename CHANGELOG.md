## [0.10.73-dev] - 2026-12-14

### Correction de la nullabilité de la source sélectionnée
- La sélection du flux est copiée dans une variable locale finale, puis vérifiée avant l'ouverture du lecteur.
- Cette variable finale est utilisée dans le constructeur du lecteur, y compris dans sa fonction `builder`, afin de conserver la promotion de nullabilité de Dart sans assertion `!` redondante.
- Analyse Flutter à relancer dans GitHub Actions.

### Correction du démarrage réel des flux
- Le lecteur s'abonne aux événements de lecture avant l'ouverture de la source et revérifie l'état Media Kit après l'ouverture afin de ne pas manquer le signal de démarrage.
- Les erreurs moteur interrompent maintenant l'attente du démarrage et sont remontées immédiatement dans l'interface.
- Transmission au lecteur des en-têtes HTTP de lecture annoncés par les add-ons Stremio et les connecteurs compatibles (User-Agent, Referer, Cookie, Authorization et en-têtes X-* validés).
- Filtrage des noms/valeurs d'en-têtes et rejet des caractères CR/LF ; les en-têtes sensibles de transport comme Host ne sont pas acceptés.
- Tests unitaires ajoutés pour la conservation des en-têtes autorisés et le rejet des en-têtes dangereux.
- Analyse Flutter, tests backend et tests de compilation Android/TV à confirmer par CI.

## [0.10.72-dev] - 2026-12-14

### Correction de la compilation Android
- Le script de génération/configuration Android fixe désormais `compileSdk` à 36 pour satisfaire les dépendances Android récentes, notamment `flutter_plugin_android_lifecycle`.
- Le changement concerne uniquement le SDK de compilation ; `targetSdk` et `minSdk` restent déterminés par le projet Flutter.
- Validation APK Mobile/TV à confirmer par GitHub Actions.

## [0.10.71-dev] - 2026-12-14

### Fiabilité et ergonomie du lecteur (en validation)
- L’ouverture explicite d’une source demande maintenant au moteur de démarrer la lecture et attend l’état réel `playing` avant de masquer l’écran de chargement.
- Les erreurs remontées par le flux d’événements Media Kit sont affichées dans l’interface au lieu de laisser indéfiniment un écran de chargement.
- Le délai d’attente distingue l’acceptation de la source par le moteur et le démarrage effectif de la lecture ; les tentatives obsolètes restent ignorées.
- Timeline plus visible avec une zone de manipulation agrandie, et commandes de saut de 10 secondes autour du bouton lecture/pause.
- Les formats et le moteur Media Kit existants sont conservés ; la compatibilité effective dépend toujours de la source, des codecs et de la plateforme.
- Analyse Flutter, tests, APK Android Mobile/TV et build Windows à confirmer par CI ; aucune mise en production n’est déclarée avant vérification.

## [0.10.70-dev] - 2026-12-14

### Documentation et cohérence
- Correction du README : suppression de la section IPTV répétée et clarification du stockage de l’historique dans Supabase, séparé par installation et profil.
- Précision maintenue : les profils restent liés à l’appareil et ne proposent pas de synchronisation entre plusieurs appareils.
- Version Flutter portée à `0.10.70-dev+70` pour identifier les builds de cette étape.

### Langue créole mauricienne et vérification du code
- Le workflow traite les erreurs et avertissements d’analyse comme bloquants, mais laisse les suggestions de style de niveau info non bloquantes.
- Réparation des fonctions réseau Flutter pour les favoris et l’historique après l’analyse CI ; les appels restent isolés par profil.
- Correction des erreurs de syntaxe détectées par l’analyse Flutter dans les réglages et l’import IPTV ; les pages d’historique/profils utilisent des branches de chargement explicites.
- Ajout du choix Français / English / Kreol Morisien dans les paramètres ; le choix est sauvegardé sur l’appareil.
- Première traduction des sections principales (navigation, profils, playlists IPTV, historique, paramètres et commandes principales du lecteur) en créole mauricien, avec code de langue `mfe`.
- Nettoyage d’une duplication accidentelle du code Flutter et correction des widgets de chargement pour préserver la compilation.
- La traduction de tous les écrans secondaires, des détails de films/séries et des modules sportifs reste à compléter dans une prochaine passe.

## [0.10.69-dev] - 2026-12-14

### Profils d’appareil, favoris et reprise de lecture
- Complément : les vérifications d’activation des add-ons pour le sport et la lecture utilisent maintenant aussi le profil sélectionné, et non plus le profil principal par défaut.
- Ajout d’une gestion de six profils maximum par installation : création, sélection, renommage et suppression ; le profil principal ne peut pas être supprimé.
- Séparation des favoris et des préférences d’add-ons par profil actif.
- Ajout de l’historique Films/Séries : progression enregistrée périodiquement, affichage de la progression, suppression d’une entrée et reprise à la dernière position connue.
- Migration Supabase additive avec tables `app_profiles`, `app_favorites` et `app_watch_state`, indexées par installation et profil.
- Activation de RLS et accès aux nouvelles tables réservé au rôle serveur `service_role` ; aucun droit de lecture n’est accordé à `anon`.
- Identifiant d’installation désormais conservé dans SharedPreferences, avec migration de l’ancien fichier local pour éviter de perdre les données existantes après une mise à jour.
- Les profils actuels sont des profils d’appareil, pas des comptes utilisateurs : ils ne fournissent pas encore de connexion sécurisée ni de synchronisation entre appareils.

### Playlists IPTV et commandes TV
- Import local de playlists M3U/M3U8, recherche de chaînes, filtre par groupe et lancement dans le lecteur intégré.
- Limite de 5 Mo par fichier, 5 000 chaînes par import et validation des protocoles réseau ; les URL locales et les logos non HTTPS sont ignorés.
- Ajout de commandes clavier/télécommande dans le lecteur : Entrée/Espace pour lecture-pause, gauche/droite pour avancer ou reculer de 10 secondes, haut/bas pour afficher les commandes et Échap pour revenir.
- Le menu Paramètres ouvre un réglage réel du délai de masquage des commandes, distinct de la gestion des add-ons.
- Correction d’une référence d’identifiant dans la route Stremio des flux sportifs : la route utilise désormais l’identifiant de l’événement demandé.
- Le workflow GitHub Actions exécute maintenant aussi les tests unitaires Node.js du serveur d’administration.
- Tests Flutter, analyse, APK Android Mobile/TV et build Windows à confirmer par GitHub Actions ; déploiement Render à confirmer séparément.

## [0.10.68-dev] - 2026-12-14

### Playlists IPTV et séparation des paramètres
- Ajout d’un import local de playlists M3U/M3U8 sur Android et Windows, avec validation des URL réseau et limite de taille de fichier à 5 Mo.
- Lecture des chaînes depuis la liste importée, recherche par nom et filtre par groupe ; les entrées sont conservées localement sur l’appareil.
- Les URL locales et les schémas non autorisés sont ignorés ; les logos distants ne sont affichés que lorsqu’ils utilisent HTTPS.
- Le menu Paramètres ouvre maintenant un véritable panneau de réglage du délai de masquage des commandes du lecteur, distinct de la gestion des add-ons.
- Ajout d’un test unitaire du parseur M3U. Les builds et tests complets restent à confirmer par GitHub Actions.
- Les profils multi-utilisateurs et l’historique cloud ne sont pas inclus dans cette étape : ils nécessitent une migration Supabase et une stratégie d’identité distincte.

## [0.10.67-dev] - 2026-12-14

### Barre de progression interactive du lecteur
- Ajout d'une timeline sous les commandes centrales du lecteur plein écran : position actuelle à gauche et durée totale à droite.
- Le curseur peut être déplacé au toucher sur Android ou à la souris sur Windows ; la lecture saute à la position choisie.
- Le temps affiché suit la lecture et se met à jour pendant le déplacement du curseur.
- La timeline apparaît lorsque le moteur fournit une durée exploitable ; certains flux en direct ou certaines sources non seekables ne permettent pas l'avance/retour.
- Aucun moteur, URL, add-on ou protocole existant n'est remplacé ; tests, analyse Flutter et builds à confirmer par CI.

## [0.10.66-dev] - 2026-12-14

### Fiabilité du lecteur et retours de connexion
- Le lecteur arrête maintenant la session précédente avant de relancer un flux, afin d'éviter de superposer des tentatives de lecture.
- Une tentative devenue obsolète est abandonnée avant l'ouverture de la source, ce qui évite qu'une ancienne reconnexion prenne le dessus sur la plus récente.
- Ajout d'un délai maximal de 35 secondes à l'ouverture d'un flux, avec un message de diagnostic compréhensible et un nettoyage du lecteur en cas d'échec.
- L'état de mise en mémoire tampon affiche maintenant un indicateur central « Reconnexion au flux… » en plus de la barre de progression.
- Le moteur Media Kit, les URL des sources, les add-ons et les formats existants sont conservés.
- Analyse Flutter, tests et builds Android Mobile/TV et Windows à confirmer par GitHub Actions.

## [0.10.65-dev] - 2026-12-14

### Refonte visuelle de l’accueil (première étape)
- Remplacement du bandeau d’accueil encadré par une grande mise en avant immersive, sans modifier les routes API ni les modèles de catalogue.
- Priorité à l’image de fond paysage (`backdropUrl`) lorsqu’elle existe, avec retour automatique à l’affiche déjà utilisée si elle n’est pas disponible.
- Ajout d’un dégradé de lisibilité, d’informations de titre, d’une typographie responsive et de boutons d’action plus visibles.
- Conservation de l’ouverture de la fiche existante et de la navigation vers le catalogue ; aucune fonction de lecture ou source n’est remplacée.
- Analyse Flutter, tests et builds Android Mobile/TV et Windows à confirmer par GitHub Actions.

## [0.10.64-dev] - 2026-12-14

### Corrigé
- Correction de la règle lint `curly_braces_in_flow_control_structures` dans le contrôle de l’état `mounted` avant la mise à jour de l’interface du lecteur.
- Ajout d’un bloc explicite autour du `if` sans modifier le comportement de validation des URL ni l’ouverture des flux.
- Analyse Flutter, tests et builds Android Mobile/TV et Windows à confirmer par GitHub Actions.

## [0.10.63-dev] - 2026-12-14

### Refonte du lecteur en plein écran
- Passage du lecteur en affichage plein écran immersif : masquage des barres système Android et orientation paysage pendant la lecture, avec restauration de l’interface système à la fermeture.
- Suppression de la mise en page avec vidéo 16:9 au milieu d’une page et actions sous la vidéo ; la vidéo occupe désormais tout l’écran.
- Ajout de commandes superposées à la vidéo : retour, titre, indicateur LIVE, lecture/pause centrale, choix audio, sous-titres, vitesse et rechargement.
- Les commandes réapparaissent au toucher et se masquent automatiquement après quelques secondes pendant la lecture ; elles restent visibles en pause.
- Conservation des pistes réellement fournies par la source et des formats/protocoles déjà pris en charge.
- Analyse Flutter, tests et builds Android Mobile/TV et Windows à confirmer par GitHub Actions.

## [0.10.62-dev] - 2026-12-14

### Documentation
- Mise à jour du README principal pour refléter l’état actuel du projet : catalogues Films/Séries, favoris, espace Ultimate Sports, extensions Stremio compatibles et lecteur Media Kit.
- Ajout des informations de compilation Android Mobile/TV et Windows, du fonctionnement du workflow GitHub Actions et des limites connues.
- Clarification des dépendances envers TMDB, Supabase, Render et les fournisseurs d’extensions ; aucune fonctionnalité ni aucun comportement de l’application n’a été modifié.

## [0.10.61-dev] - 2026-12-14

### Corrigé
- Correction effective de la route de lecture Films/Séries Stremio : l’URL `/stream` utilise maintenant `videoId` (identifiant IMDb, avec saison/épisode si nécessaire) au lieu de la variable sportive `itemId`.
- Cette régression empêchait les add-ons Stremio Films/Séries de renvoyer leurs flux ; les contrôles HTTPS et DNS public restent appliqués avant de proposer une source.
- Vérifications CI et déploiement Render à confirmer.

## [0.10.60-dev] - 2026-12-14

### Corrigé
- Correction de deux variables d'identifiant dans les routes de lecture Stremio : les flux sportifs utilisent leur `itemId`, tandis que les films/séries utilisent l'identifiant IMDb calculé `videoId`.
- Évite l'erreur JavaScript `videoId is not defined` lors de la lecture des flux sportifs et rétablit le bon identifiant pour les add-ons Films/Séries.
- Vérifications CI et redéploiement Render à confirmer.

## [0.10.59-dev] - 2026-12-14

### Corrigé
- Correction de la recherche de la permission INTERNET dans le manifeste Android : suppression du sélecteur XPath avec préfixe `android` non déclaré et comparaison directe de l’attribut XML namespace.
- La vérification reste idempotente et évite les permissions en double.
- Recompilation Android Mobile/TV et Windows relancée ; résultats CI à confirmer.

## [0.10.58-dev] - 2026-12-14

### Corrigé
- Ajout explicite de la permission Android `android.permission.INTERNET` au manifeste généré pour les variantes Mobile et TV ; elle était absente de l’APK publié et pouvait bloquer les connexions réseau de l’application.
- Le script de configuration vérifie maintenant la présence de cette permission avant de générer les manifestes afin d’éviter les doublons.
- Analyse Flutter, tests et nouvelles compilations Android/Windows à confirmer par GitHub Actions.

## [0.10.57-dev] - 2026-12-13

### Corrigé
- Suppression d'une interpolation Dart inutile dans les commandes du lecteur afin que l'analyse statique Flutter puisse continuer vers les tests et les builds.

## [0.10.56-dev] - 2026-12-13

### Refonte visuelle du lecteur vidéo
- Refonte du lecteur avec une interface sombre et cinématographique inspirée des grandes plateformes de streaming, adaptée aux téléphones et aux écrans larges.
- Ajout d'un en-tête Ultimate Stream avec retour, badge « En direct » pour les titres identifiés comme live et indication du format pour les autres flux.
- Mise en valeur de la vidéo dans un cadre 16:9, avec états de connexion, de mise en mémoire tampon et d'erreur intégrés à la zone de lecture.
- Déplacement des actions audio, sous-titres, vitesse et rechargement sous la vidéo dans des commandes cohérentes.
- Conservation de media_kit, des protocoles et formats précédemment configurés ; aucune source ni aucun add-on n'est supprimé.
- Analyse Flutter, tests et builds Android/Windows à confirmer par GitHub Actions.

## [0.10.55-dev] - 2026-12-13

### Extension du lecteur pour les flux en direct
- Configuration du moteur media_kit pour autoriser les protocoles réseau courants : HTTP(S), RTMP(S), RTSP, UDP/RTP, SRT et RIST, sous réserve de leur disponibilité dans la compilation native.
- Prise en charge par détection automatique des formats/conteneurs usuels via le moteur FFmpeg : HLS/M3U8, MPEG-TS (.ts), MPEG-DASH (.mpd), MP4, MKV, MOV, WebM, FLV, AVI et formats audio courants.
- Augmentation du tampon de lecture pour améliorer la stabilité des flux soumis aux variations de réseau ; la latence et la compatibilité dépendent du flux et du fournisseur.
- Affichage du type de flux détecté dans l’en-tête du lecteur.
- Validation des URL réseau avant ouverture ; les chemins locaux et schémas non autorisés restent refusés.
- Les fichiers/listes M3U sont des playlists et non un flux vidéo direct ; leur import et leur navigation constituent une fonction distincte.
- Vérification par analyse Flutter, tests et builds Android/Windows à effectuer par CI.

## [0.10.54-dev] - 2026-12-13

### Améliorations d’Explorer et des rediffusions sportives
- Agrandissement des cartes de la rangée Explorer pour un format horizontal plus large, avec une présentation de type bannière.
- Priorité aux images de fond paysage dans les cartes de contenu sportif.
- Activation des filtres sport/compétition dans Résumés et Découvrir afin de sélectionner notamment football, moto/motorsport et e-sport.
- Correction des identifiants transmis aux routes de flux : la route sportive conserve son identifiant de contenu (`itemId`) et la route Films/Séries Stremio utilise l’identifiant IMDb calculé (`videoId`).
- Les filtres demandent toujours des catalogues déclarés par les add-ons ; la disponibilité des rediffusions dépend des catalogues et flux fournis par les extensions activées.
- Vérification CI et déploiement Render en attente.

## [0.10.53-dev] - 2026-12-13

### Correction de la lecture des add-ons Films/Séries
- Correction de l’identifiant transmis aux add-ons Stremio : le serveur utilisait une variable `itemId` inexistante au lieu de l’identifiant IMDb préparé (`videoId`). Cette erreur faisait échouer la recherche de flux pour les add-ons Stremio Films/Séries.
- Les films utilisent désormais l’identifiant IMDb et les épisodes de séries leur identifiant IMDb accompagné de la saison et de l’épisode.
- Les flux restent soumis aux contrôles HTTPS et d’hôte public existants.
- Vérification par tests CI et déploiement Render à effectuer après ce commit.

## [0.10.52-dev] - 2026-12-13

### Filtres sportifs par sport et compétition
- Ajout des filtres de sports et de compétitions annoncés par HooFoot et Nuvio (football, cricket, basket, tennis, Premier League, LaLiga, Bundesliga, Ligue 1, coupes et autres).
- Le serveur transmet désormais un filtre uniquement aux catalogues qui le déclarent ou dont l'identifiant correspond à la catégorie ; cela évite d'envoyer « Premier League » à un catalogue Nuvio de cricket ou « Cricket » à un catalogue HooFoot.
- Les filtres sont accessibles dans les sections Résumés et Découvrir ; la section En direct conserve sa liste principale sans encombrer l'écran.
- Ajout de tests unitaires sur le routage des filtres HooFoot/Nuvio.
- Tests backend et compilation Android/Windows à confirmer par GitHub Actions.

## [0.10.51-dev] - 2026-12-13

### Connexion des add-ons sportifs à Ultimate Sports
- Extension de l’importateur Stremio aux types sportifs `sports`, `tv` et `channel`, avec prise en charge des identifiants personnalisés et des préfixes propres aux add-ons ; la règle IMDb reste appliquée aux extensions Films/Séries classiques.
- Conservation des définitions de catalogues, filtres, préfixes d’identifiants et visuels déclarés dans le manifeste.
- Ajout de l’agrégation serveur des catalogues sportifs : événements en direct, chaînes, prochains événements, résumés/replays et catalogues par sport ou ligue.
- Ajout de la résolution des flux Stremio par type et identifiant de contenu ; seuls les liens vidéo HTTPS directs dont l’hôte est public sont proposés au lecteur. Les torrents et autres formats non directs ne sont pas lancés.
- Connexion de la page Sports Flutter aux catalogues sportifs, avec affiches, nom de l’add-on, filtres, actualisation, choix du flux et lecteur intégré.
- Mise à jour du panneau d’administration pour indiquer la prise en charge des add-ons sportifs ; l’installation, l’activation et la désactivation restent gérées depuis ce panneau.
- Ajout de tests pour les formats de manifestes HooFoot/Nuvio, les catalogues avec identifiants personnalisés, les URL de catalogue et les visuels HTTPS.
- Correction de la normalisation des URL de catalogue et de flux sportifs après le contrôle de syntaxe CI.
- Les add-ons ne sont pas préinstallés dans le registre : après déploiement, coller une fois chaque URL de manifeste dans Administration → Importer un add-on Stremio. Les catalogues et flux réels dépendront des réponses disponibles chez chaque fournisseur.
- Suppression du widget `_SportTag` devenu inutilisé après la refonte des filtres sportifs, afin de corriger l’avertissement bloquant de `flutter analyze`.

## [0.10.50-dev] - 2026-12-13

### Création de l’espace Ultimate Sports
- Correction de l’index de navigation du raccourci « Ma liste » sur l’accueil après l’ajout de l’onglet Sports.
- Ajout d’une entrée Sports dans la navigation mobile et desktop, séparée des catalogues Films et Séries.
- Création d’une page dédiée avec les sections En direct, Résumés et Découvrir.
- Ajout de catégories sportives (football, WWE/combats, NFL, cricket, sports mécaniques et autres).
- La page indique clairement qu’aucun add-on sportif n’est encore connecté ; les affiches, informations d’événements et flux devront provenir des add-ons compatibles.
- Cette première étape prépare l’interface uniquement : l’adaptation du connecteur Stremio aux événements sportifs et aux vidéos de highlights reste à réaliser après vérification des sept add-ons.

## [0.10.49-dev] - 2026-12-13

### Commandes audio et sous-titres du lecteur
- Le menu des sous-titres propose désormais explicitement « Désactivés », même si la source ne fournit pas de piste de désactivation dans sa liste.
- Ajout d'une coche sur la piste de sous-titres actuellement sélectionnée pour rendre l'état visible.
- La sélection des pistes audio et des sous-titres reste directement accessible depuis les commandes du lecteur ; les choix disponibles dépendent toujours des pistes fournies par le flux.

## [0.10.48-dev] - 2026-12-13

### Correction de l'analyse Flutter
- Simplification de l'interpolation de la vitesse de lecture dans le menu du lecteur afin de supprimer l'avertissement `unnecessary_brace_in_string_interps` qui faisait échouer l'étape `flutter analyze`.
- Aucun changement fonctionnel du lecteur.

## [0.10.47-dev] - 2026-12-13

### Sélection des langues audio et des sous-titres
- Ajout dans le lecteur de commandes séparées pour choisir une piste audio et une piste de sous-titres parmi celles annoncées par le flux.
- Affichage du titre ou du code de langue de chaque piste ; l'option de désactivation des sous-titres est proposée lorsque le moteur la signale.
- Les choix sont appliqués directement au moteur Media Kit sans modifier les URL ni le fonctionnement des add-ons.
- Les pistes réellement proposées dépendent du fichier vidéo et du serveur source ; aucune langue ou aucun sous-titre absent du flux n'est créé automatiquement.
- Analyse Flutter, tests et compilation à confirmer par GitHub Actions.

## [0.10.46-dev] - 2026-12-13

### Amélioration du lecteur vidéo
- Refonte de l'écran de lecture avec une présentation sombre plus nette, un indicateur de connexion et un état visuel lorsque le flux est en cours de mise en mémoire tampon.
- Ajout d'une action « Réessayer la connexion » en cas d'échec d'ouverture du flux.
- Ajout du réglage de vitesse de lecture (0,5× à 2×) via le moteur Media Kit.
- Conservation du moteur de lecture et des URL HTTPS fournis par les add-ons ; aucun fournisseur ni flux n'a été supprimé.
- Les performances réelles dépendent toujours de la stabilité, du débit et de la capacité du serveur qui héberge chaque flux.
- Analyse Flutter, tests et compilation Android/Windows à confirmer par GitHub Actions.

## [0.10.45-dev] - 2026-12-13

### Connexion de « Ma liste » aux fiches films et séries
- Ajout d'un bouton « Ma liste » dans les fiches de films et de séries ; l'enregistrement utilise l'API de favoris existante et le stockage Supabase par installation.
- Affichage d'un état de chargement et d'un message de confirmation ou d'erreur lors de l'ajout.
- Les éléments enregistrés dans « Ma liste » rouvrent maintenant leur fiche à partir de leur identifiant TMDB, avec le bon type film/série et l'affiche.
- La suppression d'un favori et le rafraîchissement de la liste restent inchangés.
- Analyse Flutter, tests et compilation Android/Windows à confirmer par GitHub Actions.

## [0.10.44-dev] - 2026-12-13

### Signature des APK Android avec la clé permanente
- Le workflow GitHub Actions décode le keystore uniquement dans l'environnement temporaire du runner, à partir des quatre secrets Android ; le fichier JKS n'est jamais ajouté au dépôt ni publié comme artefact.
- Les builds Mobile et Android TV déclenchés sur `main` ou manuellement produisent désormais des APK de release signés avec le même alias et la même clé permanente.
- Les builds de pull request restent en mode debug et ne nécessitent pas les secrets de signature.
- Le contrôle préalable vérifie la présence des quatre secrets avant de décoder le keystore ; les valeurs restent limitées à l'environnement du runner GitHub Actions.
- La configuration Gradle n'active la signature release que lorsque le chemin du keystore est fourni par le workflow.
- Les builds et la validation de la signature doivent encore être confirmés par GitHub Actions.

## [0.10.43-dev] - 2026-12-13

### Installation guidée du JDK pour le générateur Android
- Si aucun `keytool` n'est trouvé, le CMD propose maintenant d'installer Eclipse Temurin JDK 17 avec Windows Package Manager (`winget`), après confirmation de l'utilisateur.
- Si `winget` n'est pas disponible ou si l'installation échoue, le CMD affiche le lien officiel de téléchargement du JDK.
- La création de la clé reste une action séparée, locale et non destructive ; aucune installation logicielle ne démarre sans accord.

## [0.10.42-dev] - 2026-12-13

### Détection automatique de Java dans le générateur CMD Android
- Le générateur CMD recherche maintenant `keytool.exe` dans le PATH, `JAVA_HOME` et les emplacements habituels d'Android Studio sous Windows.
- Le message d'erreur indique le lien officiel Android Studio et explique qu'un JDK 17 est nécessaire si aucun outil Java n'est installé.
- Aucun fichier de clé existant n'est écrasé ; la clé reste créée localement hors du dépôt.

## [0.10.41-dev] - 2026-12-13

### Générateur de clé Android en CMD pour Windows
- Ajout de `tools/windows/Generate-Android-Signing-Key.cmd` pour lancer la création de la clé Android par double-clic, sans ouvrir directement un script PowerShell.
- Le lanceur vérifie la présence de `keytool`, refuse d'écraser une clé existante, crée le keystore hors du dépôt et génère le fichier Base64 pour GitHub Actions.
- Les mots de passe restent saisis localement et ne sont ni affichés ni envoyés au dépôt.
- Conservation du script PowerShell comme alternative ; les deux scripts utilisent le même chemin et le même alias.
- Les mises à jour automatiques Android/Windows ne sont pas encore implémentées.
- Ajout des motifs d'exclusion des keystores et fichiers d'encodage dans .gitignore afin d'éviter leur publication accidentelle.
- La même clé Android sera utilisée pour signer les APK Mobile et Android TV ; les identifiants d'application restent distincts.
- Préparation uniquement : l'intégration du vérificateur de versions, du téléchargement des mises à jour, de l'installateur Windows et de la publication des versions reste à réaliser.
- Aucun secret ni fichier de clé privée n'est ajouté au dépôt.

## [0.10.39-dev] - 2026-12-13

### Correction de l'analyse Flutter après nettoyage
- Retrait de `Map` de la liste des symboles masqués de `material_ui` : ce package ne l'exporte pas.
- Fermeture correcte du widget `Expanded` dans la grille du catalogue.
- Suppression du second exemplaire des fonctions globales d'identifiant d'installation, de favoris et de requêtes API ; les premières définitions utilisées par l'application sont conservées.
- Analyse Flutter, tests widget et builds Android/Windows à confirmer par GitHub Actions.

## [0.10.38-dev] - 2026-12-13

### Correction des erreurs d'analyse Flutter
- Suppression des trois blocs de widgets et de pages qui avaient été ajoutés en double à la fin de `lib/main.dart`, ce qui provoquait des définitions de classes en double et des erreurs de syntaxe en cascade.
- Masquage du symbole `Map` exporté par `material_ui` afin de laisser utiliser le type générique `Map` de Dart dans les modèles et réponses JSON.
- Conservation du premier ensemble complet de pages, de la recherche, des paramètres d'add-ons, du catalogue et du lecteur.
- Analyse Flutter, tests widget et builds Android/Windows à confirmer par GitHub Actions.

## [0.10.37-dev] - 2026-12-13

### Réparation du chargement du catalogue Flutter
- Reconstruction des méthodes de chargement du catalogue unifié et des collections saisonnières, dont le code était tronqué et provoquait des centaines d'erreurs d'analyse en cascade.
- Suppression d'une variable locale `poster` inutilisée dans la fiche de détails.
- Conservation des appels API, de l'authentification et de l'identifiant d'installation.
- Analyse Flutter et compilation à confirmer par GitHub Actions.

## [0.10.36-dev] - 2026-12-13

### Catalogue à défilement continu et collections saisonnières
- Remplacement du petit flux Tendances limité par une découverte TMDB complète, triée par popularité et paginée ; les pages suivantes se chargent automatiquement à mesure que l'utilisateur approche du bas de la grille, pour Films comme pour Séries.
- Ajout d'une déduplication par identifiant TMDB lors de l'ajout des pages et conservation du rafraîchissement par glissement.
- Ajout d'une route de collections saisonnières qui active automatiquement Noël en décembre, Halloween en octobre et la Saint-Valentin jusqu'au 14 février ; aucune collection saisonnière n'est affichée hors période.
- Les collections utilisent les métadonnées TMDB et ne modifient pas le système de lecture ni les add-ons.
- Analyse Flutter, tests et compilation Android/Windows à confirmer par GitHub Actions.

## [0.10.35-dev] - 2026-12-13

### Ajustement de la fiche après revue
- Suppression des indicateurs de qualité/sous-titres non garantis par les données de la source.
- Retrait du bouton Ma liste provisoire afin de ne pas afficher une action qui n'est pas encore reliée à la vraie liste personnelle.
- Aucun changement aux fonctions de lecture ou aux add-ons.

## [0.10.34-dev] - 2026-12-13

### Refonte visuelle de la page de détails
- Nouvelle fiche immersive inspirée des plateformes de streaming : image d'arrière-plan avec dégradé, titre hiérarchisé, métadonnées et résumé lisibles.
- Boutons Lecture et Ma liste, en-tête avec retour, mise en page responsive mobile/écrans larges.
- Refonte des blocs Distribution et Épisodes/Saisons avec cartes et espacements cohérents.
- Conservation de la récupération TMDB et de la lecture via les add-ons activés ; aucun flux ni add-on modifié.
- Analyse et compilation à vérifier dans GitHub Actions.

## [0.10.33-dev] - 2026-12-13

### Refonte de l'ouverture des fiches films et séries
- Remplacement de la petite fenêtre modale par une page de détails plein écran, ouverte depuis l'accueil, les catalogues Films/Séries et la recherche.
- Ajout d'un en-tête de retour et d'une présentation d'image plus immersive ; la taille de l'image et du titre s'adapte aux écrans larges et mobiles.
- Conservation des informations TMDB, de la distribution, des saisons/épisodes, des favoris et du parcours de sélection des flux via les add-ons.
- Aucun changement au lecteur vidéo, aux API ou au fonctionnement des add-ons.
- Analyse Flutter et builds Android/Windows à confirmer dans GitHub Actions.

## [0.10.32-dev] - 2026-12-13

### Correction de la navigation entre Films et Séries
- Le même écran de catalogue Flutter est réutilisé lors du passage de Films à Séries ; son état conservait donc l'ancienne requête.
- Ajout de la mise à jour du chargement lorsque le type de catalogue change, afin d'afficher les titres correspondant à l'onglet sélectionné.
- Séparation des clés de conservation du défilement entre Films et Séries pour éviter de réutiliser la position de l'autre page.
- Aucun changement aux add-ons, aux favoris, au lecteur ou aux données enregistrées.
- Analyse Flutter, tests et builds à confirmer via GitHub Actions.

## [0.10.31-dev] - 2026-12-13

### Correction de la clé API du serveur
- Le serveur accepte désormais `ULTIMATE_STREAM_API_KEY` comme clé d'accès de l'application, en complément de `ULTIMATE_STREAM_APP_API_KEY`.
- Cette compatibilité réutilise la variable déjà prévue pour les builds Flutter et évite de devoir copier la même clé dans une deuxième variable Render.
- Les contrôles de longueur minimale et la comparaison sécurisée de la clé restent inchangés.
- Aucun secret n'est ajouté au dépôt GitHub ni affiché dans les journaux.

## [0.10.30-dev] - 2026-12-13

### Désinstallation des add-ons depuis l'administration
- Ajout d'un bouton « Désinstaller » à côté de l'action Activer/Désactiver pour chaque add-on dans le panneau Admin.
- Une confirmation est demandée avant le retrait ; l'add-on est supprimé du registre Ultimate Stream et n'est plus disponible pour les lectures.
- La route DELETE vérifie qu'une ligne a réellement été supprimée et renvoie une erreur 404 si l'add-on est absent ou déjà désinstallé.
- La désinstallation ne supprime rien sur le site externe qui héberge l'add-on.
- L'action Désactiver reste distincte : elle conserve l'add-on installé pour pouvoir le réactiver plus tard.
- Tests et déploiement à confirmer via GitHub Actions et Render.

## [0.10.29-dev] - 2026-12-13

### Diagnostic du catalogue vide
- Le catalogue TMDB n'ignore plus silencieusement les réponses HTTP non réussies : l'application affiche maintenant l'erreur renvoyée par le serveur au lieu de présenter à tort une liste vide.
- Le message d'état vide explique que TMDB fournit les fiches et que les add-ons ne sont interrogés qu'au moment de la lecture ; il ne demande donc plus d'activer un add-on pour remplir les pages Films/Séries.
- Aucun réglage ni add-on installé n'est supprimé ou modifié par cette correction.
- Analyse Flutter et déploiement à confirmer via GitHub Actions et Render.

## [0.10.28-dev] - 2026-12-13

### Activation et désactivation globale des add-ons
- Ajout dans le panneau Admin d'une commande Activer/Désactiver par add-on ; la désactivation conserve le connecteur et son manifeste dans le registre Supabase.
- Ajout d'une route PATCH réservée à l'administrateur pour basculer l'état global entre `installed` et `disabled`, sans supprimer de données.
- Les add-ons globalement désactivés sont exclus des recherches de flux et ne peuvent pas être lancés directement ; leur réactivation restaure leur disponibilité.
- Correction de l'état effectif renvoyé à l'application : une préférence locale activée ne peut plus contourner une désactivation globale.
- L'agrégation de lecture continue d'isoler les erreurs par fournisseur grâce à des résultats indépendants ; un add-on en échec ne bloque pas les autres.
- Les statuts affichés distinguent Activé, Désactivé et Bloqué. Les erreurs ponctuelles sont comptabilisées par recherche et ne sont pas enregistrées comme état permanent du registre.

## [0.10.27-dev] - 2026-12-13

### Correction de l'authentification du registre Supabase
- Le serveur accepte désormais la variable serveur `SUPABASE_SECRET_KEY` pour les nouvelles clés secrètes Supabase, tout en conservant `SUPABASE_SERVICE_ROLE_KEY` pour les déploiements utilisant l'ancienne clé `service_role`.
- Les clés `sb_secret_...` sont envoyées uniquement dans l'en-tête `apikey` ; l'en-tête Bearer reste réservé aux anciennes clés JWT `service_role`.
- Aucun secret n'est ajouté au dépôt. La configuration Render et le bon couple URL/clé du même projet restent nécessaires.
- Vérifications CI et déploiement Render à confirmer.

## [0.10.26-dev] - 2026-12-13

### Correction de l'import des add-ons Stremio
- L'importateur applique désormais le comportement par défaut du protocole Stremio : lorsque `idProperty` est absent, les flux sont demandés avec l'identifiant IMDb (`imdb_id`) fourni par TMDB.
- Les manifestes qui déclarent explicitement un autre identifiant restent refusés, afin d'éviter les correspondances incorrectes entre catalogue TMDB et flux vidéo.
- Ajout de tests pour le cas `idProperty` absent et pour le rejet d'un identifiant explicitement incompatible.
- Exécution des tests et déploiement Render à confirmer après GitHub Actions.

## [0.10.25-dev] - 2026-12-13

### Import d'add-ons Stremio dans l'administration
- Ajout d'un lien vers le répertoire Stremio Addons et d'un formulaire administrateur pour importer une URL officielle de manifeste.
- Ajout d'un adaptateur de manifeste Stremio qui n'accepte que les extensions déclarant la ressource `stream` et les types film/série.
- Résolution des flux Stremio à la demande à partir de l'identifiant IMDb fourni par les métadonnées TMDB ; TMDB reste le seul catalogue de présentation.
- Seuls les liens vidéo directs HTTPS sont acceptés ; les liens HTTP, les URL avec identifiants intégrés, les torrents sans URL directe et les flux non résolus sont ignorés.
- Les requêtes distantes restent soumises aux contrôles DNS/IP publics du transport sécurisé. Aucun contournement de DRM, paywall, compte ou CAPTCHA n'est ajouté.
- Le répertoire Stremio Addons n'est pas répliqué dans l'administration : son API publique interdit les usages concurrents sans autorisation. L'administrateur choisit les add-ons sur le site puis importe leur manifeste.
- Ajout de tests unitaires pour les manifestes, la ressource stream, les URL HTTPS et la limite de flux. Déploiement Render et test réel à confirmer.

## [0.10.24-dev] - 2026-12-13

### Résolution multi-flux et configuration TMDB
- Compatibilité TMDB v3/v4 : `TMDB_API_KEY` accepte la clé API v3 (envoyée via `api_key`) et `TMDB_READ_ACCESS_TOKEN` accepte le jeton Read Access v4 (Bearer), prioritaire lorsqu'il est défini. Ajout de tests unitaires pour les deux méthodes et le rejet des identifiants invalides.
- Ajout de tests unitaires couvrant la réponse simple, les flux multiples, le rejet des URL non HTTPS et la limite par fournisseur ; correction des domaines de test pour utiliser des hôtes publics non réservés.
- Le résolveur accepte désormais une réponse simple `url` ou une liste `streams` par add-on ; chaque flux est validé individuellement en HTTPS et DNS public, avec une limite de huit flux par fournisseur et cinquante résultats au total.
- Les choix de lecture affichent la qualité, la langue et le format lorsqu'ils sont fournis par le connecteur.
- Documentation clarifiée : `TMDB_READ_ACCESS_TOKEN` attend le jeton API Read Access v4, et non la clé API v3 ; le secret reste côté serveur.
- Les flux HLS/DASH restent servis sous forme d'URL HTTPS au lecteur ; les formats déclarés par un add-on ne garantissent pas à eux seuls la compatibilité du flux.
### Indépendance du système de lecture
- Confirmation du retrait de toute connexion, route API, jeton ou configuration Plex dans le code actif : le catalogue TMDB, le Source Engine et le lecteur Ultimate Stream fonctionnent indépendamment.
- Les anciennes notes de version restent conservées comme historique ; elles ne décrivent plus le code actif, qui ne conserve aucune route Plex comme solution de repli.
- Renommage des identifiants de favoris de `ratingKey/rating_key` vers `itemId/item_id`, afin de supprimer le dernier vocabulaire hérité d'un fournisseur média.
- Ajout d'une migration Supabase qui renomme la colonne sans perdre les favoris déjà enregistrés.
- Le lecteur intégré reste basé sur MediaKit/MPV comme moteur multimédia sous-jacent ; l'interface, le résolveur, les sources et le parcours de lecture sont ceux d'Ultimate Stream. Les codecs ne sont pas réécrits depuis zéro.
- Les tests et builds doivent être confirmés par GitHub Actions après cette modification ; la migration Supabase doit être appliquée avant le déploiement serveur.

## [0.10.23-dev] - 2026-12-12

### Catalogue TMDB central et résolution multi-sources vidéo
- Le catalogue unifié de l'application utilise maintenant TMDB comme seule source de fiches, titres et affiches ; les add-ons ne génèrent plus de doublons de présentation.
- Ajout de la route de découverte des flux par identifiant TMDB : elle interroge les add-ons activés qui déclarent la capacité playback.
- Les connecteurs catalogue+lecture existants peuvent être associés à un titre TMDB via leur tmdbId ; les connecteurs playback-only peuvent recevoir directement l'identifiant TMDB et le type de média.
- Transmission des références saison/épisode aux add-ons vidéo pour la lecture des séries.
- Validation stricte du chemin de lecture personnalisé dans le manifeste.
- Dans Flutter, Play recherche les sources vidéo et propose un choix lorsque plusieurs add-ons fournissent un flux, puis conserve le lecteur intégré existant.
- Ajustement des libellés de la fiche et de l’état vide : TMDB est présenté comme catalogue et les add-ons ne sont plus indiqués comme prérequis pour afficher les titres.
- Extension du manifeste pour déclarer un chemin de lecture personnalisé ; le chemin par défaut reste /playback.
- Conservation de Plex et de l'ancienne route de lecture pour compatibilité.
- Vérifications et déploiement à confirmer dans GitHub Actions et sur Render. Les sources doivent fournir des flux HTTPS autorisés ; aucun contournement DRM, connexion ou paywall n'est ajouté.

## [0.10.22-dev] - 2026-12-12

### Diagnostic des erreurs HTTP 404 du générateur d'add-ons
- Distinction entre un site qui ne publie pas les chemins d'API standards (HTTP 404) et les autres erreurs de découverte.
- Affichage d'un message explicite dans l'Admin Panel lorsqu'aucune API JSON de catalogue compatible n'est exposée.
- Ajout de quelques chemins testés aux diagnostics pour faciliter le dépannage, sans afficher de secrets.
- Aucun contournement de connexion, de CAPTCHA, de paywall ou de DRM ; un site sans API publique compatible ne peut pas être converti en catalogue fonctionnel.
- Vérification de syntaxe et déploiement Render à confirmer.

## [0.10.21-dev] - 2026-12-12

### Amélioration du générateur automatique d'add-ons
- Élargissement de la détection aux chemins publics courants de catalogues films, séries et anime, ainsi qu'à un emplacement de découverte documenté.
- Détection du type de média à partir du chemin d'API et du type déclaré par les éléments du catalogue ; prise en charge des alias courants `film`, `films` et `movies`.
- Validation des éléments avec le même normaliseur que le catalogue Ultimate Stream avant toute installation ; un simple endpoint JSON sans éléments exploitables n'est plus accepté.
- Le générateur reste limité aux API HTTPS JSON publiques accessibles sans contournement de connexion, de paywall, de CAPTCHA ou de DRM.
- La capacité installée reste limitée au catalogue : aucune capacité de lecture n'est inventée si le fournisseur ne fournit pas un flux autorisé compatible.
- Tests et déploiement Render à confirmer après ce changement.

## [0.10.20-dev] - 2026-12-12

### Fiabilisation des builds Android face aux limites Maven Central
- Activation du cache Gradle avec `gradle/actions/setup-gradle@v4`, partagé entre les compilations Mobile et Android TV d'un même job.
- Limitation du parallélisme Gradle à deux workers pour réduire les rafales de téléchargements de dépendances.
- Ajout de trois tentatives de compilation par variante, avec attentes progressives de 30 puis 60 secondes en cas d'échec transitoire.
- Conservation des variantes Mobile/TV, des tests Flutter, des secrets de compilation et de l'artefact APK combiné.
- Le cache et les nouvelles tentatives atténuent les réponses HTTP 429 de Maven Central ; la réussite doit être confirmée par la prochaine exécution GitHub Actions.

## [0.10.19-dev] - 2026-12-12

### Premier connecteur de catalogue intégré
- Déploiement de la fonction Supabase Edge publique `starter-movies`, qui expose un catalogue JSON de dix films et filtre les requêtes par type de média.
- Enregistrement de `ultimate-stream-starter` comme connecteur installé dans `source_connectors`, avec transport HTTPS JSON et limites de requête.
- Le connecteur fournit des identifiants TMDB pour relier les éléments aux fiches de métadonnées ; il ne fournit aucun flux vidéo et ne déclare donc pas la capacité `playback`.
- Ce catalogue sert de première source de validation du parcours add-ons → catalogue. La réponse HTTP réelle depuis l'application et l'affichage sur Mobile/TV restent à tester après synchronisation et redéploiement.
 
## [0.10.18-dev] - 2026-12-12

### Correctif Gradle des variantes Android
- Activation explicite de la fonctionnalité Android Gradle Plugin `buildFeatures.resValues`, nécessaire aux valeurs de ressources `app_name` définies par les variantes Mobile et TV.
- Le script de configuration reste idempotent : il vérifie aussi ce paramètre lorsque les variantes existent déjà, au lieu de quitter trop tôt.
- Aucun changement aux identifiants distincts, aux manifestes de lancement, à l'interface Flutter ou à la distribution APK directe.
- La compilation Android doit être relancée dans GitHub Actions pour confirmer le correctif.

## [0.10.17-dev] - 2026-12-12

### Séparation des applications Android Mobile et TV
- Remplacement de l'APK Android unique par deux variantes Flutter indépendantes : Mobile et TV.
- La variante TV possède l'identifiant d'application suffixé `.tv`, le nom « Ultimate Stream TV », une entrée Android TV/Google TV Leanback et une bannière dédiée.
- La variante Mobile conserve son identifiant d'application principal, son nom « Ultimate Stream Mobile » et son lancement Android standard, sans entrée TV.
- GitHub Actions construit et publie les deux APK comme artefacts distincts ; Windows reste inchangé.
- Les deux variantes partagent pour l'instant le même code Flutter et les mêmes services/catalogues. Une interface TV plus poussée et les tests sur téléviseur restent à effectuer.
- Distribution prévue par APK direct, sans publication Google Play.

## [0.10.16-dev] - 2026-12-12

### Correctif de l'analyse Flutter Android TV
- Suppression du `const` placé devant `FocusTraversalGroup`, car `ReadingOrderTraversalPolicy` n'a pas de constructeur constant.
- Conservation de `HomeShell` en constructeur `const` afin de limiter les reconstructions inutiles.
- Correctif ciblé sur les deux erreurs `const_with_non_const` signalées dans `lib/main.dart` ; l'analyse complète reste à relancer dans GitHub Actions.

## [0.10.15-dev] - 2026-12-12

### Compatibilité Android TV et Google TV
- Ajout d’une étape de configuration idempotente du manifeste Android après la génération du projet Flutter : catégorie de lancement Leanback, fonctionnalité Android TV facultative et écran tactile non obligatoire.
- Ajout d’une bannière paysage dédiée pour l’affichage de l’application dans les lanceurs Android TV.
- Activation du mode automatique d’indication du focus et d’un ordre de navigation clavier/télécommande dans l’application Flutter ; les commandes Android D-pad peuvent ainsi déplacer le focus entre les contrôles compatibles sans imposer un focus visuel permanent sur téléphone.
- Le même APK Android reste utilisable sur téléphone et téléviseur ; la génération de l’APK est conservée dans GitHub Actions.
- La validation sur appareils physiques/émulateur Android TV, la navigation complète de chaque écran et la publication Play Store restent à effectuer.

## [0.10.14-dev] - 2026-12-12

### Génération automatique d’add-ons depuis le panneau Admin
- Remplacement de la recherche de manifeste existant par un parcours à une seule adresse : l’administrateur colle le site, puis le serveur détecte des points d’accès de catalogue JSON publics connus, vérifie un échantillon et génère un manifeste Ultimate Stream.
- Installation automatique du connecteur généré dans le registre Supabase ; il reste désactivable depuis l’application et supprimable individuellement dans le panneau Admin.
- Ajout du champ déclaratif `transport.catalogPath` afin de connecter les API dont le chemin de catalogue n’est pas `/catalog`, avec validation stricte du chemin.
- Le générateur accepte actuellement les API JSON publiques qui renvoient un tableau ou `{ items: [...] }` et des éléments identifiables par `id`/`itemId` et `title`/`name`. Les sites HTML seuls, API privées ou formats non reconnus nécessitent un adaptateur dédié ; aucune génération universelle n’est promise.
- Les requêtes passent par le transport HTTPS existant : validation DNS/IP publique, épinglage DNS, limites de taille, délais et contrôle des redirections. Aucun code distant n’est exécuté.
- Le formulaire manuel d’URL de manifeste est retiré de l’interface Admin ; la route d’installation historique reste disponible pour compatibilité.
- Tests et déploiement de production à confirmer après exécution de GitHub Actions et redéploiement Render.

## [0.10.13-dev] - 2026-12-12

### Correction complémentaire de la résolution HTTPS
- Correction du callback DNS personnalisé utilisé par `https.request` : lorsque Node.js demande toutes les adresses (`all: true`), il reçoit désormais un tableau de résultats `{ address, family }` conforme à son API.
- Le transport utilise maintenant le résolveur A/AAAA validé par défaut au lieu de contourner ce résolveur avec `dns.lookup`.
- Cette correction cible l’erreur Node.js « Invalid IP address: undefined » pendant l’analyse ou les requêtes des add-ons.
- Les contrôles d’IP publique, le DNS épinglé, la validation HTTPS et les contrôles de redirection restent actifs.

## [0.10.12-dev] - 2026-12-12

### Correction de l’erreur DNS « Invalid IP address: undefined »
- Correction du résolveur DNS du moteur de sources : si la résolution système renvoie un résultat incomplet, le serveur tente une résolution explicite A/AAAA.
- Refus explicite des réponses DNS sans adresse IP valide, avec un message exploitable au lieu d’une exception Node.js « Invalid IP address: undefined ».
- Conservation des contrôles de sécurité : seules les IP publiques sont acceptées, les réponses mixtes/privées restent bloquées et la connexion HTTPS reste épinglée sur l’IP validée.
- Ajout d’un test couvrant une réponse DNS sans adresse IP.
- Correction complémentaire de la normalisation des noms d’hôte IPv6 entre crochets.
- Aucun contournement des protections réseau ni désactivation de la validation DNS/IP.

## [0.10.11-dev] - 2026-12-12

### Refonte du panneau Admin et découverte de connecteurs
- Correction de la détection des URL de manifeste JSON directes dans l’analyseur.
- Réorganisation visuelle du tableau de bord privé avec cartes adaptatives, hiérarchie plus claire et présentation mobile améliorée.
- Ajout dans le panneau Admin uniquement d’un analyseur d’adresse de site qui recherche les emplacements de manifeste Ultimate Stream documentés.
- Ajout de la route administrateur protégée `POST /api/sources/analyze` : HTTPS public, validation DNS/IP, redirections contrôlées, limite de taille et validation stricte du manifeste.
- Si un manifeste valide est trouvé, l’administration peut l’installer directement ; sinon le panneau indique qu’aucun connecteur compatible n’a été détecté.
- Aucun scraping de contenu protégé, contournement de connexion, exécution de code tiers ou changement de l’interface des profils/utilisateurs.

## [0.10.10-dev] - 2026-12-12
- Corrected the add-on settings dialog nesting by restoring the missing SizedBox closing parenthesis after its FutureBuilder.
- Recorded the follow-up fix for the Flutter analyzer errors at lines 510–512.

## [0.10.9-dev] - 2026-12-12

### Correctifs Flutter après suppression de l'ancien fournisseur
- Correction de la fermeture de widget en trop dans la fenêtre Paramètres → Add-ons.
- Réparation de l'imbrication des widgets qui empêchait l'analyse Dart de reconnaître correctement les classes du catalogue et de la recherche.
- Relance des vérifications Flutter Android et Windows ; résultats à confirmer dans GitHub Actions.

## [0.10.8-dev] - 2026-12-12

### Suppression complète de l'ancien fournisseur média
- Retrait des anciens écrans, libellés, pages de catalogue, fiches et lecteur dédiés dans Flutter.
- Accueil, recherche, Films, Séries et Nouveautés interrogent désormais uniquement le catalogue unifié des add-ons activés.
- Suppression des routes serveur de connexion, catalogue, détails, images et proxy de lecture de l'ancien fournisseur, ainsi que du stockage de jeton et des caches associés.
- Remplacement du tableau de bord d'administration par une interface centrée sur les add-ons et TMDB.
- Nettoyage de la configuration, des variables d'environnement documentées, des tests et de la documentation.
- Conservation du moteur de sources, de TMDB, du lecteur intégré, des favoris existants et du registre Supabase. Aucun add-on fournisseur n'est préinstallé.

## [0.10.7-dev] - 2026-12-12

### Catalogue unifié et gestion des add-ons
- Corrections de sécurité validées dans les tests : blocage de la plage IPv6 de documentation et utilisation d’un nom DNS public dans le test HTTPS.
- Correction d’une propriété Flutter dépréciée détectée par l’analyse statique.
- Ajout des routes serveur d'installation d'un add-on par URL de manifeste (administration uniquement), de suppression, de liste des extensions et d'activation/désactivation.
- Ajout d'un agrégateur de catalogues déclaratifs utilisant le protocole HTTPS JSON du moteur de sources ; normalisation des films/séries et déduplication par identifiant TMDB lorsque disponible.
- Ajout d'une résolution de lecture par connecteur avec contrôle HTTPS, résolution DNS publique et vérification de la capacité playback.
- Ajout dans Flutter d'un accès Paramètres → Add-ons depuis le menu de profil, d'une liste d'extensions activables/désactivables, de bannières/rangées alimentées par le catalogue unifié, d'une fiche de contenu basée sur TMDB et d'un écran de lecture source.
- Le profil est encore limité à la préférence locale "default" par installation : le système de vrais profils et leur identité sécurisée restent à implémenter. L'installation et la suppression des add-ons restent réservées au panneau d'administration.
- Ajout du formulaire d’installation par URL de manifeste et de la liste/suppression des add-ons dans le tableau de bord d’administration.
- Ajout du chargement des saisons et épisodes depuis TMDB et de la résolution Play par saison/épisode via le connecteur.
- Ajout de l’attribution TMDB dans les paramètres de l’application.
- Documentation du protocole connecteur HTTPS JSON v1 : routes /catalog et /playback, structure des éléments et limites de sécurité.
- Les connecteurs doivent respecter les droits des fournisseurs et exposer les routes JSON documentées ; aucun code exécutable tiers n'est chargé. Les flux vidéo doivent être autorisés par leur fournisseur.
- Cette étape ne fournit pas encore de catalogue public prêt à installer : aucun fournisseur tiers n'est préconfiguré. Les pages fournisseur historique existantes sont conservées pendant la transition.

## [0.10.6-dev] - 2026-12-12

### Première intégration des métadonnées TMDB
- Choix de TMDB comme fournisseur principal de métadonnées : recherche multi-films/séries, fiches détaillées, affiches, fonds, genres, distribution, saisons et bandes-annonces YouTube.
- Ajout de l'adaptateur serveur `admin-web/source-engine/tmdb-client.mjs`, avec normalisation des résultats vers un modèle commun Ultimate Stream.
- Ajout des routes application `/api/app/metadata/search` et `/api/app/metadata/details`, protégées par la clé d'accès de l'application.
- Le jeton TMDB est lu exclusivement depuis la variable serveur `TMDB_READ_ACCESS_TOKEN` ; il n'est pas envoyé à Flutter.
- Le transport HTTPS sécurisé prend désormais en charge les en-têtes d'authentification et retire les en-têtes sensibles lors d'une redirection vers une autre origine.
- Cette étape fournit la couche de métadonnées ; elle n'agrège pas encore les catalogues des add-ons dans les bannières et ne fournit pas de flux vidéo. Les pages Flutter et le lecteur restent à raccorder au moteur de sources.
- Configuration Render requise : définir `TMDB_READ_ACCESS_TOKEN` avec le jeton API Read Access TMDB. Respecter les conditions TMDB et afficher son attribution ; un usage commercial nécessite une licence adaptée.

## [0.10.5-dev] - 2026-12-12

### Registre des extensions et préférences par profil
- Ajout de la migration `supabase/migrations/202612120002_source_connector_registry.sql` et création vérifiée des tables `source_connectors` et `profile_source_preferences` dans le projet Supabase ULTIMATE-STREAM.
- Le registre conserve l'identité, la version, le manifeste JSON et l'état de chaque connecteur installé.
- Les préférences permettent d'activer/désactiver et d'ordonner les sources par installation et clé de profil.
- RLS est activé sur les deux tables ; aucun accès `anon` ou `authenticated` n'est accordé. L'accès est réservé au serveur via `service_role`.
- Aucun secret de connecteur n'est stocké dans ces tables.
- Vérification Supabase : les deux tables existent avec RLS activé ; le contrôle de sécurité n'a signalé aucun problème.
- Étape de fondation uniquement : l'écran Profils/Paramètres, les routes d'installation et le chargement des catalogues ne sont pas encore raccordés. Le profil Flutter actuel reste provisoire.

## [0.10.4-dev] - 2026-12-12

### Sécurisation du transport réseau des connecteurs
- Ajout de `admin-web/source-engine/secure-transport.mjs` : contrôle des adresses IPv4/IPv6 publiques et refus des plages privées, locales, réservées et de documentation.
- Résolution DNS contrôlée : si une seule réponse DNS est privée ou réservée, le nom d’hôte entier est refusé.
- Requête HTTPS épinglée sur une adresse IP validée afin d’éviter une seconde résolution DNS au moment de la connexion.
- Redirections suivies manuellement avec revalidation DNS/IP à chaque destination ; maximum de trois redirections et port HTTPS standard uniquement.
- Délais d’attente plafonnés, taille maximale de réponse contrôlée, certificat TLS vérifié et réponses limitées au JSON.
- Ajout de tests couvrant IPv4, IPv6, noms locaux, ports, identifiants URL et réponses DNS mixtes.
- Cette couche est une primitive de sécurité prête à être utilisée par le registre et les adaptateurs ; aucune route d’installation ni requête de connecteur n’est encore activée. Les routes fournisseur historique existantes ne sont pas modifiées.

## [0.10.3-dev] - 2026-12-12

### Première fondation du Source Engine
- Ajout du contrat JSON versionné `admin-web/source-engine/source-manifest.v1.schema.json` pour décrire l’identité, les capacités, le transport HTTPS, les catalogues et les limites d’un connecteur.
- Ajout d’un validateur Node.js sans dépendance externe : version, identifiant, capacités, propriétés inconnues, transport et limites sont contrôlés.
- Les manifestes n’acceptent aucune propriété exécutable ; les URL déclarées doivent utiliser HTTPS.
- Ajout de tests Node natifs couvrant les manifestes valides et invalides, et de la commande `npm test` dans `admin-web`.
- Cette étape ne connecte ni n’installe encore de source et ne modifie pas les parcours fournisseur historique existants.
- Important : la validation du manifeste ne suffit pas à sécuriser les requêtes réseau ; le contrôle DNS/IP, les redirections, les délais et les tailles de réponse devront être appliqués au moment de chaque appel sortant.

## [0.10.2-dev] - 2026-12-12

### Correctifs de l'analyse Flutter
- Ajout des accolades aux conditions de chargement, d'erreur et de liste vide dans `LibraryPage`.
- Déclaration `const` du texte d'état vide afin de respecter les règles d'analyse Dart et d'éviter une reconstruction inutile.
- Aucun changement fonctionnel au chargement, à l'affichage ou à la gestion des favoris.

## [0.10.1-dev] - 2026-12-12

### Identité technique propre à Ultimate Stream
- Remplacement de la documentation provisoire par `docs/SOURCE_ENGINE_ARCHITECTURE.md`, qui définit le moteur propriétaire **Ultimate Stream Source Engine** et ses composants Source Hub, Source Manifest, Catalog Engine, Metadata Engine et Playback Resolver.
- Suppression des mentions de produits tiers dans le nom et la présentation de l’architecture cible : le contrat JSON, les schémas, les adaptateurs, les tests et le code seront développés spécifiquement pour Ultimate Stream, sans copie de code tiers.
- Les intégrations externes resteront isolées derrière des adaptateurs conformes aux conditions et protocoles autorisés par chaque fournisseur.
- Aucun lien vidéo ne sera ajouté manuellement dans l’administration ; le système reposera sur des connecteurs et des sources autorisés.
- Préservation prévue du lecteur Flutter, de Supabase, des favoris et du cache lorsqu’ils ne dépendent pas de fournisseur historique.
- Retrait de fournisseur historique différé jusqu’à validation complète du nouveau moteur, de la migration des favoris et des parcours de lecture.

## [0.9.7] - 2026-12-12

### Fondation de « Ma liste »
- Ajout de la migration Supabase `supabase/migrations/202612120001_app_favorites.sql` pour stocker les favoris par installation, avec unicité par élément et index de lecture.
- Activation de Row Level Security sans politique publique : l'accès doit rester exclusivement côté serveur via la clé `service_role`.
- Ajout des routes serveur authentifiées pour lire, ajouter et supprimer les favoris via Supabase REST ; la clé service_role reste exclusivement côté serveur.
- Ajout du bouton « Ajouter à Ma liste » dans les fiches fournisseur historique et d'une liste « Ma liste » avec affiches, actualisation, ouverture des fiches et suppression.
- L'identifiant d'installation est conservé dans le répertoire temporaire local de l'application ; une suppression des données temporaires peut créer une nouvelle liste d'appareil.
- La migration SQL doit être appliquée dans Supabase et le schéma public doit être activé pour la Data API ; seuls les droits service_role sont accordés.
- Analyse Dart, tests et builds Android/Windows encore à exécuter ; fonctionnement réel Supabase/fournisseur historique non encore confirmé.

## [0.9.6] - 2026-12-12

### Cache durable des affiches fournisseur historique avec Supabase Storage
- Correction de l'expression régulière qui normalise `SUPABASE_URL` en supprimant les barres obliques finales ; le serveur Node.js peut maintenant analyser ce fichier correctement.
- Ajout d'un cache distant privé `fournisseur historique-artwork`, créé automatiquement par le serveur lorsque les identifiants Supabase sont configurés.
- Lecture du cache Supabase avant le cache disque local ; les affiches déjà présentes localement sont également synchronisées vers Supabase.
- Enregistrement des nouvelles affiches dans Supabase après téléchargement depuis fournisseur historique, tout en conservant le cache local comme secours.
- La clé `SUPABASE_SERVICE_ROLE_KEY` reste exclusivement côté serveur ; aucune clé Supabase n'est envoyée à Flutter.
- Si Supabase est temporairement indisponible ou non configuré, le chargement fournisseur historique continue avec le cache local.

## [0.9.5] - 2026-12-12

### Optimisation du catalogue et des affiches fournisseur historique
- Ajout d'un cache serveur de 60 secondes pour les catalogues Films et Séries, indexé par empreinte du jeton fournisseur historique afin d'éviter de réutiliser les données d'une autre connexion.
- Mutualisation des chargements de catalogue simultanés : plusieurs écrans qui demandent le même catalogue partagent la même requête fournisseur historique.
- Déduplication des téléchargements d'affiches simultanés ; le cache disque d'affiches existant et le cache local Flutter sont conservés.
- Invalidation du cache de catalogue lors du changement ou de la déconnexion du compte fournisseur historique.
- Vérification du parcours de lecture existant : films et épisodes ouvrent le même lecteur à partir de leur propre identifiant fournisseur historique. La lecture réelle nécessite encore un essai avec le serveur fournisseur historique connecté.

## [0.9.4] - 2026-12-11

- Mise à jour des tests de recherche fournisseur historique pour vérifier l'état réel affiché lorsque le catalogue n'est pas configuré dans l'environnement de test.
- Correction du test de navigation Nouveautés : le libellé est présent dans l'en-tête de page et dans la navigation.

## [0.9.3] - 2026-12-11

### Correction de la structure Dart
- Suppression du bloc de catalogue fournisseur historique dupliqué qui laissait des fragments de code après les widgets.
- Reconstruction propre des pages Films, Séries et Nouveautés ainsi que de la fenêtre de recherche fournisseur historique.
- Conservation de la recherche par titre et résumé, des affiches et de l'ouverture des fiches fournisseur historique.

## [0.9.2] - 2026-12-11

### Correctif de compilation et du catalogue fournisseur historique
- Reconstruction du chargement du catalogue dans les pages Films, Séries et Nouveautés après une instruction Dart incomplète.
- Réutilisation du lecteur JSON authentifié de l’application pour charger les catalogues fournisseur historique.
- Conservation du chargement séparé des films et des séries pour la section Nouveautés.
- Correction destinée à permettre à l’analyse Dart, aux tests widget et aux builds Android/Windows de s’exécuter de nouveau.

## [0.9.1] - 2026-12-11

### Navigation et nouveautés
- Ajout d'une section « Nouveautés » dans la navigation mobile et ordinateur.
- La section rassemble les films et les séries depuis les deux catalogues fournisseur historique.
- Les résultats conservent l'ordre récent fourni par fournisseur historique (ajout décroissant).
- La section « Ma liste » reste distincte et n'est pas présentée comme un favori persistant tant que le stockage utilisateur n'existe pas.

## [0.9.0] - 2026-12-11

### Interface de recherche façon Netflix
- Remplacement de la recherche fictive par une fenêtre de recherche adaptée aux téléphones et aux ordinateurs.
- Recherche dans les catalogues fournisseur historique de films et de séries, par titre et résumé.
- Affichage des résultats avec affiches, année et type de contenu.
- Ouverture directe de la fiche fournisseur historique sélectionnée, sans modifier le lecteur ni les routes API.
- Les profils, l'historique et les favoris ne sont pas présentés comme opérationnels tant que leur stockage n'est pas connecté.

## [0.8.6] - 2026-12-11

### Correctif Windows
- Ajout du marqueur BOM UTF-8 au script du générateur de mots de passe pour assurer sa lecture correcte par Windows PowerShell 5.1.
- Remplacement des tirets typographiques des libellés de catégories par des tirets ASCII pour éviter les problèmes d'encodage lors de l'analyse du script.
- Aucun changement au générateur de hash administrateur, à l'application Flutter ou au site d'administration.

## [0.8.5] - 2026-12-11

### Générateur de mots de passe Windows
- Ajout d'un outil graphique indépendant dans `tools/windows/Ultimate-Stream-Password-Generator.ps1`, avec longueur réglable de 8 à 64 caractères.
- Choix des majuscules, minuscules, chiffres et symboles ; chaque catégorie sélectionnée est garantie dans le résultat.
- Génération locale avec le générateur cryptographique sécurisé de Windows, sans connexion Internet et sans enregistrer le mot de passe.
- Ajout des boutons Générer, Copier et Effacer, ainsi que d'un lanceur Windows dédié.
- Outil distinct du générateur de hash administrateur ; aucun changement au README, à l'application Flutter ou au site d'administration.

## [0.8.4] - 2026-12-11

### Interface du générateur Windows
- Correction des libellés français, des textes d'aide et des messages affichés par les boutons du générateur.
- Harmonisation de l'alignement et de la taille du texte dans les étiquettes et les boutons pour améliorer la lisibilité sur Windows 11.
- Clarification des instructions de création, de copie du résultat et de configuration de `ADMIN_PASSWORD_HASH` dans Render.
- Aucun changement au README, à l'application Flutter ou au site d'administration.

## [0.8.3] - 2026-12-11

### Générateur Windows professionnel
- Refonte de l'interface du générateur dans `tools/windows/Ultimate-Stream-Hash-Generator.ps1` : présentation sombre et bleue, identité Ultimate Stream et mise en page adaptée à Windows 11.
- Ajout de l'affichage/masquage du mot de passe, d'un indicateur de longueur, d'une génération avec état d'avancement, de la copie du hash et de l'effacement des champs.
- Conservation de la génération locale scrypt compatible avec `ADMIN_PASSWORD_HASH`. Le mot de passe n'est pas enregistré dans le dépôt.
- Aucun changement au README, à l'application Flutter ou au site d'administration.

## [0.8.2] - 2026-12-11

### Outil Windows indépendant
- Ajout d'un générateur graphique autonome de hash administrateur dans `tools/windows/`, destiné à Windows 11 et séparé de l'application Flutter et du site d'administration.
- Ajout d'un lanceur Windows pour ouvrir l'interface sans devoir saisir de commandes PowerShell.
- Le hash est calculé localement avec Node.js `crypto.scrypt`, au format attendu par `ADMIN_PASSWORD_HASH`. Aucun mot de passe ou hash généré n'est enregistré dans GitHub.
- Aucun changement au fichier README ni à l'application Windows/Flutter existante.

