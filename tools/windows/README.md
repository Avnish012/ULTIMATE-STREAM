# Ultimate Stream — Générateur de hash Windows

Petit outil graphique pour créer le hash attendu par `ADMIN_PASSWORD_HASH` sur Render.

## Utilisation (Windows 11)

1. Installer **Node.js LTS** si ce n'est pas déjà fait.
2. Télécharger `Ultimate-Stream-Hash-Generator.ps1` et `Lancer-Ultimate-Stream-Hash-Generator.bat` depuis ce dossier GitHub.
3. Placer les deux fichiers dans le même dossier.
4. Double-cliquer sur `Lancer-Ultimate-Stream-Hash-Generator.bat`.
5. Saisir un nouveau mot de passe d'au moins 12 caractères puis cliquer sur **GÉNÉRER LE HASH**.
6. Cliquer sur **COPIER LE HASH**.
7. Dans Render → Environment, définir `ADMIN_USERNAME=Avnish` et coller le résultat dans `ADMIN_PASSWORD_HASH`, puis sauvegarder et redéployer.

## Sécurité

- Le calcul s'effectue sur l'ordinateur avec `node:crypto` et `scryptSync`, comme le serveur.
- Le mot de passe n'est ni écrit dans le dépôt, ni envoyé à GitHub, Render ou un service tiers.
- Seul le code de l'outil est stocké dans GitHub. Ne jamais publier le mot de passe ou le hash généré.
- Le hash utilise un sel aléatoire de 16 octets et une sortie scrypt de 64 octets, au format exact `salt:hash`.
