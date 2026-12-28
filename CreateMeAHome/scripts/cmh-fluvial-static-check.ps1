param(
    [string]$PackDir = "."
)

$ErrorActionPreference = "Stop"
$PackDir = (Resolve-Path $PackDir).Path
$errors = New-Object System.Collections.Generic.List[string]

function Add-Error([string]$Message) {
    $script:errors.Add($Message) | Out-Null
}

function Read-Json($RelativePath) {
    $path = Join-Path $PackDir $RelativePath
    # Quests set aside until a later beta are renamed .json.disabled: keep checking them for their return.
    if (-not (Test-Path -LiteralPath $path) -and (Test-Path -LiteralPath "$path.disabled")) { $path = "$path.disabled" }
    if (-not (Test-Path -LiteralPath $path)) {
        Add-Error "Fichier manquant: $RelativePath"
        return $null
    }
    return Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
}

function As-Array($Value) {
    if ($null -eq $Value) { return @() }
    if ($Value -is [array]) { return $Value }
    return @($Value)
}

function Has-Requirement($Quest, [string]$QuestId) {
    return (As-Array $Quest.deps.all) -contains $QuestId
}

function Has-Objective($Quest, [string]$Type, [string]$Key, [string]$Value, [int]$RequiredAmount = 0) {
    foreach ($task in As-Array $Quest.tasks) {
        if ($task.type -ne $Type) { continue }
        if ($task.$Key -ne $Value) { continue }
        $amount = if ($Type -eq "stat") { $task.min } else { $task.count }
        if (($RequiredAmount -gt 0) -and ([int]$amount -ne $RequiredAmount)) { continue }
        return $true
    }
    return $false
}

function Has-Reward($Quest, [string]$Item, [int]$Count) {
    foreach ($reward in As-Array $Quest.rewards) {
        if ($reward.type -eq "item" -and $reward.item -eq $Item -and [int]$reward.count -eq $Count) {
            return $true
        }
    }
    return $false
}

$followRiver = Read-Json "config\embersquesting\books\main\chapters\exploration\suivre_la_riviere.json"
$dock = Read-Json "config\embersquesting\books\main\chapters\exploration\un_endroit_ou_accoster.json"
$loadHold = Read-Json "config\embersquesting\books\main\chapters\exploration\charger_la_cale.json"
$smallShips = Read-Json "config\embersquesting\books\main\chapters\exploration\un_navire_qui_ne_repartira_pas.json"
$linkDock = Read-Json "config\embersquesting\books\main\chapters\community\relier_le_quai.json"
$tradeRoute = Read-Json "config\embersquesting\books\main\chapters\community\une_route_commerciale.json"
$riverPlace = Read-Json "config\embersquesting\books\main\chapters\community\le_fleuve_devient_une_place.json"
$dockToStation = Read-Json "config\embersquesting\books\main\chapters\rail\du_quai_a_la_gare.json"

if ($followRiver) {
    if (-not (Has-Objective $followRiver "stat" "stat" "minecraft:boat_one_cm" 100000)) {
        Add-Error "suivre_la_riviere doit demander 100000 cm en bateau."
    }
    if (-not (Has-Reward $followRiver "numismatic-overhaul:bronze_coin" 8)) {
        Add-Error "suivre_la_riviere doit recompenser 8 bronze coins."
    }
    if (-not (Has-Reward $followRiver "minecraft:map" 1)) {
        Add-Error "suivre_la_riviere doit recompenser 1 map."
    }
}

if ($dock) {
    if (-not (Has-Requirement $dock "exploration/suivre_la_riviere")) {
        Add-Error "un_endroit_ou_accoster doit suivre suivre_la_riviere."
    }
    if (-not (Has-Objective $dock "place_block" "block" "minecraft:barrel" 1)) {
        Add-Error "un_endroit_ou_accoster doit demander la pose d'un barrel."
    }
    if (-not (Has-Objective $dock "place_block" "block" "minecraft:lantern" 1)) {
        Add-Error "un_endroit_ou_accoster doit demander la pose d'une lantern."
    }
}

if ($loadHold) {
    if (-not (Has-Requirement $loadHold "exploration/un_endroit_ou_accoster")) {
        Add-Error "charger_la_cale doit suivre un_endroit_ou_accoster."
    }
    # Any chest boat counts since f41f03b, not only the oak one.
    if (-not (Has-Objective $loadHold "craft" "tag" "minecraft:chest_boats" 1)) {
        Add-Error "charger_la_cale doit demander le craft d'un chest boat (#minecraft:chest_boats)."
    }
}

if ($smallShips) {
    if ($smallShips.optional -ne $true) {
        Add-Error "Une coque pour la riviere doit rester optionnelle hors main chain."
    }
    if (-not (Has-Requirement $smallShips "exploration/un_endroit_ou_accoster")) {
        Add-Error "Une coque pour la riviere doit se deverrouiller apres le quai."
    }
    # Any cog counts since f41f03b (cmh:cogs = #smallships:cogs + crimson and warped).
    if (-not (Has-Objective $smallShips "craft" "tag" "cmh:cogs" 1)) {
        Add-Error "Une coque pour la riviere doit demander le craft du cog, pas sa possession."
    }
    if (-not (Has-Objective $smallShips "advancement" "advancement" "cmh:exploration/find_shipwreck")) {
        Add-Error "Une coque pour la riviere doit demander l'avancement find_shipwreck."
    }
    if (-not (Has-Reward $smallShips "minecraft:lead" 2)) {
        Add-Error "Une coque pour la riviere doit recompenser 2 leads."
    }
}

if ($linkDock) {
    if (-not (Has-Requirement $linkDock "exploration/charger_la_cale")) {
        Add-Error "relier_le_quai doit suivre charger_la_cale."
    }
    # Via Romana 2.x: the warp block has no recipe and a warp point is a linked sign, so the step is ticked by hand.
    if (-not (Has-Objective $linkDock "checkmark" "title" "<lang key=cmh.quest.community.relier_le_quai.objective.0>")) {
        Add-Error "relier_le_quai doit demander de cocher le point Via Romana (case a cocher objective.0)."
    }
}

if ($tradeRoute) {
    if (-not (Has-Requirement $tradeRoute "community/relier_le_quai")) {
        Add-Error "une_route_commerciale doit suivre relier_le_quai."
    }
    # first_bounty was a manual (impossible) advancement: the converted quest asks the player to tick it.
    if (-not (Has-Objective $tradeRoute "checkmark" "title" "<lang key=cmh.quest.community.une_route_commerciale.objective.0>")) {
        Add-Error "une_route_commerciale doit demander la premiere prime (case a cocher objective.0)."
    }
    # Any supply cart counts since f41f03b (cmh:supply_carts).
    if (-not (Has-Objective $tradeRoute "craft" "tag" "cmh:supply_carts" 1)) {
        Add-Error "une_route_commerciale doit demander le craft du supply cart."
    }
}

if ($riverPlace) {
    if (-not (Has-Requirement $riverPlace "community/une_route_commerciale")) {
        Add-Error "le_fleuve_devient_une_place doit suivre une_route_commerciale."
    }
    if (-not (Has-Requirement $riverPlace "community/des_routes_entre_les_lieux")) {
        Add-Error "le_fleuve_devient_une_place doit rester lie au reseau Via Romana communautaire."
    }
}

if ($dockToStation) {
    if ($dockToStation.optional -ne $true) {
        Add-Error "du_quai_a_la_gare doit rester optionnel hors main chain."
    }
    if (-not (Has-Requirement $dockToStation "community/le_fleuve_devient_une_place")) {
        Add-Error "du_quai_a_la_gare doit suivre le capstone fluvial."
    }
    if (-not (Has-Requirement $dockToStation "rail/un_lieu_ou_s_arreter")) {
        Add-Error "du_quai_a_la_gare doit demander le prerequis rail station."
    }
    # Another quest already crafts the portable storage interface: this step is ticked by hand so one craft doesn't fire two quests.
    if (-not (Has-Objective $dockToStation "checkmark" "title" "<lang key=cmh.quest.rail.du_quai_a_la_gare.objective.0>")) {
        Add-Error "du_quai_a_la_gare doit demander de cocher l'interface de fret (case a cocher objective.0)."
    }
    if (-not (Has-Reward $dockToStation "minecraft:map" 1)) {
        Add-Error "du_quai_a_la_gare doit recompenser 1 map."
    }
}

$decree = Read-Json "kubejs\data\bountiful\bounty_decrees\cmh\logistique_regionale.json"
if ($decree) {
    $objectives = As-Array $decree.objectives
    $rewards = As-Array $decree.rewards
    foreach ($pool in @("logistique_regionale_objs", "logistique_regionale_smallships_objs", "routes_objs", "village_objs")) {
        if ($pool -notin $objectives) { Add-Error "Decret logistique_regionale sans objectif $pool." }
    }
    if ("logistique_regionale_rews" -notin $rewards) {
        Add-Error "Decret logistique_regionale sans rewards logistique_regionale_rews."
    }
}

$objs = Read-Json "kubejs\data\bountiful\bounty_pools\cmh\logistique_regionale_objs.json"
if ($objs) {
    $contents = @()
    foreach ($entry in $objs.content.PSObject.Properties) { $contents += $entry.Value.content }
    foreach ($required in @("minecraft:barrel", "minecraft:lantern", "minecraft:chain", "minecraft:oak_chest_boat", "create:andesite_funnel", "create:belt_connector", "create:track", "create:track_station", "create:portable_storage_interface")) {
        if ($required -notin $contents) { Add-Error "Objectif Bountiful logistique manquant: $required" }
    }
}

$smallShipsObjs = Read-Json "kubejs\data\bountiful\bounty_pools\cmh\logistique_regionale_smallships_objs.json"
if ($smallShipsObjs) {
    $contents = @()
    foreach ($entry in $smallShipsObjs.content.PSObject.Properties) { $contents += $entry.Value.content }
    # Small Ships 2.x has no sail item any more: the sail upgrade is smallships:cotton_sails.
    if ("smallships:cotton_sails" -notin $contents) {
        Add-Error "Objectif Bountiful Small Ships doit rester limite a smallships:cotton_sails."
    }
}

$rews = Read-Json "kubejs\data\bountiful\bounty_pools\cmh\logistique_regionale_rews.json"
if ($rews) {
    foreach ($entry in $rews.content.PSObject.Properties) {
        $content = [string]$entry.Value.content
        if ($content -match 'gold_coin|silver_coin') {
            Add-Error "Recompense logistique_regionale interdite ou trop forte: $content"
        }
    }
}

foreach ($file in @(
    "config\paxi\datapacks\trek.pw.toml"
)) {
    if (-not (Test-Path -LiteralPath (Join-Path $PackDir $file))) {
        Add-Error "Datapack Paxi critique manquant: $file"
    }
}

$streamsMeta = Join-Path $PackDir "mods\streams-reflowing.pw.toml"
if (-not (Test-Path -LiteralPath $streamsMeta)) {
    Add-Error "Streams Reflowing Packwiz metafile manquant."
}
else {
    $streamsText = Get-Content -LiteralPath $streamsMeta -Raw
    if ($streamsText -notmatch '(?m)^filename\s*=\s*"StreamsReflowing-1\.20\.1-fabric-3\.0\.0-pre218\.jar"') { Add-Error "Streams Reflowing doit etre la build Fabric 1.20.1 3.0.0-pre218." }
    if ($streamsText -notmatch '(?m)^side\s*=\s*"both"') { Add-Error "Streams Reflowing doit etre side = both." }
    if ($streamsText -notmatch '(?m)^url\s*=\s*"https://cdn\.modrinth\.com/data/oLS8HdJ1/versions/iReHtJrT/') { Add-Error "URL Streams Reflowing inattendue ou non Fabric." }
}

if (Test-Path -LiteralPath (Join-Path $PackDir "config\paxi\datapacks\navigable-rivers.pw.toml")) {
    Add-Error "Navigable Rivers doit etre retire de Paxi."
}
if ((Get-Content -LiteralPath (Join-Path $PackDir "index.toml") -Raw) -match 'navigable-rivers') {
    Add-Error "Navigable Rivers ne doit plus etre reference dans index.toml."
}
# Streams Reflowing 3 reads the pack's settings from a config pack; config/reflowing.properties stays the player's own.
$streamsConfig = Join-Path $PackDir "config\streamsreflowing\packs\create-me-a-home.properties"
if (-not (Test-Path -LiteralPath $streamsConfig)) {
    Add-Error "Config pack Streams Reflowing manquant: config/streamsreflowing/packs/create-me-a-home.properties"
}
else {
    $configText = Get-Content -LiteralPath $streamsConfig -Raw
    if ($configText -notmatch '(?m)^allWaterBanks\s*=\s*0\s*$') { Add-Error "Streams Reflowing doit avoir allWaterBanks = 0 pour WWOO." }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "Fluvial static invariants OK."
