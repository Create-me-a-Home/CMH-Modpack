# stop-performance-benchmark-session.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\stop-performance-benchmark-session.ps1
#
# Arrete le client direct et le serveur de test lances pour un benchmark CMH.

param(
    [string]$PackDir = ".",
    [string]$ServerDir = ".\test-profiles\server-current",
    [string]$ProfileName = "cmh-performance-benchmark"
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$profileDir = Join-Path $env:APPDATA "ModrinthApp\profiles\$ProfileName"
$pidPath = Join-Path $profileDir "direct-client.pid"

if (Test-Path $pidPath) {
    $pidValue = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
    if ($pidValue) {
        Stop-Process -Id ([int]$pidValue) -Force -ErrorAction SilentlyContinue
        Get-CimInstance Win32_Process -Filter "Name = 'javaw.exe'" -ErrorAction SilentlyContinue |
            Where-Object { $_.CommandLine -match ("local\\crash_assistant\\" + [regex]::Escape([string]$pidValue) + "_") } |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Write-Host "Client direct stoppe: PID $pidValue" -ForegroundColor Green
    }
    Remove-Item -LiteralPath $pidPath -Force -ErrorAction SilentlyContinue
}
else {
    Write-Host "Aucun PID client direct trouve."
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "stop-compat-server.ps1") -ServerDir $ServerDir
