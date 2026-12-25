# Create Me a Home

Create Me a Home is a cozy Fabric modpack for Minecraft 1.20.1. You build a home, grow a village, cook, explore rivers and seas, and automate with Create, at your own pace.

- Play it from [Modrinth](https://modrinth.com/modpack/create-me-a-home) or CurseForge.
- See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

This repository is where the pack is made: the pack itself, and every script used to build, test, run and maintain it. Issues and suggestions are welcome.

## What is in this repository

| Path | Contents |
| --- | --- |
| `CreateMeAHome/pack.toml`, `index.toml` | The [packwiz](https://packwiz.infra.link/) pack definition. |
| `CreateMeAHome/mods/`, `resourcepacks/`, `shaderpacks/` | One `.pw.toml` file per project, pointing to its official download on Modrinth (and CurseForge when the same file exists there). The only jars are the pack's own mods. |
| `CreateMeAHome/config/`, `defaultconfigs/` | Mod configuration. `config/yosbr/` holds the defaults applied on a new install only. |
| `CreateMeAHome/kubejs/` | Recipes, quests, loot, tags, data packs and client assets written for the pack. |
| `CreateMeAHome/resourcepacks/Create Me a Home Overrides/`, `CMH Essentials/` | The pack's own resource packs: Overrides on top of the others (translations, model fixes), Essentials under them (a selection of [Vanilla Tweaks](https://vanillatweaks.net/)). |
| `CreateMeAHome/emotes/` | Emotecraft emotes made for the pack. |
| `CreateMeAHome/CREDITS.md` | Every third-party project shipped inside the pack files, with its author and license. |
| `CreateMeAHome/scripts/` | Build and release, checks, local test server and client launch, smoke and performance tests. |
| `CreateMeAHome/tools/` | Release exports, CurseForge audits, quest and locale tools, and the generators of the pack's assets. |
| `CreateMeAHome/START.ps1`, `STOP.ps1`, `STATUS.ps1`, `LOGS.ps1` | Start, stop and watch a local server; also available as `npm run cmh:start` etc. (see `package.json`). |
| `.github/workflows/` | Build on every push; publish a GitHub release to Modrinth and CurseForge. |
| `docs/` | How the pack fits together, and how to build it. |

The pack's own mods and resource packs have their own repositories:

- [CMH Enchanted Book Piles](https://github.com/Create-me-a-Home/cmh-book-piles)
- [CMH Tweaks](https://github.com/Create-me-a-Home/cmh-tweaks)
- [CMH Served Dishes](https://github.com/Create-me-a-Home/cmh-dishes)
- [CMH Minimap Icons](https://github.com/Create-me-a-Home/cmh-minimap-icons)
- [EMI Chipped Integration, Java 17 rebuild](https://github.com/peyrlac/emi-chipped-integration-minecraft-mod-java-17)

## Building the pack

See [docs/building.md](docs/building.md). In short, with packwiz, Python 3.11+ and PowerShell:

```
cd CreateMeAHome
powershell -File scripts/cmh-build.ps1
```

This writes the Modrinth `.mrpack`, the CurseForge zip and the server zip to `CreateMeAHome/dist/`.

## Basing your own pack on it

Fork the repository, change `name`, `author` and `version` in `CreateMeAHome/pack.toml`, and add or remove projects with `packwiz modrinth add <slug>` and `packwiz remove <name>`. [docs/development.md](docs/development.md) explains how the pieces fit together.

## Before pushing

`python CreateMeAHome/tools/check_public.py` checks that no tracked file contains a local path, an e-mail address or a token, and that none is larger than 5 MB.

## AI notice

AI is used as an assistance tool throughout the development of this modpack. It helps with Packwiz-based assembly, compatibility checks, visual and design consistency, brainstorming, progression design, balancing, and automating repetitive or tedious tasks involved in modpack creation. Final creative decisions and curation remain human-made, and every change is reviewed, tested and validated by the author before release.

Human-made images and textures remain the priority, and their artists are credited and valued. The visuals made for the pack, such as the minimap icons and the enchanted book piles, come from in-game captures and from existing human-made textures, not from image-generation AI.

## License

The pack's own content (configuration, KubeJS scripts, quests, data packs, resource packs, emotes, scripts and tools) is licensed under the [GNU GPL v3](LICENSE), with additional terms in [NOTICE](NOTICE): forks must keep the credit and a link to the original, be marked as modified, use another name, and never be presented as someone else's work.

Mods, resource packs and shaders made by others keep their own licenses. Most are downloaded from their official pages and are not stored here. The few included in the pack files are listed with their license in [CreateMeAHome/CREDITS.md](CreateMeAHome/CREDITS.md).
