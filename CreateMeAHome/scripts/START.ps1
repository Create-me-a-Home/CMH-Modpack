# START.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\START.ps1
#   powershell -ExecutionPolicy Bypass -File .\START.ps1 -Setup

param(
    [switch]$Setup,
    [int]$TimeoutSeconds = 360
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$ScriptsDir = $PSScriptRoot
Set-Location $Root

if ($Setup) {
    Write-Host "Preparation du runtime serveur Fabric..." -ForegroundColor Cyan
    powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "setup-compat-runtime.ps1")
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Preparation du runtime serveur echouee (code $LASTEXITCODE)." -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "start-compat-server.ps1") -TimeoutSeconds $TimeoutSeconds
$startCode = $LASTEXITCODE
powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "STATUS.ps1")
if ($startCode -ne 0) {
    Write-Host "Demarrage du serveur echoue (code $startCode)." -ForegroundColor Red
    exit $startCode
}
