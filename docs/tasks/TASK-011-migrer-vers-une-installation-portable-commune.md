# TASK-011 - Migrer vers une installation portable commune

- **Statut :** À faire
- **Phase :** Hors séquence
- **Priorité :** Normale
- **Dépendances :** synchronisation du socle commun et vérification de son applicabilité.
- **Modèle :** Fort
- **XERJ :** oui
- **Dernière mise à jour :** 2026-12-16
- **Fichiers concernés :** stockage, livrable, installation, tests et documentation de distribution.
- **Objectif :** rendre installation et mises à jour Windows compatibles avec la convention commune et migrer l'installation existante sans perte d'état ni rupture des raccourcis.
- **Travail à réaliser :** inventorier les chemins et données, définir migration et retour arrière, adapter le code et l'emballage, tester sur une copie puis migrer l'installation existante. Préserver config.ini, erreurs.log, fonds générés et raccourci de démarrage.
- **Critères d'acceptation :**
  - [ ] Inventaire des données, paramètres, caches, raccourcis et chemins configurés documenté ; les emplacements explicitement choisis restent utilisables.
  - [ ] Livrable et empreinte SHA-256 compatibles avec la convention et l'outil commun ; simulation sans modification de l'installation.
  - [ ] Installation neuve et mise à jour sur copie représentative préservent données, réglages et raccourcis ; restauration vérifiée après échec provoqué.
  - [ ] Installation existante migrée après sauvegarde vérifiée ; lancement et parcours essentiels vérifiés, résultats consignés.
  - [ ] Documentation, index et roadmap à jour ; contrôles prescrits par AGENTS.md exécutés et résultats consignés.
- **Risques :** écrasement de données, chemins codés en dur, application ouverte, paquet incompatible ou raccourci cassé ; sauvegarde, simulation et vérification sur copie avant migration réelle.
- **Tests prévus :** tests de stockage et migration, SHA-256, simulation, installation neuve et mise à jour sur copie, restauration et lancement Windows ; préciser les commandes pendant le cadrage.

## Référence au socle commun

La [TASK-007 du socle](../../../_modele-projet/docs/tasks/TASK-007-stabiliser-l-installation-portable-commune.md) est terminée. Le contrat de référence est le [skill installer-application](../../../_modele-projet/skills/installer-application/SKILL.md), avec [Install-Application.ps1](../../../_modele-projet/outils/Install-Application.ps1). Depuis ../_modele-projet, contrôler la synchronisation avec `pwsh -File outils/Sync-Commun.ps1 -Name Plop-Wallpaper` ; appliquer avec -Apply après examen des écarts. Vérifier ensuite tools/commun/Install-Application.ps1 et .agents/skills/installer-application/SKILL.md dans ce projet. Une synchronisation peut concerner d’autres éléments communs : examiner ses effets et préserver les modifications existantes.

Pour une cible Windows compatible, utiliser le skill et l’outil synchronisés avec PowerShell 7, un ZIP portable ou EXE autonome et son empreinte SHA-256 ; examiner -WhatIf avant toute installation. Le script ne migre pas automatiquement les données ni les structures incompatibles : inventorier les chemins, prévoir sauvegarde et retour arrière, et tester sur copie. Conserver les procédures propres aux autres plateformes ou formats. La génération d’un livrable et une installation réelle nécessitent chacune une demande explicite ; ne pas les déduire de la présente fiche.

## Exécution

| Lot | Contenu | Fichiers | Préconditions | Contrôles | Modèle/effort | État |
|---|---|---|---|---|---|---|
| 1 | Inventorier installation et distribution ; définir applicabilité, migration et retour arrière | docs/tasks/TASK-011-migrer-vers-une-installation-portable-commune.md, AGENTS.md, src/, tests/, tools/livrable.ps1 | Socle synchronisé ; dépendances propres au projet | Présence du skill et de l’outil, inventaire et plan vérifiés | Fort / élevé | À faire |
| 2 | Adapter les éléments applicables et tester sur environnement isolé | src/, tests/, tools/livrable.ps1, documentation de distribution | Lot 1 et plan validé | Contrôles du projet, empreinte et simulation, essais isolés adaptés | Fort / élevé | À faire |
| 3 | Vérifier la migration applicable et consigner les preuves | docs/tasks/TASK-011-migrer-vers-une-installation-portable-commune.md, documentation de distribution ; installation si applicable et autorisée | Lot 2 ; sauvegarde vérifiée et demande explicite si nécessaire | Préservation, restauration, lancement et parcours adaptés | Fort / élevé | À faire |

Ces chemins délimitent le périmètre initial : préciser les fichiers et commandes exacts lors du cadrage et faire valider le plan avant le lancement des lots.

## Journal des lots

Aucun lot exécuté.

## Validation et preuves

Non exécutée.

## Obstacles et reprise

Synchroniser le socle, préciser les chemins et commandes de test propres au projet, puis valider le plan avant migration.