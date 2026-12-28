// Runs gather.mjs on a fake pack and fake add-on repositories made with git in a temporary folder.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { excerpt, gather, pickRef, urlOf, withTitle } from './gather.mjs';

const write = (file, text) => {
	fs.mkdirSync(path.dirname(file), { recursive: true });
	fs.writeFileSync(file, text);
};
const git = (cwd, ...args) =>
	execFileSync('git', ['-c', 'user.name=test', '-c', 'user.email=test@example.invalid', '-c', 'commit.gpgsign=false', ...args], {
		cwd,
		stdio: 'pipe',
	});
const commit = (repo, files, tag) => {
	for (const [name, text] of Object.entries(files)) write(path.join(repo, name), text);
	git(repo, 'add', '-A');
	git(repo, 'commit', '-q', '-m', 'step');
	if (tag) git(repo, 'tag', tag);
};
const read = (root, file) => fs.readFileSync(path.join(root, file), 'utf8');

function fixture(packDocs = {}, fakeConfig = {}) {
	const root = fs.mkdtempSync(path.join(os.tmpdir(), 'cmh-wiki-test-'));
	const wiki = path.join(root, 'pack/wiki');
	const pack = path.join(root, 'pack');
	const repos = path.join(root, 'repos');
	write(
		path.join(wiki, 'addons.json'),
		JSON.stringify({
			org: 'Org',
			pack: { repo: 'Pack', modrinth: 'https://modrinth.com/modpack/pack' },
			addons: [
				{ slug: 'fake', name: 'Fake', repo: 'Fake-Addon', jar: 'fake-addon', modrinth: 'https://modrinth.com/mod/fake', exclude: ['docs/old.md'], ...fakeConfig },
				{ slug: 'other', name: 'Other', repo: 'Other', jar: 'other' },
			],
		}),
	);
	write(path.join(pack, 'CreateMeAHome/mods/fake-addon-1.2.0.jar'), '');
	write(path.join(pack, 'modrinth-description.md'), '![Banner](https://cdn.example/b.png)\n\nThe pack intro.\n\n## Inside\n\nLong text.\n');
	for (const [name, text] of Object.entries({
		'docs/building.md': '# Building the pack\n\nSee the [readme](../README.md) and [development](development.md).\n\n```md\n[not a link](nowhere.md)\n```\n',
		'docs/development.md': '# Development\r\n\r\nBack to [building](building.md#steps).\r\n',
		'docs/images/title.png': 'png',
		...packDocs,
	}))
		write(path.join(pack, name), text);

	const fake = path.join(repos, 'Fake-Addon');
	fs.mkdirSync(fake, { recursive: true });
	git(fake, 'init', '-q');
	commit(fake, { 'docs/old.md': '# Old page\n', 'docs/fr/old.md': '# Vieille page\n' }, 'v1.1.0');
	commit(
		fake,
		{
			'docs/guide.md': '# Guide\n\n![A picture](images/1.2.0/pic.png)\n\nRead the [readme](../README.md), see [other](other.md#part) and ![a texture](../src/tex.png).\n',
			'docs/other.md': '# Other page\n',
			'docs/images/1.2.0/pic.png': 'png',
			'docs/fr/guide.md': '# Guide FR\n\n![Une image](../images/1.2.0/pic.png)\n',
			'modrinth-description.md': '![Banner](https://cdn.example/fake.png)\n\nFake does things.\n\n- one\n- two\n\n## Supported mods\n\nNot in the excerpt.\n',
			'src/tex.png': 'png',
		},
		'1.2.0',
	);
	commit(fake, {
		'docs/guide.md': '# Unreleased\n',
		'modrinth-description.md': '![Banner](https://cdn.example/fake.png)\n\nFake does things, now on main.\n\n- one\n- two\n\n## Supported mods\n',
	});

	const other = path.join(repos, 'Other');
	fs.mkdirSync(other, { recursive: true });
	git(other, 'init', '-q');
	commit(other, { 'docs/page.md': '# Version nine\n' }, '1.9.0');
	commit(other, { 'docs/page.md': '# Version ten\n' }, '1.10.0');

	const warnings = [];
	const run = () => gather({ wiki, pack, repoBase: pathToFileURL(repos).href, packRef: 'abc123', log: { warn: (w) => warnings.push(w) } });
	return { root, wiki, pack, content: path.join(wiki, 'src/content/docs'), warnings, run };
}

test('pickRef: shipped tag first, then newest tag, then default branch', () => {
	assert.deepEqual(pickRef('1.2.0', ['1.1.0', '1.2.0']), { ref: '1.2.0' });
	assert.deepEqual(pickRef('1.0.0', ['v1.0.0']), { ref: 'v1.0.0' });
	assert.equal(pickRef(null, ['1.9.0', '1.10.0', 'v1.2.0']).ref, '1.10.0');
	assert.equal(pickRef('2.0.0', ['1.0.0']).ref, '1.0.0');
	assert.match(pickRef('2.0.0', ['1.0.0']).warning, /no tag for the shipped version 2\.0\.0/);
	assert.equal(pickRef(null, []).ref, null);
	assert.equal(pickRef(null, ['1.10.0', 'release-2']).ref, '1.10.0', 'only version tags');
});

test('excerpt: text before the first section or the marker, without images', () => {
	assert.equal(excerpt('![b](x.png)\r\n\r\nIntro.\r\n\r\n## Next\r\nMore'), 'Intro.');
	assert.equal(excerpt('Intro.\n<!-- wiki -->\nHidden.\n## Next'), 'Intro.');
	assert.equal(excerpt('[![Promo](p.png)](https://x)\nKept.'), 'Kept.');
});

test('withTitle: only a heading on the first line is the title', () => {
	assert.equal(withTitle('\n# Guide\n\nText.\n', 'f'), '---\ntitle: "Guide"\n---\n\nText.\n');
	assert.match(withTitle('```sh\n# install\n```\n', 'guide'), /title: "guide"\n---\n\n```sh\n# install/);
	assert.equal(withTitle('---\nsidebar:\n  order: 2\n---\n\n# Keys\n\nText.\n', 'f'), '---\ntitle: "Keys"\nsidebar:\n  order: 2\n---\n\nText.\n');
	assert.equal(withTitle('---\ntitle: Set\n---\n\n# Kept\n', 'f'), '---\ntitle: Set\n---\n\n# Kept\n');
});

test('urlOf: directory-style site paths', () => {
	assert.equal(urlOf('index.md'), '');
	assert.equal(urlOf('play/Keyboard.md'), 'play/keyboard');
	assert.equal(urlOf('addons/fake/index.md'), 'addons/fake');
});

test('gather: pack and add-ons at their shipped versions', () => {
	const f = fixture();
	try {
		const { sidebar } = f.run();

		const building = read(f.content, 'building.md');
		assert.match(building, /^---\ntitle: "Building the pack"\n---\n\nSee the/);
		assert.match(building, /\[readme\]\(https:\/\/github\.com\/Org\/Pack\/blob\/abc123\/README\.md\)/);
		assert.match(building, /\[development\]\(\.\.\/development\/\)/);
		assert.match(building, /\[not a link\]\(nowhere\.md\)/, 'code blocks are left alone');
		assert.match(read(f.content, 'development.md'), /\[building\]\(\.\.\/building\/#steps\)/);
		const home = read(f.content, 'index.md');
		assert.match(home, /template: "splash"/);
		assert.match(home, /The pack intro\./);
		assert.doesNotMatch(home, /Banner|Long text/);

		const guide = read(f.content, 'addons/fake/guide.md');
		assert.match(guide, /title: "Guide"/, 'the 1.2.0 tag is read, not the newer commit');
		assert.match(guide, /!\[A picture\]\(\.\/images\/1\.2\.0\/pic\.png\)/);
		assert.match(guide, /\[readme\]\(https:\/\/github\.com\/Org\/Fake-Addon\/blob\/1\.2\.0\/README\.md\)/);
		assert.match(guide, /\[other\]\(\.\.\/other\/#part\)/);
		assert.match(guide, /!\[a texture\]\(https:\/\/raw\.githubusercontent\.com\/Org\/Fake-Addon\/1\.2\.0\/src\/tex\.png\)/);
		assert.ok(fs.existsSync(path.join(f.content, 'addons/fake/images/1.2.0/pic.png')));
		assert.ok(!fs.existsSync(path.join(f.content, 'addons/fake/old.md')), 'excluded files are never published');
		assert.ok(!fs.existsSync(path.join(f.content, 'fr/addons/fake/old.md')), 'nor their French translation');
		assert.match(read(f.content, 'fr/addons/fake/guide.md'), /!\[Une image\]\(\.\.\/\.\.\/\.\.\/addons\/fake\/images\/1\.2\.0\/pic\.png\)/);

		const overview = read(f.content, 'addons/fake/index.md');
		assert.match(overview, /title: "Fake"/);
		assert.match(overview, /Fake does things, now on main\.\n\n- one\n- two/, 'the description comes from the default branch');
		assert.doesNotMatch(overview, /Banner|Supported mods/);
		assert.match(overview, /version 1\.2\.0, the one shipped in the pack/);
		assert.match(overview, /\[Modrinth page\]\(https:\/\/modrinth\.com\/mod\/fake\)/);

		assert.match(read(f.content, 'addons/other/page.md'), /title: "Version ten"/, 'newest tag by number');
		assert.ok(f.warnings.some((w) => /Other: not shipped in the pack, reading its newest tag 1\.10\.0/.test(w)));
		assert.ok(f.warnings.some((w) => /Other: no modrinth-description\.md/.test(w)));

		assert.deepEqual(
			sidebar.map((g) => g.label),
			['Add-ons', 'Development'],
		);
		assert.deepEqual(sidebar[0].items[0].items, [
			{ slug: 'addons/fake', label: 'Overview', translations: { fr: 'Présentation' } },
			'addons/fake/guide',
			'addons/fake/other',
		]);
		assert.deepEqual(sidebar[1].items, ['building', 'development']);
	} finally {
		fs.rmSync(f.root, { recursive: true, force: true });
	}
});

test('gather: player guides get their own section', () => {
	const f = fixture({ 'docs/play/keyboard.md': '# Keyboard\n\nKeys.\n\n<!-- screenshot: k-01 | menu | keys | full screen -->\n\nMore.\n' });
	try {
		const { sidebar } = f.run();
		assert.deepEqual(sidebar[0], { label: 'Play', translations: { fr: 'Jouer' }, items: [{ autogenerate: { directory: 'play' } }] });
		assert.equal(read(f.content, 'play/keyboard.md'), '---\ntitle: "Keyboard"\n---\n\nKeys.\n\nMore.\n');
	} finally {
		fs.rmSync(f.root, { recursive: true, force: true });
	}
});

test('gather: two files for one page stop the build', () => {
	const f = fixture({ 'docs/guide.md': '# A\n', 'docs/guide/index.md': '# B\n' });
	try {
		assert.throws(f.run, /are both the page \/guide/);
	} finally {
		fs.rmSync(f.root, { recursive: true, force: true });
	}
});

test('gather: a ref in addons.json wins over the shipped version', () => {
	const f = fixture({}, { ref: 'v1.1.0', refReason: 'until the next release', exclude: [] });
	try {
		f.run();
		assert.match(read(f.content, 'addons/fake/old.md'), /title: "Old page"/);
		assert.ok(!fs.existsSync(path.join(f.content, 'addons/fake/guide.md')));
		assert.ok(f.warnings.includes('Fake: reading v1.1.0: until the next release'));
	} finally {
		fs.rmSync(f.root, { recursive: true, force: true });
	}
});

test('gather: a missing file inside docs/ stops the build', () => {
	const f = fixture({ 'docs/broken.md': '# Broken\n\n![gone](images/gone.png) and [nowhere](nowhere.md)\n' });
	try {
		assert.throws(f.run, (e) => /missing file: images\/gone\.png/.test(e.message) && /missing file: nowhere\.md/.test(e.message));
	} finally {
		fs.rmSync(f.root, { recursive: true, force: true });
	}
});
