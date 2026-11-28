# launch-latest-client.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\launch-latest-client.ps1
#   powershell -ExecutionPolicy Bypass -File .\launch-latest-client.ps1 -Export
#   powershell -ExecutionPolicy Bypass -File .\launch-latest-client.ps1 -NoExport
#
# Synchronise le profil client Modrinth avec l'etat Packwiz courant, propose un export
# .mrpack, puis lance Minecraft sur la version declaree dans pack.toml.

param(
    [string]$PackDir = ".",
    [string]$ProfileName = "create-me-a-home-current",
    [string]$Server = "localhost:25565",
    [int]$MemoryMb = 12288,
    [int]$Width = 1280,
    [int]$Height = 720,
    [switch]$Export,
    [switch]$NoExport,
    [switch]$SkipSync,
    [switch]$UseJavaConsole
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

function Get-PackTomlValue([string]$Text, [string]$Key) {
    $match = [regex]::Match($Text, "(?m)^\s*$([regex]::Escape($Key))\s*=\s*`"([^`"]+)`"")
    if (-not $match.Success) {
        throw "Cle '$Key' introuvable dans pack.toml."
    }
    return $match.Groups[1].Value
}

$PackDir = (Resolve-Path $PackDir).Path
$PackTomlPath = Join-Path $PackDir "pack.toml"
$CacheDir = Join-Path $PackDir ".packwiz-cache"
$ExportsDir = Join-Path $PackDir "exports"

if (-not (Test-Path $PackTomlPath)) {
    throw "pack.toml introuvable: $PackTomlPath"
}
if (-not (Test-Path $CacheDir)) {
    New-Item -ItemType Directory -Path $CacheDir | Out-Null
}
if (-not (Test-Path $ExportsDir)) {
    New-Item -ItemType Directory -Path $ExportsDir | Out-Null
}

$packToml = Get-Content -LiteralPath $PackTomlPath -Raw
$packName = Get-PackTomlValue $packToml "name"
$packVersion = Get-PackTomlValue $packToml "version"
$minecraftVersion = Get-PackTomlValue $packToml "minecraft"
$fabricVersion = Get-PackTomlValue $packToml "fabric"
$versionId = "$minecraftVersion-$fabricVersion"

Set-Location $PackDir

Write-Host "$packName $packVersion" -ForegroundColor Cyan
Write-Host "Minecraft/Fabric: $versionId"
Write-Host "Profil client: $ProfileName"

$shouldExport = $false
if ($Export -and $NoExport) {
    throw "Utilise -Export ou -NoExport, pas les deux."
}
elseif ($Export) {
    $shouldExport = $true
}
elseif ($NoExport) {
    $shouldExport = $false
}
else {
    $answer = Read-Host "Generer un .mrpack avant lancement ? (o/N)"
    $shouldExport = $answer -match '^(o|oui|y|yes)$'
}

Write-Host "1/4 Compatibilite" -ForegroundColor Cyan
& powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "compat-check.ps1") -PackDir $PackDir
if ($LASTEXITCODE -ne 0) {
    throw "Compat-check a echoue."
}

Write-Host "2/4 Refresh Packwiz" -ForegroundColor Cyan
$refreshOutput = & packwiz --cache $CacheDir refresh 2>&1
$refreshOutput | ForEach-Object { Write-Host $_ }
if (($LASTEXITCODE -ne 0) -or (($refreshOutput -join "`n") -match '(?i)\b(error|failed)\b')) {
    throw "packwiz refresh a echoue."
}

if ($shouldExport) {
    Write-Host "3/4 Export .mrpack" -ForegroundColor Cyan
    $safeName = ($packName -replace '[^a-zA-Z0-9._-]+', '-').Trim('-')
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $exportPath = Join-Path $ExportsDir "$safeName-$packVersion-$stamp.mrpack"
    $exportOutput = & packwiz --cache $CacheDir modrinth export -o $exportPath 2>&1
    $exportOutput | ForEach-Object { Write-Host $_ }
    if (($LASTEXITCODE -ne 0) -or (($exportOutput -join "`n") -match '(?i)\b(error|failed)\b') -or (-not (Test-Path $exportPath))) {
        throw "packwiz modrinth export a echoue."
    }
    Write-Host "Export: $exportPath" -ForegroundColor Green
}
else {
    Write-Host "3/4 Export ignore" -ForegroundColor Yellow
}

if (-not $SkipSync) {
    Write-Host "4/4 Synchronisation et lancement client" -ForegroundColor Cyan
    & powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "sync-client-profile.ps1") -PackDir $PackDir -ProfileName $ProfileName
    if ($LASTEXITCODE -ne 0) {
        throw "sync-client-profile a echoue."
    }
}
else {
    Write-Host "4/4 Lancement client sans synchronisation" -ForegroundColor Yellow
}

$launchArgs = @(
    "-ExecutionPolicy", "Bypass",
    "-File", (Join-Path $ScriptsDir "launch-client-direct.ps1"),
    "-ProfileName", $ProfileName,
    "-Server", $Server,
    "-VersionId", $versionId,
    "-MemoryMb", "$MemoryMb",
    "-Width", "$Width",
    "-Height", "$Height"
)
if ($UseJavaConsole) {
    $launchArgs += "-UseJavaConsole"
}

& powershell @launchArgs

if ($LASTEXITCODE -ne 0) {
    throw "launch-client-direct a echoue."
}
