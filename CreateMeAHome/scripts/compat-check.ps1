# compat-check.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\compat-check.ps1
#
# Verifie les erreurs faciles a detecter avant export/test du modpack.

param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$PackDir = (Resolve-Path $PackDir).Path
$ModsDir = Join-Path $PackDir "mods"
$DisabledDir = Join-Path $PackDir "mods-disabled"
$IndexPath = Join-Path $PackDir "index.toml"
$PackPath = Join-Path $PackDir "pack.toml"
$TargetListPath = Join-Path $PackDir "mods.txt"

$issues = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]

function Add-Issue($Message) {
    $issues.Add($Message) | Out-Null
}

function Add-Warning($Message) {
    $warnings.Add($Message) | Out-Null
}

# Resource packs expose entries under assets as namespaces. Invalid entries can
# make a resource reload hang before the sound manager finishes preparing.
$ResourcePacksDir = Join-Path $PackDir "resourcepacks"
if (Test-Path -LiteralPath $ResourcePacksDir) {
    foreach ($pack in Get-ChildItem -LiteralPath $ResourcePacksDir -Directory) {
        $assets = Join-Path $pack.FullName "assets"
        if (-not (Test-Path -LiteralPath $assets -PathType Container)) { continue }
        foreach ($entry in Get-ChildItem -LiteralPath $assets -Force) {
            if (-not $entry.PSIsContainer -or $entry.Name -cnotmatch '^[a-z0-9_.-]+$') {
                Add-Issue "Entree de namespace invalide dans $($pack.Name)/assets: $($entry.Name)"
            }
        }
    }
}

function Get-TomlValue($Path, $Key) {
    $match = Select-String -Path $Path -Pattern ("^\s*" + [regex]::Escape($Key) + "\s*=\s*`"([^`"]+)`"") | Select-Object -First 1
    if ($match) {
        return $match.Matches[0].Groups[1].Value
    }
    return $null
}

function Get-SlugFromUrl($Url) {
    if ($Url -notmatch '^https?://') {
        return $null
    }

    $clean = ($Url -split '[?#]')[0].TrimEnd("/")
    return ($clean -split "/")[-1]
}

function ConvertTo-Array($Value) {
    if ($null -eq $Value) {
        return @()
    }
    if ($Value -is [System.Array]) {
        return @($Value)
    }
    return @($Value)
}

function Test-PlacedBlockCriterion($Criterion, [string]$BlockId) {
    if ($Criterion.trigger -ne "minecraft:placed_block") {
        return $false
    }
    if ($Criterion.conditions.block -eq $BlockId) {
        return $true
    }
    $locationBlocks = ConvertTo-Array $Criterion.conditions.location.block.blocks
    return $locationBlocks -contains $BlockId
}

function Test-CustomStatCriterion($Criterion, [string]$StatId) {
    if ($Criterion.trigger -ne "minecraft:custom") {
        return $false
    }
    return $Criterion.conditions.stat -eq $StatId
}

function Test-StartedRidingEntityCriterion($Criterion, [string]$EntityType) {
    if ($Criterion.trigger -ne "minecraft:started_riding") {
        return $false
    }
    return $Criterion.conditions.player.vehicle.type -eq $EntityType
}

$EmberQuestsDir = Join-Path $PackDir "config\embersquesting\books\main\chapters"

# Ember's Questing quest "<chapter>/<name>", or $null.
function Get-EmberQuest([string]$QuestId) {
    $questPath = Join-Path $EmberQuestsDir (($QuestId -replace '/', '\') + ".json")
    if (-not (Test-Path -LiteralPath $questPath)) {
        return $null
    }
    return Get-Content -LiteralPath $questPath -Raw | ConvertFrom-Json
}

function Test-EmberQuestDependsOn($Quest, [string]$QuestId) {
    return (ConvertTo-Array $Quest.deps.all) -contains $QuestId
}

function Test-AdvancementHasPlacedBlock($Path, [string]$BlockId, [string]$Label, [string]$QuestId) {
    # A quest renamed to .json.disabled is out of the book: nothing to validate.
    if ($QuestId -and (Test-Path -LiteralPath (Join-Path $EmberQuestsDir (($QuestId -replace '/', '\') + ".json.disabled")))) {
        return
    }
    if (-not (Test-Path -LiteralPath $Path)) {
        Add-Issue "Advancement CMH introuvable pour controle ${Label}: $Path"
        return
    }

    try {
        $advancement = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
        $hasCriterion = $false
        foreach ($criterion in $advancement.criteria.PSObject.Properties.Value) {
            if (Test-PlacedBlockCriterion $criterion $BlockId) {
                $hasCriterion = $true
            }
        }
        # A manual advancement (no criterion) is replaced by an Ember's Questing quest: that quest must place the block.
        if (-not $hasCriterion -and $QuestId) {
            $quest = Get-EmberQuest $QuestId
            if ($quest) {
                foreach ($task in (ConvertTo-Array $quest.tasks)) {
                    if ($task.type -eq "place_block" -and $task.block -eq $BlockId) {
                        $hasCriterion = $true
                    }
                }
            }
        }
        if (-not $hasCriterion) {
            Add-Issue "${Label} doit etre valide par la pose de $BlockId, pas par la simple possession d'un item."
        }
    }
    catch {
        Add-Issue "JSON advancement CMH invalide pour ${Label}: $($_.Exception.Message)"
    }
}

function Test-AdvancementHasCustomStat($Path, [string]$StatId, [string]$Label) {
    if (-not (Test-Path -LiteralPath $Path)) {
        Add-Issue "Advancement CMH introuvable pour controle ${Label}: $Path"
        return
    }

    try {
        $advancement = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
        $hasCriterion = $false
        foreach ($criterion in $advancement.criteria.PSObject.Properties.Value) {
            if (Test-CustomStatCriterion $criterion $StatId) {
                $hasCriterion = $true
            }
        }
        if (-not $hasCriterion) {
            Add-Issue "${Label} doit etre valide par la stat vanilla $StatId."
        }
    }
    catch {
        Add-Issue "JSON advancement CMH invalide pour ${Label}: $($_.Exception.Message)"
    }
}

function Test-AdvancementHasStartedRidingEntity($Path, [string]$EntityType, [string]$Label) {
    if (-not (Test-Path -LiteralPath $Path)) {
        Add-Issue "Advancement CMH introuvable pour controle ${Label}: $Path"
        return
    }

    try {
        $advancement = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
        $hasCriterion = $false
        foreach ($criterion in $advancement.criteria.PSObject.Properties.Value) {
            if (Test-StartedRidingEntityCriterion $criterion $EntityType) {
                $hasCriterion = $true
            }
        }
        if (-not $hasCriterion) {
            Add-Issue "${Label} doit etre valide par minecraft:started_riding sur $EntityType."
        }
    }
    catch {
        Add-Issue "JSON advancement CMH invalide pour ${Label}: $($_.Exception.Message)"
    }
}

function Get-NamespacedIds($Value) {
    $ids = New-Object System.Collections.Generic.List[string]

    if ($null -eq $Value) {
        return @()
    }

    if ($Value -is [string]) {
        if ($Value -match '^[a-z0-9_.-]+:[a-z0-9_/.-]+$') {
            $ids.Add($Value) | Out-Null
        }
        return @($ids)
    }

    if ($Value -is [System.Array]) {
        foreach ($item in $Value) {
            foreach ($id in (Get-NamespacedIds $item)) {
                $ids.Add($id) | Out-Null
            }
        }
        return @($ids)
    }

    if ($Value -is [pscustomobject]) {
        foreach ($property in $Value.PSObject.Properties) {
            foreach ($id in (Get-NamespacedIds $property.Value)) {
                $ids.Add($id) | Out-Null
            }
        }
    }

    return @($ids)
}

function Test-ReliableSmallShipsObjective($Objective) {
    if ($Objective.type -in @("item", "craft", "place_block")) {
        foreach ($id in (Get-NamespacedIds $Objective)) {
            if ($id -like "smallships:*") {
                return $true
            }
        }
    }

    return $false
}

Write-Host "Create Me a Home - compat check" -ForegroundColor Cyan
Write-Host "Pack: $PackDir"
Write-Host ""

if (-not (Get-Command packwiz -ErrorAction SilentlyContinue)) {
    Add-Issue "packwiz est introuvable dans le PATH."
}

if (-not (Test-Path $PackPath)) {
    Add-Issue "pack.toml est introuvable."
}

if (-not (Test-Path $ModsDir)) {
    Add-Issue "Le dossier mods/ est introuvable."
}

if (-not (Test-Path (Join-Path $PackDir ".packwizignore"))) {
    Add-Issue ".packwizignore est introuvable."
}

if ($issues.Count -eq 0) {
    $minecraft = Get-TomlValue $PackPath "minecraft"
    $fabric = Get-TomlValue $PackPath "fabric"
    $packFormat = Get-TomlValue $PackPath "pack-format"

    if ($minecraft -ne "1.20.1") {
        Add-Issue "Version Minecraft inattendue dans pack.toml: '$minecraft' au lieu de '1.20.1'."
    }

    if (-not $fabric) {
        Add-Issue "Version Fabric absente de pack.toml."
    }

    if ($packFormat -ne "packwiz:1.1.0") {
        Add-Warning "pack-format inattendu: '$packFormat'."
    }
}

$activeFiles = @()
$activeMetafiles = @()
$activeLocalJars = @()
if (Test-Path $ModsDir) {
    $activeMetafiles = @(Get-ChildItem -Path $ModsDir -File -Filter "*.pw.toml" | Sort-Object Name)
    $activeLocalJars = @(Get-ChildItem -Path $ModsDir -File -Filter "*.jar" | Sort-Object Name)
    $activeFiles = @($activeMetafiles + $activeLocalJars)
}

if ($activeFiles.Count -eq 0) {
    Add-Issue "Aucun mod actif dans mods/."
}

$allowedSides = @("client", "server", "both")
$activeSlugs = New-Object System.Collections.Generic.HashSet[string]

foreach ($file in $activeMetafiles) {
    $slug = $file.BaseName -replace '\.pw$', ''
    $null = $activeSlugs.Add($slug)

    $content = Get-Content -LiteralPath $file.FullName -Raw
    $side = Get-TomlValue $file.FullName "side"

    if (-not $side) {
        Add-Issue "$($file.Name) n'a pas de side."
    }
    elseif ($allowedSides -notcontains $side) {
        Add-Issue "$($file.Name) a un side invalide: '$side'."
    }

    if ($content -notmatch '(?m)^\[download\]') {
        Add-Issue "$($file.Name) n'a pas de section [download]."
    }

    if ($content -notmatch '(?m)^hash\s*=') {
        Add-Issue "$($file.Name) n'a pas de hash."
    }
}

foreach ($file in $activeLocalJars) {
    $slug = [IO.Path]::GetFileNameWithoutExtension($file.Name)
    $null = $activeSlugs.Add($slug)
}

$modIdToSlug = @{
    "create" = "create-fabric"
    "create_ironworks" = "create-ironworks"
    "createrailwaysnavigator" = "create-railways-navigator"
    "farmersdelight" = "farmers-delight-refabricated"
    "hybrid_aquatic" = "hybrid-aquatic"
    "immersive_aircraft" = "immersive-aircraft"
    "joshie" = "tidal-towns"
    "naturescompass" = "natures-compass"
    "repurposed_structures" = "repurposed-structures-fabric"
    "shutter" = "shutters"
    "towns_and_towers" = "towns-and-towers"
    "numismatic-overhaul" = "numismatic-overhaul"
    "railways" = "create-steam-n-rails"
    "sereneseasons" = "serene-seasons"
    "smallships" = "small-ships"
    "sophisticatedstorage" = "sophisticated-storage-(unofficial-fabric-port)"
    "spudaciousshops" = "spuds-shops"
    "vc_gliders" = "gliders"
    "via_romana" = "via-romana"
    "xercapaint" = "joy-of-painting"
}

$knownBad = @(
    "farmers-delight-fabric",
    "sodium-extras",
    "log-begone",
    "log-cleaner",
    "more-enchantment-info",
    "geckoanimfix",
    "sooty-chimneys-fabric",
    "create-power-loader-fabric",
    "create-contraption-creatures",
    "polymorphic-toms-simple-storag",
    "eldritch-end",
    "qraftys-end-villages",
    "mouse-wheelie",
    "inventory-management",
    "clientsort"
)

foreach ($slug in $knownBad) {
    if ($activeSlugs.Contains($slug)) {
        Add-Issue "Mod connu problematique actif: $slug."
    }
}

$jeiMeta = Join-Path $ModsDir "jei.pw.toml"
$emiAllowedForJeiBridge = $activeSlugs.Contains("emi") -and (Test-Path $jeiMeta) -and ((Get-Content -Raw $jeiMeta) -match '(?m)^side\s*=\s*"client"')
if ($activeSlugs.Contains("jei") -and -not $emiAllowedForJeiBridge) {
    Add-Issue "Mod connu problematique actif: jei. Autorise seulement en client avec EMI pour le bridge runtime JEI -> EMI."
}

if (Test-Path $IndexPath) {
    # CREDITS.md is shipped on purpose (.packwizignore: !/CREDITS.md).
    $polluted = Select-String -Path $IndexPath -Pattern 'mods-disabled|backup-before|exports|test-profiles|\.mrpack|\.ps1|\.md|pack-analysis|mods-list|rebuild-report|mods.txt' |
        Where-Object { $_.Line -notmatch '^file = "CREDITS\.md"$' }
    if ($polluted) {
        Add-Issue "index.toml contient des fichiers de travail exclus. Lance packwiz refresh apres correction de .packwizignore."
    }

    $indexedMods = @(Select-String -Path $IndexPath -Pattern '^file = "mods/' )
    if ($indexedMods.Count -ne $activeFiles.Count) {
        Add-Issue "index.toml reference $($indexedMods.Count) mods actifs, mais mods/ contient $($activeFiles.Count) fichiers actifs. Lance packwiz refresh."
    }
}
else {
    Add-Issue "index.toml est introuvable."
}

if (Test-Path $TargetListPath) {
    $targetSlugs = @(Get-Content $TargetListPath |
        Where-Object { $_ -match '^https?://' } |
        ForEach-Object { Get-SlugFromUrl $_ } |
        Where-Object { $_ } |
        Sort-Object -Unique)

    $localSlugs = @(Get-ChildItem -Path @($ModsDir, $DisabledDir) -Recurse -File -Filter "*.pw.toml" -ErrorAction SilentlyContinue |
        ForEach-Object { $_.BaseName -replace '\.pw$', '' } |
        Sort-Object -Unique)

    $missing = @(Compare-Object $localSlugs $targetSlugs |
        Where-Object SideIndicator -eq "=>" |
        Select-Object -ExpandProperty InputObject)

    if ($missing.Count -gt 0) {
        Add-Warning "$($missing.Count) entrees de mods.txt n'ont pas encore de metafichier local. Voir rebuild-report.txt."
    }
}
else {
    Add-Warning "mods.txt est introuvable; impossible de comparer avec la liste cible complete."
}

$economyScanRoots = @(
    (Join-Path $PackDir "config\embersquesting"),
    (Join-Path $PackDir "kubejs\data\cmh\advancements"),
    (Join-Path $PackDir "kubejs\data\bountiful")
)
$economyFiles = @()
foreach ($root in $economyScanRoots) {
    if (Test-Path -LiteralPath $root) {
        $economyFiles += @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.json")
    }
}

foreach ($file in $economyFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($content -match '"minecraft:emerald"') {
        $relative = Resolve-Path -LiteralPath $file.FullName -Relative
        Add-Issue "Reference economie vanilla detectee dans $relative. Utilise Numismatic pour les jalons et rewards economiques."
    }
}

$naturalistePool = Join-Path $PackDir "kubejs\data\bountiful\bounty_pools\cmh\naturaliste_objs.json"
if (Test-Path -LiteralPath $naturalistePool) {
    $naturalisteContent = Get-Content -LiteralPath $naturalistePool -Raw
    if ($naturalisteContent -match '"(hybrid_aquatic|aquamirae|ribbits)"') {
        Add-Issue "Le pool naturaliste Bountiful depend d'une faune non validee pour cette vague."
    }
}

$BountifulDataDir = Join-Path $PackDir "kubejs\data\bountiful"
$BountyPoolsDir = Join-Path $BountifulDataDir "bounty_pools"
$BountyDecreesDir = Join-Path $BountifulDataDir "bounty_decrees"
$knownBountyPools = New-Object System.Collections.Generic.HashSet[string]
$knownBountyDecrees = New-Object System.Collections.Generic.HashSet[string]
$bountyPoolCounts = @{}
if ((Test-Path -LiteralPath $BountyPoolsDir) -and (Test-Path -LiteralPath $BountyDecreesDir)) {
    Get-ChildItem -LiteralPath $BountyPoolsDir -Recurse -File -Filter "*.json" | ForEach-Object {
        $null = $knownBountyPools.Add($_.BaseName)
        if (-not $bountyPoolCounts.ContainsKey($_.BaseName)) {
            $bountyPoolCounts[$_.BaseName] = 0
        }
        $bountyPoolCounts[$_.BaseName] += 1
    }

    Get-ChildItem -LiteralPath $BountyDecreesDir -Recurse -File -Filter "*.json" | ForEach-Object {
        $null = $knownBountyDecrees.Add($_.BaseName)
        $relative = Resolve-Path -LiteralPath $_.FullName -Relative
        try {
            $decree = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        }
        catch {
            Add-Issue "JSON Bountiful decree invalide dans ${relative}: $($_.Exception.Message)"
            return
        }

        foreach ($poolRef in (ConvertTo-Array $decree.objectives)) {
            if (-not $knownBountyPools.Contains($poolRef)) {
                Add-Issue "Pool objectif Bountiful introuvable dans ${relative}: $poolRef"
            }
            elseif ($bountyPoolCounts[$poolRef] -gt 1) {
                Add-Issue "Pool objectif Bountiful ambigu dans ${relative}: $poolRef"
            }
        }

        foreach ($poolRef in (ConvertTo-Array $decree.rewards)) {
            if (-not $knownBountyPools.Contains($poolRef)) {
                Add-Issue "Pool recompense Bountiful introuvable dans ${relative}: $poolRef"
            }
            elseif ($bountyPoolCounts[$poolRef] -gt 1) {
                Add-Issue "Pool recompense Bountiful ambigu dans ${relative}: $poolRef"
            }
        }
    }

    Get-ChildItem -LiteralPath $BountyPoolsDir -Recurse -File -Filter "*.json" | ForEach-Object {
        $relative = Resolve-Path -LiteralPath $_.FullName -Relative
        if ($_.FullName -notlike "*\bounty_pools\cmh\*") {
            return
        }
        try {
            $pool = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        }
        catch {
            Add-Issue "JSON Bountiful pool invalide dans ${relative}: $($_.Exception.Message)"
            return
        }

        $requires = @(ConvertTo-Array $pool.requires)
        foreach ($id in (Get-NamespacedIds $pool.content)) {
            $namespace = ($id -split ":", 2)[0]
            if ($namespace -in @("minecraft", "cmh", "bountiful")) {
                continue
            }
            if ($requires -notcontains $namespace) {
                Add-Issue "Pool Bountiful utilise $id sans requires ${namespace}: $relative"
            }
        }
    }
}

$ViaRomanaConfig = Join-Path $PackDir "config\via_romana.json"
if (Test-Path -LiteralPath $ViaRomanaConfig) {
    try {
        $viaRomana = Get-Content -LiteralPath $ViaRomanaConfig -Raw | ConvertFrom-Json
    }
    catch {
        Add-Issue "JSON Via Romana invalide: $($_.Exception.Message)"
    }

    if ($viaRomana) {
        if ([double]$viaRomana.path_quality_threshold -lt 0.55) {
            Add-Issue "Via Romana path_quality_threshold trop bas: $($viaRomana.path_quality_threshold)."
        }
        if ([bool]$viaRomana.direct_warp) {
            Add-Issue "Via Romana direct_warp doit rester false pour preserver les routes."
        }
        if ([int]$viaRomana.travel_fatigue_cooldown -lt 8) {
            Add-Issue "Via Romana travel_fatigue_cooldown trop bas: $($viaRomana.travel_fatigue_cooldown)."
        }
        if ((ConvertTo-Array $viaRomana.warp_block_ids) -notcontains "via_romana:warp_block") {
            Add-Issue "Via Romana doit garder via_romana:warp_block dans warp_block_ids."
        }
    }

    # Via Romana 2.x ships via_romana:warp_block with no item model and no recipe, and a warp point is a linked sign:
    # no quest can detect it, so the Via Romana steps are checkmarks.
    foreach ($questId in @("community/relier_le_quai", "community/des_routes_entre_les_lieux")) {
        $routeQuest = $null
        try { $routeQuest = Get-EmberQuest $questId } catch { Add-Issue "JSON quete Via Romana invalide (${questId}): $($_.Exception.Message)" }
        if ($routeQuest) {
            foreach ($objective in (ConvertTo-Array $routeQuest.tasks)) {
                if ($objective.block -eq "via_romana:warp_block" -or $objective.item -eq "via_romana:warp_block") {
                    Add-Issue "La quete $questId demande via_romana:warp_block, qui ne s'obtient pas en survie : le point Via Romana doit etre une case a cocher."
                }
            }
        }
    }
}

$NumismaticConfig = Join-Path $PackDir "config\numismatic-overhaul.json5"
if (Test-Path -LiteralPath $NumismaticConfig) {
    $numismaticText = Get-Content -LiteralPath $NumismaticConfig -Raw
    if ($numismaticText -notmatch '"enableVillagerTrading"\s*:\s*true') {
        Add-Issue "Numismatic doit garder enableVillagerTrading=true pour converger les trades vers la monnaie locale."
    }
    if ($numismaticText -notmatch '"generateCurrencyInChests"\s*:\s*true') {
        Add-Issue "Numismatic doit garder generateCurrencyInChests=true pour conserver une entree de monnaie exploree."
    }
    if ($numismaticText -notmatch '"scaleOnHealth"\s*:\s*true') {
        Add-Issue "Numismatic doit garder scaleOnHealth=true pour les mobs moddes."
    }

    $healthScaleMatch = [regex]::Match($numismaticText, '"healthScaleReduction"\s*:\s*([0-9]+(?:[.][0-9]+)?)')
    if (-not $healthScaleMatch.Success) {
        Add-Issue "Numismatic healthScaleReduction est introuvable."
    }
    elseif ([double]$healthScaleMatch.Groups[1].Value -lt 2.5) {
        Add-Issue "Numismatic healthScaleReduction trop bas: $($healthScaleMatch.Groups[1].Value)."
    }
}

Test-AdvancementHasPlacedBlock (Join-Path $PackDir "kubejs\data\cmh\advancements\life\waterframe_gallery.json") "waterframes:frame" "La galerie WaterFrames" "life/une_galerie_dans_le_monde"

$WaterframesGalleryQuest = Join-Path $EmberQuestsDir "life\une_galerie_dans_le_monde.json"
if (Test-Path -LiteralPath $WaterframesGalleryQuest) {
    try {
        $galleryQuestJson = Get-Content -LiteralPath $WaterframesGalleryQuest -Raw | ConvertFrom-Json
        foreach ($requirement in (ConvertTo-Array $galleryQuestJson.deps.all)) {
            if ($requirement -eq "life/instantane") {
                Add-Issue "La galerie WaterFrames ne doit pas dependre d'Instantane tant que Camerapture n'a pas de trigger fiable."
            }
        }
    }
    catch {
        Add-Issue "JSON quete galerie WaterFrames invalide: $($_.Exception.Message)"
    }
}

$GyrodyneQuest = Join-Path $EmberQuestsDir "exploration\gyrodyne_mecanique.json"
if (Test-Path -LiteralPath $GyrodyneQuest) {
    try {
        $gyrodyneQuestJson = Get-Content -LiteralPath $GyrodyneQuest -Raw | ConvertFrom-Json
        $requiresAetherResource = $false
        foreach ($requirement in (ConvertTo-Array $gyrodyneQuestJson.deps.all)) {
            if ($requirement -eq "dimensions/ramener_quelque_chose_du_ciel") {
                $requiresAetherResource = $true
            }
        }
        if (-not $requiresAetherResource) {
            Add-Issue "La quete Gyrodyne doit rester liee au jalon Aether `ramener_quelque_chose_du_ciel`."
        }
    }
    catch {
        Add-Issue "JSON quete Gyrodyne invalide: $($_.Exception.Message)"
    }
}

$GyrodyneRecipe = Join-Path $PackDir "kubejs\data\immersive_aircraft\recipes\gyrodyne.json"
if (Test-Path -LiteralPath $GyrodyneRecipe) {
    $gyrodyneRecipeText = Get-Content -LiteralPath $GyrodyneRecipe -Raw
    if ($gyrodyneRecipeText -notmatch '"aether:zanite_gemstone"') {
        Add-Issue "La recette Gyrodyne doit garder une ressource Aether."
    }
    if ($gyrodyneRecipeText -notmatch '"minecraft:blaze_rod"') {
        Add-Issue "La recette Gyrodyne doit garder une ressource Nether."
    }
    if ($gyrodyneRecipeText -notmatch '"create:precision_mechanism"') {
        Add-Issue "La recette Gyrodyne doit garder un composant Create."
    }
}

$AdvancedNetheriteStepTwoQuest = Join-Path $EmberQuestsDir "mastery\expansion_materiau_durable_2.json"
if (Test-Path -LiteralPath $AdvancedNetheriteStepTwoQuest) {
    try {
        $advancedNetheriteStepTwo = Get-Content -LiteralPath $AdvancedNetheriteStepTwoQuest -Raw | ConvertFrom-Json
        $requiresStepOne = $false
        foreach ($requirement in (ConvertTo-Array $advancedNetheriteStepTwo.deps.all)) {
            if ($requirement -eq "mastery/expansion_materiau_durable_1") {
                $requiresStepOne = $true
            }
        }
        if (-not $requiresStepOne) {
            Add-Issue "Materiau durable II doit rester dependant de Materiau durable I pour ne pas court-circuiter Advanced Netherite."
        }
    }
    catch {
        Add-Issue "JSON Materiau durable II invalide: $($_.Exception.Message)"
    }
}

$NaturalistQuest = Join-Path $EmberQuestsDir "life\naturaliste.json"
if (Test-Path -LiteralPath $NaturalistQuest) {
    try {
        $naturalistQuestJson = Get-Content -LiteralPath $NaturalistQuest -Raw | ConvertFrom-Json
        foreach ($requirement in (ConvertTo-Array $naturalistQuestJson.deps.all)) {
            if ($requirement -eq "life/vie_hybride") {
                Add-Issue "Naturaliste ne doit pas dependre de vie_hybride tant que Hybrid Aquatic n'est pas confirme en runtime."
            }
        }
    }
    catch {
        Add-Issue "JSON quete Naturaliste invalide: $($_.Exception.Message)"
    }
}

$TrainControlsQuest = Join-Path $EmberQuestsDir "rail\prendre_les_commandes.json"
if (Test-Path -LiteralPath $TrainControlsQuest) {
    try {
        $trainControlsQuestJson = Get-Content -LiteralPath $TrainControlsQuest -Raw | ConvertFrom-Json
        if ($trainControlsQuestJson.icon -ne "create:controls") {
            Add-Issue "Prendre les commandes doit utiliser l'ID exact Create create:controls."
        }
    }
    catch {
        Add-Issue "JSON quete Prendre les commandes invalide: $($_.Exception.Message)"
    }
}

$CmhAdvancementsDir = Join-Path $PackDir "kubejs\data\cmh\advancements"
if (Test-Path -LiteralPath $CmhAdvancementsDir) {
    $technicalPlacementChecks = @(
        @{ Path = "industry\logistics_module.json"; Block = "create:brass_funnel"; Label = "Module logistique"; Quest = "industry/module_logistique" },
        @{ Path = "industry\market_delivery.json"; Block = "spudaciousshops:crate_shop"; Label = "Livrer plutot qu'entasser"; Quest = "industry/livrer_plutot_qu_entasser" },
        @{ Path = "industry\transport_not_duplicate.json"; Block = "create:portable_storage_interface"; Label = "Transporter plutot que dupliquer"; Quest = "industry/transporter_plutot_que_dupliquer" },
        @{ Path = "rail\auto_loading.json"; Block = "create:portable_storage_interface"; Label = "Charger sans main humaine"; Quest = "rail/charger_sans_main_humaine" },
        @{ Path = "rail\auto_unloading.json"; Block = "create:portable_storage_interface"; Label = "Decharger a destination"; Quest = "rail/decharger_a_destination" },
        @{ Path = "rail\drive_train.json"; Block = "create:controls"; Label = "Prendre les commandes"; Quest = "rail/prendre_les_commandes" },
        @{ Path = "rail\first_platform.json"; Block = "create:track_station"; Label = "Un quai qui ressemble a quelque chose"; Quest = "rail/un_quai_qui_ressemble_a_quelque_chose" },
        @{ Path = "rail\freight_car.json"; Block = "create:item_vault"; Label = "Un wagon qui a un metier"; Quest = "rail/un_wagon_qui_a_un_metier" },
        @{ Path = "rail\maintenance_depot.json"; Block = "create:controls"; Label = "Le depot ferroviaire"; Quest = "rail/le_depot" },
        @{ Path = "rail\mixed_service.json"; Block = "create:item_vault"; Label = "Des gens et des caisses"; Quest = "rail/des_gens_et_des_caisses" },
        @{ Path = "rail\passenger_station.json"; Block = "minecraft:lantern"; Label = "Attendre a l'abri"; Quest = "rail/attendre_a_l_abri" },
        @{ Path = "rail\public_line.json"; Block = "minecraft:bell"; Label = "Une vraie ligne publique"; Quest = "rail/une_vraie_ligne_publique" },
        @{ Path = "rail\rail_supply_chain.json"; Block = "create:portable_storage_interface"; Label = "La chaine traverse le monde"; Quest = "rail/la_chaine_traverse_le_monde" },
        @{ Path = "rail\rail_warehouse.json"; Block = "create:item_vault"; Label = "Une plateforme logistique"; Quest = "rail/une_plateforme_logistique" },
        @{ Path = "rail\regional_network.json"; Block = "create:display_board"; Label = "Reseau regional"; Quest = "rail/reseau_regional" },
        @{ Path = "rail\second_station.json"; Block = "create:track_station"; Label = "Une destination de plus"; Quest = "rail/une_destination_de_plus" },
        @{ Path = "rail\signal_block.json"; Block = "create:track_signal"; Label = "Un canton propre"; Quest = "rail/un_canton_propre" },
        @{ Path = "rail\three_stations.json"; Block = "create:track_station"; Label = "Trois arrets, un reseau"; Quest = "rail/trois_arrets_un_reseau" },
        @{ Path = "rail\timetable_route.json"; Block = "create:display_board"; Label = "Un reseau lisible"; Quest = "rail/un_reseau_lisible" },
        @{ Path = "rail\track_curve.json"; Block = "create:track"; Label = "Le train suit la courbe"; Quest = "rail/le_train_suit_la_courbe" },
        @{ Path = "rail\track_junction.json"; Block = "create:track_signal"; Label = "Deux chemins possibles"; Quest = "rail/deux_chemins_possibles" },
        @{ Path = "rail\track_slope.json"; Block = "create:track"; Label = "Prendre de la hauteur"; Quest = "rail/prendre_de_la_hauteur" }
    )

    foreach ($check in $technicalPlacementChecks) {
        Test-AdvancementHasPlacedBlock (Join-Path $CmhAdvancementsDir $check.Path) $check.Block $check.Label $check.Quest
    }

    Test-AdvancementHasStartedRidingEntity (Join-Path $CmhAdvancementsDir "rail\train_500m.json") "minecraft:minecart" "Plus qu'un tour de jardin"
    Test-AdvancementHasStartedRidingEntity (Join-Path $CmhAdvancementsDir "exploration\expansion\expansion_depart_par_l_eau_1.json") "minecraft:boat" "Depart par l'eau I"
    Test-AdvancementHasStartedRidingEntity (Join-Path $CmhAdvancementsDir "exploration\expansion\expansion_depart_par_l_eau_2.json") "minecraft:boat" "Depart par l'eau II"
    Test-AdvancementHasStartedRidingEntity (Join-Path $CmhAdvancementsDir "life\boat_wake.json") "minecraft:boat" "Le bateau laisse une trace"
}

$SpendCoinQuest = Join-Path $EmberQuestsDir "community\depenser_pas_seulement_accumuler.json"
if (Test-Path -LiteralPath $SpendCoinQuest) {
    try {
        $spendCoinQuestJson = Get-Content -LiteralPath $SpendCoinQuest -Raw | ConvertFrom-Json
        foreach ($reward in (ConvertTo-Array $spendCoinQuestJson.rewards)) {
            if ($reward.item -like "numismatic-overhaul:*_coin") {
                Add-Issue "La quete de depense ne doit pas rembourser directement en pieces Numismatic."
            }
        }
    }
    catch {
        Add-Issue "JSON quete depense invalide: $($_.Exception.Message)"
    }
}

$CirculatingEconomyQuest = Join-Path $EmberQuestsDir "community\une_economie_qui_circule.json"
if (Test-Path -LiteralPath $CirculatingEconomyQuest) {
    try {
        $circulatingEconomyQuestJson = Get-Content -LiteralPath $CirculatingEconomyQuest -Raw | ConvertFrom-Json
        foreach ($reward in (ConvertTo-Array $circulatingEconomyQuestJson.rewards)) {
            if ($reward.item -like "numismatic-overhaul:*_coin") {
                Add-Issue "Une economie qui circule ne doit pas injecter directement des pieces Numismatic."
            }
        }
    }
    catch {
        Add-Issue "JSON quete economie qui circule invalide: $($_.Exception.Message)"
    }
}

$VillageShuttleQuest = Join-Path $EmberQuestsDir "community\navette_de_village.json"
if (Test-Path -LiteralPath $VillageShuttleQuest) {
    try {
        $villageShuttleQuestJson = Get-Content -LiteralPath $VillageShuttleQuest -Raw | ConvertFrom-Json
        $requiresVillageRoute = $false
        $requiresRouteNetwork = $false
        foreach ($requirement in (ConvertTo-Array $villageShuttleQuestJson.deps.all)) {
            if ($requirement -eq "exploration/un_village_sur_la_route") {
                $requiresVillageRoute = $true
            }
            if ($requirement -eq "community/des_routes_entre_les_lieux") {
                $requiresRouteNetwork = $true
            }
        }
        if (-not $requiresVillageRoute -or -not $requiresRouteNetwork) {
            Add-Issue "Navette de village doit rester liee a un village trouve et a une route communautaire."
        }

        foreach ($reward in (ConvertTo-Array $villageShuttleQuestJson.rewards)) {
            if ($reward.item -eq "numismatic-overhaul:bronze_coin" -and [int]$reward.count -gt 12) {
                Add-Issue "Navette de village ne doit pas depasser 12 bronze coins de recompense."
            }
        }
    }
    catch {
        Add-Issue "JSON quete navette de village invalide: $($_.Exception.Message)"
    }
}

$SeasonalBountyPools = @(
    (Join-Path $PackDir "kubejs\data\bountiful\bounty_pools\cmh\saisons_objs.json"),
    (Join-Path $PackDir "kubejs\data\bountiful\bounty_pools\cmh\saisons_rews.json")
)
foreach ($seasonalBountyPool in $SeasonalBountyPools) {
    if (Test-Path -LiteralPath $seasonalBountyPool) {
        try {
            $seasonalPoolJson = Get-Content -LiteralPath $seasonalBountyPool -Raw | ConvertFrom-Json
            if ((ConvertTo-Array $seasonalPoolJson.requires) -notcontains "sereneseasons") {
                $relative = Resolve-Path -LiteralPath $seasonalBountyPool -Relative
                Add-Issue "Pool saisonnier sans requires sereneseasons: $relative"
            }
        }
        catch {
            Add-Issue "JSON pool saisonnier invalide: $($_.Exception.Message)"
        }
    }
}

$CmhBountyPoolsDir = Join-Path $PackDir "kubejs\data\bountiful\bounty_pools\cmh"
if (Test-Path -LiteralPath $CmhBountyPoolsDir) {
    Get-ChildItem -LiteralPath $CmhBountyPoolsDir -File -Filter "*_rews.json" | ForEach-Object {
        $relative = Resolve-Path -LiteralPath $_.FullName -Relative
        try {
            $poolJson = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
            foreach ($entry in $poolJson.content.PSObject.Properties) {
                $reward = $entry.Value
                if ($reward.content -eq "numismatic-overhaul:gold_coin") {
                    Add-Issue "Reward Bountiful CMH trop inflationniste dans ${relative}: gold coin interdit."
                }
                if ($reward.content -eq "numismatic-overhaul:silver_coin" -and [int]$reward.amount.max -gt 3) {
                    Add-Issue "Reward Bountiful CMH silver trop eleve dans ${relative}: $($entry.Name)."
                }
                if ($reward.content -eq "numismatic-overhaul:bronze_coin" -and [int]$reward.amount.max -gt 28) {
                    Add-Issue "Reward Bountiful CMH bronze trop eleve dans ${relative}: $($entry.Name)."
                }
            }
        }
        catch {
            Add-Issue "JSON reward pool Bountiful CMH invalide dans ${relative}: $($_.Exception.Message)"
        }
    }
}

$SmokeScript = Join-Path $PackDir "scripts\run-client-server-smoke.ps1"
if (Test-Path -LiteralPath $SmokeScript) {
    $smokeScriptText = Get-Content -LiteralPath $SmokeScript -Raw
    if ($smokeScriptText -notmatch '\[switch\]\$RequireBenchmarkMarker\s*=\s*\$true') {
        Add-Issue "Le smoke client doit exiger par defaut un marqueur de profil benchmark."
    }
    if ($smokeScriptText -notmatch '\[switch\]\$MarkBenchmarkProfile\s*=\s*\$true') {
        Add-Issue "Le smoke client doit marquer par defaut les nouveaux profils benchmark."
    }
    if ($smokeScriptText -notmatch '\[string\]\$ProfileName\s*=\s*"cmh-benchmark-smoke"') {
        Add-Issue "Le smoke client doit utiliser par defaut un profil dedie cmh-benchmark-smoke."
    }
}

$SyncProfileScript = Join-Path $PackDir "scripts\sync-client-profile.ps1"
if (Test-Path -LiteralPath $SyncProfileScript) {
    $syncProfileScriptText = Get-Content -LiteralPath $SyncProfileScript -Raw
    if ($syncProfileScriptText -notmatch 'Refus de marquer le profil existant') {
        Add-Issue "sync-client-profile doit refuser de marquer un profil existant non benchmark avant mirror."
    }
}

$CmhAdvancementsDir = Join-Path $PackDir "kubejs\data\cmh\advancements"
if (Test-Path -LiteralPath (Join-Path $PackDir "config\questlog")) {
    Add-Issue "config/questlog est encore la: QuestLog est remplace par Ember's Questing (config/embersquesting)."
}
if (-not (Test-Path -LiteralPath $EmberQuestsDir)) {
    Add-Issue "Quetes Ember's Questing introuvables: $EmberQuestsDir"
}
else {
    # Ember's Questing: one folder per chapter (chapter.json), one file per quest, id "<chapter>/<file>".
    $knownChapters = New-Object System.Collections.Generic.HashSet[string]
    Get-ChildItem -LiteralPath $EmberQuestsDir -Directory | ForEach-Object {
        if (Test-Path -LiteralPath (Join-Path $_.FullName "chapter.json")) {
            $null = $knownChapters.Add($_.Name)
        }
        else {
            Add-Issue "Chapitre Ember's Questing sans chapter.json: $($_.Name)"
        }
    }

    $questFiles = @(Get-ChildItem -LiteralPath $EmberQuestsDir -Recurse -File -Filter "*.json" | Where-Object { $_.Name -ne "chapter.json" })
    $knownQuests = New-Object System.Collections.Generic.HashSet[string]
    foreach ($questFile in $questFiles) {
        $null = $knownQuests.Add("$(Split-Path $questFile.DirectoryName -Leaf)/$($questFile.BaseName)")
    }

    $knownCmhAdvancements = New-Object System.Collections.Generic.HashSet[string]
    if (Test-Path -LiteralPath $CmhAdvancementsDir) {
        $cmhAdvancementsRoot = (Resolve-Path -LiteralPath $CmhAdvancementsDir).Path.TrimEnd('\', '/')
        Get-ChildItem -LiteralPath $CmhAdvancementsDir -Recurse -File -Filter "*.json" | ForEach-Object {
            $idPath = $_.FullName.Substring($cmhAdvancementsRoot.Length + 1)
            $idPath = $idPath -replace '\\', '/'
            $idPath = $idPath -replace '[.]json$', ''
            $null = $knownCmhAdvancements.Add("cmh:$idPath")
        }
    }

    $questFiles | ForEach-Object {
        $relative = Resolve-Path -LiteralPath $_.FullName -Relative
        try {
            $quest = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        }
        catch {
            Add-Issue "JSON Ember's Questing invalide dans ${relative}: $($_.Exception.Message)"
            return
        }

        $chapterId = Split-Path $_.DirectoryName -Leaf
        foreach ($dependency in (@(ConvertTo-Array $quest.deps.all) + @(ConvertTo-Array $quest.deps.any))) {
            $dependencyId = if ($dependency -like "*/*") { $dependency } else { "$chapterId/$dependency" }
            if (-not $knownQuests.Contains($dependencyId)) {
                Add-Issue "Reference de quete introuvable dans ${relative}: $dependency"
            }
        }

        $hasSmallShipsId = $false
        $hasReliableSmallShipsObjective = $false
        $isRiverLogisticsQuest = $false

        foreach ($objective in (ConvertTo-Array $quest.tasks)) {
            if (($objective.type -eq "advancement") -and $objective.advancement -and ($objective.advancement -like "cmh:*")) {
                if (-not $knownCmhAdvancements.Contains($objective.advancement)) {
                    Add-Issue "Advancement CMH introuvable dans ${relative}: $($objective.advancement)"
                }
            }
            if ($objective.decree -and (-not $knownBountyDecrees.Contains($objective.decree))) {
                Add-Issue "Decree Bountiful introuvable dans ${relative}: $($objective.decree)"
            }
            if ($objective.pool -and (-not $knownBountyPools.Contains($objective.pool))) {
                Add-Issue "Pool Bountiful introuvable dans ${relative}: $($objective.pool)"
            }
            if (Test-ReliableSmallShipsObjective $objective) {
                $hasReliableSmallShipsObjective = $true
            }
            if ($objective.stat -eq "minecraft:boat_one_cm") {
                $isRiverLogisticsQuest = $true
            }
        }

        foreach ($reward in (ConvertTo-Array $quest.rewards)) {
            if ($reward.item -eq "numismatic-overhaul:gold_coin") {
                Add-Issue "Reward de quete trop inflationniste dans ${relative}: gold coin interdit."
            }
            if ($isRiverLogisticsQuest) {
                if ($reward.item -eq "numismatic-overhaul:silver_coin" -and [int]$reward.count -gt 3) {
                    Add-Issue "Reward de quete silver trop eleve dans ${relative}: $($reward.count)."
                }
                if ($reward.item -eq "numismatic-overhaul:bronze_coin" -and [int]$reward.count -gt 28) {
                    Add-Issue "Reward de quete bronze trop eleve dans ${relative}: $($reward.count)."
                }
            }
        }

        foreach ($id in (Get-NamespacedIds $quest)) {
            $namespace = ($id -split ":", 2)[0]
            if ($namespace -eq "smallships") {
                $hasSmallShipsId = $true
                $isRiverLogisticsQuest = $true
            }
            if ($namespace -in @("minecraft", "cmh")) {
                continue
            }

            $expectedSlug = $namespace
            if ($modIdToSlug.ContainsKey($namespace)) {
                $expectedSlug = $modIdToSlug[$namespace]
            }
            if (-not $activeSlugs.Contains($expectedSlug)) {
                Add-Issue "ID de mod utilise sans mod actif dans ${relative}: $id (attendu: $expectedSlug)."
            }
        }

        if ($hasSmallShipsId -and -not $hasReliableSmallShipsObjective) {
            Add-Issue "Dependance Small Ships obligatoire sans tache de quete fiable dans ${relative}."
        }
    }
}

Write-Host "Actifs: $($activeFiles.Count)"
Write-Host "Problemes: $($issues.Count)"
Write-Host "Avertissements: $($warnings.Count)"
Write-Host ""

if ($warnings.Count -gt 0) {
    Write-Host "Avertissements" -ForegroundColor Yellow
    foreach ($warning in $warnings) {
        Write-Host "- $warning" -ForegroundColor Yellow
    }
    Write-Host ""
}

if ($issues.Count -gt 0) {
    Write-Host "Echecs" -ForegroundColor Red
    foreach ($issue in $issues) {
        Write-Host "- $issue" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Compatibilite de base OK." -ForegroundColor Green
exit 0
