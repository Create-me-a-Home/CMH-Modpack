# Changelog

## 1.2.0-beta.2

Second beta of 1.2.0: minimap icons made for the pack, and full credits for the projects included in the pack files.

### Upgrading from 1.2.0-beta.1

- Update the client and server together to `1.2.0-beta.2`.

### Added

- CMH Minimap Icons, made for the pack: 199 creatures from Hybrid Aquatic, Fowl Play, Clutter, the Aether, Golem Overhaul and other mods now have their own icon on Xaero's Minimap instead of a dot.
- A `CREDITS.md` file in the pack lists every project included directly in the pack files, with its author, license and official page.

### Changed

- Even More Xaero's Minimap Mod Support was replaced by CMH Minimap Icons.
- The original Even Better Enchants pack is listed and downloaded again to credit its author. It stays disabled: its textures are already built into the pack.
- CurseForge installs now download Fresh Compats and Even Better Enchants from CurseForge instead of the pack files.

### Fixes

- Removed three stray empty files from the pack.

## 1.2.0-beta.1

Create Me a Home 1.2.0-beta.1 is a beta of 1.2.0, the first release published on CurseForge as well as Modrinth. It adds three addons made for the pack (served dishes, enchanted book piles and client fixes), new emotes and AFK Camera shots, 3D food and plants, improves the first hours of play, updates more than 100 mods and packs, and fixes several issues found in 1.1.0.

### Highlights

- Now available on CurseForge, with the same content as the Modrinth pack.
- New content made for the pack: dishes you can serve on the table and eat portion by portion, enchanted book piles, 10 emotes and 16 AFK Camera shots.
- Smoother first hours: early quests now complete on their own when you reach the goal.
- More than 100 mods and resource packs updated, tested together on a dedicated server.
- Shaders are enabled by default again on new installs.
- About 1.7 GB less memory used in game: the pack now runs smoothly with the Modrinth App default of 6 GB, which previously ran out of memory.

### Upgrading from 1.1.0

- Make a complete backup of the world before updating.
- Update the client and server together to `1.2.0-beta.1`.
- Server: use the clean 1.2.0-beta.1 server pack and restore only the backed-up `world/` directory.

### Content packs

#### Added

- Cinematic Respawn and Immersive Panoramas (client-side).
- Smooth Loading Screen (client-side).
- CMH Enchanted Book Piles (client-side), a small addon made for the pack: enchanted books placed with Supplementaries or stored in a chiseled bookshelf show the colours of their enchantment.
- CMH Tweaks (client-side), a second small addon made for the pack, with performance fixes for other mods: the game no longer reloads all resources a second time at startup (Aether with Tips, about 35 s saved), Gliders no longer searches every equipment slot for each block particle while you stand on the ground, and leather armour and Stellarity's Ancient, Hallowed and Shulker armour are no longer stretched when shaders are on.
- CMH Served Dishes, a third addon made for the pack (client and server): about 115 finished dishes from Candlelight, Farm & Charm, Bakery, Meadow, Nature's Delight, Nether's Delight and other food mods can be served on a table. Sneak and right-click with the dish to place it as a 3D meal; small pieces (cookies, cupcakes, slices, sandwiches, pastries) stack up to 4 on one plate. Right-click to eat it there, with exactly the same food and effects as eating it in hand; sneak with an empty hand to take it back.
- 10 new emotes made for the pack (Emotecraft): Stretch, Cheers!, Bow, Thinking, Sit down, Celebrate, Hammering, Shrug, Warm hands and Phew. They work with the Fresh Animations player model.
- 16 new AFK Camera shots made for the pack: orbits, crane and pull-back reveals, a spiral descent, a drone flyover, a push-in, low hero arcs, a top-down tilt, a sky drop, tracking and over-the-shoulder shots. Close shots stay within a few blocks so they also work indoors.
- Fresh Food and Weskerson's Nature (client-side): food is 3D in hand with its own eating animations, and flowers, mushrooms, azaleas, pumpkins, melons and cacti are 3D. Both are made for newer Minecraft versions and work here through Modefite and CMH Tweaks.
- Fresh Animations add-ons: F.M.R.P (Friends & Foes mobs, such as the Moobloom, Wildfire and Iceologer) and Fresh Compats (Supplementaries' Red Merchant). Vanilla Backport's warm and cold cows, pigs and chickens now use Fresh Animations models; they previously had no eyes.
- New dependencies: Respackopts and LibJF (for Connected Rocks), Hybrid API (for Hybrid Aquatic), and Modder Name Lib (for Rebind Narrator).

#### Updated

- Complementary Reimagined r5.10 with Euphoria Patches 1.11.2.
- World generation: Oh The Biomes We've Gone 1.8.2, Oh The Trees You'll Grow 1.7.4, Streams Reflowing 2.17.5, Tidal Towns 2.0, and Repurposed Structures.
- Gameplay and content: Questlog 3.5.5, Vanilla Backport 1.2.2, Supplementaries, Hybrid Aquatic 1.7.4, Small Ships 2.0.2, Immersive Aircraft 1.5, Mythic Upgrades 5.1, Friends & Foes, Fowl Play, Golem Overhaul, Copycats+, Steam 'n' Rails, Create Railways Navigator, Chef's Delight, Crate Delight, Every Compat, and Fetzi's Asian Decoration and Displays.
- Visuals and resource packs: Entity Model Features 3.3.12, Entity Texture Features 7.2.7, Fresh Animations 1.11.2 with Extensions 1.10.1, Connected Rocks 3.1.1, Cubes Without Borders 5, Cycle Paintings 5, Seashells 1.1, Better Low Fire, and Vocal Villagers 1.5.
- Performance and interface: Entity Culling 1.12, ImmediatelyFast, MakeUp Ultra Fast 9.6a, Jade, EMI Loot, and EMI Ores.
- Libraries: GeckoLib 4.8.5, AzureLib, Moonlight, MCPitanLib 4, DragonLib 3.1 beta, Collective, CreativeCore, Accessories, Almanac, and Fragmentum 5.4.

#### Removed or replaced

- Seamless Loading Screen was replaced by Smooth Loading Screen.
- Enhanced Celestials was replaced by Enhanced Celestials 2 (Core, Default Lunar Events, and Shader Support for correct moons with shaders).
- Create: Structures was replaced by Create: Structures Arise.
- Removed Peaceful Moon and Miner's Moon: their Enhanced Celestials 2 versions are not available on Modrinth for 1.20.1.
- Removed Villager Transportation: it cannot be distributed in the CurseForge pack, and both platforms ship the same content.
- Death Count was removed; the death counter in the player list is now built into the pack.
- Removed Prettier Horses and Prettier Horses x Fresh Animations: the Fresh Animations version was made for Fresh Animations 1.10 and broke with 1.11 (foals had no legs and horse armour did not follow the horse). Horses now use the Fresh Animations models.
- Removed CIT Resewn and the two resource packs that only worked through it, Visual: Armor Trims and Even Better Enchants. CIT Resewn kept a cache on every item in memory, about 1.7 GB in this pack.
- The [Even Better Enchants](https://modrinth.com/resourcepack/even-better-enchants) textures by Mythitorium are now built into the pack, without CIT Resewn: each enchanted book shows its enchantment, and books with several enchantments use a larger book. The 16 enchantments added by mods (Create, Deeper Darker, Better Archeology, Farmer's Delight, Supplementaries, Vanilla Backport and others) get new books in the same style.

### Added and improved content

- Rewrote the welcome text and the four root quest descriptions in English, French, and Spanish, and removed two unlock popups that appeared at the same time.
- Early quests now complete automatically: first shelter, tilled soil, planted crop, fishing, finding a village (vanilla and modded), using a map, wall decoration, window, and the first full day.
- "Wood in your hands" now asks for 16 crafted planks instead of repeating the 8 logs of the previous quest.
- The starter kit bauble is now a necklace: worn in the necklace slot, it slowly heals you in the light (1 health every 3 seconds in daylight or a well-lit room, every 6 seconds in dim light, nothing in the dark).
- New craftable Dreamcatcher charm (string, phantom membrane, and feathers): worn in the charm slot, phantoms no longer appear for you and cannot hurt you.
- New craftable accessories, each in its own slot: Wanderer's Anklet (faster on paths), Ferryman's Ring (faster swimming), and Builder's Gloves (Haste I).
- The Discord status now shows a button to the Modrinth page.
- Carry On can no longer pick up Sophisticated Storage blocks, Lootr containers, jukeboxes, or Beach Party radios.

### Breaking changes

- Seamless Loading Screen, Enhanced Celestials, Peaceful Moon, Miner's Moon, Villager Transportation, Create: Structures, Death Count, and CIT Resewn were removed or replaced. If you manage your mods by hand, delete their old jars before updating.
- Peaceful Moon and Miner's Moon nights no longer occur.
- Armor item icons no longer show their trim. Axolotl buckets from Cube-ish Buckets show a single texture.
- Villagers can no longer ride camels and llamas.
- Create: Structures buildings already generated stay in the world; new chunks generate Create: Structures Arise buildings instead.
- Updated world generation (biomes, trees, rivers, villages, structures) only applies to new chunks. Existing worlds may show visible borders between old and new terrain.

### Fixes

- Shaders are enabled again on new installs. The default shader setting pointed to a pack name that is never generated, so the game started without shaders.
- Fixed the first rotation and steam power quests in the Create chapter: placing any block completed them.
- Fixed the server entity broadcast range: 1.1.0 used a setting name Minecraft ignores, so servers ran at 100% instead of 75%.
- Fixed Connected Rocks options not being saved.
- Fixed Fresh Animations not being enabled on CurseForge installs.
- Default options now apply on new installs: YOSBR was set to server-only, so clients never received them. New installs start at render distance 12 with reduced particles and skip the tutorial and accessibility screens.
- Fixed the chat not opening with T: Simple Voice Distance and TrashSlot used the same key. About twenty conflicting secondary keys (narrator, emote wheel, creative toolbars, inventory slot cycling, voice icons...) are unbound by default and can be set in Controls.
- Shader and Sodium settings are no longer reset by pack updates: they are only applied on first launch.
- The server pack now contains exactly what the Modrinth pack installs on a server, plus the Fabric server launcher.

### Known limitations

- Some mods are kept on their previous version because the newer one is incompatible with this pack:
  - Armourer's Workshop 3.2.7 beta: 3.4 crashes the server at startup.
  - Farmer's Delight Refabricated 2.4.1 and Slice & Dice 3.5.2: Farmer's Delight 2.5 crashes with Nature's Delight.
  - Wavify 1.2.1: 1.5 disconnects players from the server.
  - Naturalist 5.0pre3: 2.0.9 removes animals and items that exist in current worlds.
  - Beautify 2.0.0: 3.x duplicates the Every Compat wood decorations.
  - VillagersPlus 3.1, TerraBlender 3.0.1.10, and WaterMedia 2.1.37.
- The Every Compat mahogany shrub from Oh The Biomes We've Gone shows a missing texture.

## 1.1.0

Create Me a Home 1.1.0 is the recommended stable release for new servers and upgrades from 1.0. It keeps the Create, building, exploration, villages, and transport focus while adding a dedicated server-stability pass.

### Highlights

- Stable 1.1 release with a validated client/server distribution.
- Dedicated server-stability pass covering optimization, networking, redstone calculations, and conservative default distances.
- Migration path documented for existing 1.0 worlds.

### Migration from 1.0

- Make a complete backup of the world before updating.
- Update the client and server together to `1.1.0`.
- Use the clean 1.1 server pack and restore only the backed-up `world/` directory.
- Read the detailed guide at `docs/MIGRATION_1.0_TO_1.1.md`.

### Content packs

#### Added

- ServerCore 1.5.2 with a conservative optimization profile.
- Krypton 0.2.3 for server networking optimization.
- Alternate Current 1.7.0 for more efficient vanilla redstone calculations.

#### Updated

- Fabric Loader to 0.19.5.
- Fzzy Config to 0.7.7+1.20.1.
- Default server settings to `view-distance=14`, `simulation-distance=6`, and `entity-broadcast-range-percent=75`.
- Packwiz metadata and client/server release artifacts.

#### Removed

- None.

### Added and improved content

- Added a documented migration flow: back up the world, update the client and server together, and restore only the backed-up `world/` directory into a clean 1.1 server pack.
- Validated Packwiz, compatibility, export, and server boot behavior for the final release.
- Published `dist/Create-Me-a-Home-1.1.0-client.mrpack` and `dist/Create-Me-a-Home-1.1.0-server.zip`.

### Breaking changes

- Do not copy the old `mods/`, `config/`, `defaultconfigs/`, or `kubejs/` directories over the 1.1 files.
- Existing 1.0 worlds are supported as the target migration scenario, but newly generated chunks may use the 1.1 world-generation changes.

### Fixes

- Completed final server boot, compatibility, export, and release validation.

### Known limitations

- Newly generated chunks in migrated 1.0 worlds may use the 1.1 world-generation changes.

## 1.1.0-alpha.2

This alpha expanded the pack's custom progression and refreshed several parts of the modpack foundation.

### Content packs

#### Added

- Fokuso, Planned, and Streams Reflowing.
- Fresh Animations: Player Extension and additional Xaero resource packs.

#### Updated

- Broad updates across libraries, performance, visuals, navigation, and quality-of-life features.
- Create Me a Home Overrides, Complementary Reimagined, and related pack metadata.

#### Removed or replaced

- Detailed Animations Reworked was replaced by Fresh Animations: Player Extension.
- Creative Dimension was replaced by Planned.
- Navigable Rivers was replaced by Streams Reflowing.

### Added and improved content

- Expanded the home, community, exploration, food, industry, life, and rail quest lines.
- Added matching advancements and expansion objectives.
- Improved English, French, and Spanish localization.
- Improved quest generation, advancement links, validation, and Packwiz metadata.

### Fixes

- Fixed encoding issues and polished missing or inconsistent translations.

### Breaking changes

- Existing worlds should be backed up before updating. The 1.1 progression and content changes may alter quest, advancement, and datapack behavior.
- Navigable Rivers, Creative Dimension, and Detailed Animations Reworked were replaced. Remove stale copies from the instance before updating so the replacement packs can load cleanly.
- If a quest or advancement becomes invalid after updating, regenerate the affected progression data or start a fresh test world.

## 1.1.0-alpha.1

- Added new home and community quests with matching advancements.
- Localized quest, advancement, item, and mod content across English, French, and Spanish.
- Improved advancement generation and validation, including manual quest validation.
- Added translation and content-generation tools and updated the pack metadata.

### Breaking changes

- Potentially breaking relative to 1.0.0: quest, advancement, and generated-content data was expanded and reorganized.
- Back up existing worlds, keep the updated generated files, and start a fresh test world if progression data fails to load correctly.

## 1.0.0

Create Me a Home 1.0.0 was the first stable release after the alpha and beta cycle.

This release established the stable foundation of the pack around exploration, rivers, villages, transport, quests, server stability, backups, and multiplayer readiness.

Server pack: [Download the 1.0.0 server pack](https://link.pierrelac.be/cmh-100-server)

### Highlights

- First stable release with finalized 1.20.1 Fabric metadata and Modrinth packaging.
- Exploration and fluvial progression built around rivers, villages, docks, boats, and transport networks.
- Multiplayer foundation validated with client/server smoke tests, real player join, and Simple Voice Chat.
- FastBack backup/restore flow and the main progression systems validated for release.

### Content packs

#### Added

- Navigable Rivers, Trek, and Creative Dimension datapacks packaged through Paxi.
- FastBack backup and restore support for server operations.

#### Updated

- Final Questlog, KubeJS, Bountiful, Paxi, and core configuration export.
- Stable 1.20.1 Fabric metadata and final Modrinth packaging.

#### Removed

- None.

### Added and improved content

- Fluvial progression connected docks, boats, local logistics, Via Romana, NiftyCarts, Small Ships, Bountiful, and Create freight systems.
- Multiplayer readiness validated through a real client/server join and Simple Voice Chat connection.
- Server backup and restore flow validated with FastBack.
- Key progression IDs and critical runtime paths verified.

### Breaking changes

- None expected for the stable 1.0.0 release. A backup is still recommended before updating an existing world.

### Fixes

- Fixed critical advancement runtime errors and load-safe progression issues.
- Final datapack, static release, and export checks passed.

### Known limitations

- Full manual fluvial gameplay remains a recommended follow-up test.
- Creative Dimension simultaneous two-player safety has not been proven.
- Performance and deployment sizing were not fully benchmarked for every hardware configuration.

## 1.0.0-beta.1

The beta turned the initial playable pack into a more complete exploration and progression experience.

### Highlights

- Expanded the quest and advancement structure across exploration, Create, home, community, industry, life, food, dimensions, and rail progression.
- Refined the 1.20.1 Fabric pack content around rivers, villages, transport, and discovery.
- Added multiplayer-oriented utility support with CraftPresence and UniLib.

### Content packs

#### Added

- CraftPresence and UniLib.
- Additional quest and advancement content across the main progression lines.

#### Updated

- Quest, advancement, configuration, and resource-pack content from the alpha release.
- Navigable Rivers and Trek integration through Paxi.

#### Removed

- Several early utility and content experiments, including Loading Protection, Starter Kit, Healing Campfire, and selected auxiliary resource packs.

### Breaking changes

- None expected. Back up existing worlds before updating because progression and configuration content changed during the beta cycle.

## 1.0.0-alpha.1

The first archived alpha established the initial Create Me a Home experience and its core progression direction.

### Highlights

- Initial 1.20.1 Fabric modpack structure built around Create, exploration, decoration, transport, and discovery.
- First quest and advancement framework spanning home, community, exploration, Create, industry, life, food, dimensions, and rail content.
- Navigable Rivers and Trek included through Paxi to establish the pack's fluvial progression.

### Content packs

#### Added

- Initial quest, advancement, configuration, and custom resource-pack content.
- Navigable Rivers and Trek datapacks through Paxi.

#### Updated

- None; this was the first archived alpha release.

#### Removed

- None.

### Breaking changes

- None expected. This was the first archived release; later updates may require a fresh world or progression reset during early testing.
