param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportsDir = Join-Path $PackDir "test-reports"
if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

$Json = Join-Path $ReportsDir "economy-audit-$Stamp.json"
$Md = Join-Path $ReportsDir "economy-audit-$Stamp.md"
$Tool = Join-Path $PackDir "tools\cmh_economy_audit.py"

python $Tool --pack-dir $PackDir --out-json $Json --out-md $Md
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "Economy audit report: $Md" -ForegroundColor Green
