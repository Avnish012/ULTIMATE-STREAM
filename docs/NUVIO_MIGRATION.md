# Migration d’Ultimate Stream vers une architecture inspirée de Nuvio

## Décision

Ultimate Stream adopte une architecture de lecteur multimédia extensible inspirée du fonctionnement public de Nuvio. L’application ne doit pas héberger ni distribuer de films ou de séries. Elle affiche les catalogues et lit uniquement les médias fournis par des sources que l’utilisateur est autorisé à utiliser.

Le protocole d’extensions visé est le protocole d’addons compatible Stremio décrit par Nuvio : manifeste `manifest.json`, catalogues, métadonnées, flux de lecture et sous-titres. Une extension est une source distante ; elle n’est pas un fichier vidéo ajouté manuellement dans l’administration.

Référence technique : https://nuvio.tv/docs/addon-protocol

## Principes à préserver

- Conserver Flutter, le lecteur `media_kit`, le cache d’images, Supabase, les favoris et les fonctions d’application qui ne dépendent pas de Plex.
- Utiliser des identifiants de contenu stables et qualifiés par source, par exemple `addonId:contentId`, plutôt que les `ratingKey` Plex.
- Enregistrer les addons installés par profil/utilisateur, avec leur URL de manifeste et leurs informations de manifeste.
- Permettre l’activation, la désactivation, l’actualisation et la suppression d’un addon.
- Fusionner les catalogues sans confondre deux contenus qui ont le même identifiant chez deux fournisseurs.
- Afficher clairement la source d’un flux et gérer les erreurs d’une source sans bloquer les autres.
- Ne jamais exposer les secrets Supabase côté Flutter.

## Étapes de migration

1. **Contrat de données et stockage** : définir le modèle générique média/épisode/flux et la persistance des addons par profil. Préparer la migration des favoris Plex vers des clés génériques sans perdre les favoris existants.
2. **Moteur d’addons** : lire et valider les manifestes, découvrir les catalogues, rechercher, charger les métadonnées, récupérer les flux et sous-titres selon le protocole. Ajouter des limites de taille, délais d’attente, validation HTTPS et protections contre les URL locales/privées et les redirections dangereuses.
3. **Interface Flutter** : ajouter la gestion des addons dans les paramètres, les catalogues multi-sources, les fiches génériques et le choix de source avant lecture. Réutiliser le lecteur intégré.
4. **Administration** : remplacer les écrans et paramètres Plex par la gestion des réglages généraux et des sources, sans transformer l’administration en formulaire d’ajout manuel de liens vidéo.
5. **Retrait de Plex** : supprimer les routes, identifiants, stockage de jeton, cache et textes Plex uniquement lorsque les parcours addons, favoris, lecture et tests sont validés.
6. **Validation** : tests du manifeste et des réponses catalog/meta/stream/subtitles, tests Flutter, `node --check`, builds Android et Windows, puis vérification du déploiement.

## État initial vérifié

- L’application Flutter appelle actuellement les routes `/api/app/catalog`, `details`, `season`, `stream` et `image` liées à Plex.
- Les favoris utilisent actuellement `rating_key` et `item_type`, donc leur modèle doit être migré avant de supprimer les identifiants Plex.
- Le serveur Node contient la connexion Plex, le proxy de lecture et le cache d’affiches.
- L’interface d’administration contient encore la configuration Plex.
- Les tests widget contiennent encore des attentes explicites sur Plex.

## Règle de retrait

Plex reste temporairement en place pendant la migration afin de ne pas casser le catalogue et la lecture existants. Il sera retiré dans une étape distincte, après validation du remplacement. Aucun catalogue, flux ou addon tiers non vérifié n’est préinstallé par défaut.
