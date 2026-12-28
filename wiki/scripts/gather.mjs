// Fills src/content/docs and src/sidebar.json from the docs/ folder of the pack and of each add-on in
// addons.json, every add-on read at the version the pack ships. README.md describes the conventions.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const posix = path.posix;
const IMAGE = /\.(png|jpe?g|gif|webp|avif|svg)$/i;
// Inline Markdown links and images. shortcut: reference-style links, <bracketed targets> and linked images [![a](b)](c) are left as
// they are, and a link written inside inline code is still checked; move to a Markdown parser if docs/ ever needs them.
const LINK = /(!?)\[([^\]]*)\]\(([^)\s]+)(\s+"[^"]*")?\)/g;

const git = (args, cwd) => execFileSync('git', args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });

/** Version of the add-on jar in the pack's mods folder. Only file names are read: no jar is opened. */
export function shippedVersion(modsDir, jarPrefix) {
	if (!jarPrefix || !fs.existsSync(modsDir)) return null;
	const re = new RegExp(`^${jarPrefix.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}-(\\d[^/]*)\\.jar$`, 'i');
	const found = fs.readdirSync(modsDir).map((n) => n.match(re)?.[1]).filter(Boolean);
	if (found.length > 1) throw new Error(`${jarPrefix}: several jars in ${modsDir}: ${found.join(', ')}`);
	return found[0] ?? null;
}

/** The ref to read: the shipped version's tag, with or without "v", else the newest tag, else the default branch (null). */
export function pickRef(version, tags) {
	if (version) for (const t of [version, `v${version}`]) if (tags.includes(t)) return { ref: t };
	// shortcut: numeric ordering ranks 1.2.0-beta.1 above 1.2.0; fine while add-ons tag plain releases.
	const newest = tags
		.filter((t) => /^v?\d/.test(t))
		.map((t) => [t, t.replace(/^v/, '')])
		.sort((a, b) => b[1].localeCompare(a[1], 'en', { numeric: true }))[0]?.[0];
	const why = version ? `no tag for the shipped version ${version}` : 'not shipped in the pack';
	return newest
		? { ref: newest, warning: `${why}, reading its newest tag ${newest}` }
		: { ref: null, warning: `${why} and no tag, reading its default branch` };
}

export function remoteTags(url) {
	return git(['ls-remote', '--tags', '--refs', url])
		.split('\n')
		.filter(Boolean)
		.map((l) => l.split('\t')[1].replace('refs/tags/', ''));
}

/** Shallow clone of only the given paths at ref (null: default branch); returns the commit read. */
export function fetchRepo(url, ref, dest, paths) {
	fs.rmSync(dest, { recursive: true, force: true });
	git(['clone', '--quiet', '--depth', '1', '--filter=blob:none', '--sparse', ...(ref ? ['--branch', ref] : []), url, dest]);
	git(['sparse-checkout', 'set', '--no-cone', ...paths], dest);
	return git(['rev-parse', 'HEAD'], dest).trim();
}

/** Site URL of a content file, relative to the site root: "a/b.md" -> "a/b/", "a/index.md" -> "a/". */
export function urlOf(contentPath) {
	const parts = contentPath.replace(/\.md$/i, '').toLowerCase().split('/');
	if (parts.at(-1) === 'index') parts.pop();
	return parts.join('/');
}

const relUrl = (from, to) => (posix.relative(from || '.', to || '.') || '.') + '/';

/** Rewrites relative links: pages to site URLs, images to their copied place, anything outside docs/ to GitHub. */
export function rewriteLinks(md, ctx) {
	let fence = false;
	return md
		.split('\n')
		.map((line) => {
			if (/^\s*(```|~~~)/.test(line)) fence = !fence;
			if (fence || /^\s*(```|~~~)/.test(line)) return line;
			return line.replace(LINK, (all, bang, text, target, title = '') => {
				if (/^([a-z][a-z0-9+.-]*:|\/\/|#|\/)/i.test(target)) return all;
				const [file, hash = ''] = target.split(/(?=#)/);
				const repoPath = posix.normalize(posix.join(posix.dirname(ctx.srcFile), decodeURI(file)));
				if (repoPath.startsWith('..')) {
					ctx.errors.push(`${ctx.label}: ${ctx.srcFile} links outside its repository: ${target}`);
					return all;
				}
				const out = ctx.outOf(repoPath);
				let url;
				if (out === null) url = (bang ? ctx.raw(repoPath) : ctx.blob(repoPath)) + hash;
				else if (!fs.existsSync(path.join(ctx.repoRoot, repoPath))) {
					ctx.errors.push(`${ctx.label}: ${ctx.srcFile} links to a missing file: ${target}`);
					return all;
				} else if (/\.md$/i.test(repoPath)) url = relUrl(urlOf(ctx.outFile), urlOf(out)) + hash;
				else if (IMAGE.test(repoPath)) {
					url = posix.relative(posix.dirname(ctx.outFile), out);
					if (!url.startsWith('.')) url = `./${url}`;
				} else url = ctx.blob(repoPath) + hash;
				return `${bang}[${text}](${encodeURI(url)}${title})`;
			});
		})
		.join('\n');
}

/** Front matter title from a "# " heading on the first line, which is removed: Starlight prints the title itself. */
export function withTitle(md, fallback) {
	// Front matter without a title (a page that only sets its sidebar order) still takes its title from the H1.
	const fm = md.match(/^---\n([\s\S]*?)\n---\n/);
	if (fm && /^title:/m.test(fm[1])) return md;
	const rest = fm ? md.slice(fm[0].length) : md;
	const m = rest.match(/^\s*# (.+)\n*/);
	const body = m ? rest.slice(m[0].length) : rest;
	return `---\ntitle: ${JSON.stringify(m ? m[1].trim() : fallback)}\n${fm ? fm[1] + '\n' : ''}---\n\n${body.trimStart()}`;
}

/** What a Modrinth description says before its first "## " (or a <!-- wiki --> marker), without images. */
export function excerpt(md) {
	md = md.replace(/\r\n/g, '\n');
	const cut = md.indexOf('<!-- wiki -->');
	const head = cut >= 0 ? md.slice(0, cut) : md.split(/^## /m)[0];
	return head
		.split('\n')
		.filter((l) => !/^\s*\[?!\[/.test(l))
		.join('\n')
		.trim();
}

function* walk(dir, rel = '') {
	for (const e of fs.readdirSync(path.join(dir, rel), { withFileTypes: true })) {
		const r = rel ? `${rel}/${e.name}` : e.name;
		if (e.isSymbolicLink()) throw new Error(`${path.join(dir, r)} is a symbolic link: the wiki only copies real files`);
		if (e.isDirectory()) yield* walk(dir, r);
		else yield r;
	}
}

/** Copies one repository's docs/ into the content folder; returns the Markdown pages written. */
function copyDocs({ repoRoot, content, outOf, label, errors, seen, exclude = [], ...links }) {
	const docs = path.join(repoRoot, 'docs');
	const pages = [];
	if (!fs.existsSync(docs)) return pages;
	for (const rel of walk(docs)) {
		const srcFile = `docs/${rel}`;
		// An excluded file takes its French translation with it.
		if (exclude.some((x) => srcFile === x || srcFile === x.replace(/^docs\//, 'docs/fr/'))) continue;
		const out = outOf(srcFile);
		const dest = path.join(content, out);
		if (fs.existsSync(dest)) errors.push(`${label}: ${out} is written twice`);
		fs.mkdirSync(path.dirname(dest), { recursive: true });
		if (!/\.md$/i.test(rel)) {
			fs.copyFileSync(path.join(docs, rel), dest);
			continue;
		}
		const page = urlOf(out);
		if (seen.has(page)) errors.push(`${label}: ${srcFile} and ${seen.get(page)} are both the page /${page}`);
		seen.set(page, `${label} ${srcFile}`);
		// Screenshot markers are notes for whoever takes the captures: they stay in the sources, not on the site.
		const md = fs.readFileSync(path.join(docs, rel), 'utf8').replace(/\r\n/g, '\n').replace(/^<!-- screenshot:.*-->\n\n?/gm, '');
		const ctx = { srcFile, outFile: out, outOf, repoRoot, label, errors, ...links };
		fs.writeFileSync(dest, withTitle(rewriteLinks(md, ctx), posix.basename(rel, '.md')));
		pages.push(out);
	}
	return pages;
}

// JSON values are valid YAML.
const frontMatter = (fields) => `---\n${Object.entries(fields).map(([k, v]) => `${k}: ${JSON.stringify(v)}`).join('\n')}\n---\n\n`;

export function gather({ wiki, pack, repoBase, packRef, log = console } = {}) {
	wiki ??= path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
	pack ??= path.resolve(wiki, '..');
	packRef ??= process.env.WIKI_PACK_REF || 'main';
	const cfg = JSON.parse(fs.readFileSync(path.join(wiki, 'addons.json'), 'utf8'));
	repoBase ??= process.env.WIKI_REPO_BASE || `https://github.com/${cfg.org}`;
	const content = path.join(wiki, 'src/content/docs');
	fs.rmSync(content, { recursive: true, force: true });
	fs.mkdirSync(content, { recursive: true });
	const errors = [];
	const seen = new Map();
	const github = (repo, ref) => ({
		blob: (p) => `https://github.com/${cfg.org}/${repo}/blob/${ref}/${p}`,
		raw: (p) => `https://raw.githubusercontent.com/${cfg.org}/${repo}/${ref}/${p}`,
	});

	const packOut = (p) => (p.startsWith('docs/') ? p.slice(5) : null);
	const packLinks = { ...github(cfg.pack.repo, packRef), outOf: packOut, repoRoot: pack, label: 'pack', errors, seen };
	const packPages = copyDocs({ ...packLinks, content });
	if (!fs.existsSync(path.join(content, 'index.md'))) {
		const description = path.join(pack, 'modrinth-description.md');
		const intro = fs.existsSync(description)
			? rewriteLinks(excerpt(fs.readFileSync(description, 'utf8')), { ...packLinks, srcFile: 'modrinth-description.md', outFile: 'index.md' })
			: '';
		const hero = { actions: [{ text: 'Download on Modrinth', link: cfg.pack.modrinth, icon: 'external' }] };
		fs.writeFileSync(path.join(content, 'index.md'), frontMatter({ title: 'Create Me a Home', template: 'splash', hero }) + intro + '\n');
	}

	const addonGroups = [];
	for (const a of cfg.addons) {
		const url = `${repoBase}/${a.repo}`;
		const version = shippedVersion(path.join(pack, 'CreateMeAHome/mods'), a.jar);
		// A ref set in addons.json wins over the shipped version, for instance main until a release holds a new guide.
		const { ref, warning } = a.ref ? { ref: a.ref, warning: `reading ${a.ref}: ${a.refReason ?? 'set in addons.json'}` } : pickRef(version, remoteTags(url));
		if (warning) log.warn(`${a.name}: ${warning}`);
		const dir = path.join(wiki, '.sources', a.slug);
		const commit = fetchRepo(url, ref, dir, ['/docs/']);
		// The description mirrors the live Modrinth page, which has no versions: read it from the default branch.
		const current = `${dir}.description`;
		fetchRepo(url, null, current, ['/modrinth-description.md']);
		const at = ref ?? commit;
		const outOf = (p) =>
			p.startsWith('docs/fr/') ? `fr/addons/${a.slug}/${p.slice(8)}` : p.startsWith('docs/') ? `addons/${a.slug}/${p.slice(5)}` : null;
		const links = { ...github(a.repo, at), outOf, repoRoot: dir, label: a.name, errors, seen };
		const pages = copyDocs({ ...links, content, exclude: a.exclude });
		const index = `addons/${a.slug}/index.md`;
		if (!fs.existsSync(path.join(content, index))) {
			const description = path.join(current, 'modrinth-description.md');
			const intro = fs.existsSync(description)
				? rewriteLinks(excerpt(fs.readFileSync(description, 'utf8')), { ...links, ...github(a.repo, 'HEAD'), srcFile: 'modrinth-description.md', outFile: index })
				: '';
			if (!intro) log.warn(`${a.name}: no modrinth-description.md, its page has no introduction`);
			const follows = version && ref?.replace(/^v/, '') === version ? `version ${version}, the one shipped in the pack` : at;
			const more = [
				a.modrinth && `[Modrinth page](${a.modrinth})`,
				`[Source code](https://github.com/${cfg.org}/${a.repo}/tree/${at})`,
			].filter(Boolean);
			fs.mkdirSync(path.join(content, path.dirname(index)), { recursive: true });
			fs.writeFileSync(
				path.join(content, index),
				frontMatter({ title: a.name }) + `${intro}\n\nThese pages follow ${follows}.\n\n${more.join(' · ')}\n`,
			);
		}
		const enPages = pages.filter((p) => p.endsWith('.md') && !p.startsWith('fr/') && p !== index);
		addonGroups.push({
			label: a.name,
			collapsed: true,
			items: [{ slug: urlOf(index), label: 'Overview', translations: { fr: 'Présentation' } }, ...enPages.map(urlOf)],
		});
	}

	const sidebar = [];
	if (packPages.some((p) => p.startsWith('play/'))) sidebar.push({ label: 'Play', translations: { fr: 'Jouer' }, items: [{ autogenerate: { directory: 'play' } }] });
	if (addonGroups.length) sidebar.push({ label: 'Add-ons', translations: { fr: 'Addons' }, items: addonGroups });
	const devPages = packPages.filter((p) => !p.includes('/') && p !== 'index.md');
	if (devPages.length) sidebar.push({ label: 'Development', translations: { fr: 'Développement' }, items: devPages.map(urlOf) });
	fs.writeFileSync(path.join(wiki, 'src/sidebar.json'), JSON.stringify(sidebar, null, '\t') + '\n');

	if (errors.length) throw new Error(`The wiki was not built:\n${errors.join('\n')}`);
	return { sidebar };
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) gather();
