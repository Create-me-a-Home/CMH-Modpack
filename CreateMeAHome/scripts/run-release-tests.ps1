# run-release-tests.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\run-release-tests.ps1
#
# Lance la batterie release candidate Packwiz + serveur + analyse de logs.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [int]$ServerTimeoutSeconds = 180,
    [switch]$StaticOnly,
    [switch]$NoExport,
    [switch]$NoServerStart,
    [switch]$NoClientLogScan,
    [string]$ClientProfileName,
    [string]$ClientProfileDir,
    [string]$PlayerName = "Peyrlac",
    [int]$StableConnectionSeconds = 120
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$ReportsDir = Join-Path $PackDir "test-reports"
$CacheDir = Join-Path $PackDir ".packwiz-cache"
$ExportsDir = Join-Path $PackDir "exports"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportMd = Join-Path $ReportsDir "release-candidate-$stamp.md"
$ReportJson = Join-Path $ReportsDir "release-candidate-$stamp.json"

foreach ($dir in @($ReportsDir, $CacheDir, $ExportsDir)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

Set-Location $PackDir

$steps = New-Object System.Collections.Generic.List[object]

function Add-Step($Id, $Name, $Status, $ExitCode, $Output, $Artifact) {
    $steps.Add([pscustomobject]@{
        id = $Id
        name = $Name
        status = $Status
        exit_code = $ExitCode
        output = @($Output)
        artifact = $Artifact
    }) | Out-Null
}

function Invoke-Captured($Id, $Name, [scriptblock]$Command, [switch]$AllowFailure) {
    Write-Host "$Id $Name" -ForegroundColor Cyan
    $global:LASTEXITCODE = 0
    $output = @(& $Command 2>&1)
    $exitCode = $LASTEXITCODE
    $status = if ($exitCode -eq 0) { "pass" } else { "fail" }
    $output | ForEach-Object { Write-Host $_ }
    Add-Step $Id $Name $status $exitCode $output $null
    if (($exitCode -ne 0) -and (-not $AllowFailure)) {
        throw "$Id $Name a echoue."
    }
}

function Test-MrpackExport($Path) {
    if (-not (Test-Path $Path)) {
        throw "Export introuvable: $Path"
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $entries = @($zip.Entries | ForEach-Object { $_.FullName })
    }
    finally {
        $zip.Dispose()
    }

    foreach ($required in @("modrinth.index.json", "overrides/config/packetfixer.properties", "overrides/kubejs/server_scripts/compat_sanitize.js")) {
        if ($required -notin $entries) {
            throw "Export incomplet: entree manquante $required"
        }
    }

    $forbidden = @($entries | Where-Object {
        $_ -match '^(overrides/)?(docs|test-reports|exports|ai-implementation)/' -or
        $_ -match '^(overrides/)?[^/]+\.ps1$' -or
        $_ -match '^(overrides/)?(CURRENT_STATUS|RELEASE_TEST_MATRIX|MOD_INVENTORY)\.md$'
    })

    if ($forbidden.Count -gt 0) {
        throw "Export pollue par des fichiers internes: $($forbidden -join ', ')"
    }

    Write-Host "Archive inspectee: $Path"
    Write-Host "Entrees: $($entries.Count)"
    Write-Host "Fichiers internes exclus: OK"
}

function Get-JoinEvidence($ServerLog, $PlayerName) {
    if (-not $ServerLog -or -not (Test-Path $ServerLog.FullName)) {
        return $null
    }

    $lines = @(Get-Content -LiteralPath $ServerLog.FullName)
    $login = $null
    $join = $null
    $voice = $null
    $disconnect = $null
    $latest = $null

    foreach ($line in $lines) {
        $timeMatch = [regex]::Match($line, '^\[(\d{2}):(\d{2}):(\d{2})\]')
        $timeValue = $null
        if ($timeMatch.Success) {
            $timeValue = [TimeSpan]::new([int]$timeMatch.Groups[1].Value, [int]$timeMatch.Groups[2].Value, [int]$timeMatch.Groups[3].Value)
            $latest = $timeValue
        }

        if ($line -match ([regex]::Escape($PlayerName) + '.*logged in with entity id')) {
            $login = $timeValue
        }
        elseif ($line -match ([regex]::Escape($PlayerName) + ' joined the game')) {
            $join = $timeValue
        }
        elseif ($line -match ('Player ' + [regex]::Escape($PlayerName) + ' .*successfully connected to voice chat')) {
            $voice = $timeValue
        }
        elseif ($line -match ([regex]::Escape($PlayerName) + ' (lost connection|left the game)')) {
            $disconnect = $timeValue
        }
    }

    $durationSeconds = $null
    if ($join -and $disconnect -and $disconnect -ge $join) {
        $durationSeconds = [int]($disconnect - $join).TotalSeconds
    }
    elseif ($join -and $latest -and $latest -ge $join) {
        $durationSeconds = [int]($latest - $join).TotalSeconds
    }

    [pscustomobject]@{
        player = $PlayerName
        login = if ($login) { $login.ToString("hh\:mm\:ss") } else { $null }
        join = if ($join) { $join.ToString("hh\:mm\:ss") } else { $null }
        voice = if ($voice) { $voice.ToString("hh\:mm\:ss") } else { $null }
        disconnect = if ($disconnect) { $disconnect.ToString("hh\:mm\:ss") } else { $null }
        observed_duration_seconds = $durationSeconds
        meets_stable_connection_seconds = (($durationSeconds -ne $null) -and ($durationSeconds -ge $StableConnectionSeconds))
    }
}

$exportPath = $null
$joinEvidence = $null

Invoke-Captured "A0" "Inventaire mods" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "update-mod-inventory.ps1")
}

Invoke-Captured "A1" "Packwiz refresh" {
    & packwiz --cache $CacheDir refresh
}

Invoke-Captured "A2" "Compatibilite Packwiz" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "compat-check.ps1")
}

Invoke-Captured "A2B" "Audit progression bypass" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "cmh-progression-bypass-audit.ps1") -PackDir $PackDir
}

if (-not $NoExport) {
    $exportPath = Join-Path $ExportsDir "release-candidate-$stamp.mrpack"
    Invoke-Captured "A3" "Export Modrinth" {
        & packwiz --cache $CacheDir modrinth export -o $exportPath
    }
    $steps[-1].artifact = $exportPath

    Invoke-Captured "A4" "Inspection export Modrinth" {
        Test-MrpackExport $exportPath
    }
    $steps[-1].artifact = $exportPath
}
else {
    Add-Step "A3" "Export Modrinth" "skipped" 0 @("Ignore via -NoExport.") $null
    Add-Step "A4" "Inspection export Modrinth" "skipped" 0 @("Ignore car export ignore.") $null
}

if (-not $StaticOnly) {
    Invoke-Captured "S1" "Preparation runtime serveur" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "setup-compat-runtime.ps1") -PackDir $PackDir -ServerDir $ServerDir
    }
}
else {
    Add-Step "S1" "Preparation runtime serveur" "skipped" 0 @("Ignore via -StaticOnly.") $null
}

if ((-not $NoServerStart) -and (-not $StaticOnly)) {
    Invoke-Captured "S2" "Demarrage serveur" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "start-compat-server.ps1") -ServerDir $ServerDir -TimeoutSeconds $ServerTimeoutSeconds
    }
}
else {
    Add-Step "S2" "Demarrage serveur" "skipped" 0 @("Ignore via -NoServerStart.") $null
}

if (-not $StaticOnly) {
    Invoke-Captured "S3" "Etat runtime serveur" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "check-runtime-status.ps1") -ServerDir $ServerDir
    }
}
else {
    Add-Step "S3" "Etat runtime serveur" "skipped" 0 @("Ignore via -StaticOnly.") $null
}

$serverAnalysisJson = $null
$serverLog = Get-ChildItem (Join-Path $ServerDir "logs") -File -Filter "server-*.out.log" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($StaticOnly) {
    Add-Step "S4" "Analyse log serveur" "skipped" 0 @("Ignore via -StaticOnly.") $null
}
elseif ($serverLog) {
    $joinEvidence = Get-JoinEvidence $serverLog $PlayerName
    $serverAnalysisJson = Join-Path $ReportsDir "server-log-$stamp.json"
    Invoke-Captured "S4" "Analyse log serveur" {
        & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "analyze-minecraft-log.ps1") -LogPath $serverLog.FullName -LogName "server" -OutJson $serverAnalysisJson
    }
    $steps[-1].artifact = $serverAnalysisJson
}
else {
    Add-Step "S4" "Analyse log serveur" "fail" 1 @("Aucun log serveur trouve.") $null
    throw "Aucun log serveur trouve."
}

$clientLog = $null
if ($StaticOnly) {
    Add-Step "C3" "Verification runtime client" "skipped" 0 @("Ignore via -StaticOnly.") $null
}
elseif (-not $NoClientLogScan) {
    $clientProfilePath = $null
    if ($ClientProfileDir) {
        $clientProfilePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ClientProfileDir)
    }
    else {
        $profilesRoot = Join-Path $env:APPDATA "ModrinthApp\profiles"
        if (Test-Path $profilesRoot) {
            $candidateProfile = Get-ChildItem $profilesRoot -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^release-candidate-' } |
                Sort-Object LastWriteTime -Descending |
                Select-Object -First 1
            if ($candidateProfile) {
                $clientProfilePath = $candidateProfile.FullName
                if (-not $ClientProfileName) {
                    $ClientProfileName = $candidateProfile.Name
                }
            }
            else {
                $clientProfilePath = Get-ChildItem $profilesRoot -Directory -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -match 'quick-test|Create' } |
                    Sort-Object LastWriteTime -Descending |
                    Select-Object -First 1 -ExpandProperty FullName
            }
        }
    }

    if ($ClientProfileName -or $clientProfilePath) {
        if ($ClientProfileName -and (-not $clientProfilePath)) {
            $candidatePath = Join-Path (Join-Path $env:APPDATA "ModrinthApp\profiles") $ClientProfileName
            if (Test-Path $candidatePath) {
                $clientProfilePath = $candidatePath
            }
        }

        Write-Host "C3 Verification runtime client" -ForegroundColor Cyan
        $clientCheckArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $ScriptsDir "check-client-runtime.ps1"), "-PackDir", $PackDir, "-ServerDir", $ServerDir)
        if ($ClientProfileName) {
            $clientCheckArgs += @("-ProfileName", $ClientProfileName)
        }
        elseif ($clientProfilePath) {
            $clientCheckArgs += @("-ProfileDir", $clientProfilePath)
        }
        $clientOutput = @(& powershell @clientCheckArgs 2>&1)
        $clientExit = $LASTEXITCODE
        $clientOutput | ForEach-Object { Write-Host $_ }
        $clientStatus = if ($clientExit -eq 0) { "pass" } elseif ($clientExit -eq 2) { "manual-required" } else { "fail" }
        Add-Step "C3" "Verification runtime client" $clientStatus $clientExit $clientOutput $clientProfilePath
        if ($clientStatus -eq "fail") {
            throw "C3 Verification runtime client a echoue."
        }

        if ($clientProfilePath) {
            $candidateClientLog = Join-Path $clientProfilePath "logs\latest.log"
            if (Test-Path $candidateClientLog) {
                $clientLog = Get-Item -LiteralPath $candidateClientLog
            }
            else {
                $clientLog = Get-ChildItem (Join-Path $clientProfilePath "logs") -File -Filter "direct-client-*.out.log" -ErrorAction SilentlyContinue |
                    Sort-Object LastWriteTime -Descending |
                    Select-Object -First 1
            }

            if ($clientLog) {
                $clientAnalysisJson = Join-Path $ReportsDir "client-log-$stamp.json"
                Invoke-Captured "C4" "Analyse log client" {
                    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "analyze-minecraft-log.ps1") -LogPath $clientLog.FullName -LogName "client" -OutJson $clientAnalysisJson
                }
                $steps[-1].artifact = $clientAnalysisJson
            }
            else {
                Add-Step "C4" "Analyse log client" "manual-required" 0 @("Aucun latest.log trouve dans le profil client: $clientProfilePath") $clientProfilePath
            }
        }
    }
    else {
        Add-Step "C3" "Analyse log client existant" "manual-required" 0 @("Aucun log client trouve pour le profil release candidate. Lancer le client, rejoindre localhost:25565, puis relancer avec -ClientProfileDir si necessaire.") $null
    }
}
else {
    Add-Step "C3" "Analyse log client existant" "skipped" 0 @("Ignore via -NoClientLogScan.") $null
}

$failed = @($steps | Where-Object status -eq "fail")
$manual = @($steps | Where-Object status -eq "manual-required")
$warnings = @()

if ($serverAnalysisJson -and (Test-Path $serverAnalysisJson)) {
    $serverAnalysis = Get-Content -LiteralPath $serverAnalysisJson -Raw | ConvertFrom-Json
    $warnings += @($serverAnalysis.findings |
        Where-Object { $_.severity -eq "warn" } |
        ForEach-Object { "$($_.code): $($_.message) (ligne $($_.line_number))" })
}

if ($clientAnalysisJson -and (Test-Path $clientAnalysisJson)) {
    $clientAnalysis = Get-Content -LiteralPath $clientAnalysisJson -Raw | ConvertFrom-Json
    $warnings += @($clientAnalysis.findings |
        Where-Object { $_.severity -eq "warn" } |
        ForEach-Object { "$($_.code): $($_.message) (client ligne $($_.line_number))" })
}

$overall = "pass"
if ($failed.Count -gt 0) {
    $overall = "fail"
}
elseif ($manual.Count -gt 0) {
    $overall = "manual-required"
}
elseif ($warnings.Count -gt 0) {
    $overall = "pass-with-warnings"
}

$serverLogPath = if ($serverLog) { [string]$serverLog.FullName } else { $null }
$clientLogPath = if ($clientLog) { [string]$clientLog.FullName } else { $null }
$safeSteps = @($steps | ForEach-Object {
    $artifactPath = if ($_.artifact) { [string]$_.artifact } else { $null }
    [ordered]@{
        id = [string]$_.id
        name = [string]$_.name
        status = [string]$_.status
        exit_code = [int]$_.exit_code
        artifact = $artifactPath
    }
})

$summary = [ordered]@{
    generated = (Get-Date).ToString("s")
    pack_dir = $PackDir
    server_dir = $ServerDir
    overall = $overall
    export = $exportPath
    server_log = $serverLogPath
    client_log = $clientLogPath
    join_evidence = $joinEvidence
    steps = $safeSteps
    tracked_warnings = @($warnings)
}

$summary | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $ReportJson

$md = New-Object System.Collections.Generic.List[string]
$exportDisplay = if ($exportPath) { $exportPath } else { "non genere" }
$serverLogDisplay = if ($serverLogPath) { $serverLogPath } else { "absent" }
$clientLogDisplay = if ($clientLogPath) { $clientLogPath } else { "absent" }
$md.Add("# Create Me a Home - rapport release candidate $stamp") | Out-Null
$md.Add("") | Out-Null
$md.Add(("- Verdict: ``{0}``" -f $overall)) | Out-Null
$md.Add(("- Pack: ``{0}``" -f $PackDir)) | Out-Null
$md.Add(("- Export: ``{0}``" -f $exportDisplay)) | Out-Null
$md.Add(("- Log serveur: ``{0}``" -f $serverLogDisplay)) | Out-Null
$md.Add(("- Log client analyse: ``{0}``" -f $clientLogDisplay)) | Out-Null
$md.Add("") | Out-Null
$md.Add("## Connexion serveur/client") | Out-Null
$md.Add("") | Out-Null
if ($joinEvidence) {
    $md.Add(("- Joueur: ``{0}``" -f $joinEvidence.player)) | Out-Null
    $md.Add(("- Login serveur: ``{0}``" -f $joinEvidence.login)) | Out-Null
    $md.Add(("- Join serveur: ``{0}``" -f $joinEvidence.join)) | Out-Null
    $md.Add(("- Voice chat valide: ``{0}``" -f $joinEvidence.voice)) | Out-Null
    $md.Add(("- Duree observee: ``{0}s``" -f $joinEvidence.observed_duration_seconds)) | Out-Null
    $md.Add(("- Seuil stable ``{0}s`` atteint: ``{1}``" -f $StableConnectionSeconds, $joinEvidence.meets_stable_connection_seconds)) | Out-Null
}
else {
    $md.Add("- Aucune preuve de connexion serveur extraite dans ce run.") | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Etapes") | Out-Null
$md.Add("") | Out-Null
foreach ($step in $steps) {
    $md.Add(("- ``{0}`` {1}: ``{2}`` (exit ``{3}``)" -f $step.id, $step.name, $step.status, $step.exit_code)) | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Avertissements suivis") | Out-Null
$md.Add("") | Out-Null
if ($warnings.Count -gt 0) {
    foreach ($warning in ($warnings | Select-Object -Unique)) {
        $md.Add("- $warning") | Out-Null
    }
}
else {
    $md.Add("- Aucun avertissement suivi detecte.") | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Travail manuel restant") | Out-Null
$md.Add("") | Out-Null
if ($manual.Count -gt 0) {
    $md.Add("- Lancer le client Minecraft importe depuis le `.mrpack`, rejoindre `localhost:25565`, puis relancer l'analyse de log client.") | Out-Null
}
else {
    $md.Add("- Aucun travail manuel detecte par l'orchestrateur.") | Out-Null
}

Set-Content -LiteralPath $ReportMd -Value $md

Write-Host "Rapport Markdown: $ReportMd" -ForegroundColor Green
Write-Host "Rapport JSON: $ReportJson" -ForegroundColor Green
Write-Host "Verdict: $overall" -ForegroundColor $(if ($overall -eq "fail") { "Red" } elseif ($overall -eq "pass") { "Green" } else { "Yellow" })

if ($overall -eq "fail") {
    exit 1
}

exit 0
