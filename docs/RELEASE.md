# Production d’une version

Depuis la racine du dépôt, exécuter `pwsh -NoProfile -File tools/livrable.ps1`. Le script construit l’exécutable Release x64, prépare le paquet, calcule son empreinte et appelle l’outil commun de vérification.

| Cible | Format | Contenu |
|---|---|---|
| Windows 11 x64 | `Plop-Wallpaper-<version>-windows-x64.zip` et son fichier `.sha256` | Exécutable portable, `CHANGELOG.md`, [licence MIT](../LICENSE) et notices de licences si nécessaire. |

Le paquet est produit dans `livrable/` à partir de la version déclarée dans [VERSION](../VERSION). L’exécutable utilise le runtime C++ statique. Le paquet exclut les réglages personnels ainsi que les images de l’utilisateur ; l’[exemple INI](config.example.ini) reste dans `docs/` comme documentation et n’est pas livré.

## Installation et mise à jour

L’installation réelle ne se fait que sur demande explicite de l’utilisateur. Le contrat de l’outil est décrit par le skill [installer-application](../.agents/skills/installer-application/SKILL.md).

- Destination : `D:/Logiciels/Plop-Wallpaper/`.
- Outil : `pwsh -NoProfile -File tools/commun/Install-Application.ps1 -Livrable <zip> -Destination D:/Logiciels/Plop-Wallpaper`, lancé d’abord avec `-WhatIf` pour examiner les opérations prévues.
- L’utilisateur ferme lui-même l’application (menu de la zone de notification) avant l’installation, parce que l’exécutable ouvert ne peut pas être remplacé.
- Les fichiers d’état, absents du paquet, sont conservés : `config.ini`, `erreurs.log`, `erreurs.1.log` et `fonds-générés/`.
- Le raccourci du dossier Démarrage reste valide sans action, parce que le chemin de `PlopWallpaper.exe` ne change pas.
