# Ultimate Stream

Application de streaming personnelle et multiplateforme, organisée autour d'un moteur d'extensions, d'un catalogue unifié et d'un lecteur intégré.

## Plateformes ciblées
- Android (téléphones et tablettes)
- Windows (application de bureau)
- Android TV / Google TV (navigation à la télécommande)

## Architecture
- `/` : application native Flutter.
- `/admin-web` : site web privé d'administration, destiné à Render.
- `admin-web/source-engine` : manifeste d'extension, transport HTTPS sécurisé, catalogue unifié et intégrations de métadonnées.
- Supabase : registre des extensions installées et préférences d'activation par installation/profil.
- TMDB : métadonnées, affiches, distributions, saisons et épisodes. TMDB ne fournit pas les flux vidéo.

## Fonctionnement
1. L'administrateur installe une extension compatible depuis son manifeste HTTPS dans le tableau de bord.
2. L'utilisateur active les extensions disponibles dans Paramètres → Add-ons.
3. Les films et séries fournis par les extensions actives apparaissent dans les mêmes rangées et catalogues.
4. Une fiche présente les métadonnées disponibles ; le lecteur intégré ouvre un flux HTTPS autorisé retourné par le connecteur.

Les extensions utilisent le protocole JSON documenté dans [docs/SOURCE_ENGINE_ARCHITECTURE.md](docs/SOURCE_ENGINE_ARCHITECTURE.md). Aucun code exécutable tiers n'est chargé. Les fournisseurs doivent autoriser l'accès aux catalogues et aux flux.

## Site d'administration
Consulter [admin-web/README.md](admin-web/README.md) pour la configuration Render, les variables d'environnement et la création du hash administrateur.

## Sécurité
- Les manifestes et réponses de connecteurs sont validés.
- Le transport refuse les hôtes locaux/privés, revalide les redirections et limite taille/durée des réponses.
- Les clés et jetons de fournisseurs restent côté serveur.
- Les connecteurs doivent respecter les conditions d'utilisation et les droits des fournisseurs.

## État
Le registre des extensions, le protocole de connecteur, le catalogue unifié, l'interface d'administration et le lecteur source sont en cours d'intégration. Les profils complets et leur identité sécurisée restent à terminer. Aucun fournisseur tiers n'est préinstallé.

Voir [CHANGELOG.md](CHANGELOG.md) pour l'historique des ajouts, modifications et suppressions.
