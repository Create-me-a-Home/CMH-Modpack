---
sidebar:
  order: 30
---

# Frequently asked questions

These answers cover the 1.2 beta, on Minecraft 1.20.1 with Fabric. For a first tour of the pack, see [Getting started](getting-started.md).

## Installing and updating

### How do I install the pack?

From Modrinth, with a launcher that installs Modrinth packs, such as the Modrinth App. [Getting started](getting-started.md) lists what you need.

### What should I do before updating a world?

Make a backup of the world and read the changelog for removed or replaced mods. Update the client and the server together, and use a fresh instance when you change major versions.

## Memory and performance

### How much memory should I allocate?

The pack runs with 6 GB, the Modrinth App default, and 8 GB is recommended with shaders. These are the amounts you allocate to the game: your computer needs more for its system and other programs.

### Can I turn shaders off?

Yes. Shaders are on by default: **F7** turns them on or off, and **F6** chooses a shader pack. See [Keyboard and controls](keyboard.md).

### Am I safe while the world loads?

Yes. Loading Protection keeps you safe for 30 seconds after you join a world, so a slower computer can finish loading before mobs reach you.

## Playing on a server

### Which version do I need to join a server?

The same pack version as the server. Server owners: allocate 6 GB to the server for a small group, and 8 GB or more for a larger one.

### Where do server owners get Ember's mods?

Ember's mods are not in the server zip, as their licence forbids it. Before the first start, download them with the commands in `DOWNLOAD-EMBER-MODS.txt`, at the root of the zip.

### What if one of Ember's mods is missing on the server?

The server warns in its log at startup, and players are disconnected shortly after joining until the mods are installed.

:::caution
That join drops the Ember's Questing data saved in the player's file. Back up the world before you start the server without these mods.
:::

## Quests and progress

### Where are my quests?

In the Quest Book: press **K**, or use the book button in your inventory. [Getting started](getting-started.md) explains how its chapters are laid out.

### Why do I tick some objectives myself?

The game completes the objectives it can check, such as crafting an item, placing a block or reaching a place. It cannot check the others, more than half of them, so you tick those yourself in the book.

### Does my quest progress carry over from 1.1?

Yes. The first time each player joins, the quests they completed in 1.1 are completed in the Quest Book, and objectives in progress keep their count.

## Building together

### How do I protect my builds?

With Ember's Teams and Claims: create a team, claim chunks and choose who may build there. Each player can claim 16 chunks by default.

### What money do claims use?

Numismatic Overhaul silver coins, the pack's money: chunks are sold and rented for them instead of emeralds. Your first quests already reward bronze coins, see [Getting started](getting-started.md).

### How do I serve a dish on a table?

About 115 finished dishes can be served. Sneak and right-click with the dish to set it down as a 3D meal, then right-click to eat it there. Sneak with an empty hand to take it back. Small pieces, such as cookies, slices or sandwiches, stack up to 4 on one plate.

## World and known issues

### Will my map carry over from 1.1?

Keep the 1.1 map folders until everyone has played once: the 1.2 changelog names them. Your waypoints are imported on first launch and, on a server, the map you explored is imported the first time you enter each dimension. In single player, only your waypoints carry over: the map fills in again as you explore.

### Why does new terrain look different from my old world?

The updated world generation (biomes, trees, rivers, villages, structures) only applies to new chunks, so you may see borders between old and new terrain.

### Why does a mahogany shrub show a missing texture?

It is a known issue with the Every Compat mahogany shrub from Oh The Biomes We've Gone.

### Can I use the Super Duper Grabber on a server?

No, it works in single player only: it crashes dedicated servers at startup, so it is not installed on them.
