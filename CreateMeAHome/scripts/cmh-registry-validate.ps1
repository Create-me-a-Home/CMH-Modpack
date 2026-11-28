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

$Json = Join-Path $ReportsDir "registry-validation-$Stamp.json"
$Md = Join-Path $ReportsDir "registry-validation-$Stamp.md"
$Tool = Join-Path $PackDir "tools\cmh_registry_validate.py"

python $Tool --pack-dir $PackDir --out-json $Json --out-md $Md
if ($LASTEXITCODE -ne 0) {
    Write-Host "Registry report: $Md" -ForegroundColor Yellow
    exit $LASTEXITCODE
}

Write-Host "Registry report: $Md" -ForegroundColor Green
