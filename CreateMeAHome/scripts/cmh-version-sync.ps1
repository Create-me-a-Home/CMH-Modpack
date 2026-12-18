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

$bcc = Get-Content -LiteralPath $bccPath -Raw | ConvertFrom-Json
$bcc.modpackName = $name
$bcc.modpackVersion = $version
# No BOM: Windows PowerShell's Set-Content -Encoding UTF8 adds one, which Java JSON readers often reject.
[IO.File]::WriteAllText($bccPath, ($bcc | ConvertTo-Json -Depth 10) + "`r`n", (New-Object System.Text.UTF8Encoding $false))

$nmpvc = Get-Content -LiteralPath $nmpvcPath -Raw
if ($nmpvc -notmatch '(?m)^modpack-versions\s*=\s*"[^"]*"') { throw "modpack-versions introuvable dans $nmpvcPath" }
$nmpvc = [regex]::Replace($nmpvc, '(?m)^(modpack-versions\s*=\s*)"[^"]*"', { param($m) $m.Groups[1].Value + '"' + $version + '"' })
[IO.File]::WriteAllText($nmpvcPath, $nmpvc, (New-Object System.Text.UTF8Encoding $false))

Write-Host "Version synchronisee: $name $version"
