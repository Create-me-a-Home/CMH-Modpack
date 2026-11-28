# check-client-runtime.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\check-client-runtime.ps1
#   powershell -ExecutionPolicy Bypass -File .\check-client-runtime.ps1 -ProfileName release-candidate-20260822-130719
#
# Verifie le profil client Modrinth importe et analyse ses logs Minecraft quand ils existent.

param(
    [string]$PackDir = ".",
    [string]$ProfileName,
    [string]$ProfileDir,
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$PlayerName,
    [datetime]$Since
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

if (-not $ProfileDir) {
    $profilesRoot = Join-Path $env:APPDATA "ModrinthApp\profiles"
    if ($ProfileName) {
        $ProfileDir = Join-Path $profilesRoot $ProfileName
    }
    else {
        $ProfileDir = Get-ChildItem $profilesRoot -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match 'release-candidate|quick-test|Create' } |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 1 -ExpandProperty FullName
    }
}

if (-not $ProfileDir) {
    throw "Aucun profil client Modrinth trouve."
}

$ProfileDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ProfileDir)
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
if (-not (Test-Path $ProfileDir)) {
    throw "Profil client introuvable: $ProfileDir"
}

$PackDir = (Resolve-Path $PackDir).Path
$packModsDir = Join-Path $PackDir "mods"
$packResourcePacksDir = Join-Path $PackDir "resourcepacks"
$modsDir = Join-Path $ProfileDir "mods"
$resourcePacksDir = Join-Path $ProfileDir "resourcepacks"
$logsDir = Join-Path $ProfileDir "logs"
$mods = @()
if (Test-Path $modsDir) {
    $mods = @(Get-ChildItem $modsDir -File -Filter "*.jar")
}
$resourcePacks = @()
if (Test-Path $resourcePacksDir) {
    $resourcePacks = @(Get-ChildItem $resourcePacksDir -File -Filter "*.zip")
}

$expected = @()
foreach ($meta in Get-ChildItem $packModsDir -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue) {
    $content = Get-Content -LiteralPath $meta.FullName -Raw -Encoding UTF8
    $filenameMatch = [regex]::Match($content, '(?m)^filename\s*=\s*"([^"]+)"')
    $sideMatch = [regex]::Match($content, '(?m)^side\s*=\s*"([^"]+)"')
    if ($filenameMatch.Success -and $sideMatch.Success -and $sideMatch.Groups[1].Value -ne "server") {
        $expected += $filenameMatch.Groups[1].Value
    }
}

foreach ($localJar in Get-ChildItem $packModsDir -File -Filter "*.jar" -ErrorAction SilentlyContinue) {
    $expected += $localJar.Name
}

$expectedResourcePacks = @()
if (Test-Path $packResourcePacksDir) {
    foreach ($meta in Get-ChildItem $packResourcePacksDir -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue) {
        $content = Get-Content -LiteralPath $meta.FullName -Raw -Encoding UTF8
        $filenameMatch = [regex]::Match($content, '(?m)^filename\s*=\s*"([^"]+)"')
        $sideMatch = [regex]::Match($content, '(?m)^side\s*=\s*"([^"]+)"')
        if ($filenameMatch.Success -and $sideMatch.Success -and $sideMatch.Groups[1].Value -ne "server") {
            $expectedResourcePacks += $filenameMatch.Groups[1].Value
        }
    }
}

$log = $null
if (Test-Path $logsDir) {
    $log = Get-ChildItem $logsDir -File -Include "launcher_log.txt", "latest.log" -ErrorAction SilentlyContinue |
        Where-Object { $_.Length -gt 0 } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

$logDisplay = if ($log) { $log.FullName } else { "none" }
$pidPath = Join-Path $ProfileDir "direct-client.pid"
$clientProcess = $null
if (Test-Path $pidPath) {
    $pidValue = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
    if ($pidValue) {
        $clientProcess = Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
    }
}

if (-not $Since) {
    if (Test-Path $pidPath) {
        $Since = (Get-Item -LiteralPath $pidPath).LastWriteTime
    }
    else {
        $Since = (Get-Item -LiteralPath $ProfileDir).LastWriteTime
    }
}

$serverLog = $null
$serverLogDir = Join-Path $ServerDir "logs"
if (Test-Path $serverLogDir) {
    $serverLog = Get-ChildItem $serverLogDir -File -Filter "server-*.out.log" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

Write-Host "Client runtime status" -ForegroundColor Cyan
Write-Host "Profile: $ProfileDir"
Write-Host "Mods jars: $($mods.Count)"
Write-Host "Expected client jars: $($expected.Count)"
Write-Host "Resource packs zips: $($resourcePacks.Count)"
Write-Host "Expected resource packs zips: $($expectedResourcePacks.Count)"
Write-Host "Logs: $logDisplay"
Write-Host "Client process: $(if ($clientProcess) { "running PID $($clientProcess.Id)" } else { "not detected" })"
Write-Host "Server log: $(if ($serverLog) { $serverLog.FullName } else { "none" })"
Write-Host "Evidence since: $($Since.ToString('s'))"

$actualNames = @($mods | Select-Object -ExpandProperty Name)
$missing = @(Compare-Object ($actualNames | Sort-Object) ($expected | Sort-Object) |
    Where-Object SideIndicator -eq "=>" |
    Select-Object -ExpandProperty InputObject)
$extra = @(Compare-Object ($actualNames | Sort-Object) ($expected | Sort-Object) |
    Where-Object SideIndicator -eq "<=" |
    Select-Object -ExpandProperty InputObject)

if ($missing.Count -gt 0) {
    Write-Host "Echec: profil client incomplet. Jars attendus manquants:" -ForegroundColor Red
    $missing | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

if ($extra.Count -gt 0) {
    Write-Host "Echec: profil client contient des jars obsoletes ou non attendus:" -ForegroundColor Red
    $extra | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

$actualResourcePackNames = @($resourcePacks | Select-Object -ExpandProperty Name)
$missingResourcePacks = @(Compare-Object ($actualResourcePackNames | Sort-Object) ($expectedResourcePacks | Sort-Object) |
    Where-Object SideIndicator -eq "=>" |
    Select-Object -ExpandProperty InputObject)
$extraResourcePacks = @(Compare-Object ($actualResourcePackNames | Sort-Object) ($expectedResourcePacks | Sort-Object) |
    Where-Object SideIndicator -eq "<=" |
    Select-Object -ExpandProperty InputObject)

if ($missingResourcePacks.Count -gt 0) {
    Write-Host "Echec: profil client incomplet. Resource packs attendus manquants:" -ForegroundColor Red
    $missingResourcePacks | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

if ($extraResourcePacks.Count -gt 0) {
    Write-Host "Echec: profil client contient des resource packs obsoletes ou non attendus:" -ForegroundColor Red
    $extraResourcePacks | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

$clientJoin = $false
if ($log) {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "analyze-minecraft-log.ps1") -LogPath $log.FullName -LogName "client"
    $analysisExit = $LASTEXITCODE
    if ($analysisExit -ne 0) {
        exit $analysisExit
    }

    $text = Get-Content -LiteralPath $log.FullName -Raw
    $clientJoin = $text -match '(?i)(joined the game|logged in with entity id|Connecting to localhost|Joining.*localhost)'
}

$serverJoin = $false
if ($serverLog) {
    $serverLines = @(Get-Content -LiteralPath $serverLog.FullName)
    $recentServerText = New-Object System.Collections.Generic.List[string]
    foreach ($line in $serverLines) {
        $timeMatch = [regex]::Match($line, '^\[(\d{2}):(\d{2}):(\d{2})\]')
        if ($timeMatch.Success) {
            $candidate = Get-Date -Hour ([int]$timeMatch.Groups[1].Value) -Minute ([int]$timeMatch.Groups[2].Value) -Second ([int]$timeMatch.Groups[3].Value)
            if ($candidate -lt (Get-Date).Date) {
                $candidate = $candidate.AddDays(1)
            }
            if ($candidate -lt $Since) {
                continue
            }
        }
        $recentServerText.Add($line) | Out-Null
    }
    $serverText = $recentServerText -join "`n"
    if ($PlayerName) {
        $serverJoin = $serverText -match ([regex]::Escape($PlayerName) + '.*(logged in|joined the game)')
    }
    else {
        $serverJoin = $serverText -match '(?i)(\[Server thread/INFO\]: .*\[/127\.0\.0\.1:.*\] logged in with entity id|\[Server thread/INFO\]: .* joined the game)'
    }
}

if (-not $log -and -not $serverJoin) {
    Write-Host "Action requise: lancer ce profil, rejoindre localhost:25565, puis relancer ce script." -ForegroundColor Yellow
    exit 2
}

if (-not $clientJoin -and -not $serverJoin) {
    Write-Host "Action requise: aucune preuve de connexion a localhost:25565 dans les logs client/serveur." -ForegroundColor Yellow
    exit 2
}

Write-Host "OK: client lance et connexion locale detectee." -ForegroundColor Green
exit 0
