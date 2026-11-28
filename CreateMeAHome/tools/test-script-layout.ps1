# test-script-layout.ps1

$ErrorActionPreference = "Stop"

$PackDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ScriptsDir = Join-Path $PackDir "scripts"
$publicWrappers = @("START.ps1", "STOP.ps1", "STATUS.ps1", "LOGS.ps1")
$internalScripts = @(
    "analyze-minecraft-log.ps1",
    "assert-release-state.ps1",
    "check-client-runtime.ps1",
    "check-runtime-status.ps1",
    "cmh-economy-audit.ps1",
    "cmh-quest-semantics.ps1",
    "cmh-registry-validate.ps1",
    "cmh-source-runtime-sync.ps1",
    "collect-performance-hardware.ps1",
    "compat-check.ps1",
    "inventory-disabled-mods.ps1",
    "invoke-minecraft-rcon.ps1",
    "launch-client-direct.ps1",
    "launch-latest-client.ps1",
    "open-ftb-quests-editor.ps1",
    "packwiz-pillar-tester.ps1",
    "performance-benchmark.ps1",
    "promote-mod-batch.ps1",
    "quick-test.ps1",
    "rebuild-from-target-list.ps1",
    "run-client-server-smoke.ps1",
    "run-release-tests.ps1",
    "setup-compat-runtime.ps1",
    "stabilize-pack.ps1",
    "start-compat-server.ps1",
    "start-performance-benchmark-session.ps1",
    "stop-compat-server.ps1",
    "stop-performance-benchmark-session.ps1",
    "sync-client-profile.ps1",
    "update-mod-inventory.ps1"
)

foreach ($name in $publicWrappers) {
    $path = Join-Path $PackDir $name
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Wrapper public manquant: $name"
    }
    $content = Get-Content -LiteralPath $path -Raw
    if ($content -notmatch [regex]::Escape("scripts")) {
        throw "Wrapper public sans delegation scripts/: $name"
    }
}

foreach ($name in $internalScripts) {
    if (Test-Path -LiteralPath (Join-Path $PackDir $name)) {
        throw "Script interne encore a la racine: $name"
    }
    if (-not (Test-Path -LiteralPath (Join-Path $ScriptsDir $name))) {
        throw "Script interne manquant dans scripts/: $name"
    }
}

$scriptFiles = Get-ChildItem -LiteralPath $ScriptsDir -Filter "*.ps1" -File -ErrorAction SilentlyContinue
foreach ($script in $scriptFiles) {
    $text = Get-Content -LiteralPath $script.FullName -Raw
    if ($text -match 'Join-Path\s+\$PackDir\s+"(?:analyze|assert|check|collect|compat|export|inventory|invoke|launch|open|packwiz|performance|promote|quick|rebuild|run|setup|stabilize|start|stop|sync|update)[^"]+\.ps1"') {
        throw "Reference de script non migree vers scripts/: $($script.Name)"
    }
}

Write-Host "script layout ok"
