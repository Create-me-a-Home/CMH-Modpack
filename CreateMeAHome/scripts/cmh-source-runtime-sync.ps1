param(
    [string]$PackDir = ".",
    [string]$RuntimeDir = "test-profiles/server-current"
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$RuntimeDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RuntimeDir)
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportsDir = Join-Path $PackDir "test-reports"
if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

$Json = Join-Path $ReportsDir "source-runtime-sync-$Stamp.json"
$Md = Join-Path $ReportsDir "source-runtime-sync-$Stamp.md"
$Tool = Join-Path $PackDir "tools\cmh_source_runtime_sync.py"

python $Tool --pack-dir $PackDir --runtime-dir $RuntimeDir --out-json $Json --out-md $Md
if ($LASTEXITCODE -ne 0) {
    Write-Host "Sync report: $Md" -ForegroundColor Yellow
    exit $LASTEXITCODE
}

Write-Host "Sync report: $Md" -ForegroundColor Green
