$ErrorActionPreference = "Stop"

$tipsDir = Join-Path $PSScriptRoot "..\resourcepacks\Create Me a Home Overrides\assets\cmh_tips\tips"
foreach ($path in Get-ChildItem -LiteralPath $tipsDir -Filter "*.json" -File) {
    $raw = [System.IO.File]::ReadAllText($path.FullName)
    $updated = $raw.Replace('"text": "Astuce"', '"translate": "cmh_tips.title"')
    if ($updated -ne $raw) {
        [System.IO.File]::WriteAllText($path.FullName, $updated, [System.Text.UTF8Encoding]::new($false))
    }
}

$configPath = Join-Path $PSScriptRoot "..\config\tips.json"
$rawConfig = [System.IO.File]::ReadAllText($configPath)
$updatedConfig = $rawConfig.Replace('"text": "Astuce"', '"translate": "cmh_tips.title"')
[System.IO.File]::WriteAllText($configPath, $updatedConfig, [System.Text.UTF8Encoding]::new($false))
