# assert-release-state.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\assert-release-state.ps1
#
# Verifie les invariants release du pack courant et ecrit un rapport exploitable.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$ClientProfileName = "release-candidate-direction-artistique",
    [string]$PlayerName = "Peyrlac",
    [string]$OutMd,
    [string]$OutJson
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$ReportsDir = Join-Path $PackDir "test-reports"
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if (-not $OutMd) {
    $OutMd = Join-Path $ReportsDir "release-state-audit-$Stamp.md"
}
if (-not $OutJson) {
    $OutJson = Join-Path $ReportsDir "release-state-audit-$Stamp.json"
}
foreach ($dir in @($ReportsDir, (Split-Path -Parent $OutMd), (Split-Path -Parent $OutJson))) {
    if ($dir -and (-not (Test-Path $dir))) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

function Get-TomlValue($Path, $Key) {
    $match = Select-String -Path $Path -Pattern ("^\s*" + [regex]::Escape($Key) + "\s*=\s*`"([^`"]+)`"") | Select-Object -First 1
    if ($match) {
        return $match.Matches[0].Groups[1].Value
    }
    return ""
}

function Add-Check($Id, $Name, $Passed, $Evidence, $Recommendation = "") {
    $script:checks.Add([pscustomobject]@{
        id = $Id
        name = $Name
        status = if ($Passed) { "pass" } else { "fail" }
        evidence = @($Evidence)
        recommendation = $Recommendation
    }) | Out-Null
}

function Invoke-CheckCommand($Command, $Arguments) {
    $output = @(& $Command @Arguments 2>&1)
    [pscustomobject]@{
        exit_code = $LASTEXITCODE
        output = @($output)
    }
}

function Read-JsonFile($Path) {
    if (-not $Path) {
        return $null
    }
    if (-not (Test-Path -LiteralPath $Path)) {
        return $null
    }
    return Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
}

$checks = New-Object System.Collections.Generic.List[object]
$modsDir = Join-Path $PackDir "mods"
$disabledDir = Join-Path $PackDir "mods-disabled"
$activeMetas = @(Get-ChildItem $modsDir -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue | Sort-Object Name)
$activeJars = @(Get-ChildItem $modsDir -File -Filter "*.jar" -ErrorAction SilentlyContinue | Sort-Object Name)
$activeFiles = @($activeMetas + $activeJars)
$disabledMetas = @(Get-ChildItem $disabledDir -Recurse -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue | Sort-Object FullName)
$activeSlugs = @($activeMetas | ForEach-Object { $_.BaseName -replace '\.pw$', '' }) + @($activeJars | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) })
$disabledSlugs = @($disabledMetas | ForEach-Object { $_.BaseName -replace '\.pw$', '' })

Add-Check "PACK-COUNT" "Inventaire Packwiz actif lisible" ($activeFiles.Count -gt 0) "Actifs detectes: $($activeFiles.Count)" "Verifier le dossier mods/."

$inventoryPath = Join-Path $PackDir "MOD_INVENTORY.md"
$inventoryText = if (Test-Path $inventoryPath) { Get-Content -LiteralPath $inventoryPath -Raw } else { "" }
$inventoryActiveOk = $inventoryText -match ("- Actifs: " + [regex]::Escape([string]$activeFiles.Count))
$inventoryDisabledOk = $inventoryText -match ("- Desactives: " + [regex]::Escape([string]$disabledMetas.Count))
Add-Check "INVENTORY" "Inventaire actif/desactive a jour" ($inventoryActiveOk -and $inventoryDisabledOk) "MOD_INVENTORY.md attendu: actifs=$($activeFiles.Count), desactives=$($disabledMetas.Count)." "Relancer update-mod-inventory.ps1."

$compatResult = Invoke-CheckCommand "powershell" @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", (Join-Path $ScriptsDir "compat-check.ps1"), "-PackDir", $PackDir)
$compatEvidence = if ($compatResult.exit_code -eq 0) { "compat-check OK." } else { @($compatResult.output | Select-Object -Last 20) }
Add-Check "COMPAT-CHECK" "Compatibilite statique et invariants gameplay" ($compatResult.exit_code -eq 0) $compatEvidence "Relancer npm run cmh:compat et corriger les echecs."

$removedMustStayRemoved = @(
    "levelz",
    "levelz-additions",
    "lets-do-compat-levelz",
    "even-more-levelz-support",
    "partyaddon",
    "distant-horizons",
    "createz",
    "obsidian-equipment",
    "zombie-horse-spawn",
    "roadweaver",
    "roadarchitect",
    "duckling",
    "pyrotechnic-elytra",
    "universal-sawmill",
    "betterend",
    "betternether",
    "c2me-fabric",
    "item-obliterator",
    "yungs-better-end-island",
    "yungs-better-strongholds",
    "trinkets",
    "sooty-chimneys-fabric",
    "open-parties-and-claims",
    "inventory-mending",
    "vein-mining",
    "simple-nicknames",
    "trade-cycling",
    "create-peaceful",
    "exposure",
    "exposure-catalog",
    "exposure-polaroid"
)
$removedStillActive = @($removedMustStayRemoved | Where-Object { $_ -in $activeSlugs })
Add-Check "REMOVED-MODS" "Mods retires absents du pack actif" ($removedStillActive.Count -eq 0) $(if ($removedStillActive.Count) { $removedStillActive } else { "Aucun mod interdit actif." }) "Deplacer les slugs listes hors de mods/."

$requiredActive = @(
    "waterframes",
    "watermedia-yt-plugin",
    "endrem",
    "stellarity",
    "accessories-tc-layer",
    "vanillabackport",
    "vb-compat",
    "supplementaries",
    "supplementaries-squared",
    "aether",
    "hybrid-aquatic",
    "spuds-shops",
    "notenoughrecipebook",
    "simple-voice-chat",
    "enhanced-groups",
    "styled-chat"
)
$requiredMissing = @($requiredActive | Where-Object { $_ -notin $activeSlugs })
Add-Check "REQUIRED-MODS" "Mods objectifs presents dans le pack actif" ($requiredMissing.Count -eq 0) $(if ($requiredMissing.Count) { $requiredMissing } else { "Mods requis presents." }) "Ajouter ou corriger les slugs requis."

$serverPropertiesPath = Join-Path $ServerDir "server.properties"
$serverProperties = if (Test-Path $serverPropertiesPath) { Get-Content -LiteralPath $serverPropertiesPath } else { @() }
$serverPropsOk = (
    ($serverProperties -contains "gamemode=creative") -and
    ($serverProperties -contains "force-gamemode=true") -and
    ($serverProperties -contains "allow-flight=true") -and
    ($serverProperties -contains "enable-command-block=true")
)
Add-Check "SERVER-PROPS" "Serveur test en creatif par defaut" $serverPropsOk ($serverProperties | Where-Object { $_ -match '^(gamemode|force-gamemode|allow-flight|enable-command-block)=' }) "Relancer setup-compat-runtime.ps1."

$opsPath = Join-Path $ServerDir "ops.json"
$ops = Read-JsonFile $opsPath
$peyrlacOps = @($ops | Where-Object { $_.name -eq $PlayerName -and $_.level -eq 4 })
Add-Check "SERVER-OPS" "Peyrlac operateur niveau 4" ($peyrlacOps.Count -ge 1) "Entrees ops Peyrlac niveau 4: $($peyrlacOps.Count)" "Relancer setup-compat-runtime.ps1."

$staleRuntimePaths = @(
    (Join-Path $ServerDir "config\levelz.json5"),
    (Join-Path $ServerDir "config\letsdocompatlevelz.json5"),
    (Join-Path $ServerDir "config\DistantHorizons.toml"),
    (Join-Path $ServerDir "Distant_Horizons_server_data")
)
$staleRuntimeFound = @($staleRuntimePaths | Where-Object { Test-Path $_ })
Add-Check "RUNTIME-STALE" "Runtime serveur sans traces LevelZ/Distant Horizons" ($staleRuntimeFound.Count -eq 0) $(if ($staleRuntimeFound.Count) { $staleRuntimeFound } else { "Aucune trace runtime interdite." }) "Relancer setup-compat-runtime.ps1 apres nettoyage."

$latestStatic = Get-ChildItem $ReportsDir -File -Filter "release-candidate-*.json" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
$staticJson = if ($latestStatic) { Read-JsonFile $latestStatic.FullName } else { $null }
$staticOk = $staticJson -and $staticJson.overall -eq "pass" -and @($staticJson.steps | Where-Object { $_.id -eq "A4" -and $_.status -eq "pass" }).Count -gt 0
Add-Check "STATIC-EXPORT" "Dernier export statique inspecte" $staticOk $(if ($latestStatic) { "$($latestStatic.Name): $($staticJson.overall)" } else { "Aucun rapport statique." }) "Relancer run-release-tests.ps1 -StaticOnly."

$latestSmoke = Get-ChildItem $ReportsDir -File -Filter "client-server-smoke-*.json" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
$smokeJson = if ($latestSmoke) { Read-JsonFile $latestSmoke.FullName } else { $null }
$smokeOk = $smokeJson -and $smokeJson.overall -eq "pass" -and $smokeJson.stable_observation_passed -eq $true
Add-Check "SMOKE" "Dernier smoke serveur/client direct vert" $smokeOk $(if ($latestSmoke) { "$($latestSmoke.Name): $($smokeJson.overall), stable=$($smokeJson.stable_observation_passed)" } else { "Aucun rapport smoke." }) "Relancer run-client-server-smoke.ps1."

$serverAnalysisOk = $false
$clientAnalysisOk = $false
if ($smokeJson) {
    $serverAnalysis = Read-JsonFile $smokeJson.server_analysis
    $clientAnalysis = Read-JsonFile $smokeJson.client_analysis
    $serverAnalysisOk = $serverAnalysis -and $serverAnalysis.status -eq "pass" -and $serverAnalysis.fatal_count -eq 0 -and $serverAnalysis.warning_count -eq 0 -and $serverAnalysis.ready -eq $true -and $serverAnalysis.joined_local_server -eq $true
    $clientAnalysisOk = $clientAnalysis -and $clientAnalysis.status -eq "pass" -and $clientAnalysis.fatal_count -eq 0 -and $clientAnalysis.warning_count -eq 0 -and $clientAnalysis.joined_local_server -eq $true
}
Add-Check "SERVER-LOG" "Analyse serveur du smoke sans fatal/warning" $serverAnalysisOk $(if ($smokeJson) { $smokeJson.server_analysis } else { "Aucun smoke." }) "Relancer le smoke ou analyser le log serveur."
Add-Check "CLIENT-LOG" "Analyse client du smoke sans fatal/warning" $clientAnalysisOk $(if ($smokeJson) { $smokeJson.client_analysis } else { "Aucun smoke." }) "Relancer le smoke ou analyser le log client."

$overall = if (@($checks | Where-Object status -eq "fail").Count -eq 0) { "pass" } else { "fail" }
$latestStaticPath = $null
if ($latestStatic) {
    $latestStaticPath = [string]$latestStatic.FullName
}
$latestSmokePath = $null
if ($latestSmoke) {
    $latestSmokePath = [string]$latestSmoke.FullName
}
$safeChecks = @($checks | ForEach-Object {
    @{
        id = [string]$_.id
        name = [string]$_.name
        status = [string]$_.status
        evidence = @($_.evidence | ForEach-Object { [string]$_ })
        recommendation = [string]$_.recommendation
    }
})
$result = @{
    generated = (Get-Date).ToString("s")
    overall = $overall
    pack_dir = $PackDir
    server_dir = $ServerDir
    active_mods = $activeFiles.Count
    disabled_mods = $disabledMetas.Count
    latest_static_report = $latestStaticPath
    latest_smoke_report = $latestSmokePath
    checks = $safeChecks
}
$result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutJson

$md = New-Object System.Collections.Generic.List[string]
$md.Add("# Create Me a Home - audit release state $Stamp") | Out-Null
$md.Add("") | Out-Null
$md.Add("- Verdict: ``$overall``") | Out-Null
$md.Add("- Mods actifs: ``$($activeFiles.Count)``") | Out-Null
$md.Add("- Mods desactives: ``$($disabledMetas.Count)``") | Out-Null
$md.Add("- Rapport statique: ``$(if ($latestStatic) { $latestStatic.FullName } else { 'absent' })``") | Out-Null
$md.Add("- Rapport smoke: ``$(if ($latestSmoke) { $latestSmoke.FullName } else { 'absent' })``") | Out-Null
$md.Add("") | Out-Null
$md.Add("## Checks") | Out-Null
$md.Add("") | Out-Null
foreach ($check in $checks) {
    $md.Add("- ``$($check.id)`` $($check.name): ``$($check.status)``") | Out-Null
    foreach ($line in $check.evidence) {
        $md.Add("  - $line") | Out-Null
    }
    if ($check.status -eq "fail" -and $check.recommendation) {
        $md.Add("  - Action: $($check.recommendation)") | Out-Null
    }
}
Set-Content -LiteralPath $OutMd -Value $md

Write-Host "Audit release state: $overall" -ForegroundColor $(if ($overall -eq "pass") { "Green" } else { "Red" })
Write-Host "Rapport Markdown: $OutMd"
Write-Host "Rapport JSON: $OutJson"

if ($overall -ne "pass") {
    exit 1
}
exit 0
