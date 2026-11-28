# Procedure de compatibilite et test rapide

Cette procedure part de `mods.txt`, la liste cible complete, et teste l'etat actif courant du pack Packwiz.

## Test rapide

Depuis `D:\Development\Modpacks\CreateMeAHome` :

```powershell
powershell -ExecutionPolicy Bypass -File .\quick-test.ps1
```

Le script fait :

1. verification de compatibilite locale ;
2. `packwiz refresh` ;
3. export `.mrpack` dans `exports/` ;
4. lancement d'un serveur Packwiz local sur `http://localhost:8080/pack.toml`.

Pour seulement verifier sans exporter ni lancer le serveur :

```powershell
powershell -ExecutionPolicy Bypass -File .\compat-check.ps1
```

Pour exporter sans serveur :

```powershell
powershell -ExecutionPolicy Bypass -File .\quick-test.ps1 -NoServe
```

## Benchmark performance 20 chunks + shader

Pour lancer une session serveur/client gardee ouverte pour mesures FPS/MSPT :

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1
```

Par defaut, cette commande utilise le profil Modrinth dedie `cmh-performance-benchmark`.
Pour activer aussi la commande serveur assistee via RCON local:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1 -EnableBenchmarkRcon
```

Pour recreer un monde runtime de benchmark avec la seed fixe `6420260828`, lancer:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-performance-benchmark-session.ps1 -ResetBenchmarkWorld
```

Cette option sauvegarde d'abord l'ancien monde runtime dans `test-profiles/server-current/world-backups/`. Sans cette option, le monde courant reste en place.

Remplir ensuite `test-reports/performance-benchmark-results.csv`, puis valider :

Pour capturer la preuve des reglages baseline reels:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Snapshot
```

Pour generer la feuille de route de mesure :

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Runbook
```

Pour guider une scene precise avec commandes et timers:

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -SceneGuide -NextScene -RunTimers -CollectHardware
```

Pendant la fenetre de mesure de 60 secondes, collecter les metriques materielles:

```powershell
powershell -ExecutionPolicy Bypass -File .\collect-performance-hardware.ps1 -SceneId BENCH-01 -Seconds 60 -OutArgs .\test-reports\hardware-BENCH-01.args.txt -OutJson .\test-reports\hardware-BENCH-01.json
```

Si RCON a ete active au lancement de session, relever Spark depuis PowerShell apres la mesure:

```powershell
powershell -ExecutionPolicy Bypass -File .\invoke-minecraft-rcon.ps1 -Password cmh-local-benchmark -Command "spark tps"
```

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Record -SceneId BENCH-01 -AvgFps 58 -OnePercentLowFps 43 -MinFps 37 -AvgMspt 18 -P95Mspt 25 -GpuPercent 92 -VramGb 5.1 -RamGb 7.4 -CpuMainThreadPercent 65 -BaselineSnapshot .\test-reports\performance-baseline-snapshot-YYYYMMDD-HHMMSS.md -HardwareSampleJson .\test-reports\hardware-BENCH-01.json -HardwareArgsFile .\test-reports\hardware-BENCH-01.args.txt
```

```powershell
powershell -ExecutionPolicy Bypass -File .\performance-benchmark.ps1 -Validate -ResultsCsv .\test-reports\performance-benchmark-results.csv
```

Pour arreter la session :

```powershell
powershell -ExecutionPolicy Bypass -File .\stop-performance-benchmark-session.ps1
```

## Boucle conseillee

1. Reconstruire la base stable :

```powershell
powershell -ExecutionPolicy Bypass -File .\rebuild-from-target-list.ps1 -SkipInstall -NoExport
```

2. Tester la base :

```powershell
powershell -ExecutionPolicy Bypass -File .\quick-test.ps1
```

3. Importer le dernier `.mrpack` depuis `exports/` dans Modrinth App.
4. Lancer Minecraft.
5. Creer un monde neuf.
6. Tester dans cet ordre : menu principal, creation monde, Overworld, Nether, End, puis seulement ensuite les piliers Create/farming/deco.

## Regles de compatibilite

- `pack.toml` doit rester sur Minecraft `1.20.1`.
- Les fichiers actifs doivent etre uniquement dans `mods/`.
- Les mods en attente restent dans `mods-disabled/`.
- Les backups, exports, scripts et rapports ne doivent pas apparaitre dans `index.toml`.
- Les mods connus problematiques restent dans `mods-disabled/99-known-bad`.
- Les datapacks de `mods.txt` qui echouent dans Packwiz demandent un datapack loader ou une strategie separee avant activation.

## Diagnostic

Le rapport principal est `rebuild-report.txt`.

Les logs du serveur local sont dans `logs/`.

Si `compat-check.ps1` echoue, corriger l'erreur avant tout export. Si seulement des avertissements apparaissent, le pack actif peut etre teste, mais la liste cible complete n'est pas encore entierement materialisee en fichiers Packwiz.
