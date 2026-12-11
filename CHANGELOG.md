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

## [0.8.1] - 2026-12-11

### Configuration de l'administration
- Correction de l'identifiant administrateur indiqué dans la documentation Render : `Avnish`.
- Précision que `ADMIN_PASSWORD_HASH` doit contenir un hash scrypt au format `salt:hash` (32 caractères hexadécimaux, deux-points, puis 128 caractères hexadécimaux), et jamais le mot de passe en clair.
- Ajout d'une procédure PowerShell utilisant une saisie sécurisée pour générer un nouveau hash localement.
- Rappel du délai de cinq minutes après le déclenchement de la protection contre les tentatives de connexion répétées.
- Aucun mot de passe, hash, jeton Plex ou autre secret n'est ajouté au dépôt. Les variables Render doivent être mises à jour manuellement par l'administrateur ; aucun secret Render n'a été modifié par ce commit.

## [0.8.0] - 2026-12-11

### Lecture Plex intégrée
- Ajout de `media_kit` et de ses bibliothèques vidéo natives pour Android et Windows.
- Ajout d'un bouton Lecture sur les cartes de films et dans les fiches ; les épisodes disposent d'une commande de lecture individuelle dans leur saison.
- Ajout du lecteur intégré avec lecture/pause, progression, retour de 10 secondes et avance de 30 secondes.
- Ajout de la sélection des pistes audio et des sous-titres détectés dans le média.
- Ajout de `GET /api/app/stream` côté Render : le serveur récupère le fichier Plex et relaie le flux avec prise en charge des en-têtes HTTP Range pour le seek et la reprise.
- Le jeton Plex reste exclusivement sur Render ; l'application n'envoie que sa clé d'accès à l'API Ultimate Stream.

### Correctif de validation
- Une première exécution CI a détecté une insertion Dart incomplète dans le nouveau lecteur ; le widget a été reconstruit et le workflow relancé sur le commit correctif.

### Limites connues
- Cette version utilise la lecture directe du fichier Plex. Le transcodage adaptatif Plex n'est pas encore implémenté ; certains fichiers ou codecs peuvent donc ne pas être lisibles selon l'appareil.
- Les pistes audio et sous-titres proposés dépendent des pistes détectées par le lecteur dans le flux du média.
- La validation sur appareils Android, Windows et Android TV, ainsi que les résultats de l'analyse et des compilations GitHub Actions, restent à confirmer.

## [0.7.1] - 2026-12-11

### Corrigé
- Suppression de la variable locale `imageUrl` inutilisée dans la fiche détaillée afin de corriger l'avertissement bloquant de `flutter analyze`.
- Aucun changement fonctionnel du catalogue ou de l'affichage des images.

### Vérification
- Résultat de `flutter analyze`, des tests et des compilations à confirmer par GitHub Actions.

## [0.7.0] - 2026-12-11

### Catalogue Plex enrichi
- Chargement paginé des bibliothèques Plex par blocs de 200 éléments au lieu de limiter chaque bibliothèque aux 100 premiers résultats.
- Enrichissement des fiches de films et séries avec les métadonnées Plex : genres, studio, classification, durée et distribution lorsque ces informations existent dans la bibliothèque.
- Ajout des saisons dans les fiches de séries et chargement à la demande des épisodes de chaque saison pour éviter de télécharger tous les épisodes au premier affichage.
- Affichage des résumés, numéros d'épisodes, affiches/miniatures et photos de distribution lorsque Plex les fournit.
- Les affiches et portraits Plex passent par le relais d'images authentifié et son cache serveur ; le jeton Plex reste exclusivement côté Render.
- Les cartes Films et Séries ouvrent maintenant leur fiche détaillée depuis le catalogue.

### Limites
- Les métadonnées dépendent de ce qui est renseigné dans la bibliothèque Plex ; les acteurs, portraits ou résumés absents de Plex ne peuvent pas être inventés.
- Les 40 premiers éléments du catalogue peuvent recevoir l'enrichissement d'affiche TMDB afin de ne pas ralentir le chargement de toute une grande bibliothèque.
- Cette version n'ajoute pas encore la lecture vidéo : le lecteur Plex intégré reste une étape distincte.

### Vérification
- Analyse Dart, tests widget, syntaxe Node et compilations Android / Windows à confirmer par GitHub Actions.

## [0.6.4] - 2026-12-11

### Corrigé
- Correction de la seconde attente obsolète du test d’accueil : le titre réel de la section est « Explorer », et non « Explorer Ultimate Stream ».
- Le test vérifie désormais les libellés réellement affichés par l’accueil actuel ; aucun changement de l’interface ou du comportement de l’application.

### Vérification
- Nouvelle exécution GitHub Actions pour l’analyse Dart, les tests widget et les compilations Android / Windows ; résultats à confirmer.

## [0.6.3] - 2026-12-11

### Tests
- Mise à jour du test widget de l’accueil : le texte attendu correspond désormais à la bannière actuelle « Tout votre divertissement. Au même endroit. » au lieu d’un ancien slogan supprimé lors de la refonte.
- Aucun changement du comportement ou du design de l’application ; le test des sections Films et Séries est conservé.

### Vérification
- GitHub Actions relance l’analyse Dart, les tests widget et les compilations Android / Windows. Résultats à confirmer après exécution.

## [0.6.2] - 2026-12-11

### Corrigé
- Suppression des dernières concaténations de chaînes signalées dans les en-têtes d'autorisation des images Plex.
- Conservation de la vérification de nullité avant l'affichage de l'image de la bannière.
- La rangée d'affiches a été restructurée dans la version 0.6.1 pour supprimer les erreurs de parenthèses et d'arguments positionnels.

### Vérification
- Une nouvelle exécution GitHub Actions est déclenchée pour vérifier l'analyse Dart, les tests et les compilations Android / Windows.

## [0.6.1] - 2026-12-11

### Corrigé
- Correction du type nullable transmis à l'affiche de la bannière lorsque l'image est disponible.
- Réécriture structurée de la rangée horizontale d'affiches pour corriger les parenthèses et les arguments du constructeur.
- Remplacement des concaténations de chaînes signalées par l'analyseur Dart par l'interpolation.

### Vérification
- Le correctif est envoyé à GitHub Actions ; le résultat de l'analyse et des compilations doit encore être confirmé.

## [0.6.0] - 2026-12-11

### Refonte de l’accueil
- Remplacement de l’accueil statique par une expérience de découverte inspirée des plateformes de streaming : bannière à la une, rangées horizontales d’affiches et navigation Explorer.
- Chargement des films et séries depuis les routes de catalogue Plex déjà existantes.
- Ajout de fiches d’information avec affiche, titre, année, bibliothèque et résumé, accessibles depuis les affiches.
- Conservation du cache local des images et du relais Plex authentifié ; aucun jeton Plex ni secret TMDB n’est ajouté à l’application.

### Limites connues
- Cette livraison refond l’accueil et la découverte, mais ne prétend pas ajouter le lecteur vidéo, les saisons/épisodes détaillés, les profils persistants ou une liste synchronisée. Ces fonctions nécessitent des API et du stockage supplémentaires.
- L’interface reprend des conventions générales de streaming sans copier les marques ou éléments propriétaires de Netflix.

## [0.5.9] - 2026-12-11

### Optimisé
- Ajout d'un cache disque durable des affiches Plex dans `PLEX_DATA_DIR/artwork-cache`, sur le même stockage persistant Render que les données Plex.
- Les affiches Plex déjà mises en cache sont servies sans nouvel appel au serveur Plex, même après redémarrage ou redéploiement Render si le disque persistant est conservé.
- Ajout d'en-têtes HTTP de cache longue durée (un an) pour les chemins d'affiches versionnés Plex.
- Remplacement de `Image.network` par `CachedNetworkImage` dans Flutter : les affiches TMDB et Plex sont mises en cache localement sur Android et Windows et réutilisées lors des ouvertures suivantes.
- Les images Plex continuent d'être chargées via le relais authentifié ; aucun jeton Plex ni clé TMDB n'est ajouté au client.

### Configuration et limites
- Le cache serveur utilise `PLEX_DATA_DIR`. Pour survivre aux redéploiements Render, ce chemin doit être situé sur le disque persistant déjà configuré (par exemple `/var/data`).
- Le cache Flutter est géré par le cache disque du paquet et peut être évincé par le système lorsque l'espace manque.
- Les affiches TMDB sont conservées côté application ; le cache disque serveur concerne les images relayées depuis Plex.

## [0.5.8] - 2026-12-11

### Corrigé
- Remplacement de l'import déprécié `package:flutter/material.dart` par `package:material_ui/material_ui.dart`.
- Import ciblé de `Column` depuis `package:flutter/widgets.dart` afin de conserver le constructeur Flutter standard à paramètre nommé `children`, sans réintroduire l'API Material dépréciée.
- Conservation des autres composants Material fournis par `material_ui`.

### Vérification
- Le rapport précédent ne signalait plus d'erreur de syntaxe ; cette modification traite le dernier avertissement devenu bloquant dans le pipeline.

## [0.5.7] - 2026-12-11

### Corrigé
- Rétablissement de l'import officiel `package:flutter/material.dart` : l'API `Column` de `material_ui` n'est pas compatible avec la syntaxe des widgets utilisée dans l'application et provoquait de nombreuses erreurs de compilation.
- Suppression du second fragment de grille Films / Séries resté après la déclaration de `_CatalogConfigurationException`, qui rendait la fin de `lib/main.dart` invalide.
- Conservation de la grille de catalogue, de la priorité des affiches TMDB et du relais d'images Plex.

### Note
- L'analyse peut encore signaler des informations de dépréciation Flutter non bloquantes ; elles sont distinctes des erreurs de compilation corrigées ici.

## [0.5.6] - 2026-12-11

### Corrigé
- Reconstruction du widget de grille Films / Séries après une insertion incomplète du code de sélection des affiches TMDB.
- Correction de la construction de l'URL de secours Plex et du choix des en-têtes d'autorisation : TMDB est chargé directement, Plex passe par l'API protégée.
- Correction du rafraîchissement de la grille pour attendre le rechargement du catalogue.
- Suppression du fragment de widget dupliqué qui provoquait les erreurs en cascade de l'analyse Dart.

### Préservé
- Priorité aux affiches TMDB, avec repli sur Plex si aucune affiche TMDB n'est disponible.
- Aucune clé TMDB ou jeton Plex ajouté à l'application Flutter.

## [0.5.5] - 2026-12-11

### Ajouté
- Recherche des affiches TMDB côté serveur pour les films et séries du catalogue Plex, avec correspondance exacte du titre et contrôle de l'année lorsqu'elle est disponible.
- Utilisation prioritaire de l'affiche TMDB dans Flutter ; si TMDB ne trouve aucune affiche correspondante, l'application conserve automatiquement l'affiche Plex.
- Mise en cache en mémoire des résultats TMDB (y compris les absences d'affiche) pendant 6 heures et limitation à cinq recherches simultanées.
- La clé TMDB reste uniquement dans les variables d'environnement Render ; elle n'est jamais transmise à Flutter.

### Configuration
- Ajouter la variable Render `TMDB_API_KEY` avec la clé API TMDB (clé API v3). Si elle n'est pas configurée, le catalogue continue d'utiliser les affiches Plex.

### Limites
- Le cache est en mémoire et peut être réinitialisé lors d'un redémarrage ou déploiement Render.
- Les affiches TMDB sont chargées directement depuis le CDN public TMDB ; les affiches de secours restent servies par le relais Plex existant.

## [0.5.4] - 2026-12-11

### Optimisé
- Mise en cache en mémoire des adresses du serveur Plex pendant 5 minutes : les demandes d'affiches réutilisent la découverte du serveur au lieu d'interroger Plex.tv à chaque image.
- Mutualisation des découvertes Plex simultanées afin que plusieurs affiches chargées ensemble ne déclenchent qu'un seul appel de découverte.
- Invalidation du cache lors de l'enregistrement d'un nouveau jeton Plex et lors de la déconnexion.
- Le jeton Plex n'est pas conservé dans la clé du cache ; seule une empreinte HMAC est utilisée.

### Portée
- Cette optimisation concerne la découverte du serveur Plex côté Render. Elle ne remplace pas encore le cache durable des fichiers d'affiches.

## [0.5.3] - 2026-12-11

### Corrigé
- Transmission de `ULTIMATE_STREAM_API_URL` et `ULTIMATE_STREAM_API_KEY` depuis les secrets GitHub Actions aux compilations Android et Windows via `--dart-define`.
- L'application Flutter peut désormais appeler les routes de catalogue et d'affiches Plex avec les paramètres configurés dans GitHub Actions.
- Aucun secret n'est ajouté au dépôt ; les valeurs restent stockées dans les secrets GitHub. La clé d'application est intégrée au binaire compilé et doit donc rester considérée comme extractible par un utilisateur avancé.

## [0.5.2] - 2026-12-11

### Corrigé
- Suppression des caractères littéraux `\\n` placés avant `function requireAdmin` dans `admin-web/server.mjs` (ligne 172), responsables du `SyntaxError` au démarrage sur Render.
- Aucun changement au fonctionnement de l'authentification administrateur ou de l'API Plex.

## [0.5.1] - 2026-12-11

### Corrigé
- Suppression d'une séquence littérale `\n` isolée à la ligne 659 de `lib/main.dart`, qui empêchait l'analyse Dart de reconnaître la déclaration suivante.
- Aucun changement fonctionnel au catalogue Plex ; correction limitée à la syntaxe du fichier.

# Journal des modifications

## [0.5.0] - 2026-12-11

### Ajouté
- Ajout d'une API côté serveur pour lire les films et séries des bibliothèques Plex du serveur « TV », avec titre, année, résumé et informations de bibliothèque.
- Ajout d'un relais d'affiches Plex : les requêtes d'images passent par Render afin que le jeton Plex ne soit jamais envoyé à Flutter.
- Protection des routes de catalogue et d'images par `PLEX_APP_API_KEY`, distincte du jeton Plex.
- Remplacement des écrans provisoires Films et Séries dans Flutter par une grille d'affiches, titres et années, avec chargement, actualisation et messages d'erreur.
- Ajout des instructions de configuration Render et de compilation Flutter via `--dart-define`.

### Limites
- La clé d'application intégrée au binaire peut être extraite ; elle ne constitue pas une authentification individuelle.
- Les pages détaillées, saisons/épisodes, lecture vidéo et profils restent à développer.
- Le service Render doit pouvoir joindre le serveur Plex ; une adresse LAN privée du PC n'est généralement pas accessible depuis Render.
- Les tests et builds doivent être confirmés par GitHub Actions après ce commit.

## [0.4.1] - 2026-12-11

### Corrigé
- Correction du test widget d'accueil : le nom « ULTIMATE STREAM » est volontairement affiché dans le logo supérieur et dans le bandeau principal ; le test vérifie désormais ces deux occurrences au lieu d'en attendre une seule.

## [0.4.0] - 2026-12-11

### Modifié
- Refonte de l'interface Flutter avec une identité visuelle inspirée de Netflix : fond noir, accent rouge, typographie renforcée et grande zone de présentation.
- Remplacement de l'accueil initial par une page d'accueil éditoriale avec cartes horizontales pour accéder aux sections Films, Séries et Ma liste.
- Harmonisation de la navigation : barre inférieure sur les petits écrans et navigation supérieure sur les grands écrans et téléviseurs.
- Refonte des pages Films, Séries et Ma liste avec des états d'attente explicites au lieu du simple message « Bientôt disponible ».
- Ajout d'une fenêtre de recherche et d'un accès au profil avec indication claire des fonctions qui restent à développer.
- Conservation de la connexion Plex exclusivement dans le site d'administration ; aucun identifiant ni jeton Plex ajouté à Flutter.

### Tests et limites
- Mise à jour des tests widget pour vérifier l'accueil, l'absence de bouton de connexion Plex dans Flutter et l'ouverture des sections Films / Séries.
- Les tests Flutter et les compilations Android / Windows doivent encore être confirmés par GitHub Actions.
- Le catalogue réel, les profils fonctionnels, la liste persistante, le lecteur vidéo et les tests de télécommande sur Android TV / Google TV restent à développer.

## [0.3.0] - 2026-12-11

### Ajouté
- Ajout du flux officiel Plex par PIN depuis le tableau de bord web d'administration, sans bouton ni secret Plex dans l'application Flutter.
- Ajout des routes serveur protégées pour démarrer l'autorisation, vérifier le PIN, afficher les serveurs Plex accessibles et déconnecter le compte.
- Chiffrement du jeton Plex avec AES-256-GCM avant stockage côté serveur ; le jeton n'est jamais transmis à l'interface web après l'autorisation.
- Ajout des contrôles Connecter / Déconnecter Plex et de l'état de connexion dans le tableau de bord.
- Documentation du disque persistant Render requis pour conserver le jeton après les redéploiements.

### Notes
- La connexion OAuth doit encore être testée avec le compte Plex du propriétaire et le serveur nommé « TV ».
- Pour conserver le jeton après un redéploiement Render, configurer un disque persistant monté sur `/var/data` et `PLEX_DATA_DIR=/var/data`.
- La sélection du serveur Plex pour l'application Flutter et l'API de lecture ne sont pas encore implémentées.


## [0.2.2] - 2026-12-11

### Ajouté
- Ajout de l'identifiant administrateur configurable via `ADMIN_USERNAME`, avec `Avnish0125` comme identifiant prérempli dans la page de connexion.
- Vérification de l'identifiant et du mot de passe côté serveur ; les deux sont nécessaires pour ouvrir la session.
- Mise à jour de la documentation Render pour déclarer `ADMIN_USERNAME`.


Toutes les évolutions importantes du projet sont consignées ici, y compris les suppressions et retours arrière.

## [0.2.1] - 2026-12-11

### Corrigé
- Mise à jour du test widget de l'accueil : il vérifie désormais le message indiquant que le serveur sera configuré depuis le site d'administration.
- Ajout d'une vérification confirmant que le bouton de connexion Plex reste absent de l'application Flutter.

## [0.2.0] - 2026-12-11

### Ajouté
- Création du premier socle du site web d'administration indépendant dans `admin-web/`, destiné à être déployé séparément sur Render.
- Ajout d'une page de connexion administrateur, d'un tableau de bord initial et d'une route de santé Render.
- Ajout de la vérification du mot de passe avec scrypt, d'un cookie de session signé HttpOnly / SameSite=Strict et d'une limitation temporaire des tentatives de connexion.
- Ajout de la documentation de configuration Render et de génération du hash du mot de passe.

### Modifié
- Suppression de la carte et du bouton de connexion Plex de l'application Flutter : la gestion Plex sera effectuée depuis le site web d'administration.
- Mise à jour du texte d'accueil Flutter pour indiquer que la configuration du serveur se fera depuis le site d'administration.

### Notes
- Plex OAuth, le stockage chiffré et persistant du jeton côté serveur, et l'API authentifiée consommée par Flutter ne sont pas encore implémentés.
- Le site n'est pas encore déployé sur Render ; aucun compte Plex ni jeton Plex n'a été demandé ou enregistré.
- Les tests et la compilation de cette nouvelle version restent à effectuer.

## [0.1.4] - 2026-12-11

### Corrigé
- Remplacement de la compilation Windows Debug par une compilation Windows Release, afin de ne plus dépendre du runtime de débogage Visual C++ (`VCRUNTIME140D.dll`) absent des PC ordinaires.
- Publication de l'application Windows dans l'artefact `ultimate-stream-windows-release`, depuis le dossier `Release`.
- La compilation Android reste en mode debug pour les tests d'installation actuels.

## [0.1.3] - 2026-12-11

### Modifié
- Mise à jour de `actions/checkout` de v4 vers v7 dans les jobs Android et Windows pour utiliser un runtime Node.js 24.
- Mise à jour de `actions/upload-artifact` de v4 vers v7 dans les jobs Android et Windows pour utiliser un runtime Node.js 24.
- Aucun changement apporté au code de l'application Flutter.

## [0.1.2] - 2026-12-11

### Corrigé
- Correction du débordement de mise en page dans les tuiles Films / Séries : remplacement de l'espace flexible `Spacer` par un espacement fixe compatible avec le défilement vertical.
- Conservation du test widget d'accueil afin de vérifier le rendu réel de l'écran.

## [0.1.1] - 2026-12-11

### Corrigé
- Migration de l'interface vers le paquet officiel `material_ui` pour Flutter 3.47+ / 3.50+, avec dépendance déclarée.
- Remplacement du test widget générique généré par Flutter par un test adapté à `UltimateStreamApp` et à son écran d'accueil.
- Ajout de l'exécution de `flutter test` dans les pipelines Android et Windows.
- Correction des erreurs d'import manquant et de référence à une classe `MyApp` inexistante dans le test généré.

## [0.1.0] - 2026-12-11

### Ajouté
- Création de la documentation initiale du projet Ultimate Stream.
- Définition des plateformes cibles : Android, Windows, Android TV et Google TV.
- Définition de l'orientation technique : Flutter / Dart, avec interface TV adaptée à la télécommande.
- Création du premier socle Flutter : `pubspec.yaml`, `lib/main.dart`, `analysis_options.yaml` et `.gitignore`.
- Création d'un premier écran d'accueil sombre et adaptatif avec navigation, tuiles Films / Séries et emplacement de connexion Plex.
- Ajout d'un workflow GitHub Actions pour générer les fichiers de plateforme Android et Windows, analyser le code Dart et tenter les deux compilations.
- Ajout de l'envoi des résultats de compilation sous forme d'artefacts téléchargeables dans GitHub Actions.
- Documentation de l'état réel du code et des prochaines étapes.

### Notes
- Aucun code de MOVIES-PLUS n'a été copié.
- Aucun secret Plex ou identifiant n'a été ajouté au dépôt.
- La connexion Plex, la navigation complète et la lecture vidéo ne sont pas encore implémentées.
- Le workflow de compilation vient d'être ajouté ; aucune exécution réussie n'est encore confirmée.
- Les fichiers Android et Windows sont générés temporairement pendant le workflow et ne sont pas encore versionnés.
- Android TV / Google TV nécessite encore une configuration de lancement TV, la prise en charge du focus et des tests sur appareil réel.
- Le choix du lecteur vidéo reste à valider sur les plateformes cibles.
