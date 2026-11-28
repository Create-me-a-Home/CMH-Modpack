param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$packToml = Join-Path $PackDir "pack.toml"
$bccPath = Join-Path $PackDir "config/bcc.json"

function Get-PackTomlValue($Path, $Key) {
    $match = Select-String -LiteralPath $Path -Pattern ("(?m)^{0}\s*=\s*`"([^`"]+)`"" -f [regex]::Escape($Key)) | Select-Object -First 1
    if (-not $match) { throw "Valeur $Key introuvable dans $Path" }
    return $match.Matches[0].Groups[1].Value
}

$name = Get-PackTomlValue $packToml "name"
$version = Get-PackTomlValue $packToml "version"

$bcc = Get-Content -LiteralPath $bccPath -Raw | ConvertFrom-Json
$bcc.modpackName = $name
$bcc.modpackVersion = $version
$bcc | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $bccPath -Encoding UTF8

Write-Host "Version synchronisee: $name $version"
