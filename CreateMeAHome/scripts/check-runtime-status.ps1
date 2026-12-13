# check-runtime-status.ps1

param(
    [string]$ServerDir = ".\test-profiles\server-current",
    [int]$ServerPort = 25565
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$PidPath = Join-Path $ServerDir "server.pid"
$LogsDir = Join-Path $ServerDir "logs"

$pidValue = $null
if (Test-Path $PidPath) {
    $pidValue = Get-Content $PidPath -ErrorAction SilentlyContinue
}

$process = $null
if ($pidValue) {
    $process = Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
}

$latestOut = Get-ChildItem $LogsDir -File -Filter "server-*.out.log" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

$logText = ""
if ($latestOut) {
    $logText = Get-Content -LiteralPath $latestOut.FullName -Raw
}

$ready = $logText -match 'Done \([0-9\.,]+s\)! For help, type "help"'
$listen = Get-NetTCPConnection -LocalPort $ServerPort -State Listen -ErrorAction SilentlyContinue
if (-not $listen) {
    $netstat = netstat -ano | Select-String ":$ServerPort\b"
    $listen = $netstat | Where-Object { $_ -match 'LISTENING' }
}
$necronomiconWarning = $logText -match 'Mixin apply for mod necronomicon failed'

Write-Host "Compat runtime status" -ForegroundColor Cyan
Write-Host "Server process: $(if ($process) { "running PID $($process.Id)" } else { "not running" })"
Write-Host "Server ready log: $ready"
Write-Host "Port $ServerPort listen: $(if ($listen) { "yes" } else { "no" })"
Write-Host "Latest log: $(if ($latestOut) { $latestOut.FullName } else { "none" })"

if ($necronomiconWarning) {
    Write-Host "Info: necronomicon optional animated item-name mixin skipped." -ForegroundColor DarkGray
}

if ($process -and $ready -and $listen) {
    Write-Host "OK: connect client to localhost:$ServerPort" -ForegroundColor Green
    exit 0
}

exit 1
