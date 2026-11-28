param(
    [string]$Source = (Join-Path $PSScriptRoot "..\config\craftpresence.json"),
    [ValidateSet("", "en_us", "es_es")]
    [string]$ActivateLocale = ""
)

$ErrorActionPreference = "Stop"
$sourceObject = Get-Content -Raw -LiteralPath $Source | ConvertFrom-Json
$aAcute = [char]0x00E1
$oAcute = [char]0x00F3
$uAcute = [char]0x00FA

$translations = @{
    "Explore le biome {biome.name}" = @{ en_us = "Explore the {biome.name} biome"; es_es = "Explora el bioma {biome.name}" }
    "Dans la dimension {dimension.name}" = @{ en_us = "In the {dimension.name} dimension"; es_es = "En la dimensi$($oAcute)n {dimension.name}" }
    "{player.name} explore l'Overworld" = @{ en_us = "{player.name} explores the Overworld"; es_es = "{player.name} explora el Overworld" }
    "Dans l'Overworld" = @{ en_us = "In the Overworld"; es_es = "En el Overworld" }
    "{player.name} traverse le Nether" = @{ en_us = "{player.name} travels through the Nether"; es_es = "{player.name} recorre el Nether" }
    "Dans le Nether" = @{ en_us = "In the Nether"; es_es = "En el Nether" }
    "{player.name} marche dans l'End" = @{ en_us = "{player.name} walks through the End"; es_es = "{player.name} recorre el End" }
    "Dans l'End" = @{ en_us = "In the End"; es_es = "En el End" }
    "Serveur Minecraft" = @{ en_us = "Minecraft server"; es_es = "Servidor de Minecraft" }
    "Un serveur Minecraft" = @{ en_us = "A Minecraft server"; es_es = "Un servidor de Minecraft" }
    "Joue sur {server.name}" = @{ en_us = "Playing on {server.name}"; es_es = "Jugando en {server.name}" }
    "Create Me a Home {general.version}" = @{ en_us = "Create Me a Home {general.version}"; es_es = "Create Me a Home {general.version}" }
    "Dans le menu principal" = @{ en_us = "In the main menu"; es_es = "En el men$($uAcute) principal" }
    "{player.name} prépare son retour au foyer" = @{ en_us = "{player.name} is preparing to return home"; es_es = "{player.name} se prepara para volver a casa" }
    "{player.name} prÃ©pare son retour au foyer" = @{ en_us = "{player.name} is preparing to return home"; es_es = "{player.name} se prepara para volver a casa" }
    "Chargement..." = @{ en_us = "Loading..."; es_es = "Cargando..." }
    "Create Me a Home se charge" = @{ en_us = "Create Me a Home is loading"; es_es = "Create Me a Home se est$($aAcute) cargando" }
    "Démarrage du jeu..." = @{ en_us = "Starting the game..."; es_es = "Iniciando el juego..." }
    "DÃ©marrage du jeu..." = @{ en_us = "Starting the game..."; es_es = "Iniciando el juego..." }
    "Joue sur un serveur LAN" = @{ en_us = "Playing on a LAN server"; es_es = "Jugando en un servidor LAN" }
    "Joue en solo" = @{ en_us = "Playing solo"; es_es = "Jugando en solitario" }
    "{player.name} construit son monde" = @{ en_us = "{player.name} is building their world"; es_es = "{player.name} construye su mundo" }
    "Aventure en solo" = @{ en_us = "Single-player adventure"; es_es = "Aventura en solitario" }
    "Joue sur {server.motd.raw}" = @{ en_us = "Playing on {server.motd.raw}"; es_es = "Jugando en {server.motd.raw}" }
    "{player.name} parcourt la liste des serveurs" = @{ en_us = "{player.name} is browsing the server list"; es_es = "{player.name} consulta la lista de servidores" }
    "Recherche un serveur" = @{ en_us = "Searching for a server"; es_es = "Buscando un servidor" }
    "{player.name} rejoint une partie" = @{ en_us = "{player.name} is joining a game"; es_es = "{player.name} se une a una partida" }
    "Connexion en cours..." = @{ en_us = "Connecting..."; es_es = "Conectando..." }
    "{player.name} cherche un Realm" = @{ en_us = "{player.name} is looking for a Realm"; es_es = "{player.name} busca un Realm" }
    "Parcourt les Realms" = @{ en_us = "Browsing Realms"; es_es = "Explorando Realms" }
    "Dans l'écran {screen.name}" = @{ en_us = "On the {screen.name} screen"; es_es = "En la pantalla {screen.name}" }
    "Dans l'Ã©cran {screen.name}" = @{ en_us = "On the {screen.name} screen"; es_es = "En la pantalla {screen.name}" }
    "Tient {item.message.holding}" = @{ en_us = "Holding {item.message.holding}"; es_es = "Sosteniendo {item.message.holding}" }
    "Regarde {entity.target.name}" = @{ en_us = "Looking at {entity.target.name}"; es_es = "Mirando a {entity.target.name}" }
    "Monte {entity.riding.name}" = @{ en_us = "Riding {entity.riding.name}"; es_es = "Montando {entity.riding.name}" }
    "Joue à Create Me a Home" = @{ en_us = "Playing Create Me a Home"; es_es = "Jugando a Create Me a Home" }
    "Joue Ã  Create Me a Home" = @{ en_us = "Playing Create Me a Home"; es_es = "Jugando a Create Me a Home" }
    "{general.mods} mod(s) installÃ©s" = @{ en_us = "{general.mods} mod(s) installed"; es_es = "{general.mods} mod(s) instalados" }
    "Aux coordonnÃ©es {player.position.x}, {player.position.z}" = @{ en_us = "At coordinates {player.position.x}, {player.position.z}"; es_es = "En las coordenadas {player.position.x}, {player.position.z}" }
    "{server.players.current} / {server.players.max} joueur(s)" = @{ en_us = "{server.players.current} / {server.players.max} player(s)"; es_es = "{server.players.current} / {server.players.max} jugador(es)" }
    "Vie : {player.health.current}/{player.health.max}" = @{ en_us = "Health: {player.health.current}/{player.health.max}"; es_es = "Salud: {player.health.current}/{player.health.max}" }
    "Objets : {item.main_hand.message}" = @{ en_us = "Items: {item.main_hand.message}"; es_es = "Objetos: {item.main_hand.message}" }
    "Avec {player.name}" = @{ en_us = "With {player.name}"; es_es = "Con {player.name}" }
    "Dans {world.name}" = @{ en_us = "In {world.name}"; es_es = "En {world.name}" }
}

$translations["{general.mods} mod(s) install$([char]0xFFFD)s"] = @{ en_us = "{general.mods} mod(s) installed"; es_es = "{general.mods} mod(s) instalados" }
$translations["Aux coordonn$([char]0xFFFD)es {player.position.x}, {player.position.z}"] = @{ en_us = "At coordinates {player.position.x}, {player.position.z}"; es_es = "En las coordenadas {player.position.x}, {player.position.z}" }

function Convert-Value([object]$value, [string]$locale) {
    if ($value -is [string]) {
        if ($translations.ContainsKey($value)) { return $translations[$value][$locale] }
        return $value
    }
    if ($value -is [System.Collections.IList]) {
        foreach ($i in 0..($value.Count - 1)) { $value[$i] = Convert-Value $value[$i] $locale }
        return $value
    }
    if ($null -ne $value -and $value.PSObject.Properties) {
        foreach ($property in @($value.PSObject.Properties)) {
            $property.Value = Convert-Value $property.Value $locale
        }
    }
    return $value
}

foreach ($locale in @("en_us", "es_es")) {
    $copy = Convert-Value ($sourceObject | ConvertTo-Json -Depth 100 | ConvertFrom-Json) $locale
    $copy.accessibilitySettings.languageId = $locale
    if ($locale -eq "en_us") {
        $copy.displaySettings.dynamicVariables.mods = "{general.mods} mod(s) installed"
        $copy.displaySettings.dynamicVariables.player_info_coordinate = "At coordinates {player.position.x}, {player.position.z}"
    } else {
        $copy.displaySettings.dynamicVariables.mods = "{general.mods} mod(s) instalados"
        $copy.displaySettings.dynamicVariables.player_info_coordinate = "En las coordenadas {player.position.x}, {player.position.z}"
    }
    $destination = Join-Path (Split-Path -Parent $Source) ("craftpresence.{0}.json" -f $locale)
    $json = $copy | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($destination, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
}

if ($ActivateLocale) {
    $activeSource = Join-Path (Split-Path -Parent $Source) ("craftpresence.{0}.json" -f $ActivateLocale)
    Copy-Item -LiteralPath $activeSource -Destination $Source -Force
}
