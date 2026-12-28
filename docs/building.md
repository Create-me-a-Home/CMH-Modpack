# Building the pack

## Requirements

- [packwiz](https://packwiz.infra.link/installation/) on your `PATH`.
- Python 3.11 or newer.
- PowerShell: Windows PowerShell 5.1, or PowerShell 7 on Linux and macOS.
- Internet access: the build downloads every mod once to check the exports, and keeps them in `CreateMeAHome/.packwiz-cache/`.

## Build

```
cd CreateMeAHome
powershell -File scripts/cmh-build.ps1
```

The script:

1. checks that the version in `pack.toml` matches the configs that display it;
2. checks the resource pack order, the data packs and the river settings;
3. refreshes `index.toml` with packwiz;
4. exports the pack with packwiz, then `tools/release_exports.py` builds the three files in `dist/`:

| File | Use |
| --- | --- |
| `Create-Me-a-Home-<version>-client.mrpack` | Modrinth App, Prism Launcher and other launchers that read `.mrpack`. Client-only files are in `client-overrides/`, server settings in `server-overrides/`. |
| `Create-Me-a-Home-<version>-curseforge.zip` | CurseForge. Projects that have the same file on CurseForge are listed in `manifest.json`; the others are included under `overrides/`. |
| `Create-Me-a-Home-<version>-server.zip` | A dedicated server: exactly what the `.mrpack` installs on a server, plus the Fabric server launcher. |

The build stops when a CurseForge reference does not have the same content as the Modrinth file. `tools/curseforge_audit.py` writes the details to `dist/curseforge-audit.csv`.

## After changing a mod

```
packwiz modrinth add <slug>          # or: packwiz update <name>
python tools/curseforge_realign.py . mods/<name>.pw.toml
```

`curseforge_realign.py` points the CurseForge reference of a project to the CurseForge file that matches the Modrinth file, when there is one. A project without an identical CurseForge file is included in the CurseForge zip's overrides: check its license first, and add it to `CREDITS.md`.

## Running the pack's own generators

These scripts rebuild assets that are already committed. Install the Python dependency first with `pip install -r requirements.txt`.

| Script | Rebuilds |
| --- | --- |
| `tools/gen_emotes.py` | The Emotecraft emotes in `emotes/`. |
| `tools/gen_afk_camera.py` | The AFK Camera shots in `kubejs/assets/cmh/cinematic_camera/`. |

## The pack's own addons

The jars of CMH Enchanted Book Piles, CMH Served Dishes and CMH Tweaks in `mods/` are the files of the addons' GitHub Releases. The pack never builds them: each addon is built by the release workflow of its own repository, from a version tag.

The server zip leaves out Ember's mods (Ember's Atlas, Questing, Teams and Claims, Restrictions Lib): Ember's Modding License lets a launcher download them, not a server pack ship them. `tools/release_exports.py` (`DOWNLOAD_ONLY`) replaces them with `DOWNLOAD-EMBER-MODS.txt`, the curl commands that fetch them from Modrinth; add any new Ember mod to that list.

## Releasing

Releases start from VS Code, in the `Create me a home.code-workspace` workspace: Terminal > Run Task > `CMH : release`. The form, `CMH Internals/scripts/cmh_release.py`:

1. shows each repository with its version, last tag and state;
2. asks which repositories to release and their new versions;
3. opens a changelog draft for each one, made from the commits since the last tag;
4. releases the addons first (version, changelog, commit, tag, push; their workflow builds the GitHub Release), waits for their release files, and puts them in the pack;
5. then releases the pack: version, changelog, `cmh-version-sync.ps1`, `packwiz refresh`, commit, tag, push, and the GitHub Release that starts `publish-packs.yml`.

`CMH : release (essai)` runs the same form without changing or publishing anything. If a release stops halfway, `CMH : release (reprendre)` picks it up with the same choices. It needs the [GitHub CLI](https://cli.github.com/) (`gh auth login`).

## Publishing

`.github/workflows/publish-packs.yml` publishes the exports attached to a GitHub release to Modrinth and CurseForge. It is the only workflow that builds and publishes; `build-packs.yml` never runs on a push, only by hand (Actions > Build Packs > Run workflow) or from a release. It needs the secrets `MODRINTH_TOKEN` and `CURSEFORGE_TOKEN` (organization or repository), and `MODRINTH_PROJECT_ID` and `CURSEFORGE_PROJECT_ID` as repository variables or secrets. The Actions publisher also requires `CURSEFORGE_API_KEY` as a secret: a CurseForge for Studios Core API key, distinct from the author upload token, to check existing public files before upload. The Core API may not expose files awaiting moderation, so check pending uploads before retrying. `scripts/cmh-publish.ps1` does the same from a local machine, with the tokens in environment variables.

The Modrinth page itself comes from the repository. `update-modrinth-description.yml` sends `modrinth-description.md` as the page description, and `update-modrinth-gallery.yml` sends the images listed in `modrinth-gallery.json`, read from `docs/images/`. Both run only by hand (Actions > Update Modrinth description or Update Modrinth gallery > Run workflow), never on a push. They need `MODRINTH_PROJECT_ID` and a `MODRINTH_TOKEN` with the PROJECT_WRITE scope. A run changes nothing when the page already matches: the description is sent only if it differs, and an image already in the gallery, found by its title or its content, is never sent again; only its title, description, order and featured flag are updated. The addon repositories have the same two workflows.
