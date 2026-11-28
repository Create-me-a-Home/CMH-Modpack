param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$globalPacks = Join-Path $PackDir "config/global_packs.toml"
$yosbr = Join-Path $PackDir "config/yosbr/options.txt"
$paxi = Join-Path $PackDir "config/paxi"
$errors = New-Object System.Collections.Generic.List[string]

function Add-Error($Message) {
    $script:errors.Add($Message) | Out-Null
}

$globalText = Get-Content -LiteralPath $globalPacks -Raw
if ($globalText -notmatch '(?m)^config_version\s*=\s*4\s*$') {
    Add-Error "Global Packs doit etre en config_version = 4."
}

$required = New-Object System.Collections.Generic.List[string]
$inResourcePacks = $false
$inRequired = $false
foreach ($line in ($globalText -split "\r?\n")) {
    if ($line -match '^\s*\[resourcepacks\]\s*$') {
        $inResourcePacks = $true
        continue
    }
    if ($line -match '^\s*\[' -and $line -notmatch '^\s*\[resourcepacks\]\s*$') {
        $inResourcePacks = $false
        $inRequired = $false
    }
    if ($inResourcePacks -and $line -match '^\s*required\s*=\s*\[\s*$') {
        $inRequired = $true
        continue
    }
    if ($inRequired -and $line -match '^\s*\]\s*$') {
        $inRequired = $false
        continue
    }
    if ($inRequired) {
        $match = [regex]::Match($line, '"([^"]+)"')
        if ($match.Success) {
            $required.Add($match.Groups[1].Value) | Out-Null
        }
    }
}
if ($required.Count -eq 0) {
    Add-Error "Section [resourcepacks].required introuvable."
}

if ($required.Count -eq 0 -or $required[$required.Count - 1] -ne "resourcepacks/Create Me a Home Overrides") {
    Add-Error "Create Me a Home Overrides doit etre la derniere entree resourcepacks.required pour apparaitre en priorite maximale dans Minecraft."
}

$duplicates = @($required | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
if ($duplicates.Count -gt 0) {
    Add-Error "Entrees Global Packs dupliquees: $($duplicates -join ', ')"
}

function Assert-Before($LowerPriority, $HigherPriority) {
    $lowerIndex = $required.IndexOf($LowerPriority)
    $higherIndex = $required.IndexOf($HigherPriority)
    if ($lowerIndex -lt 0 -or $higherIndex -lt 0) {
        Add-Error "Ordre resource packs impossible a verifier: $LowerPriority / $HigherPriority"
    }
    elseif ($lowerIndex -ge $higherIndex) {
        Add-Error "$HigherPriority doit etre apres $LowerPriority dans required pour avoir une priorite plus haute en jeu."
    }
}

Assert-Before "resourcepacks/FreshAnimations_v1.11.2_1.20+.zip" "resourcepacks/FA+All_Extensions-v1.10.1.zip"
Assert-Before "resourcepacks/FA+All_Extensions-v1.10.1.zip" "resourcepacks/FA+Player-v1.1.zip"
Assert-Before "resourcepacks/FA+Player-v1.1.zip" "resourcepacks/Freshly Modded 3.0.5.zip"
Assert-Before "resourcepacks/FA+Player-v1.1.zip" "resourcepacks/FreshCompats_v1.6.zip"
Assert-Before "resourcepacks/Better_Cats_V0.09.zip" "resourcepacks/Fresh Better Cats v1.0 1.21.zip"
Assert-Before "resourcepacks/Cube-ish Buckets (1.1.1).zip" "resourcepacks/Cube-ish Buckets Compats.zip"

if ($required -contains "resourcepacks/DetailedAnimationsReworked - V1.15.zip") {
    Add-Error "Detailed Animations ne doit plus etre active: Fresh Animations Player Extension est le pack joueur principal."
}

foreach ($entry in $required) {
    $target = Join-Path $PackDir $entry
    $existsInSource = Test-Path -LiteralPath $target
    if (-not $existsInSource -and $entry -like "resourcepacks/*") {
        $fileName = Split-Path $entry -Leaf
        $metafileMatch = @(Get-ChildItem -LiteralPath (Join-Path $PackDir "resourcepacks") -Filter "*.pw.toml" -File | Where-Object {
            (Get-Content -LiteralPath $_.FullName -Raw) -match ('(?m)^filename\s*=\s*"' + [regex]::Escape($fileName) + '"')
        })
        $existsInSource = $metafileMatch.Count -gt 0
    }
    if (-not $existsInSource) {
        Add-Error "Chemin Global Packs introuvable: $entry"
    }
}

$datapacksMatch = [regex]::Match($globalText, '(?s)\[datapacks\](.*?)(\n\[|$)')
if ($datapacksMatch.Success -and $datapacksMatch.Groups[1].Value -match 'resourcepacks/') {
    Add-Error "Global Packs ne doit pas traiter resourcepacks/ comme datapack."
}

$yosbrText = Get-Content -LiteralPath $yosbr -Raw
if ($yosbrText -match '(?m)^(resourcePacks|incompatibleResourcePacks):') {
    Add-Error "YOSBR contient encore resourcePacks ou incompatibleResourcePacks."
}

if (Test-Path -LiteralPath $paxi) {
    $paxiResourcePacks = @(Get-ChildItem -LiteralPath $paxi -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
        $_.FullName -match '\\resourcepacks\\'
    })
    if ($paxiResourcePacks.Count -gt 0) {
        Add-Error "Paxi contient des resource packs: $($paxiResourcePacks.FullName -join ', ')"
    }
}

$moonsu = Test-Path -LiteralPath (Join-Path $PackDir "resourcepacks/better-gui-for-toms-simple-storage.pw.toml")
$toms = Test-Path -LiteralPath (Join-Path $PackDir "resourcepacks/toms-create-storage.pw.toml")
if ($moonsu -and $toms) {
    Add-Error "Deux packs GUI Tom's concurrents sont encore presents."
}
if (-not $toms) {
    Add-Error "Tom's Create Storage doit rester present."
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "Resource packs OK: $($required.Count) entrees Global Packs."
