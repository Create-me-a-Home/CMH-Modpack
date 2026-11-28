# quick-test.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\quick-test.ps1
#   powershell -ExecutionPolicy Bypass -File .\quick-test.ps1 -NoServe
#
# Enchaine la verification, le refresh Packwiz, l'export .mrpack et le serveur local.

param(
    [string]$PackDir = ".",
    [int]$Port = 8080,
    [switch]$NoExport,
    [switch]$NoServe
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ExportsDir = Join-Path $PackDir "exports"
$LogsDir = Join-Path $PackDir "logs"
$CacheDir = Join-Path $PackDir ".packwiz-cache"

if (-not (Test-Path $ExportsDir)) {
    New-Item -ItemType Directory -Path $ExportsDir | Out-Null
}

if (-not (Test-Path $LogsDir)) {
    New-Item -ItemType Directory -Path $LogsDir | Out-Null
}

if (-not (Test-Path $CacheDir)) {
    New-Item -ItemType Directory -Path $CacheDir | Out-Null
}

Set-Location $PackDir

Write-Host "1/5 Inventaire mods" -ForegroundColor Cyan
& powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "update-mod-inventory.ps1")
if ($LASTEXITCODE -ne 0) {
    throw "update-mod-inventory a echoue."
}

Write-Host "2/5 Refresh Packwiz" -ForegroundColor Cyan
$refreshOutput = & packwiz --cache $CacheDir refresh 2>&1
$refreshOutput | ForEach-Object { Write-Host $_ }
if (($LASTEXITCODE -ne 0) -or (($refreshOutput -join "`n") -match 'Error|Failed')) {
    throw "packwiz refresh a echoue."
}

Write-Host "3/5 Compatibilite" -ForegroundColor Cyan
& powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "compat-check.ps1")
if ($LASTEXITCODE -ne 0) {
    throw "Compat-check a echoue."
}

if (-not $NoExport) {
    Write-Host "4/5 Export Modrinth" -ForegroundColor Cyan
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $exportPath = Join-Path $ExportsDir "quick-test-$stamp.mrpack"
    $exportOutput = & packwiz --cache $CacheDir modrinth export -o $exportPath 2>&1
    $exportOutput | ForEach-Object { Write-Host $_ }
    if (($LASTEXITCODE -ne 0) -or (($exportOutput -join "`n") -match 'Error|Failed') -or (-not (Test-Path $exportPath))) {
        throw "packwiz modrinth export a echoue."
    }
    Write-Host "Export: $exportPath" -ForegroundColor Green
}
else {
    Write-Host "4/5 Export ignore" -ForegroundColor Yellow
}

if (-not $NoServe) {
    Write-Host "5/5 Serveur Packwiz" -ForegroundColor Cyan
    $existing = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "Port $Port deja utilise; serveur non relance." -ForegroundColor Yellow
        Write-Host "URL probable: http://localhost:$Port/pack.toml"
        exit 0
    }

    $logPath = Join-Path $LogsDir "packwiz-serve-$Port.log"
    $errPath = Join-Path $LogsDir "packwiz-serve-$Port.err.log"
    Start-Process -FilePath "packwiz" `
        -ArgumentList @("--cache", $CacheDir, "serve", "--port", "$Port") `
        -WorkingDirectory $PackDir `
        -RedirectStandardOutput $logPath `
        -RedirectStandardError $errPath `
        -WindowStyle Hidden

    Start-Sleep -Seconds 2
    Write-Host "Serveur: http://localhost:$Port/pack.toml" -ForegroundColor Green
    Write-Host "Logs: $logPath"
}
else {
    Write-Host "5/5 Serveur ignore" -ForegroundColor Yellow
}
