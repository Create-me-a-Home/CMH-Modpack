param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$packToml = Join-Path $PackDir "pack.toml"
$bccPath = Join-Path $PackDir "config/bcc.json"
$nmpvcPath = Join-Path $PackDir "config/nmpvc-common.toml"

function Get-PackTomlValue($Path, $Key) {
    $match = Select-String -LiteralPath $Path -Pattern ("(?m)^{0}\s*=\s*`"([^`"]+)`"" -f [regex]::Escape($Key)) | Select-Object -First 1
    if (-not $match) { throw "Valeur $Key introuvable dans $Path" }
    return $match.Matches[0].Groups[1].Value
}

$name = Get-PackTomlValue $packToml "name"
$version = Get-PackTomlValue $packToml "version"
$nmpvcVersion = Get-PackTomlValue $nmpvcPath "modpack-versions"
$bcc = Get-Content -LiteralPath $bccPath -Raw | ConvertFrom-Json
$errors = New-Object System.Collections.Generic.List[string]

if ($bcc.modpackName -ne $name) {
    $errors.Add("BCC modpackName='$($bcc.modpackName)' attendu '$name'") | Out-Null
}
if ($bcc.modpackVersion -ne $version) {
    $errors.Add("BCC modpackVersion='$($bcc.modpackVersion)' attendu '$version'") | Out-Null
}

if ($nmpvcVersion -ne $version) {
    $errors.Add("NMPVC modpack-versions='$nmpvcVersion' attendu '$version'") | Out-Null
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "Version OK: $name $version"
