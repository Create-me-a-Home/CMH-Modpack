param(
    [string]$PackDir = ".",
    [string]$Password = "cmh-local-benchmark"
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$ScriptsDir = $PSScriptRoot
$ReportsDir = Join-Path $PackDir "test-reports"
if (-not (Test-Path $ReportsDir)) {
    New-Item -ItemType Directory -Path $ReportsDir | Out-Null
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$out = Join-Path $ReportsDir "rcon-smoke-$stamp.md"
$commands = @(
    "list",
    "datapack list enabled",
    "locate structure minecraft:shipwreck",
    "locate structure minecraft:village_plains",
    "locate biome minecraft:river"
)

$rows = New-Object System.Collections.Generic.List[string]
$rows.Add("# CMH RCON smoke $stamp") | Out-Null
$rows.Add("") | Out-Null
$ok = $true
foreach ($command in $commands) {
    $rows.Add("## $command") | Out-Null
    try {
        $response = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ScriptsDir "invoke-minecraft-rcon.ps1") -Password $Password -RconCommand $command
        if ($LASTEXITCODE -ne 0) {
            throw "RCON command failed with exit code $LASTEXITCODE."
        }
        $text = ($response | Out-String).Trim()
        if (-not $text) { $text = "(empty response)" }
        if ($text -eq "(empty response)") {
            $rows.Add("WARN") | Out-Null
        }
        else {
            $rows.Add("PASS") | Out-Null
        }
        $rows.Add('```') | Out-Null
        $rows.Add($text) | Out-Null
        $rows.Add('```') | Out-Null
    }
    catch {
        $ok = $false
        $rows.Add("FAIL") | Out-Null
        $rows.Add('```') | Out-Null
        $rows.Add($_.Exception.Message) | Out-Null
        $rows.Add('```') | Out-Null
    }
    $rows.Add("") | Out-Null
}

$content = $rows -join "`n"
Set-Content -LiteralPath $out -Value $content -Encoding UTF8
Write-Host "RCON smoke report: $out"
if (-not $ok) { exit 1 }
