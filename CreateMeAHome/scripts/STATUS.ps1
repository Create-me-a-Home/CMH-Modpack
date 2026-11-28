# STATUS.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\STATUS.ps1

param()

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

function Get-PidState([string]$Name, [string]$PidPath) {
    if (-not (Test-Path $PidPath)) {
        return [pscustomobject]@{ Name = $Name; State = "stopped"; Pid = ""; Started = "" }
    }

    $pidValue = (Get-Content -LiteralPath $PidPath -Raw -ErrorAction SilentlyContinue).Trim()
    if (-not $pidValue) {
        return [pscustomobject]@{ Name = $Name; State = "stopped"; Pid = ""; Started = "" }
    }

    $process = Get-Process -Id ([int]$pidValue) -ErrorAction SilentlyContinue
    if (-not $process) {
        return [pscustomobject]@{ Name = $Name; State = "stale pid"; Pid = $pidValue; Started = "" }
    }

    return [pscustomobject]@{ Name = $Name; State = "running"; Pid = $pidValue; Started = $process.StartTime }
}

function Test-Port([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try {
        $iar = $client.BeginConnect("127.0.0.1", $Port, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(500, $false)) {
            $client.EndConnect($iar)
            return "open"
        }
        return "closed"
    } catch {
        return "closed"
    } finally {
        $client.Close()
    }
}

function Get-LatestBackendLog([string]$BackendDir) {
    $logsDir = Join-Path $BackendDir "logs"
    Get-ChildItem -LiteralPath $logsDir -File -Filter "server-*.out.log" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

function Test-BackendReady([string]$BackendDir) {
    $log = Get-LatestBackendLog $BackendDir
    if (-not $log) {
        return "unknown"
    }

    $text = Get-Content -LiteralPath $log.FullName -Tail 500 -ErrorAction SilentlyContinue
    if ($text -match 'Done \([0-9\.,]+s\)! For help, type "help"') {
        return "ready"
    }
    return "starting/unknown"
}

$backendDir = Join-Path $Root "test-profiles\server-current"
$backendPid = Join-Path $backendDir "server.pid"

$states = @(
    Get-PidState -Name "Backend Fabric direct" -PidPath $backendPid
)

$states | Format-Table -AutoSize

Write-Host "Mode actif: Fabric direct, sans Velocity"
Write-Host "Port: direct 25565 = $(Test-Port 25565)"
Write-Host "Backend Minecraft: $(Test-BackendReady $backendDir)"
Write-Host "Connexion joueur: 127.0.0.1:25565"
