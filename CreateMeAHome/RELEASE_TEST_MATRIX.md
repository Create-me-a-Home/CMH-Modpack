# Create Me a Home - matrice de tests release candidate

Objectif: livrer un modpack Packwiz/Modrinth pret a l'emploi, reproductible, testable cote serveur et cote client.

## Critere de sortie

Le pack peut etre considere release candidate quand:

- `compat-check.ps1` passe sans probleme bloquant.
- `packwiz refresh` passe et `index.toml` ne reference que le contenu publiable.
- `packwiz modrinth export` produit un `.mrpack` importable.
- Le serveur Fabric dedie demarre avec les mods serveur actifs et atteint `Done`.
- Le port serveur `25565` ecoute localement.
- Le log serveur ne contient aucun crash, echec de resolution Fabric, entrypoint casse ou erreur Java critique.
- Un client Minecraft lance le pack, atteint le menu principal, rejoint `localhost:25565`, puis reste connecte au moins 2 minutes.
- Le log client ne contient aucun crash, echec de resolution Fabric, entrypoint casse ou erreur Java critique.
- Les avertissements connus sont documentes et classes comme non bloquants ou a corriger.

## Batterie automatique

| ID | Test | Commande | Bloquant |
| --- | --- | --- | --- |
| A0 | Inventaire mods actif/desactive | `.\update-mod-inventory.ps1` | Oui |
| A1 | Coherence Packwiz et mods actifs | `.\compat-check.ps1` | Oui |
| A2 | Regeneration index | `packwiz --cache .\.packwiz-cache refresh` | Oui |
| A3 | Export Modrinth | `packwiz --cache .\.packwiz-cache modrinth export` | Oui |
| A4 | Inspection hygiene `.mrpack` | integre a `.\run-release-tests.ps1` | Oui |
| S1 | Runtime serveur isole | `.\setup-compat-runtime.ps1` | Oui |
| S2 | Boot serveur dedie | `.\start-compat-server.ps1` | Oui |
| S3 | Etat serveur et port | `.\check-runtime-status.ps1` | Oui |
| S4 | Analyse log serveur | `.\analyze-minecraft-log.ps1` | Oui si fatal |
| C1 | Import/lancement client | Modrinth App avec le `.mrpack` exporte | Oui |
| C2 | Connexion client serveur | `localhost:25565` | Oui |
| C3 | Analyse log client | `.\analyze-minecraft-log.ps1` sur `launcher_log.txt`/`latest.log` | Oui si fatal |
| R1 | Audit invariants release | `.\assert-release-state.ps1` | Oui |

## Batteries orchestrées

- Statique/export sans runtime Minecraft: `powershell -ExecutionPolicy Bypass -File .\run-release-tests.ps1 -StaticOnly`.
- Serveur/client direct avec duree stable et voice chat: `powershell -ExecutionPolicy Bypass -File .\run-client-server-smoke.ps1 -ProfileName release-candidate-direction-artistique -StableConnectionSeconds 120`.
- Release complete orchestrée: `powershell -ExecutionPolicy Bypass -File .\run-release-tests.ps1`, puis lancement/import client si l'orchestrateur demande une preuve manuelle.
- Audit final des invariants: `powershell -ExecutionPolicy Bypass -File .\assert-release-state.ps1`.

## Dernier audit release state

- Date: 2026-08-24 19:27.
- Rapport: `test-reports/release-state-audit-20260824-192731.md`.
- Verdict: `pass`.
- Couverture: inventaire, retraits utilisateur, mods objectifs, serveur creatif/op, absence de traces LevelZ/Distant Horizons dans le runtime serveur, export statique inspecte, smoke serveur/client direct, analyses serveur/client.

## Avertissements suivis

- `necronomicon-mixin`: actif et classe non bloquant; le mixin optionnel echoue, mais le serveur atteint `Done`, le client rejoint et le voice chat valide.
- `terraform-boat-empty`: resolu en isolant `[Let's Do] API`, qui etait actif sans mod de contenu dependant.
- `modernfix-lithium-overwrite`: resolu via `config/modernfix-mixins.properties`.
- Refmaps manquantes et cibles mixin client absentes cote serveur: generalement informatif, sauf si un crash suit.
- `etf-first-run-default-config`: ETF cree sa config par defaut au premier lancement client, non bloquant si le client rejoint.
- `vanilla-backport-empty-variant-registry`: registres de variantes vides observes avec Vanilla Backport, non bloquants sur le run serveur+client actuel.
- `supplementaries-emi-plugin-sack-coloring`: integration EMI optionnelle de Supplementaries bruyante; surveiller les recettes de sacks en test manuel.
- `watermedia-youtube-url-fix-failed`: resolu sur le run 19:05 en passant `watermedia-yt-plugin` de 2.1.0 a 2.1.2 et en reactivant les configs WaterFrames multimedia.
- `direction-artistique-packetfixer`: resolu sur le run 2026-08-24 18:22 en gardant `allSizesUnlimited=false`, avec `decoderSize=33554432` et `varInt21=4`.
- `direction-artistique-client-warnings`: reclasses et documentes dans `test-reports/warning-triage-2026-08-24.md`; les warnings restants sont non bloquants pour demarrage/join, mais restent a surveiller pour le silence release.

## Derniere validation longue

- Date: 2026-08-24 19:22.
- Rapport smoke direct: `test-reports/client-server-smoke-20260824-191527.md`.
- Serveur: `test-reports/server-log-20260824-191527-smoke.json`, pass, 0 fatal, 0 warning, join detecte.
- Client: `test-reports/client-log-20260824-191527-smoke.json`, pass, 0 fatal, 0 warning, join detecte.
- Connexion: `Peyrlac` login 19:19:16, join 19:19:17, voice chat valide 19:19:28, observation stable par timer 120s.
- Decision: smoke serveur/client direct automatise valide; orchestrateur corrige pour rendre la main sur `S2` et `C2`, puis nettoyer Crash Assistant.

## Validation longue precedente

- Date: 2026-08-24 18:40.
- Rapport: `test-reports/direction-artistique-baseline-2026-08-24.md`.
- Diff configs: `test-reports/direction-artistique-config-diff-2026-08-24.md`.
- Serveur: `test-reports/server-log-20260824-direction-artistique-long-session-final-reclassified.json`, pass, 0 fatal, 0 warning, join detecte.
- Client: `test-reports/client-log-20260824-direction-artistique-long-session-final-reclassified.json`, pass, 0 fatal, 0 warning, join detecte.
- Export: `exports/quick-test-20260824-direction-artistique-network-fixed.mrpack`.
- Decision: palier jouable, connexion reseau corrigee, session client longue validee; bruit residuel suivi dans `test-reports/warning-triage-2026-08-24.md`.

## Derniere validation statique/export

- Date: 2026-08-24 18:49.
- Rapport: `test-reports/release-candidate-20260824-184927.md`.
- Export inspecte: `exports/release-candidate-20260824-184927.mrpack`.
- Verdict: `pass`.
- Couverture: inventaire, compat-check, Packwiz refresh, export Modrinth, inspection archive.
- Hygiene archive: `modrinth.index.json`, `overrides/config/packetfixer.properties` et `overrides/kubejs/server_scripts/compat_sanitize.js` presents; fichiers internes `docs/`, `test-reports/`, `exports/`, scripts PowerShell et statuts Markdown exclus.

## Derniere validation complete

- Date: 2026-08-23 19:12.
- Rapport: `test-reports/watermedia-yt-212-config-tune-2026-08-23.md`.
- Serveur: `test-reports/server-log-20260823-watermedia-yt-212-post-client.json`, pass, 0 fatal, 0 warning, join detecte.
- Client: `test-reports/client-log-20260823-watermedia-yt-212.json`, pass, 0 fatal, 0 warning, join detecte.
- Export: `exports/quick-test-20260823-watermedia-yt-212-config-tune.mrpack`, contient le plugin WaterMEDIA YouTube 2.1.2 et les overrides config ajoutes.
- Connexion: `Peyrlac` connecte a 19:04:36, voice chat valide a 19:04:47, protection de chargement expiree a 19:05:36.
- Decision: pack jouable et plus propre cote WaterFrames/YouTube; restent surtout des tests manuels de gameplay/UX avant distribution publique.

## Validation precedente propre automatisable

- Date: 2026-08-23 16:47.
- Rapport: `test-reports/release-readiness-2026-08-23.md`.
- Serveur: `test-reports/server-log-20260823-end-watermedia-clean-final.json`, pass, 0 fatal, 0 warning, join detecte.
- Client: `test-reports/client-log-20260823-end-watermedia-clean-final.json`, pass, 0 fatal, 0 warning, join detecte.
- Connexion: `Peyrlac` connecte plus de 2 minutes, voice chat authentifie et valide.

## Procedure rapide

```powershell
powershell -ExecutionPolicy Bypass -File .\run-release-tests.ps1
```

Pour une verification rapide sans lancer Minecraft:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-release-tests.ps1 -StaticOnly
```

Pour un smoke serveur/client direct:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-client-server-smoke.ps1 -ProfileName release-candidate-direction-artistique
```

Pour valider les invariants release sans relancer Minecraft:

```powershell
powershell -ExecutionPolicy Bypass -File .\assert-release-state.ps1
```

Pour terminer proprement le serveur de test:

```powershell
powershell -ExecutionPolicy Bypass -File .\stop-compat-server.ps1
```

Le rapport final est ecrit dans `test-reports/`.
