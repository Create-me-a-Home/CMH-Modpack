// The wiki of the pack and its add-ons. Pages come from scripts/gather.mjs, see README.md.
import fs from 'node:fs';
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const sidebar = JSON.parse(fs.readFileSync(new URL('./src/sidebar.json', import.meta.url), 'utf8'));

export default defineConfig({
	site: 'https://create-me-a-home.github.io',
	base: '/CMH-Modpack',
	integrations: [
		starlight({
			title: 'Create Me a Home',
			description: 'Guides for the Create Me a Home modpack and its add-ons.',
			// Copied from the pack's docs/images by scripts/gather.mjs.
			logo: { src: './src/content/docs/images/modpack-title.png', alt: 'Create Me a Home', replacesTitle: true },
			defaultLocale: 'root',
			locales: {
				root: { label: 'English', lang: 'en' },
				fr: { label: 'Français', lang: 'fr' },
			},
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/Create-me-a-Home/CMH-Modpack' }],
			sidebar,
		}),
	],
});
