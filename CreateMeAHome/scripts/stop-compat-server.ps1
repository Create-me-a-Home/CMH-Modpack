# stop-compat-server.ps1
# Arrete le serveur de test : "stop" par RCON (le monde est sauvegarde), puis, en dernier recours,
# tout l'arbre de processus. Le PID enregistre est celui du lanceur Fabric, qui demarre le vrai
# serveur dans un processus Java enfant : tuer le seul PID enregistre laissait le serveur tourner.

param(
    [string]$ServerDir = ".\test-profiles\server-current",
    [int]$TimeoutSeconds = 60
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$ServerDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ServerDir)
$PidPath = Join-Path $ServerDir "server.pid"

function Get-AliveIds([int[]]$Ids) {
    @($Ids | Where-Object { Get-Process -Id $_ -ErrorAction SilentlyContinue })
}

if (-not (Test-Path $PidPath)) {
    Write-Host "Aucun PID serveur trouve."
    exit 0
}

$pidValue = Get-Content $PidPath -ErrorAction SilentlyContinue
if (-not $pidValue) {
    Remove-Item -LiteralPath $PidPath -Force
    exit 0
}

$rootId = [int]$pidValue
if (-not (Get-Process -Id $rootId -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $PidPath -Force
    Write-Host "Serveur deja arrete."
    exit 0
}

$serverIds = @($rootId) + @(Get-CimInstance Win32_Process -Filter "ParentProcessId = $rootId" | ForEach-Object { [int]$_.ProcessId })

$propertiesPath = Join-Path $ServerDir "server.properties"
$properties = @{}
if (Test-Path $propertiesPath) {
    foreach ($line in Get-Content -LiteralPath $propertiesPath) {
        if ($line -match '^([^#=]+)=(.*)$') { $properties[$Matches[1].Trim()] = $Matches[2].Trim() }
    }
}

if ($properties["enable-rcon"] -eq "true" -and $properties["rcon.password"]) {
    $port = if ($properties["rcon.port"]) { [int]$properties["rcon.port"] } else { 25575 }
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "invoke-minecraft-rcon.ps1") `
        -Port $port -Password $properties["rcon.password"] -RconCommand "stop" | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
        while ((Get-Date) -lt $deadline -and (Get-AliveIds $serverIds).Count -gt 0) {
            Start-Sleep -Seconds 1
        }
    } else {
        Write-Warning "Commande RCON stop refusee ou serveur injoignable."
    }
}

$alive = Get-AliveIds $serverIds
if ($alive.Count -gt 0) {
    Write-Warning "Arret force, le monde n'est peut-etre pas sauvegarde: PID $($alive -join ', ')"
    foreach ($id in $alive) {
        # /T has already ended the children of an earlier PID: only kill what is still running.
        if (Get-Process -Id $id -ErrorAction SilentlyContinue) {
            Start-Process taskkill.exe -ArgumentList "/PID $id /T /F" -WindowStyle Hidden -Wait
        }
    }
    Start-Sleep -Seconds 2
}

$alive = Get-AliveIds $serverIds
if ($alive.Count -gt 0) {
    Write-Host "Serveur toujours actif: PID $($alive -join ', ')" -ForegroundColor Red
    exit 1
}

Remove-Item -LiteralPath $PidPath -Force
Write-Host "Serveur stoppe: PID $($serverIds -join ', ')" -ForegroundColor Green
