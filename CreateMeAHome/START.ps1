# START.ps1

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$Script = Join-Path $Root "scripts\START.ps1"

& powershell -NoProfile -ExecutionPolicy Bypass -File $Script @args
exit $LASTEXITCODE
