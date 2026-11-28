# Create Me a Home - protocole benchmark performance

Objectif: mesurer une baseline exploitable avant toute nouvelle optimisation importante. Le but n'est pas de maximiser les FPS, mais de confirmer un minimum stable de 40 FPS, idealement 45-60 FPS, avec 20 chunks et shader actif, sans mutiler le contenu CMH.

## Baseline obligatoire

- Resolution: 1920x1080.
- Render distance client: 20 chunks.
- Simulation distance: 6 ou plus.
- Entity distance: 75 % pour le preset Balanced.
- Shader: actif.
- Shader de reference: Complementary Reimagined, preset Low CMH.
- Serveur baseline test A/B: `view-distance=14`, `simulation-distance=6`, `entity-broadcast-range-percentage=75`, `sync-chunk-writes=false`.
- Seed de benchmark pour les nouveaux mondes: `6420260828`.
- Warmup par scene: 120 secondes.
- Mesure par scene: 60 secondes minimum.

## Mesures a relever

- Average FPS.
- 1% low FPS.
- Minimum FPS.
- Average MSPT serveur.
- P95 MSPT serveur.
- GPU utilisation.
- VRAM.
- RAM.
- CPU main thread si l'outil utilise le permet.

Pour le MSPT serveur, utiliser `spark` pendant la session. Pour le FPS client, utiliser un outil qui donne average, 1% low et minimum sur la fenetre de mesure; ne pas se limiter a l'affichage instantane F3.

Pour automatiser la commande serveur sur une future session, lancer la session avec RCON local:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1 -EnableBenchmarkRcon
```

Puis apres une mesure:

```powershell
powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -Command "spark tps"
```

La session deja demarree sans RCON garde le chemin manuel `/spark tps`.

Pour les metriques materielles, utiliser le collecteur local pendant la meme fenetre de 60 secondes:

```powershell
powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId BENCH-01 -Seconds 60 -OutArgs .\test-reports\hardware-BENCH-01.args.txt
```

Le collecteur imprime ensuite les arguments `-GpuPercent`, `-VramGb`, `-RamGb` et `-CpuMainThreadPercent` a recopier dans la commande `-Record`, et `-OutArgs` les sauvegarde aussi dans un fichier texte.
Ajouter aussi `-OutJson .\test-reports\hardware-BENCH-01.json`: ce JSON est une preuve obligatoire pour valider la scene.

## Scenes

| ID | Scene | Seuil |
| --- | --- | --- |
| BENCH-01 | Nature riche | avg >= 55, 1% low >= 40 |
| BENCH-02 | Ocean | avg >= 50, 1% low >= 38 |
| BENCH-03 | Village | avg >= 45, pas de chute durable <40 |
| BENCH-04 | Create | avg >= 40 |
| BENCH-05 | Train | avg >= 40 |
| BENCH-06A | Exploration rapide pregenerated | avg >= 50 |
| BENCH-06B | Exploration rapide new chunks | avg >= 40, chutes temporaires tolerees |
| BENCH-07 | Nuit/pluie | avg >= 40 |

## Workflow

1. Generer le CSV de mesure:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Template
```

2. Lancer le serveur/client de baseline et garder la session ouverte:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1
```

Le script genere le CSV s'il manque, lance le smoke serveur/client avec `-KeepRunning`, puis affiche les chemins du rapport smoke, du CSV a remplir et de la commande d'arret.

Note Windows: la synchronisation du profil utilise `robocopy /MIR` pour `config`, `kubejs` et `shaderpacks`, afin de mieux gerer les dossiers volumineux et chemins longs du shaderpack.
Par defaut, le profil utilise est `cmh-performance-benchmark`, separe des profils release ou joueur existants.
Le lanceur marque ce profil avec `.cmh-benchmark-profile` et refuse de mirrorer un profil existant sans ce marqueur.
Ajouter `-EnableBenchmarkRcon` si la collecte MSPT doit passer par `invoke-minecraft-rcon.ps1`; cela redemarre le runtime avec `enable-rcon=true` et le mot de passe local `cmh-local-benchmark`.

Pour recreer explicitement le monde runtime avec la seed de benchmark `6420260828`, utiliser:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1 -ResetBenchmarkWorld
```

Cette option sauvegarde d'abord l'ancien `test-profiles/server-current/world` dans `test-profiles/server-current/world-backups/`, puis regenere le monde. Sans cette option, le monde courant est conserve.

Commande equivalente manuelle:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-client-server-smoke.ps1 -NoResetWorld -StableConnectionSeconds 30 -ClientWaitSeconds 420 -KeepRunning
```

La derniere validation automatique sans `-KeepRunning` sur cette baseline est `test-reports/client-server-smoke-20260827-205719.md`, verdict `pass`. Pour mesurer les FPS, relancer avec `-KeepRunning` afin de garder le serveur et le client disponibles pendant le parcours manuel.

3. Pour chaque scene, attendre 120 secondes, mesurer 60 secondes, puis remplir le CSV genere dans `test-reports/`.

Avant de relever les FPS, capturer la preuve des reglages baseline reels:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot
```

Commande conseillee apres chaque scene:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Record -SceneId BENCH-01 -AvgFps 58 -OnePercentLowFps 43 -MinFps 37 -AvgMspt 18 -P95Mspt 25 -GpuPercent 92 -VramGb 5.1 -RamGb 7.4 -CpuMainThreadPercent 65 -BaselineSnapshot .\test-reports\performance-baseline-snapshot-YYYYMMDD-HHMMSS.md -HardwareSampleJson .\test-reports\hardware-BENCH-01.json -HardwareArgsFile .\test-reports\hardware-BENCH-01.args.txt
```

Pour afficher les scenes et seuils:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -ListScenes
```

Pour generer une feuille de route de mesure par scene:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Runbook
```

Pour guider une scene precise avec les commandes en jeu et les timers warmup/mesure:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers -CollectHardware
```

Cette commande lance le warmup, cadence les 60 secondes de mesure et collecte GPU/VRAM/RAM/CPU pendant la fenetre. Les FPS average/1% low/min restent a relever dans l'outil client.

4. Valider le CSV:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv .\test-reports\performance-benchmark-results.csv
```

La validation refuse aussi les mesures qui ne respectent plus la baseline: `render_distance=20`, `simulation_distance>=6`, `entity_distance_percent=75`, `server_view_distance=14`, shader et preset renseignes, warmup >= 120s, mesure >= 60s, colonnes hardware renseignees, snapshot baseline et JSON hardware existants.

5. Pour une modification A/B, garder un CSV avant et un CSV apres, puis comparer:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Compare -BeforeCsv .\test-reports\before.csv -AfterCsv .\test-reports\after.csv
```

6. Arreter la session de benchmark:

```powershell
powershell -ExecutionPolicy Bypass -File .\stop-performance-benchmark-session.ps1
```

## Regles d'interpretation

- Une optimisation qui degrade fortement l'identite visuelle, la densite, la faune, Create ou les shaders pour produire des FPS inutiles est rejetee.
- Toute modification importante doit avoir un avant, un apres et un diff.
- Si le gain est inferieur a 2 % et ajoute une dependance, un risque ou une complexite, la modification n'est pas retenue sans autre raison.
- Ne jamais baisser `renderDistance` sous 20 pour valider ce protocole.
- Ne pas compter un passage temporaire sous 40 FPS pendant generation de chunks comme echec si la mesure BENCH-06B le documente clairement et que la scene revient au-dessus du seuil.
