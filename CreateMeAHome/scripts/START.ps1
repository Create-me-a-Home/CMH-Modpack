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
}

powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "start-compat-server.ps1") -TimeoutSeconds $TimeoutSeconds
powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "STATUS.ps1")
