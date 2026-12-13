# packwiz-pillar-tester.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\packwiz-pillar-tester.ps1
#
# Objectif:
# - Tester un gros modpack Fabric 1.20.1 par piliers
# - Activer/désactiver des groupes de mods
# - Exporter des .mrpack étape par étape
# - Garder une trace claire de ce qui est activé

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

# ------------------------------------------------------------
# CONFIG
# ------------------------------------------------------------

$PackDir = (Resolve-Path ".").Path
$ModsDir = Join-Path -Path $PackDir -ChildPath "mods"
$DisabledDir = Join-Path -Path $PackDir -ChildPath "mods-disabled"
$ProfilesDir = Join-Path -Path $PackDir -ChildPath "test-profiles"
$ExportsDir = Join-Path -Path $PackDir -ChildPath "exports"

$AllDisabledDir = Join-Path -Path $DisabledDir -ChildPath "00-all-disabled"
$KnownBadDir = Join-Path -Path $DisabledDir -ChildPath "99-known-bad"

# ------------------------------------------------------------
# UTILS
# ------------------------------------------------------------

function Write-Title($Text) {
    Clear-Host
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host " $Text" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Section($Text) {
    Write-Host ""
    Write-Host "---- $Text ----" -ForegroundColor Cyan
}

function Write-Ok($Text) {
    Write-Host "[OK] $Text" -ForegroundColor Green
}

function Write-Warn($Text) {
    Write-Host "[WARN] $Text" -ForegroundColor Yellow
}

function Write-Err($Text) {
    Write-Host "[ERR] $Text" -ForegroundColor Red
}

function Pause-Menu {
    Write-Host ""
    Read-Host "Appuie sur Entrée pour continuer"
}

function Ensure-Dirs {
    foreach ($dir in @($ModsDir, $DisabledDir, $ProfilesDir, $ExportsDir, $AllDisabledDir, $KnownBadDir)) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir | Out-Null
        }
    }
}

function Require-Packwiz {
    $cmd = Get-Command packwiz -ErrorAction SilentlyContinue
    if (-not $cmd) {
        throw "packwiz est introuvable dans le PATH."
    }

    if (-not (Test-Path (Join-Path $PackDir "pack.toml"))) {
        throw "Aucun pack.toml trouvé. Lance le script à la racine du modpack."
    }
}

function Get-ModFile($Slug) {
    $possible = @(
        (Join-Path -Path $ModsDir -ChildPath "$Slug.pw.toml"),
        (Join-Path -Path $ModsDir -ChildPath "$Slug.pw"),
        (Join-Path -Path $AllDisabledDir -ChildPath "$Slug.pw.toml"),
        (Join-Path -Path $AllDisabledDir -ChildPath "$Slug.pw")
    )

    foreach ($path in $possible) {
        if (Test-Path $path) {
            return $path
        }
    }

    $searchRoots = @()

    if (Test-Path $ModsDir) {
        $searchRoots += $ModsDir
    }

    if (Test-Path $DisabledDir) {
        $searchRoots += $DisabledDir
    }

    if ($searchRoots.Count -eq 0) {
        return $null
    }

    $found = Get-ChildItem -Path $searchRoots -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -ieq "$Slug.pw.toml" -or
            $_.Name -ieq "$Slug.pw"
        } |
        Select-Object -First 1

    if ($found) {
        return $found.FullName
    }

    return $null
}

function Move-Mod-To($Slug, $TargetDir) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir | Out-Null
    }

    $file = Get-ModFile $Slug

    if (-not $file) {
        Write-Warn "Introuvable : $Slug"
        return $false
    }

    $currentDir = Split-Path $file -Parent

    if ((Resolve-Path $currentDir).Path -eq (Resolve-Path $TargetDir).Path) {
        return $true
    }

    $target = Join-Path $TargetDir (Split-Path $file -Leaf)

    if (Test-Path $target) {
        Remove-Item $target -Force
    }

    Move-Item -Path $file -Destination $target
    return $true
}

function Enable-Mod($Slug) {
    $result = Move-Mod-To $Slug $ModsDir
    if ($result) {
        Write-Ok "Activé : $Slug"
    }
}

function Disable-Mod($Slug, $Reason = "manual-disabled") {
    $targetDir = Join-Path $DisabledDir $Reason
    $result = Move-Mod-To $Slug $targetDir
    if ($result) {
        Write-Ok "Désactivé : $Slug"
    }
}

function Disable-All-Mods {
    Write-Section "Désactivation de tous les mods"

    Get-ChildItem -Path $ModsDir -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "*.pw" -or $_.Name -like "*.pw.toml" } |
        ForEach-Object {
            $target = Join-Path $AllDisabledDir $_.Name
            if (Test-Path $target) {
                Remove-Item $target -Force
            }
            Move-Item $_.FullName $target
            Write-Host "Désactivé : $($_.Name)" -ForegroundColor DarkGray
        }

    Write-Ok "Tous les mods sont dans mods-disabled/00-all-disabled"
}

function Refresh-Pack {
    Write-Section "packwiz refresh"
    packwiz refresh
    Write-Ok "Refresh terminé"
}

function Export-Pack($Name) {
    if (-not (Test-Path $ExportsDir)) {
        New-Item -ItemType Directory -Path $ExportsDir | Out-Null
    }

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $output = Join-Path $ExportsDir "$Name-$timestamp.mrpack"

    Write-Section "Export Modrinth"
    packwiz modrinth export -o $output
    Write-Ok "Export créé : $output"
}

function Set-Side($Slug, $Side) {
    $file = Get-ModFile $Slug

    if (-not $file) {
        Write-Warn "Impossible de définir side, introuvable : $Slug"
        return
    }

    $content = Get-Content $file -Raw

    if ($content -match '(?m)^side\s*=') {
        $content = $content -replace '(?m)^side\s*=\s*".*"', "side = `"$Side`""
    }
    elseif ($content -match '(?m)^name\s*=.*$') {
        $content = $content -replace '(?m)^(name\s*=.*)$', "`$1`nside = `"$Side`""
    }
    else {
        $content = "side = `"$Side`"`n" + $content
    }

    Set-Content -Path $file -Value $content -NoNewline
}

function Enable-Group($GroupName, $Mods, $Side = $null) {
    Write-Section "Activation du groupe : $GroupName"

    foreach ($mod in $Mods) {
        Enable-Mod $mod

        if ($Side) {
            Set-Side $mod $Side
        }
    }

    Refresh-Pack
    Export-Pack $GroupName
}

function Disable-Known-Bad {
    Write-Section "Isolation des mods connus comme problématiques"

    $knownBad = @(
        # Doublons / versions problématiques
        "farmers-delight-fabric",
        "sodium-extras",
        "jei",
        "log-begone",
        "log-cleaner",
        "more-enchantment-info",
        "geckoanimfix",

        # Crashs Create / AzureLib / Polymorph vus dans le rapport
        "sooty-chimneys-fabric",
        "create-contraption-creatures",
        "polymorphic-toms-simple-storag",

        # À tester plus tard
        "c2me-fabric",
        "eldritch-end",
        "qraftys-end-villages",
        "mouse-wheelie",
        "inventory-management",
        "clientsort"
    )

    foreach ($mod in $knownBad) {
        Disable-Mod $mod "99-known-bad"
    }

    Refresh-Pack
}

# ------------------------------------------------------------
# GROUPES DE TEST
# ------------------------------------------------------------

$Libraries = @(
    "fabric-api",
    "fabric-language-kotlin",
    "architectury-api",
    "cloth-config",
    "yacl",
    "modmenu",
    "owo-lib",
    "patchouli",
    "geckolib",
    "azurelib",
    "moonlight",
    "resourceful-lib",
    "resourceful-config",
    "balm",
    "bookshelf-lib",
    "supermartijn642s-core-lib",
    "supermartijn642s-config-lib",
    "forge-config-api-port",
    "puzzles-lib",
    "konkrete",
    "iceberg",
    "midnightlib",
    "creativecore",
    "frozenlib",
    "libz",
    "jamlib",
    "kiwi",
    "cristel-lib",
    "corgilib",
    "glitchcore",
    "cicada",
    "do-api",
    "mavapi",
    "mcpitanlibarch",
    "necronomicon",
    "octo-lib",
    "prism-lib",
    "platform",
    "omnilib",
    "pandalib",
    "carrasconlib",
    "deltaboxlib",
    "library-ferret",
    "lavender",
    "melody",
    "faux-custom-entity-data",
    "ranged-weapon-api",
    "knightlib",
    "lithostitched"
)

$Optimisation = @(
    "sodium",
    "sodium-extra",
    "reeses-sodium-options",
    "sodium-options-api",
    "sodium-options-mod-compat",
    "indium",
    "iris",
    "iris-flw-compat",
    "lithium",
    "ferrite-core",
    "modernfix",
    "immediatelyfast",
    "entityculling",
    "moreculling",
    "badoptimizations",
    "debugify",
    "noisium",
    "lazydfu",
    "rrls",
    "fastquit",
    "memoryleakfix",
    "faster-random"
)

$Worldgen = @(
    "tectonic",
    "terrablender",
    "regions-unexplored",
    "oh-the-biomes-weve-gone",
    "oh-the-trees-youll-grow",
    "natures-spirit",
    "geophilic",
    "biome-spawn-point",
    "biome_particle_weather",
    "modern-world-creation"
)

$Structures = @(
    "repurposed-structures-fabric",
    "towns-and-towers",
    "dungeons-and-taverns",
    "dungeons-and-taverns-ancient-city-overhaul",
    "dungeons-and-taverns-pillager-outpost-overhaul",
    "dungeons-and-taverns-stronghold-overhaul",
    "dungeons-and-taverns-swamp-hut-overhaul",
    "yungs-api",
    "yungs-better-dungeons",
    "yungs-better-mineshafts",
    "yungs-better-strongholds",
    "yungs-better-nether-fortresses",
    "yungs-bridges",
    "yungs-extras",
    "ct-overhaul-village",
    "ctov-beautify-compat",
    "improved-pillager-outpost",
    "tidal-towns",
    "sparsestructures",
    "structure-layout-optimizer",
    "structure-credits",
    "embers-underground-rooms",
    "create-structures"
)

$Nether = @(
    "bclib",
    "betternether",
    "incendium",
    "nethers-delight-refabricated"
)

$End = @(
    "bclib",
    "betterend",
    "yungs-better-end-island"
)

$Create = @(
    "create-fabric",
    "create-deco",
    "create-steam-n-rails",
    "copycats",
    "create-structures",
    "create-ironworks",
    "create-peaceful",
    "createz",
    "create_oxidized",
    "chipped-x-create-fabric",
    "delightful-creators",
    "slice-and-dice",
    "emi-create-schematics"
)

$FarmFood = @(
    "farmers-delight-refabricated",
    "chefs-delight",
    "crate-delight",
    "display-delight-fabric",
    "enders-delight",
    "oceans-delight",
    "natures-delight",
    "farmers-knives",
    "lets-do-addon-compat",
    "lets-do-addon-structures",
    "lets-do-bakery-farmcharm-compat",
    "lets-do-beachparty",
    "lets-do-bloomingnature",
    "lets-do-brewery-farmcharm-compat",
    "lets-do-candlelight-farmcharm-compat",
    "lets-do-compat-levelz",
    "lets-do-emi-compat",
    "lets-do-farm-charm",
    "lets-do-herbalbrews",
    "lets-do-meadow",
    "lets-do-vinery",
    "lets-do-wildernature",
    "manure",
    "nutritious-milk",
    "rightclickharvest",
    "smarter-farmers-farmers-replant",
    "experienced_crops",
    "crops-love-rain",
    "secure-crops"
)

$RpgMobsProgression = @(
    "levelz",
    "levelz-additions",
    "even-more-levelz-support",
    "mariums-soulslike-weaponry",
    "mythic-upgrades",
    "advanced-netherite",
    "obsidian-equipment",
    "trims-overhaul",
    "naturally-trimmed",
    "allthetrims",
    "things",
    "extra-trinkets",
    "elytra_trinket",
    "aquamirae",
    "deeperdarker",
    "friends-and-foes",
    "naturalist",
    "duckling",
    "ribbits",
    "golem-overhaul",
    "villagersplus",
    "villages-and-pillages",
    "village-healthcare",
    "zombie-villagers-from-spawner",
    "zombie-horse-spawn",
    "skeleton-horse-spawn",
    "stray-spawn",
    "naturally-charged-creepers",
    "you-shall-not-spawn",
    "spawn-mod"
)

$StorageDecorTransport = @(
    "chipped",
    "handcrafted",
    "beautify-refabricated",
    "supplementaries",
    "supplementaries-squared",
    "twigs",
    "amendments",
    "diagonal-fences",
    "diagonal-walls",
    "diagonal-windows",
    "connectiblechains",
    "convenient-decor",
    "dusty-decorations",
    "fetzis-asian-decoration",
    "fetzis-displays",
    "dark-paintings",
    "macaws-paintings",
    "macaws-paths-and-pavings",
    "more-chiseled-bookshelf-variants",
    "perfect-plushies",
    "clutter",
    "cluttered",
    "ironchests",
    "sophisticated-core-(unofficial-fabric-port)",
    "sophisticated-backpacks-(unoffical-fabric-port)",
    "sophisticated-storage-(unofficial-fabric-port)",
    "toms-storage",
    "trash-cans",
    "simple-copper-pipes",
    "wirelessredstone",
    "roadarchitect",
    "via-romana",
    "the-roads-more-travelled",
    "immersive-aircraft",
    "niftycarts",
    "gliders",
    "zipline",
    "pandas-falling-trees"
)

$QoLClient = @(
    "emi",
    "emi-enchanting",
    "emi-loot",
    "emi-ores",
    "emiffect",
    "emitrades",
    "jade",
    "jade-addons-fabric",
    "appleskin",
    "xaeros-minimap",
    "xaeros-world-map",
    "mouse-tweaks",
    "stack-refill",
    "trashslot",
    "inventory-totem",
    "inventory-mending",
    "dynamiccrosshair",
    "better-mount-hud",
    "detail-armor-bar",
    "gui-effect-timer",
    "chat-heads",
    "morechathistory",
    "no-chat-reports",
    "no-resource-pack-warnings",
    "rebind-narrator",
    "screenshot-to-clipboard",
    "screenshot-viewer",
    "fabrishot",
    "legendary-tooltips",
    "tool-stats",
    "advancementinfo",
    "advancement-plaques",
    "notenoughcrashes",
    "notenoughrecipebook",
    "language-reload",
    "cherished-worlds",
    "cubes-without-borders",
    "drippy-loading-screen",
    "fancymenu"
)

$AudioVisualClient = @(
    "ambientsounds",
    "presence-footsteps",
    "sound-physics-remastered",
    "visuality",
    "wakes",
    "lambdynamiclights",
    "eating-animation",
    "not-enough-animations",
    "3dskinlayers",
    "boat-item-view",
    "do-a-barrel-roll",
    "euphoria-patches",
    "continuity",
    "athena-ctm",
    "modelfix",
    "ebe",
    "subtle-effects",
    "particle-rain",
    "coolrain",
    "puddles-floods",
    "living-wind",
    "windy-configurable",
    "chroma-lights",
    "extreme_sound_muffler"
)

$ServerTools = @(
    "chunky",
    "chunk-loaders",
    "open-parties-and-claims",
    "simple-voice-chat",
    "spark",
    "kubejs",
    "rhino",
    "paxi",
    "open-loader",
    "globalpacks",
    "simple-datapacks",
    "item-obliterator",
    "recipe-generator",
    "polymorph",
    "lootr",
    "starter-kit",
    "areas",
    "almanac",
    "extra-thicc-packets",
    "packet-fixer",
    "preloading-tricks",
    "mixintrace",
    "mixin-conflict-helper",
    "stackdeobf",
    "better-compatibility-checker",
    "yosbr"
)

# ------------------------------------------------------------
# SCÉNARIOS
# ------------------------------------------------------------

function Scenario-Reset-And-Base {
    Write-Title "Reset complet + base librairies"

    $confirm = Read-Host "Cela va déplacer tous les mods actifs vers mods-disabled/00-all-disabled. Tape OUI pour confirmer"

    if ($confirm -ne "OUI") {
        Write-Warn "Annulé"
        Pause-Menu
        return
    }

    Disable-All-Mods
    Enable-Group "01-base-libraries" $Libraries "both"
    Disable-Known-Bad

    Write-Ok "Base prête. Teste maintenant le lancement Minecraft."
    Pause-Menu
}

function Scenario-Add-Optimisation {
    Write-Title "Pilier 2 : Optimisation"
    Enable-Group "02-optimisation" $Optimisation "client"
    Pause-Menu
}

function Scenario-Add-Worldgen {
    Write-Title "Pilier 3 : Worldgen Overworld"
    Enable-Group "03-worldgen-overworld" $Worldgen "both"

    Write-Host ""
    Write-Host "Test conseillé ensuite en jeu/serveur :" -ForegroundColor Yellow
    Write-Host "/chunky radius 3000"
    Write-Host "/chunky start"

    Pause-Menu
}

function Scenario-Add-Structures {
    Write-Title "Pilier 4 : Structures"
    Enable-Group "04-structures" $Structures "both"

    Write-Host ""
    Write-Host "Test conseillé : créer plusieurs mondes et vérifier villages, mineshafts, donjons, strongholds." -ForegroundColor Yellow

    Pause-Menu
}

function Scenario-Add-Nether {
    Write-Title "Pilier 5 : Nether"
    Enable-Group "05-nether" $Nether "both"

    Write-Host ""
    Write-Host "Test conseillé : entrer dans le Nether, voler en spectator, générer beaucoup de chunks." -ForegroundColor Yellow

    Pause-Menu
}

function Scenario-Add-End {
    Write-Title "Pilier 6 : End stable"
    Enable-Group "06-end-stable" $End "both"

    Write-Host ""
    Write-Host "Note : Stellarity, Eldritch End et Qrafty's End Villages restent désactivés pour l’instant." -ForegroundColor Yellow

    Pause-Menu
}

function Scenario-Add-Create {
    Write-Title "Pilier 7 : Create stable"
    Enable-Group "07-create-stable" $Create "both"

    Write-Host ""
    Write-Host "Mods Create volontairement exclus pour l’instant :" -ForegroundColor Yellow
    Write-Host "- create-contraption-creatures"
    Write-Host "- sooty-chimneys-fabric"
    Write-Host ""
    Write-Host "Ils ont déjà généré des erreurs de classes Create/AzureLib dans ton crash." -ForegroundColor Yellow

    Pause-Menu
}

function Scenario-Add-FarmFood {
    Write-Title "Pilier 8 : Farmer's / Let's Do / Food"
    Enable-Group "08-farming-food" $FarmFood "both"

    Write-Host ""
    Write-Host "Note : farmers-delight-fabric reste désactivé. Base choisie : farmers-delight-refabricated." -ForegroundColor Yellow

    Pause-Menu
}

function Scenario-Add-RpgMobs {
    Write-Title "Pilier 9 : RPG / Mobs / Progression"
    Enable-Group "09-rpg-mobs-progression" $RpgMobsProgression "both"
    Pause-Menu
}

function Scenario-Add-StorageDecorTransport {
    Write-Title "Pilier 10 : Storage / Décoration / Transport"
    Enable-Group "10-storage-decor-transport" $StorageDecorTransport "both"
    Pause-Menu
}

function Scenario-Add-QoLClient {
    Write-Title "Pilier 11 : QoL client"
    Enable-Group "11-qol-client" $QoLClient "client"
    Pause-Menu
}

function Scenario-Add-AudioVisualClient {
    Write-Title "Pilier 12 : Audio / Visuel client"
    Enable-Group "12-audio-visual-client" $AudioVisualClient "client"
    Pause-Menu
}

function Scenario-Add-ServerTools {
    Write-Title "Pilier 13 : Outils serveur"
    Enable-Group "13-server-tools" $ServerTools "both"
    Pause-Menu
}

function Scenario-Export-Current {
    Write-Title "Exporter l’état actuel"
    Refresh-Pack
    Export-Pack "current-state"
    Pause-Menu
}

function Scenario-Show-Active {
    Write-Title "Mods actifs"

    $active = Get-ChildItem -Path $ModsDir -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "*.pw" -or $_.Name -like "*.pw.toml" } |
        Sort-Object Name

    Write-Host "Total actif : $($active.Count)" -ForegroundColor Cyan
    Write-Host ""

    $active | ForEach-Object {
        Write-Host $_.Name
    }

    Pause-Menu
}

function Scenario-Show-Disabled {
    Write-Title "Mods désactivés"

    $disabled = Get-ChildItem -Path $DisabledDir -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "*.pw" -or $_.Name -like "*.pw.toml" } |
        Sort-Object FullName

    Write-Host "Total désactivé : $($disabled.Count)" -ForegroundColor Cyan
    Write-Host ""

    $disabled | ForEach-Object {
        $relative = $_.FullName.Replace($PackDir, ".")
        Write-Host $relative
    }

    Pause-Menu
}

function Scenario-Reenable-Known-Test {
    Write-Title "Réactiver un mod désactivé manuellement"

    $slug = Read-Host "Nom exact du mod à réactiver sans extension, ex: c2me-fabric"

    if ([string]::IsNullOrWhiteSpace($slug)) {
        Write-Warn "Aucun mod indiqué"
        Pause-Menu
        return
    }

    Enable-Mod $slug
    Refresh-Pack
    Export-Pack "manual-reactivation-$slug"

    Pause-Menu
}

function Scenario-Disable-Manual {
    Write-Title "Désactiver un mod manuellement"

    $slug = Read-Host "Nom exact du mod à désactiver sans extension"

    if ([string]::IsNullOrWhiteSpace($slug)) {
        Write-Warn "Aucun mod indiqué"
        Pause-Menu
        return
    }

    Disable-Mod $slug "manual-disabled"
    Refresh-Pack
    Export-Pack "manual-disable-$slug"

    Pause-Menu
}

function Scenario-Experimental-C2ME {
    Write-Title "Test expérimental : C2ME"

    Write-Host "C2ME est utile mais à tester après stabilité worldgen." -ForegroundColor Yellow
    $confirm = Read-Host "Activer c2me-fabric maintenant ? Tape OUI"

    if ($confirm -eq "OUI") {
        Enable-Mod "c2me-fabric"
        Set-Side "c2me-fabric" "both"
        Refresh-Pack
        Export-Pack "experimental-c2me"
    }
    else {
        Write-Warn "Annulé"
    }

    Pause-Menu
}

function Scenario-Experimental-End {
    Write-Title "Test expérimental : extensions End"

    Write-Host "Choisis UN SEUL mod à tester à la fois." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. eldritch-end"
    Write-Host "2. stellarity"
    Write-Host "3. qraftys-end-villages"
    Write-Host "4. Annuler"
    Write-Host ""

    $choice = Read-Host "Choix"

    switch ($choice) {
        "1" { $mod = "eldritch-end" }
        "2" { $mod = "stellarity" }
        "3" { $mod = "qraftys-end-villages" }
        default {
            Write-Warn "Annulé"
            Pause-Menu
            return
        }
    }

    Enable-Mod $mod
    Set-Side $mod "both"
    Refresh-Pack
    Export-Pack "experimental-end-$mod"

    Pause-Menu
}

function Scenario-Experimental-CreateBad {
    Write-Title "Test expérimental : addons Create problématiques"

    Write-Host "Ces mods ont déjà généré ou risquent de générer des crashs de classes Create/AzureLib." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. sooty-chimneys-fabric"
    Write-Host "2. create-contraption-creatures"
    Write-Host "3. Annuler"
    Write-Host ""

    $choice = Read-Host "Choix"

    switch ($choice) {
        "1" { $mod = "sooty-chimneys-fabric" }
        "2" { $mod = "create-contraption-creatures" }
        default {
            Write-Warn "Annulé"
            Pause-Menu
            return
        }
    }

    Enable-Mod $mod
    Set-Side $mod "both"
    Refresh-Pack
    Export-Pack "experimental-create-$mod"

    Pause-Menu
}

function Scenario-Full-Stable {
    Write-Title "Activer tous les piliers stables"

    $confirm = Read-Host "Cela active tous les groupes stables, sans les mods connus problématiques. Tape OUI"

    if ($confirm -ne "OUI") {
        Write-Warn "Annulé"
        Pause-Menu
        return
    }

    $groups = @(
        @{ Name = "01-base-libraries"; Mods = $Libraries; Side = "both" },
        @{ Name = "02-optimisation"; Mods = $Optimisation; Side = "client" },
        @{ Name = "03-worldgen-overworld"; Mods = $Worldgen; Side = "both" },
        @{ Name = "04-structures"; Mods = $Structures; Side = "both" },
        @{ Name = "05-nether"; Mods = $Nether; Side = "both" },
        @{ Name = "06-end-stable"; Mods = $End; Side = "both" },
        @{ Name = "07-create-stable"; Mods = $Create; Side = "both" },
        @{ Name = "08-farming-food"; Mods = $FarmFood; Side = "both" },
        @{ Name = "09-rpg-mobs-progression"; Mods = $RpgMobsProgression; Side = "both" },
        @{ Name = "10-storage-decor-transport"; Mods = $StorageDecorTransport; Side = "both" },
        @{ Name = "11-qol-client"; Mods = $QoLClient; Side = "client" },
        @{ Name = "12-audio-visual-client"; Mods = $AudioVisualClient; Side = "client" },
        @{ Name = "13-server-tools"; Mods = $ServerTools; Side = "both" }
    )

    foreach ($group in $groups) {
        Write-Section "Activation : $($group.Name)"
        foreach ($mod in $group.Mods) {
            Enable-Mod $mod
            Set-Side $mod $group.Side
        }
    }

    Disable-Known-Bad
    Refresh-Pack
    Export-Pack "full-stable-pillars"

    Pause-Menu
}

# ------------------------------------------------------------
# MENU
# ------------------------------------------------------------

function Show-Menu {
    Write-Title "Packwiz Pillar Tester - Fabric 1.20.1"

    Write-Host "État conseillé : avance étape par étape, exporte, teste dans Modrinth, puis continue." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1.  Reset complet + activer base librairies"
    Write-Host "2.  Ajouter optimisation"
    Write-Host "3.  Ajouter worldgen Overworld"
    Write-Host "4.  Ajouter structures"
    Write-Host "5.  Ajouter Nether"
    Write-Host "6.  Ajouter End stable"
    Write-Host "7.  Ajouter Create stable"
    Write-Host "8.  Ajouter Farmer's / Let's Do / Food"
    Write-Host "9.  Ajouter RPG / Mobs / Progression"
    Write-Host "10. Ajouter Storage / Décoration / Transport"
    Write-Host "11. Ajouter QoL client"
    Write-Host "12. Ajouter Audio / Visuel client"
    Write-Host "13. Ajouter outils serveur"
    Write-Host ""
    Write-Host "20. Activer tous les piliers stables"
    Write-Host "21. Exporter l’état actuel"
    Write-Host ""
    Write-Host "30. Voir mods actifs"
    Write-Host "31. Voir mods désactivés"
    Write-Host "32. Désactiver un mod manuellement"
    Write-Host "33. Réactiver un mod manuellement"
    Write-Host ""
    Write-Host "40. Test expérimental C2ME"
    Write-Host "41. Test expérimental End : Eldritch / Stellarity / Qrafty's"
    Write-Host "42. Test expérimental addons Create problématiques"
    Write-Host ""
    Write-Host "0. Quitter"
    Write-Host ""
}

# ------------------------------------------------------------
# MAIN
# ------------------------------------------------------------

Ensure-Dirs
Require-Packwiz

while ($true) {
    Show-Menu
    $choice = Read-Host "Choix"

    try {
        switch ($choice) {
            "1"  { Scenario-Reset-And-Base }
            "2"  { Scenario-Add-Optimisation }
            "3"  { Scenario-Add-Worldgen }
            "4"  { Scenario-Add-Structures }
            "5"  { Scenario-Add-Nether }
            "6"  { Scenario-Add-End }
            "7"  { Scenario-Add-Create }
            "8"  { Scenario-Add-FarmFood }
            "9"  { Scenario-Add-RpgMobs }
            "10" { Scenario-Add-StorageDecorTransport }
            "11" { Scenario-Add-QoLClient }
            "12" { Scenario-Add-AudioVisualClient }
            "13" { Scenario-Add-ServerTools }

            "20" { Scenario-Full-Stable }
            "21" { Scenario-Export-Current }

            "30" { Scenario-Show-Active }
            "31" { Scenario-Show-Disabled }
            "32" { Scenario-Disable-Manual }
            "33" { Scenario-Reenable-Known-Test }

            "40" { Scenario-Experimental-C2ME }
            "41" { Scenario-Experimental-End }
            "42" { Scenario-Experimental-CreateBad }

            "0" {
                Write-Host "Fin." -ForegroundColor Green
                break
            }

            default {
                Write-Warn "Choix invalide"
                Pause-Menu
            }
        }
    }
    catch {
        Write-Err $_.Exception.Message
        Pause-Menu
    }
}
