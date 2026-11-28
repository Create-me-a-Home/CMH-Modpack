$ErrorActionPreference = "Stop"

$configDir = Join-Path $PSScriptRoot "..\config"
$paths = @(
    (Join-Path $configDir "craftpresence.json"),
    (Join-Path $configDir "craftpresence.en_us.json"),
    (Join-Path $configDir "craftpresence.es_es.json")
)

$expressions = @{
    "Explore the {biome.name} biome" = '{mcTranslate("cmh.rich_presence.biome.default", biome.name)}'
    "In the {dimension.name} dimension" = '{mcTranslate("cmh.rich_presence.dimension.default", dimension.name)}'
    "{player.name} explores the Overworld" = '{mcTranslate("cmh.rich_presence.overworld.details", player.name)}'
    "In the Overworld" = '{mcTranslate("cmh.rich_presence.overworld.state")}'
    "{player.name} travels through the Nether" = '{mcTranslate("cmh.rich_presence.nether.details", player.name)}'
    "In the Nether" = '{mcTranslate("cmh.rich_presence.nether.state")}'
    "{player.name} walks through the End" = '{mcTranslate("cmh.rich_presence.end.details", player.name)}'
    "In the End" = '{mcTranslate("cmh.rich_presence.end.state")}'
    "Playing on {server.name}" = '{mcTranslate("cmh.rich_presence.server.details", server.name)}'
    "In the main menu" = '{mcTranslate("cmh.rich_presence.main_menu")}'
    "{player.name} is preparing to return home" = '{mcTranslate("cmh.rich_presence.main_menu.details", player.name)}'
    "Create Me a Home is loading" = '{mcTranslate("cmh.rich_presence.loading.details")}'
    "Starting the game..." = '{mcTranslate("cmh.rich_presence.loading.state")}'
    "Playing on a LAN server" = '{mcTranslate("cmh.rich_presence.lan")}'
    "Playing solo" = '{mcTranslate("cmh.rich_presence.singleplayer")}'
    "{player.name} is building their world" = '{mcTranslate("cmh.rich_presence.singleplayer.details", player.name)}'
    "Single-player adventure" = '{mcTranslate("cmh.rich_presence.singleplayer.state")}'
    "Playing on {server.motd.raw}" = '{mcTranslate("cmh.rich_presence.realm", server.motd.raw)}'
    "On the {screen.name} screen" = '{mcTranslate("cmh.rich_presence.gui.default", screen.name)}'
    "{player.name} is browsing the server list" = '{mcTranslate("cmh.rich_presence.server_list.details", player.name)}'
    "Searching for a server" = '{mcTranslate("cmh.rich_presence.server_list.state")}'
    "{player.name} is joining a game" = '{mcTranslate("cmh.rich_presence.join.details", player.name)}'
    "Connecting..." = '{mcTranslate("cmh.rich_presence.join.state")}'
    "{player.name} is looking for a Realm" = '{mcTranslate("cmh.rich_presence.realm_search.details", player.name)}'
    "Browsing Realms" = '{mcTranslate("cmh.rich_presence.realm_search.state")}'
    "Holding {item.message.holding}" = '{mcTranslate("cmh.rich_presence.item", item.message.holding)}'
    "Looking at {entity.target.name}" = '{mcTranslate("cmh.rich_presence.entity.target", entity.target.name)}'
    "Riding {entity.riding.name}" = '{mcTranslate("cmh.rich_presence.entity.riding", entity.riding.name)}'
    "Playing Create Me a Home" = '{mcTranslate("cmh.rich_presence.presence")}'
    "{general.mods} mod(s) installed" = '{mcTranslate("cmh.rich_presence.mods", general.mods)}'
    "At coordinates {player.position.x}, {player.position.z}" = '{mcTranslate("cmh.rich_presence.coordinates", player.position.x, player.position.z)}'
    "{server.players.current} / {server.players.max} player(s)" = '{mcTranslate("cmh.rich_presence.players", server.players.current, server.players.max)}'
    "Items: {item.main_hand.message}" = '{mcTranslate("cmh.rich_presence.items", item.main_hand.message)}'
    "With {player.name}" = '{mcTranslate("cmh.rich_presence.with_player", player.name)}'
    "Health: {player.health.current}/{player.health.max}" = '{mcTranslate("cmh.rich_presence.health", player.health.current, player.health.max)}'
    "In {world.name}" = '{mcTranslate("cmh.rich_presence.world", world.name)}'
}

function Convert-Value([object]$value) {
    if ($value -is [string] -and $expressions.ContainsKey($value)) { return $expressions[$value] }
    if ($value -is [string]) { return $value }
    if ($value -is [System.Collections.IList]) {
        foreach ($i in 0..($value.Count - 1)) { $value[$i] = Convert-Value $value[$i] }
        return $value
    }
    if ($null -ne $value -and $value.PSObject.Properties) {
        foreach ($property in @($value.PSObject.Properties)) { $property.Value = Convert-Value $property.Value }
    }
    return $value
}

foreach ($path in $paths) {
    $object = Get-Content -Raw -LiteralPath $path | ConvertFrom-Json
    $object = Convert-Value $object
    $json = $object | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($path, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
}

$active = Get-Content -Raw -LiteralPath (Join-Path $configDir "craftpresence.json") | ConvertFrom-Json
$active.accessibilitySettings.languageId = "es_es"
$esPath = Join-Path $configDir "craftpresence.es_es.json"
[System.IO.File]::WriteAllText($esPath, (($active | ConvertTo-Json -Depth 100) + [Environment]::NewLine), [System.Text.UTF8Encoding]::new($false))
