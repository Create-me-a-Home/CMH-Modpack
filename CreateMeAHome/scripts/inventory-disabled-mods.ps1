# inventory-disabled-mods.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\inventory-disabled-mods.ps1
#
# Produit un inventaire des mods desactives pour planifier une reintegration par lots.

param(
    [string]$PackDir = ".",
    [string]$OutCsv = ".\test-reports\disabled-mods-inventory.csv",
    [string]$OutMd = ".\test-reports\disabled-mods-inventory.md"
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$DisabledDir = Join-Path $PackDir "mods-disabled"
$OutCsv = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutCsv)
$OutMd = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutMd)

function Get-TomlValue($Path, $Key) {
    $match = Select-String -Path $Path -Pattern ("^\s*" + [regex]::Escape($Key) + "\s*=\s*`"([^`"]+)`"") | Select-Object -First 1
    if ($match) {
        return $match.Matches[0].Groups[1].Value
    }
    return $null
}

function Get-RiskTags($Slug, $Name, $Side, $Bucket) {
    $text = "$Slug $Name".ToLowerInvariant()
    $tags = New-Object System.Collections.Generic.List[string]

    if ($Bucket -eq "99-known-bad") { $tags.Add("known-bad") | Out-Null }
    if ($Bucket -eq "01-warnings") { $tags.Add("warning-isolated") | Out-Null }
    if ($Side -eq "client") { $tags.Add("client-only") | Out-Null }
    if ($Side -eq "server") { $tags.Add("server-only") | Out-Null }
    if ($text -match 'create|flywheel') { $tags.Add("create-stack") | Out-Null }
    if ($text -match 'world|biome|terrain|structure|dungeon|village|tower|nether|end|incendium|tectonic|terrablender|bclib|betterend|betternether|regions|repurposed') { $tags.Add("worldgen") | Out-Null }
    if ($text -match 'emi|jei|jade|recipe|loot|enchant') { $tags.Add("ui-recipe") | Out-Null }
    if ($text -match 'sodium|iris|shader|continuity|dynamiclights|visual|camera|screenshot|skin|animation|sound|ambientsounds|fabrishot|modmenu') { $tags.Add("client-visual") | Out-Null }
    if ($text -match 'farm|delight|brewery|vinery|bakery|candlelight|beachparty|meadow|herbal|food|crop') { $tags.Add("food-farming") | Out-Null }
    if ($text -match 'storage|backpack|chest|inventory|sort|trash|stack') { $tags.Add("inventory-storage") | Out-Null }
    if ($text -match 'voice|open-parties|claims|chunk-loader|server|spark|kubejs|paxi|datapack|simple-datapacks') { $tags.Add("server-system") | Out-Null }
    if ($text -match 'library|lib|api|core|cloth|architectury|balm|collective|resourceful|supermartijn|owo|yacl|trinkets|gecko|azure|moonlight|terrablender|bclib') { $tags.Add("library") | Out-Null }

    if ($tags.Count -eq 0) { $tags.Add("content") | Out-Null }
    return ($tags | Sort-Object -Unique) -join ","
}

$items = @()
foreach ($file in Get-ChildItem $DisabledDir -Recurse -File -Filter "*.pw.toml" | Sort-Object FullName) {
    $bucket = Split-Path (Split-Path $file.FullName -Parent) -Leaf
    $slug = $file.BaseName -replace '\.pw$', ''
    $name = Get-TomlValue $file.FullName "name"
    $filename = Get-TomlValue $file.FullName "filename"
    $side = Get-TomlValue $file.FullName "side"
    $modId = Get-TomlValue $file.FullName "mod-id"
    $tags = Get-RiskTags $slug $name $side $bucket

    $items += [pscustomobject]@{
        bucket = $bucket
        slug = $slug
        name = $name
        side = $side
        filename = $filename
        mod_id = $modId
        tags = $tags
        path = $file.FullName.Substring($PackDir.Length + 1)
    }
}

$parent = Split-Path -Parent $OutCsv
if ($parent -and (-not (Test-Path $parent))) {
    New-Item -ItemType Directory -Path $parent | Out-Null
}

$items | Export-Csv -NoTypeInformation -Encoding UTF8 -LiteralPath $OutCsv

$md = New-Object System.Collections.Generic.List[string]
$md.Add("# Inventaire des mods desactives") | Out-Null
$md.Add("") | Out-Null
$md.Add("Generated: $(Get-Date -Format s)") | Out-Null
$md.Add("") | Out-Null
$md.Add("## Synthese") | Out-Null
$md.Add("") | Out-Null
$md.Add("- Total: $($items.Count)") | Out-Null
foreach ($g in ($items | Group-Object bucket | Sort-Object Name)) {
    $md.Add(("- Bucket ``{0}``: {1}" -f $g.Name, $g.Count)) | Out-Null
}
foreach ($g in ($items | Group-Object side | Sort-Object Name)) {
    $name = if ($g.Name) { $g.Name } else { "unknown" }
    $md.Add(("- Side ``{0}``: {1}" -f $name, $g.Count)) | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Tags") | Out-Null
$md.Add("") | Out-Null
$tagRows = @()
foreach ($item in $items) {
    foreach ($tag in ($item.tags -split ",")) {
        $tagRows += [pscustomobject]@{ tag = $tag; slug = $item.slug }
    }
}
foreach ($g in ($tagRows | Group-Object tag | Sort-Object Count -Descending)) {
    $md.Add(("- ``{0}``: {1}" -f $g.Name, $g.Count)) | Out-Null
}
$md.Add("") | Out-Null
$md.Add("## Candidats faible risque") | Out-Null
$md.Add("") | Out-Null
$lowRisk = @($items |
    Where-Object { $_.bucket -eq "00-all-disabled" -and $_.tags -match 'client-only|client-visual|ui-recipe' -and $_.tags -notmatch 'known-bad|create-stack|worldgen|server-system' } |
    Sort-Object slug |
    Select-Object -First 80)
foreach ($item in $lowRisk) {
    $md.Add(("- ``{0}`` [{1}] {2}" -f $item.slug, $item.side, $item.tags)) | Out-Null
}

Set-Content -LiteralPath $OutMd -Value $md

Write-Host "Inventaire: $OutCsv" -ForegroundColor Green
Write-Host "Rapport: $OutMd" -ForegroundColor Green
Write-Host "Total desactives: $($items.Count)"
