# update-mod-inventory.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\update-mod-inventory.ps1
#
# Genere une vue a jour des mods actifs et desactives depuis les fichiers Packwiz et jars locaux.

param(
    [string]$PackDir = ".",
    [string]$OutMd = "",
    [string]$OutCsv = "",
    [string]$ValidatedLabel = ""
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
if (-not $OutMd) {
    $OutMd = Join-Path $PackDir "MOD_INVENTORY.md"
}
if (-not $OutCsv) {
    $OutCsv = Join-Path $PackDir "test-reports\mod-inventory.csv"
}
$OutMd = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutMd)
$OutCsv = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutCsv)

function Get-TomlValue($Path, $Key) {
    $match = Select-String -Path $Path -Pattern ("^\s*" + [regex]::Escape($Key) + "\s*=\s*`"([^`"]+)`"") | Select-Object -First 1
    if ($match) {
        return $match.Matches[0].Groups[1].Value
    }
    return ""
}

function Read-ModMeta($File, $State, $Bucket) {
    $slug = $File.BaseName -replace '\.pw$', ''
    [pscustomobject]@{
        state = $State
        bucket = $Bucket
        slug = $slug
        name = Get-TomlValue $File.FullName "name"
        side = Get-TomlValue $File.FullName "side"
        filename = Get-TomlValue $File.FullName "filename"
        project_id = Get-TomlValue $File.FullName "mod-id"
        path = $File.FullName.Substring($PackDir.Length + 1)
    }
}

$items = @()
$activeDir = Join-Path $PackDir "mods"
if (Test-Path $activeDir) {
    $items += Get-ChildItem $activeDir -File -Filter "*.pw.toml" |
        Sort-Object Name |
        ForEach-Object { Read-ModMeta $_ "active" "mods" }

    $items += Get-ChildItem $activeDir -File -Filter "*.jar" |
        Sort-Object Name |
        ForEach-Object {
            [pscustomobject]@{
                state = "active"
                bucket = "mods"
                slug = [IO.Path]::GetFileNameWithoutExtension($_.Name)
                name = [IO.Path]::GetFileNameWithoutExtension($_.Name)
                side = "both"
                filename = $_.Name
                project_id = ""
                path = $_.FullName.Substring($PackDir.Length + 1)
            }
        }
}

$disabledDir = Join-Path $PackDir "mods-disabled"
if (Test-Path $disabledDir) {
    $items += Get-ChildItem $disabledDir -Recurse -File -Filter "*.pw.toml" |
        Sort-Object FullName |
        ForEach-Object {
            $bucket = Split-Path (Split-Path $_.FullName -Parent) -Leaf
            Read-ModMeta $_ "disabled" $bucket
        }
}

foreach ($outPath in @($OutMd, $OutCsv)) {
    $parent = Split-Path -Parent $outPath
    if ($parent -and (-not (Test-Path $parent))) {
        New-Item -ItemType Directory -Path $parent | Out-Null
    }
}

$items | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $OutCsv

$active = @($items | Where-Object state -eq "active")
$disabled = @($items | Where-Object state -eq "disabled")
$stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$label = if ($ValidatedLabel) { $ValidatedLabel } else { "non precise" }

$md = New-Object System.Collections.Generic.List[string]
$md.Add("# Create Me a Home - inventaire des mods") | Out-Null
$md.Add("") | Out-Null
$md.Add("- Mis a jour: $stamp") | Out-Null
$md.Add("- Palier valide indique: $label") | Out-Null
$md.Add("- Actifs: $($active.Count)") | Out-Null
$md.Add("- Desactives: $($disabled.Count)") | Out-Null
$md.Add("- CSV: ``test-reports/mod-inventory.csv``") | Out-Null
$md.Add("") | Out-Null
$md.Add("## Actifs") | Out-Null
$md.Add("") | Out-Null
foreach ($item in $active) {
    $display = if ($item.name) { $item.name } else { $item.slug }
    $side = if ($item.side) { $item.side } else { "unknown" }
    $md.Add(("- ``{0}`` [{1}] {2}" -f $item.slug, $side, $display)) | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Desactives") | Out-Null
$md.Add("") | Out-Null
foreach ($group in ($disabled | Group-Object bucket | Sort-Object Name)) {
    $md.Add("### $($group.Name)") | Out-Null
    $md.Add("") | Out-Null
    foreach ($item in ($group.Group | Sort-Object slug)) {
        $display = if ($item.name) { $item.name } else { $item.slug }
        $side = if ($item.side) { $item.side } else { "unknown" }
        $md.Add(("- ``{0}`` [{1}] {2}" -f $item.slug, $side, $display)) | Out-Null
    }
    $md.Add("") | Out-Null
}

Set-Content -LiteralPath $OutMd -Encoding UTF8 -Value $md

Write-Host "Inventaire Markdown: $OutMd" -ForegroundColor Green
Write-Host "Inventaire CSV: $OutCsv" -ForegroundColor Green
Write-Host "Actifs: $($active.Count)"
Write-Host "Desactives: $($disabled.Count)"
