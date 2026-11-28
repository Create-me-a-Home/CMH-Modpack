# STATUS.ps1

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$Script = Join-Path $Root "scripts\STATUS.ps1"

& powershell -NoProfile -ExecutionPolicy Bypass -File $Script @args
exit $LASTEXITCODE
