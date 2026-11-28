# stop-compat-server.ps1

param(
    [string]$ServerDir = ".\test-profiles\server-current"
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$PidPath = Join-Path $ServerDir "server.pid"

if (-not (Test-Path $PidPath)) {
    Write-Host "Aucun PID serveur trouve."
    exit 0
}

$pidValue = Get-Content $PidPath -ErrorAction SilentlyContinue
if (-not $pidValue) {
    Remove-Item -LiteralPath $PidPath -Force
    exit 0
}

$process = Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
if (-not $process) {
    Remove-Item -LiteralPath $PidPath -Force
    Write-Host "Serveur deja arrete."
    exit 0
}

Stop-Process -Id $process.Id -Force
Remove-Item -LiteralPath $PidPath -Force
Write-Host "Serveur stoppe: PID $($process.Id)" -ForegroundColor Green
