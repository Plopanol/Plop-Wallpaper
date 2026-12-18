# TASK-011 - Migrer vers une installation portable commune

- **Statut :** Terminée
- **Phase :** Hors séquence
- **Priorité :** Normale
- **Dépendances :** synchronisation du socle commun et vérification de son applicabilité.
- **Modèle :** Fort
- **XERJ :** oui
- **Dernière mise à jour :** 2026-12-18
- **Fichiers concernés :** stockage, livrable, installation, tests et documentation de distribution.
- **Objectif :** rendre installation et mises à jour Windows compatibles avec la convention commune et migrer l'installation existante sans perte d'état ni rupture des raccourcis.
- **Travail à réaliser :** inventorier les chemins et données, définir migration et retour arrière, adapter le code et l'emballage, tester sur une copie puis migrer l'installation existante. Préserver config.ini, erreurs.log, fonds générés et raccourci de démarrage.
- **Critères d'acceptation :**
  - [x] Inventaire des données, paramètres, caches, raccourcis et chemins configurés documenté ; les emplacements explicitement choisis restent utilisables.
  - [x] Livrable et empreinte SHA-256 compatibles avec la convention et l'outil commun ; simulation sans modification de l'installation.
  - [x] Installation neuve et mise à jour sur copie représentative préservent données, réglages et raccourcis ; restauration vérifiée après échec provoqué.
  - [x] Installation existante migrée après sauvegarde vérifiée ; lancement et parcours essentiels vérifiés, résultats consignés.
  - [x] Documentation, index et roadmap à jour ; contrôles prescrits par AGENTS.md exécutés et résultats consignés.
- **Risques :** écrasement de données, chemins codés en dur, application ouverte, paquet incompatible ou raccourci cassé ; sauvegarde, simulation et vérification sur copie avant migration réelle.
- **Tests prévus :** tests de stockage et migration, SHA-256, simulation, installation neuve et mise à jour sur copie, restauration et lancement Windows ; préciser les commandes pendant le cadrage.

## Référence au socle commun

La [TASK-007 du socle](../../../_modele-projet/docs/tasks/TASK-007-stabiliser-l-installation-portable-commune.md) est terminée. Le contrat de référence est le [skill installer-application](../../../_modele-projet/skills/installer-application/SKILL.md), avec [Install-Application.ps1](../../../_modele-projet/outils/Install-Application.ps1). Depuis ../_modele-projet, contrôler la synchronisation avec `pwsh -File outils/Sync-Commun.ps1 -Name Plop-Wallpaper` ; appliquer avec -Apply après examen des écarts. Vérifier ensuite tools/commun/Install-Application.ps1 et .agents/skills/installer-application/SKILL.md dans ce projet. Une synchronisation peut concerner d’autres éléments communs : examiner ses effets et préserver les modifications existantes.

Pour une cible Windows compatible, utiliser le skill et l’outil synchronisés avec PowerShell 7, un ZIP portable ou EXE autonome et son empreinte SHA-256 ; examiner -WhatIf avant toute installation. Le script ne migre pas automatiquement les données ni les structures incompatibles : inventorier les chemins, prévoir sauvegarde et retour arrière, et tester sur copie. Conserver les procédures propres aux autres plateformes ou formats. La génération d’un livrable et une installation réelle nécessitent chacune une demande explicite ; ne pas les déduire de la présente fiche.

## Exécution

| Lot | Contenu | Fichiers | Préconditions | Contrôles | Modèle/effort | État |
|---|---|---|---|---|---|---|
| 1 | Inventorier installation et distribution ; définir applicabilité, migration et retour arrière | docs/tasks/TASK-011-migrer-vers-une-installation-portable-commune.md, AGENTS.md, src/, tests/, tools/livrable.ps1 | Socle synchronisé ; dépendances propres au projet | Présence du skill et de l’outil, inventaire et plan vérifiés | Fort / élevé | Fait |
| 2 | Adapter les éléments applicables et tester sur environnement isolé | src/, tests/, tools/livrable.ps1, documentation de distribution | Lot 1 et plan validé | Contrôles du projet, empreinte et simulation, essais isolés adaptés | Fort / élevé | Fait |
| 3 | Vérifier la migration applicable et consigner les preuves | docs/tasks/TASK-011-migrer-vers-une-installation-portable-commune.md, documentation de distribution ; installation si applicable et autorisée | Lot 2 ; sauvegarde vérifiée et demande explicite si nécessaire | Préservation, restauration, lancement et parcours adaptés | Fort / élevé | Fait |

Ces chemins délimitent le périmètre initial : préciser les fichiers et commandes exacts lors du cadrage et faire valider le plan avant le lancement des lots.

## Inventaire et plan

Inventaire établi au lot 1 par lecture du code, sans exécution. `<exe>` désigne le dossier de `PlopWallpaper.exe`, obtenu par `GetModuleFileNameW` (src/main.cpp:817-824, src/error_log.cpp:37-42).

### 1. Chemins lus ou écrits

| Élément | Chemin réel | Dérivé de | Source |
|---|---|---|---|
| Réglages | `<exe>/config.ini`, lu et écrit ; créé en UTF-16 avec BOM au premier enregistrement | dossier de l'exe | src/main.cpp:78 ; src/settings.cpp:18-29, 117-141 (BOM 119-131) |
| Dossiers et images par écran | valeurs `Folder`, `LastImage`, `PreviousFolderImage`, `UniqueImage` de `config.ini` : chemins absolus, lus seulement | choisis par l'utilisateur dans le sélecteur Windows | src/settings.cpp:49-54, 94-100 ; src/wallpapers.cpp:176-223 (214-217) |
| Journal | `<exe>/erreurs.log` (UTF-8, ajout) ; roulement vers `<exe>/erreurs.1.log` au-delà de 1 Mo | dossier de l'exe | src/error_log.cpp:12, 35-55 (54), 72-87 |
| Fonds générés (cache) | `<exe>/fonds-générés/{GUID}.bmp`, dossier créé au besoin ; le bitmap précédent n'est supprimé que s'il est dans ce dossier et nommé par un GUID ; le dernier reste utilisé par Windows | dossier de l'exe | src/main.cpp:77 ; src/wallpapers.cpp:250-261, 264, 275, 278-285 |
| Raccourci de démarrage | `FOLDERID_Startup/Plop-Wallpaper.lnk` du compte ; présence lue au lancement, créé ou supprimé par la case « Lancer avec Windows » ; cible et dossier de travail = chemin absolu de l'exe au moment du clic | dossier Démarrage (admis) | src/startup.cpp:12-21, 25-38, 40-68 (59, 62) ; src/main.cpp:460-469, 871-878 |
| Objets nommés | mutex `Local\Plop-Wallpaper.SingleInstance` et `Local\Plop-Wallpaper.ErrorLog` ; aucun fichier | noyau, session | src/main.cpp:899-910 ; src/error_log.cpp:44-53 |
| Fichiers temporaires, registre | aucun dans `src/` : pas de `GetTempPath`, `SHGetKnownFolderPath` autre que Démarrage, `Reg*`, `HKEY` ni variable d'environnement | — | recherche dans src/ ; seule API système de réglages : `SystemParametersInfoW(SPI_GETHIGHCONTRAST)` en lecture (src/theme.cpp:21) |
| Tests | `%TEMP%/plp*.tmp` (INI de test) et `%TEMP%/plp*.tmp.logs/erreurs*.log` | `GetTempPathW` | tests/regressions.cpp:157-161, 185-191 |

Incertitude : `IDesktopWallpaper::SetWallpaper` (src/wallpapers.cpp:273) fait mémoriser par Windows le chemin du bitmap et une copie transcodée dans le profil ; c'est un comportement du système, non vérifié ici, et non un chemin fixé par l'application.

### 2. Écarts avec la convention commune

- Application : aucun écart. Tout l'état (config.ini, journaux, cache) est ancré dans le dossier de l'exe ; aucun défaut vers AppData, TEMP ou USERPROFILE ; le `.lnk` Démarrage est créé seulement à la demande. Les chemins d'images restent des emplacements choisis explicitement et ne sont pas déplacés.
- Tests : tests/regressions.cpp:159 et 187 écrivent dans `%TEMP%`, contraire à la règle du socle (`.tmp/` du dépôt).
- Emplacement : la convention impose `D:/Logiciels/Plop-Wallpaper/` ; l'emplacement de l'installation existante n'est pas connu (non exploré, voir questions). S'il diffère, le `.lnk` pointe vers l'ancien exe (src/startup.cpp:59, 62) et casse au déplacement.
- Documentation : docs/RELEASE.md ne décrit que la production du paquet, pas l'installation ni la mise à jour.

### 3. Compatibilité du paquet actuel

| Point | Constat | Bloquant |
|---|---|---|
| Format et nom | ZIP `Plop-Wallpaper-<version>-windows-x64.zip` (tools/livrable.ps1:10), fichiers à la racine (tools/livrable.ps1:26-27) ; accepté (tools/commun/Install-Application.ps1:102-103, 144-146) | Non |
| Empreinte | `<hash minuscule>  <nom>` en ASCII avec fin de ligne (tools/livrable.ps1:28-29) ; conforme à la regex et au contrôle du nom (Install-Application.ps1:89-94) | Non |
| Exécutable | `PlopWallpaper.exe` fixe à la racine (tools/livrable.ps1:26) ; remplaçable (Install-Application.ps1:176) ; chemin stable, le `.lnk` reste valide si le dossier ne change pas | Non |
| CHANGELOG.md, LICENSE | remplaçables (Install-Application.ps1:176) | Non |
| config.example.ini | absent de la liste des fichiers remplaçables (Install-Application.ps1:176-177) : ignoré s'il est identique (175), mais une mise à jour qui le modifie, ou une copie installée retouchée, interrompt l'installation | Conditionnel : arbitrage Q1 |
| Données utilisateur | config.ini, erreurs*.log, fonds-générés/ absents du paquet (tools/livrable.ps1:26) donc conservés (fichiers absents du livrable laissés en place) | Non |
| Application ouverte | l'exe est ouvert en `FileShare.None` (Install-Application.ps1:218) : échec puis restauration si l'application tourne ; la fermer avant | Non, procédure |
| Génération | `livrable.ps1` refuse un paquet existant pour la même version (tools/livrable.ps1:12-14) | Non |

### 4. Applicabilité

- Code applicatif : rien à changer pour le stockage.
- Code de test : optionnel, déplacer les fichiers des tests de `%TEMP%` vers `.tmp/` (arbitrage Q2).
- Emballage : rien si Q1 retient le maintien de config.example.ini tel quel ; sinon tools/livrable.ps1:26, 32 et docs/RELEASE.md.
- Migration de données : aucune si l'installation existante est déjà `D:/Logiciels/Plop-Wallpaper/` (mise à jour en place par l'outil commun). Sinon : copie de config.ini, erreurs.log, erreurs.1.log et fonds-générés/ vers le nouveau dossier, puis recréation du `.lnk` (décocher et recocher « Lancer avec Windows » dans le nouvel exe, src/startup.cpp:40-68), l'ancien dossier conservé jusqu'à validation. Vérifier qu'aucun chemin de config.ini ne pointe dans l'ancien dossier.
- Documentation : section d'installation dans docs/RELEASE.md.

### 5. Plan de migration

Précautions communes : la génération du livrable et l'installation réelle exigent chacune une demande explicite ; l'utilisateur ferme lui-même l'application (menu de la zone de notification), l'agent ne l'arrête pas. Une copie lancée pendant que l'application installée tourne se ferme aussitôt (instance unique, src/main.cpp:908-910) ; lancée seule, elle agit sur les vrais fonds d'écran et partage le `.lnk` Démarrage : ne pas toucher sa case de démarrage. Tout sous `.tmp/task-011/`, à ne pas nettoyer avant la fin de la tâche (l'outil de nettoyage du dépôt inclut `.tmp/`).

**Lot 2 — adapter et tester sur copie**

1. Fichiers selon arbitrages : tests/regressions.cpp (Q2 ; probablement CMakeLists.txt pour fixer le dossier de travail des tests, non lu) ; tools/livrable.ps1 (Q1) ; docs/RELEASE.md (section « Installation et mise à jour » : destination `D:/Logiciels/Plop-Wallpaper/`, `-WhatIf` d'abord, application fermée, fichiers conservés, raccourci).
2. Contrôles : `node tools/commun/tache.mjs verif` ; build et tests du projet selon docs/06-CONVENTIONS.md (non lu dans ce lot).
3. Livrable (sur demande) : `pwsh -NoProfile -File tools/livrable.ps1`, puis `$zip = 'livrable/Plop-Wallpaper-<version>-windows-x64.zip'`.
4. Installation neuve simulée puis réelle sur copie :
   `pwsh -NoProfile -File tools/commun/Install-Application.ps1 -Livrable $zip -Destination .tmp/task-011/neuve -WhatIf` (attendu : 4 fichiers listés, dossier non créé), puis sans `-WhatIf` ; vérifier les 4 fichiers et leurs SHA-256 contre l'archive.
5. Mise à jour sur copie représentative : `Copy-Item -Recurse <installation existante> .tmp/task-011/maj` (lecture seule de l'original) ; manifeste avant `Get-ChildItem .tmp/task-011/maj -Recurse -File | Get-FileHash | Select-Object Path,Hash | Export-Csv .tmp/task-011/maj-avant.csv` ; `-WhatIf` puis installation ; manifeste après et comparaison (`Compare-Object`) : config.ini, erreurs*.log et fonds-générés/ inchangés, exe et CHANGELOG remplacés.
6. Échec provoqué et restauration : nouvelle copie `.tmp/task-011/echec`, manifeste avant, puis
   `$h = [IO.File]::Open((Convert-Path .tmp/task-011/echec/PlopWallpaper.exe), 'Open', 'Read', 'Read'); try { pwsh -NoProfile -File tools/commun/Install-Application.ps1 -Livrable $zip -Destination .tmp/task-011/echec } finally { $h.Dispose() }`
   Attendu : code 1, CHANGELOG.md restauré (copié avant l'exe dans l'ordre trié), manifeste identique.
7. Collision : retoucher `.tmp/task-011/maj2/config.example.ini` sur une copie ; attendu : refus « Fichier existant à préserver » sans modification.
8. Lancement de la copie (validation manuelle par l'utilisateur, application installée fermée) : sauvegarder d'abord `Copy-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Plop-Wallpaper.lnk') .tmp/task-011/lnk-avant/` si présent ; lancer `.tmp/task-011/maj/PlopWallpaper.exe` ; vérifier fenêtre, écrans, réglages repris de config.ini, rotation et zone de notification ; quitter.

**Lot 3 — installation existante (sur demande explicite)**

1. Application fermée par l'utilisateur. Sauvegarde : `Copy-Item -Recurse D:/Logiciels/Plop-Wallpaper .tmp/task-011/sauvegarde/install` et copie du `.lnk` dans `.tmp/task-011/sauvegarde/` ; manifestes source et copie identiques (`Compare-Object` sur les SHA-256).
2. `pwsh -NoProfile -File tools/commun/Install-Application.ps1 -Livrable $zip -Destination D:/Logiciels/Plop-Wallpaper -WhatIf`, examen, puis installation sans `-WhatIf`.
3. Vérifications : fichiers d'état inchangés (manifeste) ; SHA-256 de l'exe installé égal à celui de l'archive ; cible du raccourci `(New-Object -ComObject WScript.Shell).CreateShortcut(<lnk>).TargetPath` égale à `D:\Logiciels\Plop-Wallpaper\PlopWallpaper.exe` ; lancement et parcours essentiels par l'utilisateur ; résultats consignés dans « Validation et preuves ».
4. Retour arrière : en cas d'échec, l'outil restaure lui-même (Install-Application.ps1:234-279) ; après une installation réussie mais rejetée, application fermée, recopier depuis `.tmp/task-011/sauvegarde/install` les seuls fichiers remplacés (exe, CHANGELOG.md, LICENSE) et le `.lnk`, puis vérifier le manifeste.
5. Si l'installation existante n'est pas dans `D:/Logiciels/Plop-Wallpaper/` : installation neuve à cet emplacement, copie des fichiers d'état listés au §4, recréation du `.lnk` depuis le nouvel exe, ancien dossier conservé jusqu'à validation ; plan à confirmer après réponse à Q3.

### Questions à arbitrer

- Q1 : config.example.ini dans le paquet — le garder (une mise à jour qui le modifie sera refusée par l'outil commun), le retirer du paquet, ou demander au socle de l'ajouter aux fichiers remplaçables ?
- Q2 : corriger dans cette tâche l'écriture des tests dans `%TEMP%` (tests/regressions.cpp:159, 187), ou l'inscrire dans docs/DETTE.md ?
- Q3 : emplacement exact de l'installation existante et présence du raccourci Démarrage ?
- Q4 : la sauvegarde réelle sous `.tmp/task-011/` (dans le dépôt, exposée au nettoyage) convient-elle, ou faut-il un autre emplacement choisi par l'utilisateur ?

## Journal des lots

- 2026-12-18 — Lot 1 fait : inventaire et plan ajoutés (section « Inventaire et plan »). Stockage déjà conforme ; écarts : tests écrivant dans %TEMP% et config.example.ini non remplaçable par l'outil. Questions Q1 à Q4 en attente de l'utilisateur.

- 2026-12-18 — Lot 2 fait (partie code et doc) : tests déplacés de %TEMP% vers .tmp/tests (tests/regressions.cpp, CMakeLists.txt), config.example.ini retiré du paquet (tools/livrable.ps1), section « Installation et mise à jour » dans docs/RELEASE.md. Build Release et Debug sans avertissement, 7 tests sur 7. Essais d'installation sur copie reportés au lot 3 : ils exigent un nouveau livrable, à générer sur demande explicite.

## Validation et preuves

Preuves du 2026-12-18.

- Version provisoire 0.1.15 posée à la main (commit d6b1c81) pour pouvoir générer le livrable avant la clôture ; la clôture ne l'incrémente pas de nouveau. Écart consenti par l'utilisateur.
- Livrable généré sur demande : `livrable/Plop-Wallpaper-0.1.15-windows-x64.zip`, SHA-256 `4869722d64bd7205c4fc3078f5d4dc1e8138c0f088ba34d51af60418ae3b1175` ; contenu : PlopWallpaper.exe, CHANGELOG.md, LICENSE (sans config.example.ini) ; vérification `Verify-Livrable.ps1` conforme.
- Essais sur copies sous `.tmp/task-011/` (scripts essais.ps1 et essais3.ps1), D:/Logiciels non touchée par ces essais :
  - installation neuve : `-WhatIf` liste 3 fichiers sans créer le dossier ; installation réelle OK, 3 fichiers ;
  - mise à jour d'une copie de D:/Logiciels/Plop-Wallpaper : `-WhatIf` sans modification ; seul CHANGELOG.md change ; config.ini, erreurs.log, fonds-générés/ et config.example.ini (resté en place) identiques ; l'exe installé est identique à celui du build ;
  - mise à jour avec exe différent : exe et CHANGELOG remplacés, exe final = build, reste inchangé ;
  - échec provoqué (CHANGELOG verrouillé, exe différent) : code 1, copie restaurée identique (manifeste SHA-256) ;
  - collision (dossier à la place de LICENSE) : refus, aucune modification, code 1.
- Réussis : tests du projet 7 sur 7 (Release et Debug, lot 2), vérification rapide, contrôle complet sur l'état final (2026-12-18).
- Installation réelle sur D:/Logiciels/Plop-Wallpaper (demande explicite, application fermée par l'utilisateur) : sauvegarde `.tmp/task-011/sauvegarde/` identique (SHA-256), `-WhatIf` sans modification (1 fichier prévu), installation code 0 ; seul CHANGELOG.md change ; config.ini, erreurs.log, fonds-générés/, config.example.ini, LICENSE et exe inchangés, exe == build ; cible du raccourci Démarrage inchangée (D:\Logiciels\Plop-Wallpaper\PlopWallpaper.exe).
- Lancement et parcours essentiels (zone de notification, réglages repris, rotation, instance unique, lancement avec Windows) : validés par l'utilisateur le 2026-12-18.

## Consommation de tokens

Mesure du 2026-12-18, lue dans les transcripts disponibles pour la branche `task/011-…` (`node tools/commun/tache.mjs tokens 011 --ecrire`). Pour Claude, hors appels faits en dehors de la branche de la tâche. Les tokens relus du cache dominent et coûtent environ dix fois moins que les autres : comparer deux tâches par ce total n'a de sens qu'à taille et modèle comparables.

**Total : 4,3 M tokens**, 58 relevés de consommation, 1 session(s) ; sortie du modèle 0,0 M, cache écrit 0,2 M, cache relu 4,1 M.

| Poste | Relevés | Tokens | Part |
|---|---|---|---|
| Session principale (orchestration, clôture) | 34 | 3,2 M | 74 % |
| Lot 1 (sous-agents) | 11 | 0,6 M | 13 % |
| Lot 2 (sous-agents) | 13 | 0,6 M | 13 % |

Par modèle : Sonnet 3,2 M (74 %), Opus 1,1 M (26 %).

## Obstacles et reprise

Synchroniser le socle, préciser les chemins et commandes de test propres au projet, puis valider le plan avant migration.