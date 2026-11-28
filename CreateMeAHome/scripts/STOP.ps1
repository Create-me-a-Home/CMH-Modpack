# STOP.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\STOP.ps1

param()

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$ScriptsDir = $PSScriptRoot
Set-Location $Root

powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "stop-compat-server.ps1")
exit $LASTEXITCODE
