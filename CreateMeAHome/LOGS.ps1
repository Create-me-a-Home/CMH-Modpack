# LOGS.ps1

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$Script = Join-Path $Root "scripts\LOGS.ps1"

& powershell -NoProfile -ExecutionPolicy Bypass -File $Script @args
exit $LASTEXITCODE
