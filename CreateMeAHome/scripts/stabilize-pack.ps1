# stabilize-pack.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\stabilize-pack.ps1
#
# Objectif:
# - Désactiver les doublons/problèmes probables
# - Définir side = client/server/both dans les fichiers .pw.toml
# - Refresh packwiz
# - Export Modrinth .mrpack

param(
    [string]$PackDir = ".",
    [switch]$NoExport,
    [switch]$NoBackup
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

function Write-Title($Text) {
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
}

function Write-Ok($Text) {
    Write-Host "[OK] $Text" -ForegroundColor Green
}

function Write-Warn($Text) {
    Write-Host "[WARN] $Text" -ForegroundColor Yellow
}

function Write-Info($Text) {
    Write-Host "[INFO] $Text" -ForegroundColor Gray
}

function Resolve-ModMetaFile($Slug) {
    $patterns = @(
        "mods\$Slug.pw.toml",
        "mods\$Slug.pw",
        "$Slug.pw.toml",
        "$Slug.pw"
    )

    foreach ($pattern in $patterns) {
        $path = Join-Path $PackDir $pattern
        if (Test-Path $path) {
            return (Resolve-Path $path).Path
        }
    }

    # Fallback case-insensitive search
    $modsDir = Join-Path $PackDir "mods"
    if (Test-Path $modsDir) {
        $found = Get-ChildItem -Path $modsDir -File -Recurse |
            Where-Object {
                $_.Name -ieq "$Slug.pw.toml" -or
                $_.Name -ieq "$Slug.pw" -or
                $_.BaseName -ieq "$Slug.pw"
            } |
            Select-Object -First 1

        if ($found) {
            return $found.FullName
        }
    }

    return $null
}

function Disable-Mod($Slug, $ReasonFolder) {
    $file = Resolve-ModMetaFile $Slug

    if (-not $file) {
        Write-Warn "Introuvable, ignoré : $Slug"
        return
    }

    $disabledRoot = Join-Path $PackDir "mods-disabled"
    $targetDir = Join-Path $disabledRoot $ReasonFolder

    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir | Out-Null
    }

    $target = Join-Path $targetDir (Split-Path $file -Leaf)

    if (Test-Path $target) {
        $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $target = Join-Path $targetDir "$timestamp-$((Split-Path $file -Leaf))"
    }

    Move-Item -Path $file -Destination $target
    Write-Ok "Désactivé : $Slug -> mods-disabled/$ReasonFolder"
}

function Set-ModSide($Slug, $Side) {
    $file = Resolve-ModMetaFile $Slug

    if (-not $file) {
        Write-Warn "Side non appliqué, introuvable : $Slug"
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
    Write-Ok "Side défini : $Slug = $Side"
}

function Require-Packwiz {
    $cmd = Get-Command packwiz -ErrorAction SilentlyContinue
    if (-not $cmd) {
        throw "packwiz est introuvable dans le PATH. Installe packwiz ou ajoute-le au PATH avant de lancer ce script."
    }
}

Write-Title "Vérification du dossier packwiz"

$PackDir = (Resolve-Path $PackDir).Path
Set-Location $PackDir

if (-not (Test-Path (Join-Path $PackDir "pack.toml"))) {
    throw "Aucun pack.toml trouvé dans $PackDir. Lance le script à la racine du modpack."
}

Require-Packwiz

Write-Ok "pack.toml trouvé"
Write-Ok "packwiz trouvé"

if (-not $NoBackup) {
    Write-Title "Sauvegarde"

    $backupDir = Join-Path $PackDir ("backup-before-stabilize-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
    New-Item -ItemType Directory -Path $backupDir | Out-Null

    Copy-Item -Path (Join-Path $PackDir "pack.toml") -Destination $backupDir -Force

    if (Test-Path (Join-Path $PackDir "index.toml")) {
        Copy-Item -Path (Join-Path $PackDir "index.toml") -Destination $backupDir -Force
    }

    if (Test-Path (Join-Path $PackDir "mods")) {
        Copy-Item -Path (Join-Path $PackDir "mods") -Destination $backupDir -Recurse -Force
    }

    Write-Ok "Backup créé : $backupDir"
}

Write-Title "Désactivation des doublons / mods à tester sans"

# Suppressions immédiates conseillées dans l'audit
$removeImmediate = @(
    "farmers-delight-fabric",
    "sodium-extras",
    "jei",
    "log-begone",
    "log-cleaner"
)

foreach ($slug in $removeImmediate) {
    Disable-Mod $slug "01-doublons-et-redondants"
}

# Mods à mettre de côté pour test comparatif
$reviewInventory = @(
    "mouse-wheelie",
    "inventory-management",
    "clientsort"
)

foreach ($slug in $reviewInventory) {
    Disable-Mod $slug "02-inventory-a-tester-plus-tard"
}

# End trop chargé : on garde BetterEnd/BCLib/YUNG au début, on met les gros overlays de côté
$reviewEnd = @(
    "stellarity",
    "eldritch-end",
    "qraftys-end-villages"
)

foreach ($slug in $reviewEnd) {
    Disable-Mod $slug "03-end-a-tester-plus-tard"
}

# C2ME est utile mais à activer après stabilité worldgen
$lateOptimization = @(
    "c2me-fabric"
)

foreach ($slug in $lateOptimization) {
    Disable-Mod $slug "04-optimisation-avancee-a-tester-plus-tard"
}

Write-Title "Définition des mods client-only"

$clientOnly = @(
    "3dskinlayers",
    "advancement-plaques",
    "advancementinfo",
    "ambientsounds",
    "appleskin",
    "better-mount-hud",
    "boat-item-view",
    "camerapture",
    "chat-heads",
    "cherished-worlds",
    "continuity",
    "cubes-without-borders",
    "detail-armor-bar",
    "do-a-barrel-roll",
    "drippy-loading-screen",
    "dynamiccrosshair",
    "eating-animation",
    "emi",
    "emi-create-schematics",
    "emi-enchanting",
    "emi-loot",
    "emi-ores",
    "emiffect",
    "emitrades",
    "emojiful",
    "entityculling",
    "euphoria-patches",
    "extreme_sound_muffler",
    "fabrishot",
    "fancymenu",
    "fastquit",
    "gui-effect-timer",
    "immediatelyfast",
    "indium",
    "iris",
    "iris-flw-compat",
    "jade",
    "jade-addons-fabric",
    "lambdynamiclights",
    "language-reload",
    "legendary-tooltips",
    "modmenu",
    "morechathistory",
    "moreculling",
    "no-resource-pack-warnings",
    "not-enough-animations",
    "notenoughcrashes",
    "presence-footsteps",
    "reeses-sodium-options",
    "rebind-narrator",
    "rrls",
    "screenshot-to-clipboard",
    "screenshot-viewer",
    "sodium",
    "sodium-extra",
    "sodium-options-api",
    "sodium-options-mod-compat",
    "sound-physics-remastered",
    "tool-stats",
    "travelers-titles",
    "visuality",
    "wakes",
    "xaeros-minimap",
    "xaeros-world-map"
)

foreach ($slug in $clientOnly) {
    Set-ModSide $slug "client"
}

Write-Title "Définition des mods server-side"

$serverSide = @(
    "accelerated-decay",
    "achievements-optimizer",
    "areas",
    "biome-spawn-point",
    "boat-break-fix",
    "chunk-loaders",
    "chunk-schedudeler",
    "chunky",
    "crops-love-rain",
    "darksmelting",
    "debugify",
    "despawning-eggs-hatch",
    "enchanter-fix",
    "experienced_crops",
    "extra-thicc-packets",
    "faster-random",
    "fire-spread-tweaks",
    "flower-tweaks",
    "globalpacks",
    "grass-seeds",
    "healing-campfire",
    "hoe-tweaks",
    "item-obliterator",
    "just-mob-heads",
    "kubejs",
    "lazydfu",
    "leaf-me-alone",
    "lithostitched",
    "lootr",
    "modernfix",
    "no-animal-tempt-delay",
    "no-chat-reports",
    "noisium",
    "open-loader",
    "open-parties-and-claims",
    "packet-fixer",
    "paxi",
    "polymorph",
    "preloading-tricks",
    "recipe-generator",
    "rightclickharvest",
    "simple-datapacks",
    "spark",
    "starter-kit",
    "structure-layout-optimizer",
    "trade-cycling",
    "vein-mining",
    "yosbr",
    "you-shall-not-spawn"
)

foreach ($slug in $serverSide) {
    Set-ModSide $slug "server"
}

Write-Title "Définition des mods both"

$bothSide = @(
    "advanced-netherite",
    "alcocraft",
    "allthetrims",
    "almanac",
    "amendments",
    "animal_feeding_trough",
    "aquamirae",
    "architectury-api",
    "armor-statues",
    "armourers-workshop",
    "arrow+",
    "arrow-collector",
    "athena-ctm",
    "attributefix",
    "azurelib",
    "balm",
    "bclib",
    "beautify-refabricated",
    "better-archeology",
    "better-climbing",
    "better-compatibility-checker",
    "better-than-mending",
    "betterend",
    "betternether",
    "biome_particle_weather",
    "bl4cks-sit",
    "block-runner",
    "boids",
    "bookshelf-lib",
    "bottled-air",
    "bridging-mod",
    "bronze",
    "carrasconlib",
    "carry-on",
    "celestial-config",
    "chefs-delight",
    "chipped-x-create-fabric",
    "chipped",
    "chroma-lights",
    "cicada",
    "cloth-config",
    "clutter",
    "cluttered",
    "collective",
    "comforts",
    "companion",
    "connectiblechains",
    "convenient-decor",
    "convenient-name-tags",
    "coolrain",
    "copycats",
    "corgilib",
    "coroutil",
    "crate-delight",
    "create-contraption-creatures",
    "create-contraption-terminals",
    "create-deco",
    "create-fabric",
    "create-ironworks",
    "create-peaceful",
    "create-steam-n-rails",
    "create-structures",
    "createz",
    "create_oxidized",
    "creativecore",
    "cristel-lib",
    "ct-overhaul-village",
    "ctov-beautify-compat",
    "cycle-paintings",
    "dark-paintings",
    "data-anchor",
    "deeperdarker",
    "delightful-creators",
    "deltaboxlib",
    "diagonal-fences",
    "diagonal-walls",
    "diagonal-windows",
    "display-delight-fabric",
    "do-api",
    "double-doors",
    "duckling",
    "dungeons-and-taverns",
    "dungeons-and-taverns-ancient-city-overhaul",
    "dungeons-and-taverns-pillager-outpost-overhaul",
    "dungeons-and-taverns-stronghold-overhaul",
    "dungeons-and-taverns-swamp-hut-overhaul",
    "dusty-decorations",
    "easy-magic",
    "ebe",
    "elytra_trinket",
    "embers-underground-rooms",
    "enders-delight",
    "enhanced-celestials",
    "even-more-levelz-support",
    "evenmoreinstruments",
    "exposure",
    "exposure-catalog",
    "exposure-polaroid",
    "extra-mod-integrations",
    "extra-trinkets",
    "fabric-api",
    "fabric-language-kotlin",
    "fadeless",
    "farmers-delight-refabricated",
    "farmers-knives",
    "faux-custom-entity-data",
    "ferrite-core",
    "fetzis-asian-decoration",
    "fetzis-displays",
    "forge-config-api-port",
    "fragmentum",
    "friends-and-foes",
    "frozenlib",
    "fzzy-config",
    "geckoanimfix",
    "geckolib",
    "genshin-instruments",
    "geophilic",
    "gliders",
    "glitchcore",
    "golem-overhaul",
    "grind-enchantments",
    "handcrafted",
    "hearth-and-home",
    "hexalia",
    "iceberg",
    "icterine",
    "immersive-aircraft",
    "immersive-machinery",
    "immersive-winds",
    "improved-pillager-outpost",
    "improved-sign-editing",
    "improved-signs",
    "incendium",
    "inventory-mending",
    "inventory-totem",
    "ironchests",
    "jamlib",
    "joy-of-painting",
    "jump-over-fences",
    "just-hammers",
    "kiwi",
    "knight-quest",
    "konkrete",
    "labels",
    "lavender",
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
    "levelz",
    "levelz-additions",
    "library-ferret",
    "libz",
    "lithium",
    "lmd",
    "lmft",
    "loot-journal",
    "macaws-paintings",
    "macaws-paths-and-pavings",
    "malilib",
    "manure",
    "mariums-soulslike-weaponry",
    "mavapi",
    "mavm",
    "mcpitanlibarch",
    "melody",
    "midnightlib",
    "miners-moon",
    "mixin-conflict-helper",
    "mixintrace",
    "mmmmmmmmmmmm",
    "modelfix",
    "modern-world-creation",
    "modmenu-badges-lib",
    "moonlight",
    "more-chiseled-bookshelf-variants",
    "more-enchantment-info",
    "mythic-upgrades",
    "naturalist",
    "naturally-charged-creepers",
    "naturally-trimmed",
    "natures-compass",
    "natures-delight",
    "natures-spirit",
    "necronomicon",
    "nethers-delight-refabricated",
    "niftycarts",
    "notenoughrecipebook",
    "nuit",
    "nuit-interop",
    "nutritious-milk",
    "obscure-api",
    "obsidian-equipment",
    "oceans-delight",
    "octo-lib",
    "oh-the-biomes-weve-gone",
    "oh-the-trees-youll-grow",
    "omnilib",
    "owo-lib",
    "pale-garden-backport",
    "pandalib",
    "pandas-falling-trees",
    "particle-rain",
    "partyaddon",
    "patchouli",
    "peaceful-hunger",
    "peaceful-moon",
    "perfect-plushies",
    "pet-names",
    "piglin-names",
    "platform",
    "polymorphic-toms-simple-storag",
    "prism-lib",
    "puddles-floods",
    "puzzle",
    "puzzles-lib",
    "radiant-gear",
    "rain-be-gone-ritual",
    "random-village-names",
    "ranged-weapon-api",
    "realistic-bees",
    "regions-unexplored",
    "repurposed-structures-fabric",
    "resourceful-config",
    "resourceful-lib",
    "rethinking-ores",
    "rhino",
    "ribbits",
    "roadarchitect",
    "secure-crops",
    "serene-seasons",
    "show-me-what-you-got",
    "shulker-drops-two",
    "simple-copper-pipes",
    "simple-voice-chat",
    "skeleton-horse-spawn",
    "slice-and-dice",
    "smarter-farmers-farmers-replant",
    "sooty-chimneys-fabric",
    "sophisticated-backpacks-(unoffical-fabric-port)",
    "sophisticated-core-(unofficial-fabric-port)",
    "sophisticated-storage-(unofficial-fabric-port)",
    "sparsestructures",
    "spawn-mod",
    "spelunkery",
    "stack-refill",
    "stackdeobf",
    "stray-spawn",
    "structure-credits",
    "subtle-effects",
    "super-duper-grabber",
    "supermartijn642s-config-lib",
    "supermartijn642s-core-lib",
    "supplementaries",
    "supplementaries-squared",
    "tectonic",
    "terrablender",
    "the-roads-more-travelled",
    "things",
    "tidal-towns",
    "toms-storage",
    "towns-and-towers",
    "trash-cans",
    "trashslot",
    "trims-overhaul",
    "trinkets",
    "trowel",
    "twigs",
    "txnilib",
    "universal-bone-meal",
    "universal-sawmill",
    "vanillabackport",
    "via-romana",
    "village-healthcare",
    "villager-names",
    "villagersplus",
    "villages-and-pillages",
    "welcome-screen",
    "what-are-they-up-to",
    "why-stacks-of-16",
    "wirelessredstone",
    "wool-tweaks",
    "yacl",
    "yungs-api",
    "yungs-better-dungeons",
    "yungs-better-end-island",
    "yungs-better-mineshafts",
    "yungs-better-nether-fortresses",
    "yungs-better-strongholds",
    "yungs-bridges",
    "yungs-extras",
    "zipline",
    "zombie-horse-spawn",
    "zombie-villagers-from-spawner"
)

foreach ($slug in $bothSide) {
    Set-ModSide $slug "both"
}

Write-Title "Refresh packwiz"

packwiz refresh

Write-Ok "Index packwiz rafraîchi"

if (-not $NoExport) {
    Write-Title "Export Modrinth"

    $exportName = "stabilized-fabric-1.20.1-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".mrpack"

    packwiz modrinth export -o $exportName

    Write-Ok "Export créé : $exportName"
}

Write-Title "Résumé"

Write-Host "Mods désactivés dans : mods-disabled/" -ForegroundColor Yellow
Write-Host ""
Write-Host "À tester ensuite dans cet ordre :" -ForegroundColor Cyan
Write-Host "1. Lancement client"
Write-Host "2. Lancement serveur"
Write-Host "3. Création monde solo"
Write-Host "4. Génération chunks Overworld"
Write-Host "5. Nether"
Write-Host "6. End"
Write-Host "7. Create"
Write-Host "8. Farmer's Delight / Let's Do"
Write-Host ""
Write-Host "Mods à réactiver plus tard un par un :" -ForegroundColor Cyan
Write-Host "- c2me-fabric"
Write-Host "- stellarity"
Write-Host "- eldritch-end"
Write-Host "- qraftys-end-villages"
Write-Host "- inventory-management / mouse-wheelie / clientsort"
Write-Host "- jei si EMI ne suffit pas"
Write-Host ""
Write-Ok "Stabilisation terminée"
