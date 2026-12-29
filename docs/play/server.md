---
sidebar:
  order: 80
---

# Running a server

This page is for players who host Create Me a Home on their own server. Each version's server pack is on its [GitHub release](https://github.com/Create-me-a-Home/CMH-Modpack/releases): download `Create-Me-a-Home-<version>-server.zip`. Players install the pack from Modrinth, with the same version as the server.

## Requirements

- **Java.** Java 17 or newer.
- **Minecraft and Fabric.** Minecraft 1.20.1 with Fabric Loader 0.20.1. The Fabric server launcher is in the zip.
- **Memory.** Allocate 6 GB to the server for a small group, and 8 GB or more for a larger one.
- **Port.** The default port is `25565`. For players outside your network, allow TCP port `25565` in the server's firewall and forward it to the server on your router.

## What is in the server pack

- **Mods and settings.** `mods/`, `config/`, `defaultconfigs/` and `kubejs/`, with the pack's `server.properties`.
- **Launcher.** The Fabric server launcher jar, `fabric-server-mc.1.20.1-loader…jar`. Its name changes between versions.
- **Datapack.** Paxi loads the Trek datapack from `config/paxi/datapacks/`.
- **Ember's mods.** `DOWNLOAD-EMBER-MODS.txt` replaces them, see below.

Client-only mods, resource packs and shaders are not in the zip. It has no start script and no `eula.txt`.

Ember's Atlas, Ember's Questing, Ember's Teams and Claims and Ember's Restrictions Lib are not in the zip either: their licence forbids shipping them in a server pack. You download them yourself before the first start.

## First start

1. Unzip the server pack into an empty folder.
2. Open `DOWNLOAD-EMBER-MODS.txt` and run its `curl` commands in a terminal open in the server folder. They save the four jars into `mods/`. Curl comes with Windows 10 and newer, macOS and Linux. On Windows, use the Command Prompt, or type `curl.exe` instead of `curl` in PowerShell.
3. In the same terminal, start the server. Replace `<launcher.jar>` with the full name of the Fabric server launcher jar:

   ```text
   java -Xmx6G -jar <launcher.jar> nogui
   ```

   Raise `-Xmx` for a larger group. On its first start, the launcher downloads the Minecraft server, so it needs internet.
4. The server stops and asks you to accept the Minecraft EULA. Set `eula=true` in `eula.txt`, then start the server again.
5. In the server console, type `op <name>` for each admin. For a private server, type `whitelist on`, then `whitelist add <name>` for each player.

:::caution
If one of Ember's mods is missing, the server warns in its log at startup, and players are disconnected shortly after joining. That join drops the Ember's Questing data saved in the player's file. Back up the world before you start the server without these mods.
:::

<!-- screenshot: server-01 | server console after the first full start | the "Done" line and no Ember warning | console window, last lines visible -->

## Server settings

The pack's `server.properties` sets a view distance of 14 chunks and a simulation distance of 6, survival mode, normal difficulty and online mode. Change them in that file while the server is stopped.

## Updating

1. Back up the world.
2. Read the changelog of the new version, especially its "Upgrading from …" section, for the changes your world needs.
3. Unzip the new server pack into a new folder, and run its `DOWNLOAD-EMBER-MODS.txt` again: the Ember's mods can change between versions.
4. Copy only your backed-up `world/` folder into the new folder. Then set your admins, your whitelist and your own `server.properties` changes again.
5. Update the server and every player's pack together.

Settings in `defaultconfigs/` apply when a world is created. When an existing world needs a change in `world/serverconfig/`, the changelog says so.

## Playing together

- **Claims.** With Ember's Teams and Claims, each player can claim 16 chunks by default. See [Money and trade](economy.md) for trading chunks.
- **Super Duper Grabber.** It works in single player only: it crashes dedicated servers at startup, so it is not installed on them.

For other questions, see the [FAQ](faq.md).
