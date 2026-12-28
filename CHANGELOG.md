# Changelog

<!--
Conventions
- Alpha and beta: experiments and feature drops. An introduction (the experiments made, the goal of this pre-release, the direction taken next,
  how to update), then "### Added" and "### Removed" in full but briefly, and "### Updated" as a count only
  ("N mods updated (full list in the X.Y.Z release notes)"). Empty sections are left out.
- Stable release: everything since the previous stable release, merged by theme. It absorbs its alphas and betas
  and reads on its own for a player coming from the previous stable release. Updates list every mod as
  "**Name** `old version` → `new version`".
- Mod and pack names in bold, versions in backticks.
- "## Unreleased" is the next pre-release: replace "Unreleased" with its version when publishing.
- "## 1.2.0 (draft)" accumulates the 1.2.0 cycle: add each beta's changes to it, drop "(draft)" at release.
- Every version has a short title: "## <version> — <title>". A stable release's title sums up its whole cycle,
  the alphas and betas before it included; an alpha or beta's title names its own feature drop.
- Publishing reads the "## <version>" section matching pack.toml (with or without its title).
-->

## 1.2.0 (draft) — On the Menu

Create Me a Home 1.2.0 adds content made for the pack (served dishes, enchanted book piles, emotes and AFK Camera shots), a new look for menus, a new map and quest book, smoother first hours, and updates 131 mods and packs.

### Highlights

- New content made for the pack: dishes you can serve on the table and eat portion by portion, enchanted book piles, 10 emotes and 16 AFK Camera shots.
- A new map and quest book: **Ember's Atlas** replaces Xaero's Minimap and World Map, and **Ember's Questing** replaces QuestLog, with all 533 quests. Your waypoints and completed quests carry over. **Ember's Teams and Claims** lets you protect your builds.
- Keys laid out by family, so no key is left doing nothing, and a map of your keyboard on F10 (**Keybind Atlas**).
- Smoother first hours: early quests now complete on their own when you reach the goal.
- A new look for menus and inventories with **Immersive Interfaces**.
- 3D food in hand and 3D flowers, mushrooms and plants.
- 131 mods, resource packs and shaders updated, tested together on a dedicated server.
- About 1.7 GB less memory used in game: the pack runs with 6 GB, the Modrinth App default, and 8 GB is recommended with shaders.

### Upgrading from 1.1.0

- Make a complete backup of the world before updating.
- Update the client and server together.
- Server: use the clean server pack and restore only the backed-up `world/` directory.
- Server owners: Ember's mods are not in the server zip, as their licence forbids it. Before the first start, download them with the commands in `DOWNLOAD-EMBER-MODS.txt`, at the root of the zip. Until they are installed, players are disconnected shortly after joining, and that join drops the Ember's Questing data saved in their player file: back up the world before starting it without them.
- Keep the Xaero's folders until everyone has played once: Ember's Atlas imports your waypoints on first launch and, on a server, the map you explored the first time you enter each dimension. In single player, only your waypoints carry over: the map fills in again as you explore.
- The first time each player joins, the quests they completed in QuestLog are completed in the quest book, and objectives in progress keep their count. Their rewards can be claimed in the book, even if they were already claimed in QuestLog.
- To get the new key layout, click Reset Keys in Options > Controls. Your existing controls are kept until then, and Reset Keys also undoes keys you changed yourself.
- The pack is published on Modrinth only. CurseForge releases are paused.

### Added

#### Made for the pack

- **CMH Served Dishes** (client and server): about 115 finished dishes from **Candlelight**, **Farm & Charm**, **Bakery**, **Meadow**, **Nature's Delight**, **Nether's Delight** and other food mods can be served on a table. Sneak and right-click with the dish to place it as a 3D meal; small pieces (cookies, cupcakes, slices, sandwiches, pastries) stack up to 4 on one plate. Right-click to eat it there, with the same food and effects as eating it in hand; sneak with an empty hand to take it back.
- **CMH Enchanted Book Piles** (client-side): enchanted books get icons drawn for the pack, one for each level of the 103 enchantments in the pack. The cover, its fittings and a symbol tell the enchantment; the level shows in the thickness of the book, its ribbons and the gem on its clasp, from stone at level I to diamond at level V, and the top level of each enchantment is animated. Placed with **Supplementaries** or stored in a chiseled bookshelf, each book keeps its colours. A book with several enchantments shows the highest one. Books and quills, written books, knowledge books and the books of other mods (**Patchouli** guides, the **Alex's Caves** cave book and codex, the **Aether** book of lore, the **Aquamirae** logbook, **Stellarity** tomes, **Camerapture** albums and others) can be placed and stored the same way, each with its own colours.
- **CMH Tweaks** (client-side): the game no longer reloads all resources a second time at startup (**The Aether** with **Tips**, about 35 s saved), **Gliders** no longer searches every equipment slot for each block particle, leather armour and **Stellarity**'s Ancient, Hallowed and Shulker armour are no longer stretched with shaders, and screens opened in a world keep the vanilla background instead of **Immersive Panoramas**' blur, which flashed behind them with shaders. Joining a world no longer freezes the game for about 30 seconds and the **EMI** item list is ready about 40 seconds sooner; "Loading terrain" now stays until the terrain around you is built, then fades into the world. Create stations show as markers on **Ember's Atlas**, and loading screen tips show at the top left. A second command key on "/" lets the pack put commands on the key that types ":" on AZERTY keyboards, and **Keybind Atlas** shows its key categories in your game language. The **CraftPresence** Discord status is translated, and **Biome Particle Weather** lightning no longer trips **Neruina** in single player.
- **EMI Chipped Integration** (client-side), based on RaneKun's mod, moves to `1.1.0`: **EMI** shows each **Chipped** group (the variants of a block made on the same workbench) as one recipe, its variants on pages of 15, instead of one recipe per block. EMI uses about 250 MB less memory.
- 10 emotes (**Emotecraft**): Stretch, Cheers!, Bow, Thinking, Sit down, Celebrate, Hammering, Shrug, Warm hands and Phew. They work with the **Fresh Animations** player model.
- 16 **AFK Camera** shots: orbits, crane and pull-back reveals, a spiral descent, a drone flyover, a push-in, low hero arcs, a top-down tilt, a sky drop, tracking and over-the-shoulder shots. Close shots stay within a few blocks so they also work indoors.
- **CMH Essentials**, a resource pack made for the pack, loaded under all the others, with 25 tweaks from [**Vanilla Tweaks**](https://vanillatweaks.net/): 3D ladders and iron bars, varied stone, cobblestone, bricks, planks, grass, gravel, dirt, coarse dirt and mycelium, round log tops, visible sapling growth and honey levels, hoppers that show their direction, flint-tipped arrows, a golden crown and more. **Fresh Animations**, **Create Utility** and **Create Enhanced Display** keep their own textures where they overlap.
- A `CREDITS.md` file lists every project included directly in the pack files, with its author, license and official page.

#### Mods and resource packs

- **Ember's Atlas** `1.2.1` replaces Xaero's Minimap and World Map: a minimap and a world map in parchment or antique styles, the structures you reach marked on the map, in multiplayer too, and creature faces on the minimap. The map opens in the parchment style, and it also shows the land your team has explored. The minimap takes about a quarter of the screen height with the automatic interface scale, and about half when enlarged. A structure goes on the map once you reach it, within 16 blocks.
- **Ember's Questing** `1.12.0` replaces QuestLog: the quests open in a quest book (K key, or the book button in the inventory). It holds all 533 quests, in the Home, Engineering, Exploration, Farming, Life, Dimensions, Community, Industry, Transport and Mastery chapters, gathered under Living, Building, Exploring and Together. A first chapter, The Journey, links to the start and the milestones of every chapter. Each chapter reads left to right: the start is a hexagon, milestones are stars and optional quests are small circles. About 300 objectives used to need an operator (sharing a meal, welcoming a neighbour, visiting a friend…): 26 now complete on their own when you do the action, and you tick the others yourself in the book. Task progress no longer shows above the hotbar (it can be turned back on in the book settings, Notifications page).
- **Ember's Teams and Claims** `2.1.0` and **Ember's Restrictions Lib** `1.0.3`: create a team, claim chunks to protect your builds, and choose who may build there. Each player can claim 16 chunks by default. Chunks are sold and rented for **Numismatic Overhaul** silver coins, the pack's money, instead of emeralds. In a claim, players cannot fight each other unless the team allows it, and teammates never hurt each other. Visitors can still buy from Numismatic Overhaul and Spud's Shops shops and sit on stairs, slabs and seats. `/party home` is turned off, as the pack has no teleportation.
- **Keybind Fix** `1.0.0` (client-side): a key runs every action bound to it, instead of only one. The pack uses it to share a key between actions you never need at the same time, like the aircraft and soul elytra boosts.
- **Keybind Atlas** `3.0.0` (client-side), on F10: a map of your keyboard and mouse with the action of every key. On the first launch it draws a French or Belgian AZERTY keyboard when you have one, and QWERTY otherwise. Keys are coloured by family, with names in your game language. Search an action or a mod, and rebind keys from the map.
- **Default Options** `18.0.6` (client-side): the pack's keys become the default of each key, so Reset Keys in Options > Controls brings them back. They also reach Modrinth App installs, which write the options file before the game starts.
- **Soft Imprints** `2.8.0` (client-side): players and mobs leave footprints in snow and sand.
- **Golem Patrol** `1.0.1`: iron golems patrol past the village doors by day, stand watch at night, walk villagers home at dusk and come running when a bell rings.
- **Immersive Overlays** `1.8.10` (client-side): your coordinates, the time and other useful information show on screen, as long as you carry the right item.
- **FancyMenu** `3.9.1` (client-side), for a new title screen that is still being made. For now the title screen does not change. FancyMenu stays on `3.9.1`: later versions need **WaterMedia** `3`.
- **Immersive Interfaces** and **Immersive Interfaces - Mod Support Unofficial**: a new look for menus and inventories.
- **Fresh Food** and **Weskerson's Nature** (client-side): food is 3D in hand with its own eating animations, and flowers, mushrooms, azaleas, pumpkins, melons and cacti are 3D. Both are made for newer Minecraft versions and work here through **Modefite** and **CMH Tweaks**.
- **Fresh Animations** add-ons: **F.M.R.P** (**Friends & Foes** mobs, such as the Moobloom, Wildfire and Iceologer) and **Fresh Compats** (**Supplementaries**' Red Merchant). **Vanilla Backport**'s warm and cold cows, pigs and chickens now use **Fresh Animations** models; they previously had no eyes.
- **Cinematic Respawn** and **Immersive Panoramas** (client-side).
- **Animated Items** `1.4`: animated textures for some items.
- **Goose's Crops** and **Goose's Leaves** (in testing): fuller crops and leaves.
- **Living Wind** `1.5.1`: wind that changes with the weather, with gusts and calm days. It blows particles, pushes **Immersive Aircraft** planes, and adds windmills, wind vanes, a wind pointer, an anemometer, flags, pinwheels, balloons, kites and confetti. Its windmill is crafted with **Create** parts. **Create** windmills turn faster or slower with the wind, from 5 % to 250 % of their usual speed.
- **Windy: Configurable** `1.2.1.1` (client-side): wind particles.
- **Weather Glass** `0.6.2` (client-side): rain runs down windows, snow piles up at the bottom of the glass, frost covers it and your breath fogs frosted glass. It works on vanilla glass blocks and panes, stained and tinted glass included. Glass from other mods (**Create**, **Chipped**, **Every Compat** and others) is enabled automatically. Rain and dust follow the available wind, and the pack preconfigures the detected glass and wind sources to avoid their setup messages in chat. **Particle Rain**'s rain streaks no longer run down glass, so windows don't get rain from two mods. Settings are in **Mod Menu**.
- **Chimes** `2.1.1`: wind chimes in bamboo, iron, copper and amethyst, and a glass wind bell whose sail and base come in 16 colours. They ring in the wind.
- **Sign Plates: Letters & Symbols** `1.2.1`: iron plates with letters, numbers, arrows and symbols, readable from afar. They go on any side of a block, in any orientation; right-click one to choose its background, frame, symbol, colour and glow. Crafted from iron ingots and deepslate. The pack adds French and Spanish translations.
- **Rustling Leaves** `2.9.3`: leaves fall from every tree, pile up on the ground, float on water and blow away with **Living Wind**'s gusts. They follow **Serene Seasons**: leaves in autumn, blossom in spring. Sneak with a hoe or a shovel to rake a pile. **Vanilla Backport**'s falling leaves are turned off, so trees don't shed twice.
- **Horsing Around** `0.8.1`: horses, donkeys and mules ride like real animals, with walk, trot, canter and gallop, stamina, jumps without charging and a third-person camera over the shoulder.
- **Alex's Caves Continued** `1.1.3`: the Fabric port of **Alex's Caves**, with six rare cave biomes (Magnetic Caves, Primordial Caves, Toxic Caves, Abyssal Chasm, Forlorn Hollows and Candy Cavity), their creatures, blocks and cave book. The biomes only appear in newly generated chunks. Nuclear bombs and the Tremorzilla's beam still hurt mobs and players, but no longer break blocks.
- Performance: **Particle Core** `0.3.3` (client-side, culls off-screen particles), **Memory Leak Fix** `1.1.5`, **Async Locator** `1.3.0` (server-side: explorer maps, dolphins and `/locate` search for structures without freezing the server), and **C2ME** `0.2.0+alpha.11.18` (new chunks are generated and loaded on several CPU cores; in testing).
- Default **Complementary Reimagined** settings (new installs, or players who never changed them): shadows up to 128 blocks instead of 192, and lighter light shafts and block reflections, for about 15 % more FPS with shaders. Creatures keep their shadows.
- **More Music Discs** `35.2`: 112 new music discs, each placed where it fits: in structure chests (desert pyramids, ancient cities, Aether dungeons, Nether fortresses, End cities, shipwrecks, villages...), dropped by bosses and some mobs (a creeper killed by a skeleton, the Warden, the Wither, the Ender Dragon...), as rare bounty rewards, and four made with **Create** parts.
- **Farmer's Delight** add-ons for other mods in the pack: **Hybrid Delights** `1.3.3` (dishes made from **Hybrid Aquatic** fish, cooked in the **Farmer's Delight** cooking pot or the **Farm & Charm** pot; cutting cod, salmon and tropical fish can also give roe), **Alex's Caves Continued Delight** `1.0.0` (every **Alex's Caves** meat can be cut on the cutting board, and new dishes come from the six caves), and **Farmer's Cutting** for **The Aether**, **Oh The Biomes We've Gone**, **Regions Unexplored** and **Nature's Spirit** (their logs, planks, flowers and plants can be cut on the cutting board, like vanilla ones).
- New **Farmer's Delight** recipes and crops: **Expanded Delight** `0.3.2`, **Cultural Delights** `1.0.5`, **More Delight** `26.05.07` and **Barbeque's Delight** `1.1.0`. They bring asparagus, sweet potatoes, chili peppers, peanuts, cucumbers, eggplants, cinnamon and avocado trees, about 100 dishes, jams, berry juices, a juicer and a working grill with skewers. Items they share with other food mods are merged into one, and their wild corn does not generate. **Storm Survival Crop Farmland Compat** `0.2.0` (in testing) lets **Farm & Charm** and **Herbal Brews** crops grow on vanilla and **Regions Unexplored** farmland.
- New dependencies: **Respackopts** and **LibJF** (for **Connected Rocks**), **Hybrid API** (for **Hybrid Aquatic**), **Modder Name Lib** (for **Rebind Narrator**), **Asphodel API** (for **Immersive Overlays**), **CodxLib** (for **Alex's Caves Continued**) and **Deimos** (for **More Music Discs**).

#### Gameplay

- Early quests complete automatically: first shelter, tilled soil, planted crop, catching five fish, finding a village (vanilla and modded), using a map, wall decoration, window, and the first full day.
- "Wood in your hands" asks for 16 crafted planks instead of repeating the 8 logs of the previous quest.
- The starter kit bauble is now a necklace: worn in the necklace slot, it slowly heals you in the light (1 health every 3 seconds in daylight or a well-lit room, every 6 seconds in dim light, nothing in the dark).
- New craftable Dreamcatcher charm (string, phantom membrane and feathers): worn in the charm slot, phantoms no longer appear for you and cannot hurt you.
- New craftable accessories, each in its own slot: Wanderer's Anklet (faster on paths), Ferryman's Ring (faster swimming) and Builder's Gloves (Haste I).
- **Carry On** can no longer pick up **Sophisticated Storage** blocks, **Lootr** containers, jukeboxes or **Beach Party** radios.
- The Discord status (**CraftPresence**) now says what you are doing: riding a horse, a camel, a boat, a minecart, a train, a Create contraption, a ship or an aircraft, reading the quest book, painting, looking through a photo album or taking photos, or else the biome you explore. It also shows the dimension, with its picture, and whether you play solo or how many players are on the server. It follows the game language (French, English or Spanish). Its buttons open the Modrinth page and the pack's Discord server. It no longer shows your name or the server's name, and no longer asks a third-party site for the server icon, which sent it the server address.

### Updated

- **Fabric Loader** `0.19.5` → `0.20.1`

#### Mods

- **3D Skin Layers** `1.11.4` → `1.12.0`
- **Accelerated Decay** `3.0.1` → `20.1.1`
- **Accessories** `1.0.0-beta.48` → `1.0.0-beta.49`
- **Achievements Optimizer** `1.0.1` → `3.0.0`
- **Almanac** `1.0.2` → `1.26.11.1`
- **Alternate Current** `1.7.0` → `1.9.0`
- **AmbientSounds** `6.3.10` → `6.4.1`
- **Aquamirae** `6.0.0` → `7.1.14` (beta)
- **Areas** `6.6` → `8.1`
- **Biome Spawn Point** `3.0` → `4.2`
- **Bottled Air** `2.6` → `2.7`
- **Carry On** `2.1.2.7` → `2.1.6`
- **Chef's Delight** `1.0.4` → `1.0.6`
- **Cloth Config** `11.1.136` → `11.1.165`
- **Collective** `8.58` → `9.8`
- **Copycats+** `3.0.7` → `3.0.10`
- **Crate Delight** `25.09.22` → `26.07.01`
- **Create Railways Navigator** `beta-0.9.1-C6` → `beta-0.10.1-C6`
- **Create: Steam 'n' Rails** `1.7.2` → `1.7.4`
- **CreativeCore** `2.12.36` → `2.12.44`
- **Cubes Without Borders** `3.0.0` → `5.0.1`
- **Cycle Paintings** `4.2` → `5.0`
- **Data Anchor** `1.0.0.23` → `1.0.0.24`
- **Despawning Eggs Hatch** `4.6` → `5.0`
- **Double Doors** `7.2` → `7.6`
- **DragonLib** `beta-3.0.28` → `3.1.1`
- **EMI Loot** `0.7.9` → `0.7.10`
- **EMI Ores** `1.2` → `1.3`
- **Entity Culling** `1.10.2` → `1.12.3`
- **Entity Model Features** `3.2.4` → `3.3.17`
- **Entity Texture Features** `7.1` → `7.2.11`
- **Euphoria Patches** `1.10.5-r5.9.3` → `1.11.8-r5.10.1`
- **Even More Instruments** `6.1.4` → `6.2`
- **Every Compat** `2.9.24` → `2.9.31`
- **Fabric API** `0.92.12` → `0.92.13`
- **Fabric Language Kotlin** `1.14.2+kotlin.2.4.21` → `1.14.4+kotlin.2.5.0`
- **Fetzi's Asian Decoration** `1.7.4` → `1.8.2.2`
- **Fetzi's Displays** `1.1.0` → `1.2.0`
- **Fire Spread Tweaks** `2.8` → `3.0`
- **Fowl Play** `1.2.3` → `1.2.4`
- **Fragmentum** `1.3.0` → `5.6.0`
- **Friends & Foes** `5.0.2` → `5.0.9`
- **GeckoLib** `4.8.3` → `4.8.6`
- **Genshin Instruments** `5.0` → `5.2`
- **Golem Overhaul** `1.1.0` → `1.1.1`
- **GUI Effect Timer** `1.0` → `1.4`
- **Hexalia** `1.3.2` → `1.3.8.3`
- **Hoe Tweaks** `3.6` → `3.7`
- **Hybrid Aquatic** `1.6.9` → `1.7.5`
- **ImmediatelyFast** `1.5.4` → `1.5.6`
- **Immersive Aircraft** `1.4.0` → `1.5.0`
- **Immersive Optimization** `0.2.0` → `0.3.0`
- **Improved Sign Editing** `1.5` → `2.0`
- **Interactive Foliage** `1.3.0` → `2.3.1`
- **Inventory Totem** `3.4` → `3.7`
- **Jade** `11.13.1` → `11.13.3`
- **Jade Addons** `5.5.1` → `5.5.2`
- **JamLib** `1.3.6` → `1.3.6-patch.1`
- **Joy of Painting** `1.1.0` → `3.0.0`
- **Just Enough Breeding** `3.0.0` → `3.1.1`
- **Just Enough Effect Descriptions** `2.2.5` → `2.2.6`
- **Kiss a Friend!** `2.0.0` → `2.1.0`
- **Kiwi** `11.10.2` → `11.10.3`
- **Knight Lib** `1.4.3` → `2.1.1`
- **Knight Quest** `1.9.3` → `1.9.7`
- **Let Me Despawn** `1.5.0` → `1.26.11.1`
- **Let's Do EMI Compat** `1.8.1` → `1.8.2`
- **Lithostitched** `1.4.11` → `1.4.12`
- **Loot Journal** `6.1.2` → `7.1.0`
- **Macaw's Paths and Pavings** `1.1.1` → `1.1.2`
- **Manure** `3.9` → `5.1`
- **Moonlight** `2.16.33` → `2.16.40`
- **More Chiseled Bookshelf Variants** `1.7.5` → `1.8.0`
- **Mythic Upgrades** `4.2.0` → `5.1.1`
- **Naturally Charged Creepers** `3.6` → `3.7`
- **No Chat Reports** `v2.2.2` → `v2.2.6`
- **Not Enough Animations** `1.12.3` → `1.12.8`
- **Numismatic Overhaul** `0.2.18` → `0.2.19`
- **Nutritious Milk** `3.5` → `3.7`
- **Oh The Biomes We've Gone** `1.7.5` → `1.8.3`
- **Oh The Trees You'll Grow** `1.6.0` → `1.7.4`
- **PandaLib** `0.6.1` → `0.6.2`
- **Particle Rain** `v4-beta.10` → `v4.0.5`
- **Pet Names** `3.5` → `3.7`
- **Piglin Names** `1.3` → `1.6`
- **Platform** `1.4` → `1.4.2`
- **Polymorph** `0.49.10` → `0.49.11`
- **Puzzles Lib** `v8.1.33` → `v8.1.36`
- **Rain Be Gone Ritual** `3.5` → `4.1`
- **Random Village Names** `4.0` → `6.0`
- **Realistic Bees** `4.2` → `5.0`
- **Rebind Narrator** `2025.12.23` → `2026.08.31`
- **Repurposed Structures** `7.1.23` → `7.1.25`
- **RightClickHarvest** `4.6.1` → `4.7.2`
- **SeasonHUD** `2.0.10` → `2.0.12`
- **Serene Seasons** `9.1.0.2` → `9.1.0.3`
- **ShatterLib (OctoLib)** `0.5.0.1` → `0.5.0.2`
- **Simple Datapacks** `2.7` → `2.9.1`
- **Simple Voice Chat** `2.6.22` → `2.6.28`
- **Skeleton Horse Spawn** `4.1` → `4.5`
- **Small Ships** `2.0.0-b1.4` → `2.0.2`
- **Sodium Options API** `1.0.10` → `2.2.0`
- **Sodium Options Mod Compat** `1.0.0` → `2.0.0`
- **Stack Refill** `4.9` → `6.2`
- **Stray Spawn** `3.7` → `4.0`
- **Streams Reflowing** `2.15.2` → `3.0.0-pre218` (pre-release)
- **Structure Layout Optimizer** `1.0.11` → `1.0.12`
- **Subtle Effects** `1.15.1-hotfix.1` → `1.15.3`
- **SuperMartijn642's Config Lib** `1.1.8a` → `1.1.8.2`
- **SuperMartijn642's Core Lib** `1.1.25` → `1.1.29`
- **Supplementaries** `3.1.44` → `3.1.45`
- **SWAY** `2.4.5` → `2.5.0`
- **The Roads More Travelled** `0.5` → `0.6`
- **Tidal Towns** `1.3.4` → `2.0`
- **Trash Cans** `1.0.18` → `1.1.3`
- **Vanilla Backport** `1.1.7.10` → `1.2.2`
- **Vanilla Backport Compat** `2.2` → `2.4`
- **Wool Tweaks** `4.1` → `4.2`
- **Zombie Villagers From Spawner** `4.1` → `4.2`

#### Resource packs

- **Better Low Fire** `0.1.16` → `0.1.18`
- **Connected Rocks** `1.1.1` → `3.2`
- **Cube-ish Buckets Compats** `7.0` → `8.0`
- **Fresh Animations** `1.10.4` → `1.11.3`
- **Fresh Animations: Extensions** `1.8.1` → `1.10.3`
- **Let's Do Seashells** `1.0` → `1.1`
- **Os' Colorful Grasses** `S2` → `Short-26.3`
- **True Doors** `1.1` → `1.4`
- **Vocal Villagers** `1.4` → `1.5`

#### Shaders

- **Complementary Reimagined** `r5.9.3` → `r5.10.1`
- **MakeUp Ultra Fast** `9.5e` → `9.6b`
- **Super Duper Vanilla** `1.3.8` → `1.3.9.h2`

### Changed

- **Create Sophisticated Storages** and **Create Immersive Aircrafts** keep their Create-style blocks, items and models, but their menus use the original look.
- **Serene Seasons**: 44 hot biomes from **Nature's Spirit**, **Regions Unexplored**, **Oh The Biomes We've Gone** and **Hybrid Aquatic** (deserts, badlands, savannas, shrublands, jungles, rainforests, mangroves, coral reefs) now have the wet and dry seasons, like their vanilla equivalents.
- Particle effects no longer show twice: rain, snow and the ripples rain makes on water now come from **Particle Rain** only. **Biome Particle Weather** keeps its biome particles (souls, weeping tears, sand, updrafts, fog, spores, tumbleweeds), and **Subtle Effects** alone handles slimes, amethyst sparkles and charged creepers, which **Visuality** no longer draws.
- Fewer chat messages when you start the game or join a world: the **Crash Assistant** greeting, the **Stellarity** credits, the glass count from **Weather Glass**, the **Streams Reflowing** welcome notice and the **Ember's Teams and Claims** key hint no longer show. **Simple Voice Chat**'s "Press V to set up" shows again.
- After a crash, the **Crash Assistant** help button opens a new issue on the pack's GitHub, instead of the Fabric Discord. Logs go to mclo.gs only: their details, with your Minecraft UUID, are no longer sent to the Crash Assistant author's server, and the message it prepares for the issue has no colour codes, which GitHub cannot show.
- The **Numismatic Overhaul** pawn shop, new in `0.2.19`, needs Create brass like the shop: two brass sheets, a silver coin, planks and a chest.
- The new **Joy of Painting** canvas sizes, from 3×2 to 4×4, can also be made in mechanical crafters, with one canvas per block of the painting. The deployer now makes long canvases from a canvas and a wooden slab: with a stick, it only ever made tall canvases.
- **Aquamirae** `7` no longer replaces the title screen panorama on new installs (option "Themed Main Menu").
- On new installs, **Interactive Foliage** moves plants in the wind up to about two chunks around you, instead of five at render distance 12: about 6 % more FPS with shaders. Plants farther away stay still, and plants still bend when you walk through them. Existing installs keep their setting: set Distance to Performance in the mod's settings (Mod Menu).
- **Streams Reflowing** settings now come from a config pack, `config/streamsreflowing/packs/create-me-a-home.properties`, listed under **Config packs** in its settings screen. Your own settings, in `config/reflowing.properties`, always win; your old settings file is imported on first start. The server plans its own streams: helping it would send players the world seed.
- On new installs, swimming upstream is easier: in the config pack, **Streams Reflowing** currents push players a little less than vanilla water (0.8 instead of 1.2) and mobs like vanilla (1.0 instead of 1.2). Ducks, geese, penguins, otters, beavers, capybaras, hippos and turtles swim against the current instead of drifting with it.
- The **Farmer's Delight** advancement "Crops of the Wild" is no longer announced in chat: the starter kit gives it to every new player on their first join.
- **Loading Protection** now keeps you safe for 30 seconds after you join a world, up from 20, so slower computers finish loading before mobs can reach you.
- Loading screen tips are rewritten in English and Spanish, with mod names left untranslated, and the French tips keep their apostrophes and accents.
- Keys are laid out by family on new installs. Some keys were shared by up to five actions, and Minecraft only passed a key to one of them, so the others could do nothing: the voice chat menu (V), the accessories screen (H), the claim map (N), the quest book (K) or getting out of an aircraft (R), for example. These keep their key. **Keybind Fix** now lets a key run all its actions, and the pack only shares a key between actions you never need at the same time:
  - boost on X: the rocket boost of an aircraft you fly, the soul elytra boost while you glide;
  - vehicle action on R: get out of an aircraft, raise or lower a **Small Ships** sail at the helm, attach or detach a **Nifty Carts** cart; slowing a cart goes on C, next to the boost;
  - **Zoomify** zoom on Z;
  - **Simple Voice Chat** push to talk on mouse button 4 (the back side button; without one, pick voice activation in the V menu): it had no key, so in push-to-talk mode you could not speak;
  - **Ember's Atlas** ping on mouse button 5 (the front side button), and minimap enlarge on 0, next to the minimap zoom keys;
  - the emote wheel (**Emotecraft**) on O;
  - chat on Enter, and commands on the key that types ":" on French and Belgian AZERTY keyboards (the chat opens with "/" written); on QWERTY that key types `.`, and "/" still opens commands, as a second key from **CMH Tweaks**;
  - **Ember's Atlas** new marker on T, freed by the chat;
  - **Fetzi's Displays** tool mode on `'` (ù on AZERTY), freeing the command key;
  - technical keys on the F keys: shader packs (**Iris**) on F6 and shaders on and off on F7, **Mod Menu**, with the settings of every mod, on F8, and **Keybind Atlas** on F10; the riding camera shoulder (**Horsing Around**) on F4, next to the camera view on F5;
  - quiver on Y;
  - netherite golem summon on `[` and sculk transmitter on `]`;
  - **Armourer's Workshop** undo on Backspace;
  - **Ember's Questing** build preview rotation and missing blocks on End and Home;
  - **Genshin Instruments** transpose down on Right Ctrl, so freelook while riding works with Left Alt.

  Unbound: voice chat group and disable (both are in the V menu), the second backpack upgrade toggle (like the first), petting animals (**Clutter**), the **Immersive Machinery** horn, two **Fetzi's Displays** keys, the **Aether** invisibility toggle, the second **Zoomify** zoom, the **FabricSkyboxes** debug overlay and the keys that opened the settings of **Living Wind**, **Presence Footsteps** and **Jade**, which are in Mod Menu (F8). Keys are named after their place on a QWERTY keyboard: they stay at that place on every keyboard, only the letter shown changes. On AZERTY, `[` and `]` are ^ and $, 0 is à and Z is W; on QWERTZ, Z is Y. **Keybind Atlas** (F10) draws your own keyboard with every action on it. **Default Options** makes this layout the default of each key, so Reset Keys in Options > Controls comes back to it. Existing installs keep their controls until you click Reset Keys.

### Removed or replaced

- **Create Style Interface** was replaced by **Immersive Interfaces**.
- Removed **Create Simple Storage Solid GUI**: **Tom's Simple Storage** terminals use their original look.
- **Xaero's Minimap** and **Xaero's World Map** were replaced by **Ember's Atlas**, with the resource packs made for them: **Even More Xaero's Minimap Mod Support**, **Icon Xaero's**, **Icon Fresh**, **Xaero's Naturalist Icons** and **Purpura Skies: Xaero's Minimap Frame**. The Create train map, which needed Xaero's World Map, goes with them; Create stations show as markers on Ember's Atlas.
- **QuestLog** was replaced by **Ember's Questing**.
- Removed **Seamless Loading Screen**: **Immersive Panoramas** sets the title screen panorama, and **CMH Tweaks** keeps "Loading terrain" on it until the terrain around you is built, then fades it into the world.
- **Enhanced Celestials** was replaced by **Enhanced Celestials 2** (Core, Default Lunar Events, and Shader Support for correct moons with shaders). Its lunar event names and messages are translated into French and Spanish.
- **Create: Structures** was replaced by **Create: Structures Arise**.
- Removed **Peaceful Moon** and **Miner's Moon**: their **Enhanced Celestials 2** versions are not available on Modrinth for 1.20.1.
- Removed **Villager Transportation**: it could not be distributed in the CurseForge pack.
- **Death Count** was removed; the death counter in the player list is now built into the pack.
- Removed **Prettier Horses** and **Prettier Horses x Fresh Animations**: they broke with **Fresh Animations** `1.11` (foals had no legs and horse armour did not follow the horse). Horses now use the **Fresh Animations** models.
- Removed **CIT Resewn** and the two resource packs that only worked through it, **Visual: Armor Trims** and **Even Better Enchants** (enchanted books now have icons drawn for the pack). **CIT Resewn** kept a cache on every item in memory, about 1.7 GB in this pack.
- Removed **Server Portals**, left over from proxy server tests.
- **Immersive Winds** was replaced by **Living Wind**.
- Removed 15 libraries that no mod in the pack uses anymore: **AzureLib**, **Cobweb**, **Configurable**, **Do API**, **Faux Custom Entity Data**, **FrozenLib**, **Library Ferret**, **LibZ**, **MaLiLib**, **MCPitanLib**, **ModMenu Badges Lib**, **Obscure API**, **Omnilib**, **Preloading Tricks** and **TxniLib**.
- Removed **Reese's Sodium Options**: **Sodium Options API** `2` has its own settings screen.

### Fixes

- Shaders are enabled again on new installs. The default shader setting pointed to a pack name that is never generated, so the game started without shaders.
- Default options apply on new installs: **YOSBR** was set to server-only, so clients never received them. New installs start at render distance 12 with reduced particles and skip the tutorial and accessibility screens.
- Shader and **Sodium** settings are no longer reset by pack updates: they are only applied on first launch.
- About one wolf in five from the **Vanilla Backport** variants no longer looks like a pile of dogs: **Better Dogs** has no plain texture for these variants, so they were drawn with every breed of its model at once. They now always get one of its breeds. A tamed forest wolf can still look like this in rare cases.
- Fixed the first rotation and steam power quests in the **Create** chapter: placing any block completed them.
- Fixed the "Visible rule I" quest: it asked for an item that does not exist in 1.20.1, so it could not be completed. Any sign now counts.
- Fixed the server entity broadcast range: 1.1.0 used a setting name Minecraft ignores, so servers ran at 100% instead of 75%.
- Fixed **Connected Rocks** options not being saved.
- The server pack contains exactly what the Modrinth pack installs on a server, plus the Fabric server launcher.
- Mods are now installed on the side their authors ask for: client, server or both. **Camerapture** is now installed on servers too, so pictures and albums work there.
  - 32 mods that only ran on servers now also work in single player, where the server runs inside the game: **RightClickHarvest**, **Universal Graves**, **Polymorph** (choosing between recipes), **Leaf Me Alone**, **Crops Love Rain**, **Experienced Crops**, **Despawning Eggs Hatch**, **Fire Spread Tweaks**, **Hoe Tweaks**, **Flower Tweaks**, **Immersive Snow**, **Accelerated Decay**, **Sensible Sleepiness**, **You Shall Not Spawn!**, **Wiretap** and others, and **Paxi**, which loads the **Trek** structures. Redstone in single player now follows **Alternate Current**, as on servers. **Areas**, which shows the names of **Random Village Names** villages, is now on clients too, as its author requires.
  - 7 mods that were only installed on clients now also run on servers: **EMI Ores**, which turns itself off without the server, **EMI Loot**, which reads loot tables from the server, **AppleSkin** (exact saturation values), **Jade** and its addons, **Emojiful**, and **EMI**, which the two EMI add-ons need.
  - 18 visual and menu mods are no longer installed on servers, where they did nothing: **Particle Rain**, **Mod Menu**, **Nuit**, **Fadeless**, **Enhanced Block Entities** and others.

### Breaking changes

- **Seamless Loading Screen**, **Enhanced Celestials**, **Peaceful Moon**, **Miner's Moon**, **Villager Transportation**, **Create: Structures**, **Death Count**, **CIT Resewn**, **Server Portals**, **Immersive Winds**, **QuestLog**, **Xaero's Minimap** and **Xaero's World Map** were removed or replaced. If you manage your mods by hand, delete their old jars before updating.
- **Peaceful Moon** and **Miner's Moon** nights no longer occur.
- **Aquamirae** `7` rebuilds the Ice Maze: the items it renamed are converted in existing worlds, but elodea, buckets of spinefish, the Oxygelium painting and the pillager patrol spawn egg are gone.
- The Distance, Fast Spin and Mirror enchantments are gone with **Obscure API**.
- In the 44 biomes that switch to wet and dry seasons, crops grow as in summer all year: summer crops always grow there, and crops limited to spring, autumn or winter no longer grow.
- **Create** windmills now follow the wind (**Living Wind**): machines they power slow down on calm days, and a network close to its stress limit can stop until the wind picks up.
- Armor item icons no longer show their trim. Axolotl buckets from **Cube-ish Buckets** show a single texture.
- Villagers can no longer ride camels and llamas.
- **Create: Structures** buildings already generated stay in the world; new chunks generate **Create: Structures Arise** buildings instead.
- Updated world generation (biomes, trees, rivers, villages, structures) only applies to new chunks. Existing worlds may show visible borders between old and new terrain.

### Known limitations

- Some mods are kept on their previous version because the newer one is incompatible with this pack:
  - **Armourer's Workshop** `3.2.7-beta`: `3.4` crashes the server at startup.
  - **Farmer's Delight Refabricated** `2.4.1` and **Slice & Dice** `3.5.2`: **Farmer's Delight** `2.5` crashes with **Nature's Delight**.
  - **Wavify** `1.2.1`: `1.5` disconnects players from the server.
  - **Naturalist** `5.0pre3`: `2.0.9` removes animals and items that exist in current worlds.
  - **Beautify** `2.0.0`: `3.x` duplicates the **Every Compat** wood decorations.
  - **Deeper and Darker** `1.3.3`: `2.0` (a beta) removes existing Otherside portals.
  - **BadOptimizations** `2.4.1`: `3` crashes the game after joining a server.
  - **VillagersPlus** `3.1`, **TerraBlender** `3.0.1.10` and **WaterMedia** `2.1.37`.
- The **Every Compat** mahogany shrub from **Oh The Biomes We've Gone** shows a missing texture.
- The **Super Duper Grabber** works in single player only: it crashes dedicated servers at startup, so it is not installed on them.

## 1.2.0-beta.4 — Maps and Milestones

The map and the quest book change. **Ember's Atlas** replaces Xaero's Minimap and World Map, and **Ember's Questing** replaces QuestLog: your waypoints, the map you explored on a server and the quests you completed carry over. **Ember's Teams and Claims** lets you protect your builds. The quest book holds all 533 quests, in ten chapters: when the game cannot check an objective, you tick it yourself. 87 mods, resource packs and shaders move to their latest version for Fabric 1.20.1, and the pack moves to **Fabric Loader** `0.20.1`, which three of them require. **Collective** `9` and the 15 Serilum mods that need it are updated together. **Carry On** catches up on three years of fixes, including desyncs with **ModernFix**. **Aquamirae** moves to `7` (a beta), which rebuilds the Ice Maze with new creatures, armour sets and a new dimension, the Maelstrom: the items it renamed are converted in existing worlds, but elodea, buckets of spinefish, the Oxygelium painting and the pillager patrol spawn egg are gone. The pack translates it into French. **Streams Reflowing** moves to `3.0` (a pre-release): stream planning about three times faster, banks that no longer hang over caves or leave holes at chunk edges, natural banks with pools and gravel bars in new worlds, bank scenery, frozen waterfalls, and currents that carry **Small Ships**. Existing worlds keep their streams and the classic bank style; the fixes apply to land you explore from now on. **Living Wind** now comes from Modrinth and moves to `1.5.1`. **Sign Plates**, **Golem Patrol** and **Soft Imprints** come in. **Deeper and Darker** `2.0` (a beta that removes existing Otherside portals) stays on its current version for now, as does **BadOptimizations** `3` (it crashes the game after joining a server).

### Upgrading from 1.2.0-beta.3

- Update the client and the server together to `1.2.0-beta.4`.
- To get the new key layout, grouped by family, click Reset Keys in Options > Controls: your existing controls are kept until then. Reset Keys also undoes keys you changed yourself.
- Server owners: Ember's mods are not in the server zip, as their licence forbids it. Before the first start, download them with the commands in `DOWNLOAD-EMBER-MODS.txt`, at the root of the zip.
- Server owners: if any of Ember's mods is missing, the server warns in its log at startup. Until they are installed, players are disconnected shortly after joining, and that join drops the Ember's Questing data saved in their player file: back up the world before starting it without them.
- Keep the Xaero's folders until everyone has played once: Ember's Atlas imports your waypoints on first launch and, on a server, the map you explored the first time you enter each dimension.
- In single player, only your waypoints carry over: Ember's Atlas cannot read the map Xaero's World Map saved for a single player world, so the map fills in again as you explore.
- The first time each player joins, the quests they completed in QuestLog are completed in the book, and objectives in progress keep their count. Their rewards can be claimed in the book, even if they were already claimed in QuestLog.

### Added

- A new **Create Me a Home wiki** brings the pack and its add-on guides together, with English and French pages and a guide to money and trade.
- **Sign Plates: Letters & Symbols** `1.2.1`: iron plates with letters, numbers, arrows and symbols, readable from afar. They go on any side of a block, in any orientation; right-click one to choose its background, frame, symbol, colour and glow. Crafted from iron ingots and deepslate. The pack adds French and Spanish translations.
- **Soft Imprints** `2.8.0` (client-side): players and mobs leave footprints in snow and sand.
- **Golem Patrol** `1.0.1`: iron golems patrol past the village doors by day, stand watch at night, walk villagers home at dusk and come running when a bell rings.
- **Farmer's Delight** add-ons:
  - **Expanded Delight** `0.3.2`: asparagus, sweet potatoes, chili peppers, peanuts and cinnamon trees, about 35 dishes, jams, berry juices and a juicer.
  - **Cultural Delights** `1.0.5`: cucumbers, eggplants and avocado trees, tortillas, rolls, curry and calamari.
  - **More Delight** `26.05.07`: toasts, sandwiches, burgers and other simple meals.
  - **Barbeque's Delight** `1.1.0`: a working grill, skewers and spices.
  - **Farmer's Cutting: Nature's Spirit** `1.0`: **Nature's Spirit** logs, planks and plants can be cut on the cutting board.
  - Items these mods share with mods already in the pack are merged into one, and the duplicates are hidden in EMI:
    - salt is **Hexalia**'s (and Expanded Delight's salt ore drops it);
    - cheese is **Meadow**'s, and is no longer made in the **Create** mixer;
    - corn is **Farm & Charm**'s;
    - toast is **Bakery**'s, mashed potatoes and potato salad **Brewery**'s, the sweet roll **Create**'s and apple juice **Vinery**'s.
  - **Hybrid Delights**' salt also becomes Hexalia's.
  - Cultural Delights' wild corn does not generate, as Farm & Charm already has it.
  - The new wild crops and trees only grow in newly generated chunks.
- **Storm Survival Crop Farmland Compat** `0.2.0` (in testing): **Farm & Charm** and **Herbal Brews** crops also grow on vanilla farmland and on **Regions Unexplored** peat and silt farmland.
- **Default Options** `18.0.6` (client-side): the pack's keys become the default of each key, instead of a file copied on the first start. They now reach installs whose launcher writes the options file before the game starts, which kept them from Modrinth App installs, and Reset Keys in Options > Controls brings them back.
- **Keybind Fix** `1.0.0` (client-side): a key runs every action bound to it, instead of only one. The pack uses it to share a key between actions you never need at the same time, like the aircraft and soul elytra boosts.
- **Keybind Atlas** `3.0.0` (client-side), on F10: a map of your keyboard and mouse with the action of every key, F keys included. On the first launch it draws a French or Belgian AZERTY keyboard when you have one, and QWERTY otherwise: choose another layout (QWERTZ and others) in the Keybind Atlas settings. Keys are coloured by family (movement, vehicles, map and quests, chat and voice, inventory, building, abilities, instruments, technical), with names in your game language. Search an action or a mod, and rebind keys from the map.
- **FancyMenu** `3.9.1` and **Melody** `1.0.4` (client-side), for a new title screen that is still being made. For now the title screen does not change, and FancyMenu's editing bar is hidden on new installs. FancyMenu stays on `3.9.1`: later versions need **WaterMedia** `3`.
- **CMH Essentials**, a new resource pack made for the pack, loaded under all the others, with 25 tweaks from [**Vanilla Tweaks**](https://vanillatweaks.net/): 3D ladders and iron bars, varied stone, cobblestone, bricks, planks, grass, gravel, dirt, coarse dirt and mycelium, round log tops, visible sapling growth and honey levels, hoppers that show their direction, flint-tipped arrows, a golden crown and more. **Fresh Animations**, **Create Utility** and **Create Enhanced Display** keep their own textures where they overlap.
- **Ember's Atlas** `1.2.1` replaces Xaero's Minimap and World Map: a minimap and a world map in parchment or antique styles, the structures you reach marked on the map, in multiplayer too, and creature faces on the minimap. The map opens in the parchment style, and it also shows the land your team has explored. The minimap is smaller than the mod's default: about a quarter of the screen height with the automatic interface scale (instead of half), and about half when enlarged (instead of most of the screen). On first launch it imports your Xaero's waypoints, in single player and on servers. On a server, the map you explored with Xaero's World Map is imported the first time you enter each dimension. A structure goes on the map only once you reach it, within 16 blocks (the mod's default marks it as soon as you see it from 160 blocks away). On new installs, placing a marker goes on T and pinging on mouse button 5, so they do not clash with the backpack key and with pick block.
- **Ember's Teams and Claims** `2.1.0` and **Ember's Restrictions Lib** `1.0.3`: create a team, claim chunks to protect your builds, and choose who may build there. Each player can claim 16 chunks by default. Force loading chunks is left to operators, with `/forceload`; they can give a player some with `/claims admin bonus <player> forceloads <n>`. Chunks are sold and rented for **Numismatic Overhaul** silver coins, the pack's money, instead of emeralds: take the coins out of your purse to pay, and sales and refunds come back as silver coins. In a claim, players cannot fight each other unless the team allows it, and teammates never hurt each other. Visitors can still buy from Numismatic Overhaul and Spud's Shops shops and sit on stairs, slabs and seats. `/party home` is turned off, as the pack has no teleportation.
- **Ember's Questing** `1.12.0` replaces QuestLog: the quests open in the Quest Book (Livre de quêtes in French, Libro de misiones in Spanish; K key, or the book button in the inventory). It holds all 533 quests, in the Home, Engineering, Exploration, Farming, Life, Dimensions, Community, Industry, Transport and Mastery chapters, gathered under Living, Building, Exploring and Together. A new first chapter, The Journey, links to the start and the milestones of every chapter. The chapter layouts have been arranged to make their paths easier to follow: starts are hexagons, milestones are stars and optional quests are small circles. Quests that follow one from another chapter show it as a link, and large fans of lines can be shown on hover. Each quest has its own icon within its chapter. Mastery opens step by step, from Home Master to Create Me a Home: three of its quests now follow another Mastery quest. About 300 objectives used to need an operator (sharing a meal, welcoming a neighbour, visiting a friend…): 26 now complete on their own when you do the action, and you tick the others yourself in the book. Side quests are marked optional, as the book has no main journal chapter. Task progress no longer shows above the hotbar (it can be turned back on in the book settings, Notifications page).

### Removed

- **QuestLog**, replaced by Ember's Questing.
- **Xaero's Minimap** and **Xaero's World Map**, replaced by Ember's Atlas, with the resource packs made for them: **Icon Xaero's**, **Icon Fresh**, **Xaero's Naturalist Icons**, **CMH Minimap Icons** and **Purpura Skies: Xaero's Minimap Frame**. The Create train map, which needed Xaero's World Map, goes with them; Create stations stay visible, as markers on Ember's Atlas. Removing Xaero's World Map also avoids a crash of Create 6.0.8.1 with Fabric Loader 0.20.
- **TxniLib**: no mod in the pack uses it anymore.
- **Obscure API**: Aquamirae `7` no longer needs it. Its three enchantments (Distance, Fast Spin and Mirror) go with it.
- **Reese's Sodium Options**: **Sodium Options API** `2` has its own settings screen.
- **Smooth Loading Screen** (client-side): **Immersive Panoramas** alone sets the title screen panorama. When you join a world or server, **CMH Tweaks** keeps "Loading terrain" on that panorama until the terrain around you is built, turns the panorama to where you look when you come back to the world you left last, then fades it into the world.
- **Even Better Enchants**: the pack no longer uses its textures, which it reused for 39 vanilla enchanted books, and no longer downloads it.

### Updated

- **CMH Served Dishes** moves to `1.1.0`: its 114 supported dishes have individual models and textures. Stacked portions keep their places when more are added. Hot soups and stews simmer with slow bubbles and steam, and teas steam. Animated textures (the glowing embers of the Nether slates, the magma gelatin and the frosted chillberry pie) come in a later update. Foods that another installed mod already places are left to that mod.
- 87 mods, resource packs and shaders updated (full list in the 1.2.0 release notes).
- **CMH Tweaks** (client-side) moves to `1.2.2`. Joining a world no longer freezes the game for about 30 seconds, and the **EMI** item list is ready about 40 seconds sooner. Create stations show as markers on **Ember's Atlas**, in a "Create stations" group, on the map, the minimap and as waypoints; they follow renamed and removed stations. Loading screen tips (**Tips**) now show at the top left instead of the bottom left, with the same width and text; `tipsTopLeft=false` in `config/cmh_tweaks/tweaks.properties` puts them back. A second command key, on "/", lets the pack put the command on ":" for AZERTY keyboards while QWERTY keeps "/". **Keybind Atlas** shows its key categories in your game language, and recognises a French or Belgian AZERTY keyboard on the first launch, without replacing a layout you chose. **Gliders** updraft particles first check that the block makes updrafts (fire, magma, campfires) before looking for a glider in your equipment slots: while you flew, this search ran for every animated block nearby and took about 4 % of the render thread. The **CraftPresence** Discord status shows its text in your language instead of translation keys: its library, **UniLib**, now reads the language files written in compact JSON in full. In single player, lightning from **Biome Particle Weather** no longer makes **Neruina** suspend the lightning bolt, and its particles still show.
- **EMI Chipped Integration** (client-side) moves to `1.1.0`. In **EMI**, each **Chipped** group (the variants of a block made on the same workbench) now shows as one recipe, its variants on pages of 15, instead of one recipe per block that showed only 9 of the other variants. EMI uses about 250 MB less memory and its item list is ready a few seconds sooner.
- **CMH Enchanted Book Piles** (client-side) moves to `1.1.0`: enchanted books get icons drawn for the pack, one for each level of the 103 enchantments in the pack. The cover, its fittings and a symbol tell the enchantment; the level shows in the thickness of the book, its ribbons and the gem on its clasp, from stone at level I to diamond at level V, and the top level of each enchantment is animated. Placed with **Supplementaries** or stored in a chiseled bookshelf, each book keeps its colours. A book with several enchantments shows the highest one. Books and quills, written books, knowledge books and the books of other mods (**Patchouli** guides, the **Alex's Caves** cave book and codex, the **Aether** book of lore, the **Aquamirae** logbook, **Stellarity** tomes, **Camerapture** albums and others) can be placed and stored the same way, each with its own colours.

### Changed

- **Living Wind** now comes from Modrinth instead of being carried in the pack, and moves to `1.5.1`: confetti, balloons that float against ceilings instead of popping, and smaller falling leaves closer to the vanilla style. Its new settings are translated into French and Spanish.
- Fewer chat messages when you start the game or join a world: the **Crash Assistant** greeting, the **Stellarity** credits, the glass count from **Weather Glass**, the **Streams Reflowing** welcome notice and the **Ember's Teams and Claims** key hint no longer show. **Simple Voice Chat**'s "Press V to set up" shows again.
- **Loading Protection** now keeps you safe for 30 seconds after you join a world, up from 20, so slower computers finish loading before mobs can reach you.
- After a crash, the **Crash Assistant** help button opens a new issue on the pack's GitHub, instead of the Fabric Discord. Logs go to mclo.gs only: their details, with your Minecraft UUID, are no longer sent to the Crash Assistant author's server, and the message it prepares for the issue has no colour codes, which GitHub cannot show.
- The Discord status (**CraftPresence**) now says what you are doing: riding a horse, a camel, a boat, a minecart, a train, a Create contraption, a ship or an aircraft, reading the quest book, painting, looking through a photo album or taking photos, or else the biome you explore. It also shows the dimension, with its picture, and whether you play solo or how many players are on the server. It follows the game language (French, English or Spanish). Its buttons open the Modrinth page and the pack's new Discord server. It no longer shows your name or the server's name, and no longer asks a third-party site for the server icon, which sent it the server address.
- The **Numismatic Overhaul** pawn shop, new in `0.2.19`, needs Create brass like the shop: two brass sheets, a silver coin, planks and a chest.
- The new **Joy of Painting** canvas sizes, from 3×2 to 4×4, can also be made in mechanical crafters, with one canvas per block of the painting. The deployer now makes long canvases from a canvas and a wooden slab: with a stick, it only ever made tall canvases.
- **Aquamirae** `7` no longer replaces the title screen panorama on new installs (option "Themed Main Menu").
- On new installs, **Interactive Foliage** moves plants in the wind up to about two chunks around you, instead of five at render distance 12: about 6 % more FPS with shaders. Plants farther away stay still, and plants still bend when you walk through them. Existing installs keep their setting: set Distance to Performance in the mod's settings (Mod Menu).
- **Streams Reflowing** settings now come from a config pack, `config/streamsreflowing/packs/create-me-a-home.properties`, listed under **Config packs** in its settings screen. Your own settings, in `config/reflowing.properties`, always win; your old settings file is imported on first start. The server plans its own streams: helping it would send players the world seed.
- On new installs, swimming upstream is easier: in the config pack, **Streams Reflowing** currents push players a little less than vanilla water (0.8 instead of 1.2) and mobs like vanilla (1.0 instead of 1.2). Ducks, geese, penguins, otters, beavers, capybaras, hippos and turtles swim against the current instead of drifting with it.
- The **Farmer's Delight** advancement "Crops of the Wild" is no longer announced in chat: the starter kit gives it to every new player on their first join.
- Keys are laid out by family on new installs. Some keys were shared by up to five actions, and Minecraft only passed a key to one of them, so the others could do nothing: the voice chat menu (V), the accessories screen (H), the claim map (N), the quest book (K) or getting out of an aircraft (R), for example. These keep their key. **Keybind Fix** now lets a key run all its actions, and the pack only shares a key between actions you never need at the same time:
  - boost on X: the rocket boost of an aircraft you fly, the soul elytra boost while you glide;
  - vehicle action on R: get out of an aircraft, raise or lower a **Small Ships** sail at the helm, attach or detach a **Nifty Carts** cart; slowing a cart goes on C, next to the boost;
  - **Zoomify** zoom on Z;
  - **Simple Voice Chat** push to talk on mouse button 4 (the back side button; without one, pick voice activation in the V menu): it had no key, so in push-to-talk mode you could not speak;
  - **Ember's Atlas** ping on mouse button 5 (the front side button), and minimap enlarge on 0, next to the minimap zoom keys;
  - the emote wheel (**Emotecraft**) on O;
  - chat on Enter, and commands on the key that types ":" on French and Belgian AZERTY keyboards (the chat opens with "/" written); on QWERTY that key types `.`, and "/" still opens commands, as a second key from **CMH Tweaks**;
  - **Ember's Atlas** new marker on T, freed by the chat;
  - **Fetzi's Displays** tool mode on `'` (ù on AZERTY), freeing the command key;
  - technical keys on the F keys: shader packs (**Iris**) on F6 and shaders on and off on F7, **Mod Menu**, with the settings of every mod, on F8, and **Keybind Atlas** on F10; the riding camera shoulder (**Horsing Around**) on F4, next to the camera view on F5;
  - quiver on Y;
  - netherite golem summon on `[` and sculk transmitter on `]`;
  - **Armourer's Workshop** undo on Backspace;
  - **Ember's Questing** build preview rotation and missing blocks on End and Home;
  - **Genshin Instruments** transpose down on Right Ctrl, so freelook while riding works with Left Alt.

  Unbound: voice chat group and disable (both are in the V menu), the second backpack upgrade toggle (like the first), petting animals (**Clutter**), the **Immersive Machinery** horn, two **Fetzi's Displays** keys, the **Aether** invisibility toggle, the second **Zoomify** zoom, the **FabricSkyboxes** debug overlay and the keys that opened the settings of **Living Wind**, **Presence Footsteps** and **Jade**, which are in Mod Menu (F8). Keys are named after their place on a QWERTY keyboard: they stay at that place on every keyboard, only the letter shown changes. On AZERTY, `[` and `]` are ^ and $, 0 is à and Z is W; on QWERTZ, Z is Y. **Keybind Atlas** (F10) draws your own keyboard with every action on it. **Default Options** makes this layout the default of each key, so Reset Keys in Options > Controls comes back to it. Existing installs keep their controls until you click Reset Keys.

### Fixes

- Quest texts and objectives were reviewed in English, French and Spanish: the French always says "tu", objectives name the item the task asks for, and Create blocks are named instead of described by their role. Boat, cog, cart and zinc objectives accept the relevant variants, and the two journeys by water and the boat wake no longer complete as soon as they open.
- **Handcrafted** furniture names in French and Spanish now follow Minecraft's word order and its names for woods, colours and stones ("Commode en chêne", "Silla distorsionada").
- About one wolf in five from the **Vanilla Backport** variants no longer looks like a pile of dogs. This affected wild and baby wolves from forests, snowy and old growth taigas, jungles, groves, savannas and badlands, and angry snowy wolves. **Better Dogs** has no plain texture for these variants, so they were drawn with every breed of its model at once. They now always get one of its breeds. A tamed forest wolf can still look like this in rare cases.
- Loading screen tips: apostrophes and accents are back in French, and the English and Spanish tips are rewritten, with mod names left untranslated.
- **Camerapture** is now installed on servers too. It was only installed on clients, so cameras and albums did not exist on servers: pictures can now be taken, shown to other players, hung on walls and collected in albums there.
- Mods are now installed on the side their authors ask for: client, server or both.
  - 32 mods that only ran on servers now also work in single player, where the server runs inside the game: **RightClickHarvest**, **Universal Graves**, **Polymorph** (choosing between recipes), **Leaf Me Alone**, **Crops Love Rain**, **Experienced Crops**, **Despawning Eggs Hatch**, **Fire Spread Tweaks**, **Hoe Tweaks**, **Flower Tweaks**, **Immersive Snow**, **Accelerated Decay**, **Sensible Sleepiness**, **You Shall Not Spawn!**, **Wiretap** and others, and **Paxi**, which loads the **Trek** structures. Redstone in single player now follows **Alternate Current**, as on servers. **Areas**, which shows the names of **Random Village Names** villages, is now on clients too, as its author requires.
  - 7 mods that were only installed on clients now also run on servers: **EMI Ores**, which turns itself off without the server, **EMI Loot**, which reads loot tables from the server, **AppleSkin** (exact saturation values), **Jade** and its addons, **Emojiful**, and **EMI**, which the two EMI add-ons need.
  - 18 visual and menu mods are no longer installed on servers, where they did nothing: **Particle Rain**, **Mod Menu**, **Nuit**, **Fadeless**, **Enhanced Block Entities** and others.

## 1.2.0-beta.3 — Warm Winds

This beta tries a new artistic direction for the interface: **Immersive Interfaces** replaces the Create-style menus, to see how a warmer, more varied look fits the pack. Resource packs that also restyled menus in the Create style keep their blocks and items, but their menus go back to the original look. **Goose's Leaves** is in testing, to check how denser foliage performs in forests. **C2ME** is also in testing, to see whether faster chunk generation holds up with the pack's world generation mods. **Living Wind** replaces **Immersive Winds**, for wind that follows the weather; **Create** windmills now speed up and slow down with it. Hot biomes from biome mods (deserts, savannas, jungles...) now have the wet and dry seasons, like their vanilla equivalents. Rain, snow and a few other particle effects that two mods drew at once now come from one mod only. The "Visible rule I" quest can now be completed: it asked for an item that does not exist. From now on the pack is published on Modrinth only: CurseForge releases are paused. Back up your world before updating, and update the client and server together.

### Added

- **Immersive Interfaces** and **Immersive Interfaces - Mod Support Unofficial**: a new look for menus and inventories.
- **Animated Items**: animated textures for some items.
- **Goose's Crops**: fuller crops.
- **Goose's Leaves** (in testing): fuller leaves.
- **Living Wind** `1.5.0`: wind that changes with the weather, with gusts and calm days. It blows particles, pushes **Immersive Aircraft** planes, and adds windmills, wind vanes, a wind pointer, an anemometer, flags, pinwheels, balloons and kites. Its windmill is crafted with **Create** parts. **Create** windmills turn faster or slower with the wind, from 5 % to 250 % of their usual speed. Included with the author's permission.
- **Windy: Configurable** `1.2.1.1` (client-side): wind particles.
- **Weather Glass** `0.6.2` (client-side): rain, snow, frost and dust on windows, including glass from other mods. Rain and dust follow the available wind. The pack preconfigures the detected glass and wind sources to avoid their setup messages in chat. **Particle Rain** no longer draws its rain streaks on glass.
- **Chimes** `2.1.1`: wind chimes and glass wind bells that ring in the wind.
- **Rustling Leaves** `2.9.3`: falling leaves that pile up, float and blow with **Living Wind**, following **Serene Seasons**. **Vanilla Backport**'s falling leaves are turned off.
- **Horsing Around** `0.8.1`: horses ride like real animals, with gaits, stamina and an over-the-shoulder camera.
- **Alex's Caves Continued** `1.1.3`, with its library **CodxLib**: the Fabric port of **Alex's Caves** and its six cave biomes, in newly generated chunks only. Nuclear bombs and the Tremorzilla's beam no longer break blocks.
- Performance: **Particle Core** (client-side, culls off-screen particles), **Memory Leak Fix**, **Async Locator** (server-side: maps and `/locate` search for structures without freezing the server), and **C2ME** (new chunks are generated and loaded on several CPU cores; in testing).
- Default **Complementary Reimagined** settings (new installs, or players who never changed them): shadows up to 128 blocks instead of 192, and lighter light shafts and block reflections, for about 15 % more FPS with shaders. Creatures keep their shadows.
- **More Music Discs**, with its library **Deimos**: 112 music discs found in structures, dropped by bosses and mobs, earned from bounties, or made with **Create** parts.
- **Farmer's Delight** add-ons for other mods in the pack: **Hybrid Delights** (dishes from **Hybrid Aquatic** fish), **Alex's Caves Continued Delight** (cutting-board cuts and dishes for **Alex's Caves**), and **Farmer's Cutting** for **The Aether**, **Oh The Biomes We've Gone** and **Regions Unexplored**.
- Original menu textures for **Sophisticated Storage** and **Immersive Aircraft**, over their Create-style resource packs.
- **Enhanced Celestials 2** lunar event names and messages in French and Spanish.
- **Alternate Current** now uses its Fabric build; the previous Forge build was ignored by the server.
- Fixed **Via Romana** biome colours being rejected by the map configuration.

### Removed

- **Create Style Interface**: replaced by **Immersive Interfaces**.
- **Create Simple Storage Solid GUI**: the Create-style menu for **Tom's Simple Storage**.
- **Server Portals**: left over from proxy server tests.
- **Immersive Winds**: replaced by **Living Wind**.
- 14 libraries that no mod in the pack uses anymore: **AzureLib**, **Cobweb**, **Configurable**, **Do API**, **Faux Custom Entity Data**, **FrozenLib**, **Library Ferret**, **LibZ**, **MaLiLib**, **MCPitanLib**, **Melody**, **ModMenu Badges Lib**, **Omnilib** and **Preloading Tricks**.

### Updated

- 1 mod updated (full list in the 1.2.0 release notes).

## 1.2.0-beta.2 — Credit Where Due

A short beta focused on credits and the minimap. It checks that every project included in the pack files is credited with its author and license, and tries minimap icons captured in game for the pack's own creatures instead of a third-party icon pack. The 1.2.0 cycle continues with the look and feel of the pack. Update the client and server together to `1.2.0-beta.2`.

### Added

- **CMH Minimap Icons**: icons for 199 creatures on **Xaero's Minimap**.
- `CREDITS.md`: every project included directly in the pack files, with its author, license and official page.
- **Even Better Enchants** listed again, disabled, to credit its author (its textures are built into the pack).

### Removed

- **Even More Xaero's Minimap Mod Support**: replaced by **CMH Minimap Icons**.

## 1.2.0-beta.1 — First Courses

First beta of 1.2.0. It experiments with three addons made for the pack, with 3D food and plants made for newer Minecraft versions and brought to 1.20.1 through **Modefite**, and with a CurseForge edition built from the same source as the Modrinth pack. It also removes **CIT Resewn**, which used about 1.7 GB of memory. The goal is smoother first hours and a lighter pack on the way to 1.2.0. Back up the world, then update the client and server together; on the server, use the clean server pack and restore only `world/`.

### Added

- **CMH Served Dishes**: serve dishes on a table and eat them portion by portion.
- **CMH Enchanted Book Piles**: enchanted books show the colours of their enchantment.
- **CMH Tweaks**: client performance and rendering fixes.
- Enchanted book textures from **Even Better Enchants**, built into the pack.
- **Fresh Food** and **Weskerson's Nature**: 3D food and plants.
- **Modefite - Item Definition Backport**: lets those packs work on 1.20.1.
- **F.M.R.P** and **Fresh Compats**: **Fresh Animations** add-ons.
- **Cinematic Respawn**, **Immersive Panoramas** and **Smooth Loading Screen**.
- **Enhanced Celestials 2**: Core, Default Lunar Events and Shader Support.
- **Create: Structures Arise**.
- **Respackopts**, **LibJF**, **Hybrid API** and **Modder Name Lib** (dependencies).
- 10 emotes, 16 **AFK Camera** shots, new craftable accessories, and early quests that complete on their own.

### Removed

- **CIT Resewn**, **Visual: Armor Trims** and **Even Better Enchants**: about 1.7 GB of memory.
- **Seamless Loading Screen**: replaced by **Smooth Loading Screen**.
- **Enhanced Celestials**: replaced by **Enhanced Celestials 2**.
- **Peaceful Moon** and **Miner's Moon**: no **Enhanced Celestials 2** version on Modrinth for 1.20.1.
- **Create: Structures**: replaced by **Create: Structures Arise**.
- **Villager Transportation**: could not be distributed in the CurseForge pack.
- **Death Count**: the death counter is built into the pack.
- **Prettier Horses** and **Prettier Horses x Fresh Animations**: broke with **Fresh Animations** `1.11`.

### Updated

- 103 mods and packs updated (full list in the 1.2.0 release notes).

## 1.1.0 — Steady Streams

Create Me a Home 1.1.0 is the recommended stable release for new servers and upgrades from 1.0. It expands the pack's progression, translates it into English, French and Spanish, and adds a server-stability pass.

Server pack: [Download the 1.1.0 server pack](https://link.pierrelac.be/cmh-110-server)

### Highlights

- Expanded quest lines (home, community, exploration, food, industry, life and rail) with matching advancements.
- Quests, advancements, items and mod content localized in English, French and Spanish.
- Server-stability pass covering optimization, networking, redstone calculations and conservative default distances.
- River progression now built on **Streams Reflowing**, and a creative space with **Planned**.

### Upgrading from 1.0

- Make a complete backup of the world before updating.
- Update the client and server together to `1.1.0`.
- Use the clean 1.1 server pack and restore only the backed-up `world/` directory.
- Read the detailed guide at `docs/MIGRATION_1.0_TO_1.1.md`.

### Added

- **ServerCore** `1.5.2` with a conservative optimization profile, **Krypton** `0.2.3` for server networking, and **Alternate Current** `1.7.0` for more efficient vanilla redstone.
- **Fokuso**, **Planned** and **Streams Reflowing**.
- **Fresh Animations: Player Extension** and additional **Xaero's Minimap** resource packs.
- New home and community quests, expansion objectives and matching advancements.

### Updated

- **Fabric Loader** `0.19.4` → `0.19.5`

#### Mods

- **3D Skin Layers** `1.11.1` → `1.11.4`
- **AmbientSounds** `6.3.8` → `6.3.10`
- **Amendments** `2.2.5` → `2.2.6`
- **Areas** `6.1` → `6.6`
- **AzureLib** `3.1.9` → `3.1.24`
- **Balm** `7.3.38` → `7.3.44`
- **Biome Spawn Point** `2.4` → `3.0`
- **Bottled Air** `2.5` → `2.6`
- **Chat Heads** `0.15.1` → `0.15.7`
- **Collective** `8.22` → `8.58`
- **Companion** `5.3.1` → `5.4.1`
- **CorgiLib** `4.0.3.4` → `4.0.3.6`
- **Data Anchor** `1.0.0.20` → `1.0.0.23`
- **Despawning Eggs Hatch** `4.5` → `4.6`
- **Euphoria Patches** `1.10.1-r5.9.1` → `1.10.5-r5.9.3`
- **Fabric API** `0.92.11` → `0.92.12`
- **Fabric Language Kotlin** `1.13.11-kotlin.2.3.21` → `1.14.2-kotlin.2.4.21`
- **Friends & Foes** `3.0.9` → `5.0.2`
- **Fzzy Config** `0.7.6` → `0.7.7`
- **Immersive Machinery** `0.2.0` → `0.2.1`
- **More Culling** `0.24.5` → `0.24.6`
- **Neruina** `3.3.3` → `3.3.5`
- **No Animal Tempt Delay** `1.2` → `1.3`
- **Platform** `1.3.4` → `1.4`
- **Preloading Tricks** `3.6.0` → `3.7.3`
- **Puddles & Floods** `v1.1.4-2` → `v1.1.6`
- **Subtle Effects** `1.14.3` → `1.15.1-hotfix.1`
- **SuperMartijn642's Core Lib** `1.1.21` → `1.1.25`
- **Supplementaries** `3.1.43` → `3.1.44`
- **SWAY API** `2.4.3` → `2.4.5`
- **Via Romana** `2.2.2` → `2.2.3`
- **Wavify** `1.1.2` → `1.2.1`
- **Wireless Redstone** `1.2.2` → `1.3.0`
- **Wool Tweaks** `3.9` → `4.1`
- **Xaero's Minimap** `26.4.2` → `26.6.0`
- **Xaero's World Map** `1.46.0` → `1.47.0`
- **Zombie Villagers From Spawner** `3.9` → `4.1`

#### Shaders

- **Complementary Reimagined** `r5.9.1` → `r5.9.3`

### Changed

- Expanded the home, community, exploration, food, industry, life and rail quest lines.
- Improved English, French and Spanish localization, and fixed encoding issues and missing translations.
- Default server settings: `view-distance=14`, `simulation-distance=6` and `entity-broadcast-range-percent=75`.

### Removed or replaced

- **Detailed Animations Reworked** was replaced by **Fresh Animations: Player Extension**.
- **Creative Dimension** was replaced by **Planned**.
- **Navigable Rivers** was replaced by **Streams Reflowing**.

### Breaking changes

- Do not copy the old `mods/`, `config/`, `defaultconfigs/` or `kubejs/` directories over the 1.1 files.
- Quest, advancement and datapack behaviour changed: back up existing worlds before updating.
- Existing 1.0 worlds are supported, but newly generated chunks use the 1.1 world generation.

## 1.1.0-alpha.2 — Branching Paths

Second alpha of 1.1, focused on content: the quest lines grow across every chapter, and the minimap gets icons for modded creatures. Localization is improved and encoding issues are fixed. Next: a server-stability pass before the 1.1.0 release. Back up existing worlds before updating.

### Added

- Expanded home, community, exploration, food, industry, life and rail quest lines, with matching advancements and expansion objectives.
- **Even More Xaero's Minimap Mod Support** and **Xaero's Naturalist Icons**: minimap icons for modded creatures.

### Updated

- 29 mods updated (full list in the 1.1.0 release notes).

## 1.1.0-alpha.1 — In Three Tongues

First alpha of 1.1. It experiments with generated quests and advancements and with translations into English, French and Spanish, and replaces three packs with newer alternatives. The direction for 1.1: a larger progression across every chapter. Back up existing worlds; start a fresh test world if progression data fails to load, and remove stale copies of the replaced packs if you manage the instance by hand.

### Added

- New home and community quests with matching advancements.
- Quests, advancements, items and mod content in English, French and Spanish.
- **Streams Reflowing**, **Planned**, **Fokuso** and **Fresh Animations: Player Extension**.

### Removed

- **Navigable Rivers**: replaced by **Streams Reflowing**.
- **Creative Dimension**: replaced by **Planned**.
- **Detailed Animations Reworked**: replaced by **Fresh Animations: Player Extension**.

### Updated

- 8 mods and packs updated (full list in the 1.1.0 release notes).

## 1.0.0 — Cogs and Currents

Create Me a Home 1.0.0 is the first stable release. It establishes the pack around **Create**, exploration, rivers, villages, transport, quests and multiplayer.

Server pack: [Download the 1.0.0 server pack](https://link.pierrelac.be/cmh-100-server)

### Highlights

- A 1.20.1 Fabric pack built around **Create**, exploration, decoration, transport and discovery.
- River progression built around rivers, villages, docks, boats and transport networks.
- A quest and advancement framework across home, community, exploration, **Create**, industry, life, food, dimensions and rail.
- Multiplayer validated with client/server tests, a real player join and **Simple Voice Chat**.

### Added

- Quests and advancements across home, community, exploration, **Create**, industry, life, food, dimensions and rail.
- River progression connecting docks, boats, local logistics, **Via Romana**, **NiftyCarts**, **Small Ships**, **Bountiful** and **Create** freight.
- **Navigable Rivers**, **Trek** and **Creative Dimension** datapacks through **Paxi**.
- **FastBack** backup and restore for servers.
- **CraftPresence** and **UniLib**.

### Fixes

- Fixed critical advancement runtime errors and load-safe progression issues.

### Known limitations

- Full manual river gameplay remains a recommended follow-up test.
- **Creative Dimension** with two players at the same time has not been proven safe.
- Performance was not benchmarked on every hardware configuration.

## 1.0.0-beta.1 — Further Afield

The beta turns the initial playable pack into a fuller exploration and progression experience, and drops the early utility experiments that did not fit. Next: stabilise for 1.0.0, with multiplayer and backup validation. Back up existing worlds before updating.

### Added

- Expanded quests and advancements across exploration, **Create**, home, community, industry, life, food, dimensions and rail.
- **CraftPresence** and **UniLib**.

### Removed

- **Loading Protection**, **Starter Kit**, **Healing Campfire** and some auxiliary resource packs: early experiments.

## 1.0.0-alpha.1 — Headwaters

First archived alpha. It sets the pack's direction: a 1.20.1 Fabric pack built around **Create**, exploration, decoration, transport and discovery, with progression following the rivers.

### Added

- The first quest and advancement framework.
- **Navigable Rivers** and **Trek** datapacks through **Paxi**, for river progression.
