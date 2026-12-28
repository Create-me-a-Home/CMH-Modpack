# Wiki

The Create Me a Home wiki, built with [Starlight](https://starlight.astro.build) and published on GitHub Pages at <https://create-me-a-home.github.io/CMH-Modpack/>. This folder only holds the site engine: every page comes from a `docs/` folder, of this repository or of an add-on repository.

## Where pages come from

`scripts/gather.mjs` runs before each build. It fills `src/content/docs/` and `src/sidebar.json`, which are never committed.

- **The pack.** `docs/` of this repository is copied as is.
  - `docs/play/` holds the player guides.
  - Pages at the top of `docs/` (`building.md`, `development.md`) go in the Development section.
- **The home page.** It is the introduction of `modrinth-description.md`: everything before its first `## ` heading, without images. A `<!-- wiki -->` line in that file ends the introduction earlier.
- **The add-ons.** They are listed in `addons.json`. For each one, `docs/` and `modrinth-description.md` are read from its repository, at the tag of the jar shipped in `CreateMeAHome/mods/`. When the pack does not ship the add-on, the newest tag is used. Only jar file names are read: no jar is opened.
  - Its pages go under `/addons/<slug>/`.
  - Its overview page is the introduction of its `modrinth-description.md`, read from the default branch: that file mirrors the live Modrinth page, which has no versions.
  - `exclude` lists files that are never published, such as working notes that an old tag still holds.
  - `ref` reads a branch or tag instead of the shipped version, and `refReason` says why. It serves to read `main` until a release holds a new guide: remove it once the add-on has that tag.

## Writing a page

- Write plain Markdown that reads well on GitHub. The first `# ` heading becomes the page title.
- Link to other pages and images with relative paths, as on GitHub. The build turns page links into site links. Links that leave `docs/` become links to the file on GitHub. A link to a missing file inside `docs/` stops the build.
- **Languages.** English is the main language. A French page has the same path under `docs/fr/`: for example, `docs/fr/play/keyboard.md` translates `docs/play/keyboard.md`. A page without a French version shows the English text, with a notice. Every page needs an English version.
- **Images.** Only use final textures and images from the Modrinth gallery. In-game screenshots are added once they are approved. Until then, a `<!-- screenshot: … -->` line marks where one goes: the build leaves these lines out of the site.
- Callouts use Starlight's syntax, `:::tip`, `:::note`, `:::caution` and `:::danger`. GitHub shows them as plain text.
- **Order in the sidebar.** Pages are sorted by name, unless their front matter sets `sidebar: order:`. The Play guides use 10, 20, 30… so a new guide can go between two others. Give the French page the same order.

## Building locally

Node.js 22.23 or newer:

```sh
cd wiki
npm ci --ignore-scripts
npm test          # tests of the gather script, on fake repositories
npm run dev       # local site at http://localhost:4321/CMH-Modpack/
npm run build     # static site in dist/
```

The build reads the add-on repositories from GitHub. `WIKI_REPO_BASE` points it at other repositories, for example local clones.

## Publishing

`.github/workflows/wiki.yml` builds and publishes the site on every push to `main` that touches `docs/`, `wiki/`, `modrinth-description.md` or the shipped jars. It can also be run by hand.
