# analyze-minecraft-log.ps1
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\analyze-minecraft-log.ps1 -LogPath .\test-profiles\server-current\logs\latest.log
#
# Analyse un log Minecraft/Fabric et produit un verdict exploitable pour les tests serveur/client.

param(
    [Parameter(Mandatory = $true)]
    [string]$LogPath,
    [string]$LogName = "minecraft-log",
    [string]$OutJson,
    [switch]$FailOnWarnings
)

$ErrorActionPreference = "Stop"
$ScriptsDir = $PSScriptRoot

$LogPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($LogPath)
if (-not (Test-Path $LogPath)) {
    throw "Log introuvable: $LogPath"
}

$lines = @(Get-Content -LiteralPath $LogPath)

function New-Finding($Severity, $Code, $Message, $LineNumber, $LineText, $Recommendation) {
    [pscustomobject]@{
        severity = $Severity
        code = $Code
        message = $Message
        line = $LineNumber
        evidence = $LineText
        recommendation = $Recommendation
    }
}

$findings = @()
$ready = $false
$joinedLocalServer = $false
$emptyHeightRangeReported = $false

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    $lineNumber = $i + 1

    if ($line -match 'Done \([0-9\.,]+s\)! For help, type "help"') {
        $ready = $true
    }

    if ($line -match '(?i)(Joining.*localhost|Connecting to localhost|local game hosted on port|logged in with entity id|joined the game)') {
        $joinedLocalServer = $true
    }

    if ($line -match '(?i)(Mod resolution failed|Could not find required mod|depends on|breaks with|Incompatible mod set)') {
        $findings += New-Finding "fatal" "fabric-resolution" "Fabric signale une resolution de mods impossible." $lineNumber $line "Corriger les dependances, versions Minecraft/Fabric ou retirer le mod mentionne."
        continue
    }

    if ($line -match '(?i)(A crash report has been saved|---- Minecraft Crash Report ----|Failed to start the minecraft server|Could not execute entrypoint|net\.fabricmc\.loader\.impl\.FormattedException)') {
        $findings += New-Finding "fatal" "startup-crash" "Crash ou echec de demarrage detecte." $lineNumber $line "Lire les lignes Caused by suivantes, puis isoler le mod cite dans la pile."
        continue
    }

    if ($line -match '(?i)Lithium Class Analysis Error: .*Lithium handles this error by assuming the class cannot be included in some optimizations') {
        $findings += New-Finding "info" "lithium-class-analysis-skipped" "Lithium ignore une classe de mod incompatible avec son analyse serveur." $lineNumber $line "Non bloquant si le serveur atteint l'etat pret; Lithium desactive seulement l'optimisation pour cette classe."
        continue
    }

    if ($line -match '(?i)\[worlds_together\] Unable to parse Version in jar:') {
        $findings += New-Finding "info" "worlds-together-version-parse" "Worlds Together ne parse pas une version de jar non-semver." $lineNumber $line "Non bloquant si le chargement continue; surveiller seulement les migrations BetterX/BCLib."
        continue
    }

    if ($line -match '\[Rhino\] Failed to get declared methods for com\.lowdragmc\.lowdraglib2\.') {
        $findings += New-Finding "info" "ldlib2-rhino-client-class-scan" "KubeJS (Rhino) ne peut pas lire des classes client de LDLib2, embarque par Ember's Questing, sur le serveur." $lineNumber $line "Non bloquant: ligne INFO de scan des bindings KubeJS; seules les classes d'interface client de LDLib2 sont concernees."
        continue
    }

    if ($line -match "Registry 'ldlib2:attachment_types' was empty after loading") {
        $findings += New-Finding "info" "ldlib2-empty-attachment-registry" "LDLib2, embarque par Ember's Questing, n'enregistre aucun type d'attachement dans ce pack." $lineNumber $line "Non bloquant si Ember's Questing charge ses quetes (Loaded N quests ... 0 problems)."
        continue
    }

    if ($line -match '(?i)(NoClassDefFoundError|ClassCastException|NoSuchMethodError|NoSuchFieldError|MixinTransformerError|MixinApplyError)') {
        $findings += New-Finding "fatal" "runtime-linkage" "Erreur Java de liaison ou mixin critique." $lineNumber $line "Verifier que tous les mods ciblent Minecraft 1.20.1/Fabric et que les bibliotheques requises sont presentes."
        continue
    }

    if ($line -match 'Mixin apply for mod necronomicon failed') {
        $findings += New-Finding "info" "necronomicon-optional-animated-name-mixin" "Necronomicon echoue un mixin optionnel de nom d'item anime." $lineNumber $line "Non bloquant apres validation serveur pret, connexion client et voice chat; le mixin est declare required=false dans le jar Fabric 1.20.1."
        continue
    }

    if ($line -match "Registry 'terraform:boat' was empty after loading") {
        $findings += New-Finding "warn" "terraform-boat-empty" "Le registre terraform:boat est vide au chargement." $lineNumber $line "Surveiller les mods utilisant Terraform/boats; si aucun gameplay lie aux bateaux custom n'est actif, garder comme avertissement non bloquant."
        continue
    }

    if ($line -match 'Method overwrite conflict.*modernfix.*lithium') {
        $findings += New-Finding "warn" "modernfix-lithium-overwrite" "Conflit d'overwrite ModernFix/Lithium ignore par le chargeur." $lineNumber $line "Conserver si le demarrage reste stable; revoir les options ModernFix/Lithium en cas de crash ou corruption de monde."
        continue
    }

    if ($line -match '(?i)Reference map .* could not be read') {
        $findings += New-Finding "info" "missing-refmap" "Refmap manquante, habituellement non bloquant en environnement modde." $lineNumber $line "Ignorer sauf si un crash de mixin suit pour le meme mod."
        continue
    }

    if ($line -match '(?i)@Mixin target .* was not found') {
        $findings += New-Finding "info" "missing-mixin-target" "Cible mixin absente, souvent un mixin client vu cote serveur." $lineNumber $line "Verifier seulement si le mod cite devrait agir cote serveur."
        continue
    }

    if ($line -match '(?i)No data fixer registered for picture_frame') {
        $findings += New-Finding "info" "picture-frame-datafixer" "Camerapture signale un data fixer manquant pour picture_frame." $lineNumber $line "Non bloquant si le client termine son chargement et rejoint le serveur; surveiller seulement en cas de probleme de migration de monde."
        continue
    }

    if ($line -match '(?i)No data fixer registered for\s*$') {
        $findings += New-Finding "info" "empty-datafixer-id" "Un mod signale un data fixer manquant sans identifiant." $lineNumber $line "Non bloquant si le chargement continue et que le client rejoint le serveur; surveiller si une migration de monde echoue."
        continue
    }

    if ($line -match '(?i)No data fixer registered for label') {
        $findings += New-Finding "info" "label-datafixer" "Storage Labels signale un data fixer manquant pour label." $lineNumber $line "Non bloquant si le chargement continue et que le client rejoint le serveur; surveiller seulement en cas de probleme avec les labels existants."
        continue
    }

    if ($line -match '(?i)No data fixer registered for [a-z0-9_.-]+(:[a-z0-9_./-]+)?') {
        $findings += New-Finding "info" "mod-datafixer" "Un mod signale un data fixer manquant pour une entree de registre." $lineNumber $line "Non bloquant si le chargement continue et que le client rejoint le serveur; surveiller surtout lors d'une migration de monde existant."
        continue
    }

    if ($line -match "(?i)Registry 'frozenlib:entity_texture_override' was empty after loading") {
        $findings += New-Finding "info" "frozenlib-empty-texture-registry" "FrozenLib signale un registre de textures vide." $lineNumber $line "Non bloquant si le chargement continue; a reevaluer seulement si un mod dependant de FrozenLib affiche des entites sans texture."
        continue
    }

    if ($line -match '(?i)GET request failed\. Response Code: 301') {
        $findings += New-Finding "info" "http-redirect-301" "Une requete HTTP de mod a recu une redirection 301." $lineNumber $line "Non bloquant si la connexion au serveur aboutit; identifier le mod source seulement si la fonctionnalite reseau associee manque."
        continue
    }

    if ($line -match '(?i)An error occurred while creating mappings cache') {
        $findings += New-Finding "info" "mapping-cache-network" "Un cache de mappings externe n'a pas pu etre cree pendant le test local." $lineNumber $line "Non bloquant si le serveur atteint l'etat pret; depend d'une requete reseau externe et ne change pas la resolution Fabric."
        continue
    }

    if ($line -match '(?i)Every Compat registered blocks make up more than one third of your registered blocks|You might want to uninstall some mods, biggest offender was CHIPPED') {
        $findings += New-Finding "info" "everycomp-block-budget" "Every Compat signale un budget de blocs tres eleve." $lineNumber $line "Non bloquant pour le smoke si le serveur atteint Done et que le client reste connecte; suivre separement comme finding performance/memoire si le temps de boot ou la RAM devient problematique."
        continue
    }

    if ($line -match '(?i)Failed to generate the (cutting|salvaging) recipe for farmersdelight:recipes/salvaging/(oak_furniture|oak_chest_boat)\.json') {
        $findings += New-Finding "info" "everycomp-farmersdelight-salvage-recipe-missing" "Every Compat ne genere pas certaines recettes de salvage Farmer's Delight optionnelles." $lineNumber $line "Non bloquant pour le smoke si la generation de ressources se termine; investiguer separement seulement si les recettes de salvage Every Compat sont une fonctionnalite garantie."
        continue
    }

    if ($line -match "(?i)Couldn't load tag chipped:.*terracotta.*hearth_and_home:.*terracotta_mosaic") {
        $findings += New-Finding "info" "kubejs-chipped-terracotta-tag-missing-hearth-and-home" "Un tag KubeJS Chipped reference des variantes terracotta Hearth and Home absentes." $lineNumber $line "Non bloquant pour le smoke si le chargement de data packs continue; corriger separement si ces tags/recettes de decoration sont requis."
        continue
    }

    if ($line -match '(?i)Parsing error loading custom advancement cmh:') {
        $findings += New-Finding "info" "cmh-custom-advancement-parse-error" "Des advancements CMH custom ne se chargent pas a cause de criteres ou icones invalides." $lineNumber $line "Non bloquant pour le smoke reseau si le serveur atteint Done et que le client reste connecte; a traiter separement dans un audit advancements/progression."
        continue
    }

    if ($line -match '(?i)Empty height range:') {
        if (-not $emptyHeightRangeReported) {
            $findings += New-Finding "info" "worldgen-empty-height-range" "Minecraft signale une plage de hauteur worldgen vide pendant la generation." $lineNumber $line "Finding deja suivi separement; non bloquant pour le smoke tant que le serveur atteint Done, que le client rejoint et que la stabilite 120s est validee."
            $emptyHeightRangeReported = $true
        }
        continue
    }

    if ($line -match '(?i)Failed to request yggdrasil public key') {
        $findings += New-Finding "info" "yggdrasil-key-offline-test" "Le serveur local n'a pas recupere la cle publique Yggdrasil." $lineNumber $line "Non bloquant pour un test localhost en online-mode=false; revalider seulement pour un serveur public authentifie."
        continue
    }

    if ($line -match '(?i)Failed to verify authentication') {
        $findings += New-Finding "info" "offline-auth-verify-skipped" "Le client direct utilise un jeton Modrinth/Mojang expire pendant le test offline local." $lineNumber $line "Non bloquant pour le banc de compatibilite local si le serveur est en online-mode=false et que Peyrlac rejoint localhost."
        continue
    }

    if ($line -match '(?i)Local player id .* was not found in the known players list .* FTB Teams will not be able to function correctly') {
        $findings += New-Finding "info" "ftbteams-offline-uuid-mismatch" "FTB Teams voit un UUID client different de l'UUID offline du serveur de test local." $lineNumber $line "Non bloquant pour ce smoke localhost en online-mode=false si FTB Quests charge les chapitres et que Peyrlac rejoint; revalider FTB Teams sur serveur public authentifie."
        continue
    }

    if ($line -match '(?i)Failed to retrieve profile key pair') {
        $findings += New-Finding "info" "offline-profile-key-skipped" "Minecraft ne recupere pas la cle de profil en mode offline local." $lineNumber $line "Non bloquant pour le test local; a revalider en session authentifiee avant publication publique."
        continue
    }

    if ($line -match '(?i)Unable to convert config value .* for config \[mapTest\]') {
        $findings += New-Finding "info" "distanthorizons-maptest-defaulted" "Distant Horizons remplace une valeur de test de config par son defaut." $lineNumber $line "Non bloquant si le client charge et rejoint le serveur; supprimer la config DH locale si l'avertissement persiste en profil propre."
        continue
    }

    if ($line -match '(?i)Founded directories but custom loading gif is missing') {
        $findings += New-Finding "info" "loading-screen-custom-gif-missing" "Le loading screen detecte un dossier optionnel sans gif personnalise." $lineNumber $line "Non bloquant; ajouter un gif custom ou nettoyer le dossier optionnel si l'on veut reduire le bruit."
        continue
    }

    if ($line -match '(?i)Online mod data expired') {
        $findings += New-Finding "info" "online-mod-data-expired" "Un mod client n'a pas rafraichi ses donnees en ligne pendant le test." $lineNumber $line "Non bloquant si le client charge et rejoint localhost; depend du cache et de l'acces reseau externe."
        continue
    }

    if ($line -match '(?i)Invalid path in mod resource-pack jadeaddons: .* ignoring') {
        $findings += New-Finding "info" "jadeaddons-ignored-resource-path" "Jade Addons ignore un chemin de ressource invalide pour une compat optionnelle." $lineNumber $line "Non bloquant si Jade/EMI chargent et que le client rejoint le serveur; surveiller seulement si la compat citee est ajoutee plus tard."
        continue
    }

    if ($line -match '(?i)ETF_load: Config was null, using defaults') {
        $findings += New-Finding "info" "etf-first-run-default-config" "ETF cree ou restaure sa configuration par defaut au premier lancement." $lineNumber $line "Non bloquant si le client continue son chargement et rejoint le serveur; la config sera materialisee dans le profil."
        continue
    }

    if ($line -match '(?i)Invalid path in mod resource-pack mr_stellarity: .*README\.md, ignoring') {
        $findings += New-Finding "info" "stellarity-readme-resource-path" "Stellarity embarque un README dans un chemin de data pack que Minecraft ignore." $lineNumber $line "Non bloquant si le serveur atteint l'etat pret; a reevaluer seulement si des biomes ou structures End de Stellarity manquent en jeu."
        continue
    }

    if ($line -match "(?i)Registry '(minecraft|vanillabackport):(wolf_sound_variant|cow_variant|chicken_variant|pig_variant|wolf_variant|frog_variant|cat_variant|sulfur_cube_archetypes)' was empty after loading") {
        $findings += New-Finding "info" "vanilla-backport-empty-variant-registry" "Vanilla Backport expose un registre de variantes vide pendant le chargement." $lineNumber $line "Non bloquant si le serveur atteint l'etat pret; surveiller les variantes de mobs Vanilla Backport en test manuel."
        continue
    }

    if ($line -match '(?i)Block "farmersdelight:rice_panicle".*does not exist') {
        $findings += New-Finding "info" "farmersdelight-emi-missing-rice-panicle" "EMI/Farmer's Delight reference un bloc de riz optionnel absent." $lineNumber $line "Non bloquant si EMI termine son baking et que le client rejoint le serveur."
        continue
    }

    if ($line -match '(?i)Exception thrown registering repair recipes') {
        $findings += New-Finding "info" "emi-repair-recipe-registration" "EMI ignore une entree de recette de reparation invalide pendant le baking." $lineNumber $line "Non bloquant si EMI termine ensuite son baking et que le client rejoint le serveur; surveiller si l'interface EMI devient inutilisable."
        continue
    }

    if ($line -match '(?i)Exception loading plugin provided by supplementaries') {
        $findings += New-Finding "info" "supplementaries-emi-plugin-sack-coloring" "L'integration EMI de Supplementaries echoue sur une recette de coloration optionnelle." $lineNumber $line "Non bloquant si EMI continue son chargement, que le client rejoint le serveur et que le jeu reste stable; surveiller les recettes EMI des sacks Supplementaries en test manuel."
        continue
    }

    if ($line -match '(?i)\[EMI\] Untranslated recipe category nethersdelight:composition') {
        $findings += New-Finding "info" "nethersdelight-emi-untranslated-category" "EMI signale une categorie Nethers Delight non traduite." $lineNumber $line "Non bloquant; probleme de libelle, pas de chargement ou de synchronisation."
        continue
    }

    if ($line -match "(?i)Error from mod 'immersive_machinery'") {
        $findings += New-Finding "info" "immersive-machinery-modmenu-config-screen" "Immersive Machinery declenche une erreur d'ecran de configuration ModMenu." $lineNumber $line "Non bloquant pour demarrage/join; eviter l'ecran de config du mod jusqu'a mise a jour upstream, ou isoler le mod si cette UI devient indispensable."
        continue
    }

    if ($line -match '(?i)Failed to load plugin io\.github\.mortuusars\.exposure\.forge\.integration\.kubejs\.ExposureKubeJSPlugin from source exposure') {
        $findings += New-Finding "info" "exposure-forge-kubejs-plugin-on-fabric" "Exposure Fabric reference un plugin KubeJS Forge absent." $lineNumber $line "Non bloquant apres validation serveur pret, connexion client et voice chat; conserver comme anomalie upstream de la version Fabric 1.20.1."
        continue
    }

    if ($line -match '(?i)Error when attempting to search:') {
        $findings += New-Finding "info" "emi-search-index-race" "EMI a recu une recherche pendant la reconstruction de son index." $lineNumber $line "Non bloquant si EMI termine le baking et que le client rejoint le serveur; relancer un test si l'interface de recherche reste inutilisable."
        continue
    }

    if ($line -match '(?i)Failed to load (persistent|auto join) groups') {
        $findings += New-Finding "info" "enhanced-groups-empty-store" "Enhanced Groups ne trouve pas encore de groupes persistants ou auto-join au demarrage." $lineNumber $line "Non bloquant si le serveur atteint l'etat pret et que Simple Voice Chat initialise; surveiller seulement si les groupes vocaux ne persistent pas apres creation."
        continue
    }

    if ($line -match '(?i)\[AllTheTrims\] Failed to parse config file, using default config') {
        $findings += New-Finding "info" "allthetrims-default-config" "AllTheTrims regenere sa config client par defaut." $lineNumber $line "Non bloquant si la config est chargee ensuite et que le client rejoint le serveur."
        continue
    }

    if ($line -match '(?i)ETF_load: Config was null, using defaults') {
        $findings += New-Finding "info" "etf-default-config" "Entity Texture Features utilise sa config par defaut au premier lancement." $lineNumber $line "Non bloquant si le client rejoint le serveur et reste stable."
        continue
    }

    if ($line -match '(?i)EuphoriaPatcher:') {
        $findings += New-Finding "info" "euphoria-patcher-shader-version-noise" "EuphoriaPatcher loggue un shader absent ou une mise a jour disponible." $lineNumber $line "Non bloquant pour le smoke; verifier les presets shader pendant la passe performance/visuelle."
        continue
    }

    if ($line -match '(?i)Mod experienced_crops provides a broken implementation of ModMenuApi') {
        $findings += New-Finding "info" "experienced-crops-modmenu-entrypoint" "Experienced Crops declare un ecran de reglages Mod Menu dont la classe manque dans son jar." $lineNumber $line "Non bloquant: Mod Menu n'affiche pas de bouton de reglages pour Experienced Crops, le mod fonctionne."
        continue
    }

    if ($line -match '(?i)FileAlreadyExistsException: .*\\resourcepacks\\') {
        $findings += New-Finding "info" "resourcepack-existing-file" "Le client direct rencontre un resource pack deja present pendant la preparation du profil." $lineNumber $line "Non bloquant si les packs attendus sont presents et que le client rejoint le serveur."
        continue
    }

    if ($line -match '(?i)No data fixer registered for biomeswevegone:') {
        $findings += New-Finding "info" "byg-datafixer-missing" "Oh The Biomes We've Gone n'enregistre pas de data fixer pour certains block entities." $lineNumber $line "Non bloquant sur un monde neuf si aucun crash ou corruption ne suit."
        continue
    }

    if ($line -match '(?i)\[EMF\]: Failure parsing ASM:') {
        $findings += New-Finding "info" "emf-animation-asm-parse" "Entity Model Features ignore une animation de modele non parseable." $lineNumber $line "Non bloquant si le rendu continue et que le client reste stable; surveiller seulement les modeles visuels concernes."
        continue
    }

    if ($line -match '(?i)Invalid path in mod resource-pack jadeaddons:') {
        $findings += New-Finding "info" "jadeaddons-invalid-resource-path" "Jade Addons expose un chemin de ressource invalide ignore par le client." $lineNumber $line "Non bloquant si le client charge et rejoint le serveur."
        continue
    }

    if ($line -match '\[CraftPresence/ERROR\]: Unable to connect to Discord') {
        $findings += New-Finding "info" "craftpresence-discord-absent" "CraftPresence ne trouve pas de client Discord lance." $lineNumber $line "Non bloquant : depend de la machine du joueur."
        continue
    }

    if ($line -match 'Failed to get texture for Block\{everycomp:ru/biomeswevegone/mahogany_shrub\}') {
        $findings += New-Finding "info" "everycomp-bwg-mahogany-shrub-texture" "Every Compat cherche l'ancien chemin de texture des feuilles d'acajou BWG (deplacee en 1.8)." $lineNumber $line "Cosmetique : seul le buisson d'acajou genere s'affiche sans texture."
        continue
    }

    if ($line -match 'Invalid path minecraft:textures/block/(vine_3D|Azalea_top)_e\.png') {
        $findings += New-Finding "info" "weskersons-nature-uppercase-emissive" "Weskerson's Nature nomme des textures avec majuscules; la recherche de leur variante emissive '_e' echoue." $lineNumber $line "Non bloquant : le pack n'a pas de variante emissive pour ces textures."
        continue
    }

    if ($line -match 'Invalid path createdeco:textures/block/palettes/decals/BLANK_decal_dont_use_') {
        $findings += New-Finding "info" "createdeco-blank-decal-path" "Create Deco embarque une texture decal 'dont_use' avec majuscules, ignoree par le client." $lineNumber $line "Non bloquant : texture inutilisee par le mod lui-meme."
        continue
    }

    if ($line -match '(?i)Exception baking hybrid_aquatic:message_in_a_bottle') {
        $findings += New-Finding "info" "hybrid-aquatic-message-bottle-model" "Hybrid Aquatic a un modele manquant pour message_in_a_bottle." $lineNumber $line "Non bloquant pour le smoke; a verifier visuellement si cet objet est important."
        continue
    }

    if ($line -match '(?i)\[CraftPresence/ERROR\]: Unable to get ".+" pack data') {
        $findings += New-Finding "info" "craftpresence-pack-metadata-optional" "CraftPresence ne trouve pas les metadonnees d'un launcher optionnel." $lineNumber $line "Non bloquant si le client rejoint le serveur; concerne seulement l'affichage Rich Presence."
        continue
    }

    if ($line -match '(?i)Pack ".+EuphoriaPatches.+Copy" is not valid') {
        $findings += New-Finding "info" "stale-euphoria-copy-pack" "Un ancien pack shader copie est invalide dans le profil de test." $lineNumber $line "Non bloquant pour le smoke; nettoyer le profil si le preset shader doit etre audite visuellement."
        continue
    }

    if ($line -match '(?i)\[EMF\]: ASM animation was invalid:') {
        $findings += New-Finding "info" "emf-invalid-asm-animation" "Entity Model Features ignore une animation player JEM invalide." $lineNumber $line "Non bloquant si le client reste stable; surveiller les animations player en test visuel."
        continue
    }

    if ($line -match '(?i)\[(UniLib|CraftPresence)/ERROR\]: (An exception has occurred while loading Translation Mappings|Translations for minecraft do not exist)') {
        $findings += New-Finding "info" "unilib-translation-mapping-scan" "UniLib echoue une passe de mapping de traductions optionnelle." $lineNumber $line "Non bloquant si le client charge et rejoint le serveur."
        continue
    }

    if ($line -match '(?i)Exception occurred in netty pipeline') {
        $nextLine = if ($i + 1 -lt $lines.Count) { $lines[$i + 1] } else { "" }
        if ($nextLine -match '(?i)CorruptedFrameException: length wider than 21-bit') {
            $findings += New-Finding "info" "client-netty-disconnect-frame" "Le client direct log une trame Netty invalide pendant la deconnexion post-join." $lineNumber $line "Non bloquant si le serveur a accepte Peyrlac, que le marqueur joined the game est present et qu'aucun crash client/serveur ne suit."
            continue
        }
        if ($nextLine -match '(?i)java\.net\.SocketException: Connection reset') {
            $findings += New-Finding "info" "netty-connection-reset-after-disconnect" "Netty log une fermeture socket pendant ou apres deconnexion client." $lineNumber $line "Non bloquant si le client a rejoint, que la session a dure assez longtemps et qu'aucun crash serveur ne suit."
            continue
        }
    }

    if ($line -match '(?i)Exception occurred fixing URL' -or $line -match '(?i)Unhandled exception occurred while loading image from .*youtube\.com') {
        $nearbyStart = [Math]::Max($i - 20, 0)
        $nearbyEnd = [Math]::Min($i + 20, $lines.Count - 1)
        $nearby = ($lines[$nearbyStart..$nearbyEnd] -join "`n")
        if ($nearby -match 'AgeRestrictedContentException') {
            $findings += New-Finding "info" "watermedia-youtube-age-restricted" "WaterMEDIA ne peut pas charger une video YouTube limitee par age sans authentification." $lineNumber $line "Non bloquant pour le benchmark performance si le client rejoint le serveur; remplacer l'URL du WaterFrame si cette video doit etre affichee en jeu."
            continue
        }
        $findings += New-Finding "warn" "watermedia-youtube-url-fix-failed" "WaterMEDIA YouTube n'arrive pas a resoudre ou charger l'URL YouTube testee." $lineNumber $line "A corriger ou documenter avant release si WaterFrames YouTube doit etre une fonctionnalite garantie."
        continue
    }

    if ($line -match '(?i)\[.+/ERROR\]') {
        $findings += New-Finding "warn" "generic-error-line" "Ligne ERROR non classee automatiquement." $lineNumber $line "Inspecter cette ligne et les lignes proches."
        continue
    }
}

$fatalCount = @($findings | Where-Object { $_.severity -eq "fatal" }).Count
$warningCount = @($findings | Where-Object { $_.severity -eq "warn" }).Count
$infoCount = @($findings | Where-Object { $_.severity -eq "info" }).Count

$status = "pass"
if ($fatalCount -gt 0) {
    $status = "fail"
}
elseif ($FailOnWarnings -and $warningCount -gt 0) {
    $status = "warn-fail"
}
elseif ($warningCount -gt 0) {
    $status = "warn"
}

$safeFindings = @($findings | ForEach-Object {
    $evidence = [string]$_.evidence
    if ($evidence.Length -gt 500) {
        $evidence = $evidence.Substring(0, 500)
    }

    [ordered]@{
        severity = [string]$_.severity
        code = [string]$_.code
        message = [string]$_.message
        line_number = [int]$_.line
        evidence = $evidence
        recommendation = [string]$_.recommendation
    }
})

$result = [ordered]@{
    name = $LogName
    log_path = $LogPath
    generated = (Get-Date).ToString("s")
    status = $status
    ready = $ready
    joined_local_server = $joinedLocalServer
    fatal_count = $fatalCount
    warning_count = $warningCount
    info_count = $infoCount
    findings = $safeFindings
}

Write-Host "Analyse log: $LogName" -ForegroundColor Cyan
Write-Host "Status: $status"
Write-Host "Fatal: $fatalCount"
Write-Host "Warnings: $warningCount"
Write-Host "Info: $infoCount"
Write-Host "Ready marker: $ready"
Write-Host "Client join marker: $joinedLocalServer"

foreach ($finding in @($findings | Where-Object { $_.severity -ne "info" })) {
    $color = if ($finding.severity -eq "fatal") { "Red" } else { "Yellow" }
    Write-Host "- [$($finding.severity)] $($finding.code) L$($finding.line): $($finding.message)" -ForegroundColor $color
}

if ($OutJson) {
    $OutJson = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutJson)
    $parent = Split-Path -Parent $OutJson
    if ($parent -and (-not (Test-Path $parent))) {
        New-Item -ItemType Directory -Path $parent | Out-Null
    }
    $result | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutJson
}

if ($fatalCount -gt 0) {
    exit 1
}

if ($FailOnWarnings -and $warningCount -gt 0) {
    exit 2
}

exit 0
