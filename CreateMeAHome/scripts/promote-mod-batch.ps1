# promote-mod-batch.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\promote-mod-batch.ps1 -BatchName client-qol-01 -Slugs appleskin,chat-heads
#
# Deplace des metafichiers depuis mods-disabled vers mods/ pour une reintegration testable.

param(
    [Parameter(Mandatory = $true)]
    [string]$BatchName,
    [Parameter(Mandatory = $true)]
    [string[]]$Slugs,
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ModsDir = Join-Path $PackDir "mods"
$DisabledDir = Join-Path $PackDir "mods-disabled"
$ReportsDir = Join-Path $PackDir "test-reports"
$Slugs = @($Slugs | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() } | Where-Object { $_ })

if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

$moved = New-Object System.Collections.Generic.List[object]
$missing = New-Object System.Collections.Generic.List[string]

foreach ($slug in $Slugs) {
    $target = Join-Path $ModsDir "$slug.pw.toml"
    if (Test-Path $target) {
        Write-Host "Deja actif: $slug" -ForegroundColor Yellow
        continue
    }

    $source = Get-ChildItem $DisabledDir -Recurse -File -Filter "$slug.pw.toml" -ErrorAction SilentlyContinue |
        Sort-Object FullName |
        Select-Object -First 1

    if (-not $source) {
        $missing.Add($slug) | Out-Null
        continue
    }

    Move-Item -LiteralPath $source.FullName -Destination $target
    $moved.Add([pscustomobject]@{
        slug = $slug
        from = $source.FullName.Substring($PackDir.Length + 1)
        to = "mods\$slug.pw.toml"
    }) | Out-Null
    Write-Host "Active: $slug" -ForegroundColor Green
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportPath = Join-Path $ReportsDir "promote-$BatchName-$stamp.csv"
$moved | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $reportPath

if ($missing.Count -gt 0) {
    Write-Host "Introuvables:" -ForegroundColor Red
    $missing | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

Write-Host "Rapport: $reportPath" -ForegroundColor Green
Write-Host "Promus: $($moved.Count)"
