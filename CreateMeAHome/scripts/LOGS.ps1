# LOGS.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\LOGS.ps1
#   powershell -ExecutionPolicy Bypass -File .\LOGS.ps1 -Tail 200
#   powershell -ExecutionPolicy Bypass -File .\LOGS.ps1 -Follow

param(
    [int]$Tail = 120,
    [switch]$Follow
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

function Get-LatestLog([string]$Dir, [string]$Filter) {
    Get-ChildItem -LiteralPath $Dir -File -Filter $Filter -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

function Show-Log([string]$Title, [string]$Path) {
    Write-Host ""
    Write-Host "=== $Title ===" -ForegroundColor Cyan
    if (-not $Path -or -not (Test-Path $Path)) {
        Write-Host "Log introuvable." -ForegroundColor Yellow
        return
    }

    Write-Host $Path -ForegroundColor DarkGray
    if ($Follow) {
        Get-Content -LiteralPath $Path -Tail $Tail -Wait
    } else {
        Get-Content -LiteralPath $Path -Tail $Tail
    }
}

$backendLog = Get-LatestLog -Dir (Join-Path $Root "test-profiles\server-current\logs") -Filter "server-*.out.log"

Show-Log -Title "Backend Fabric direct" -Path $backendLog.FullName
