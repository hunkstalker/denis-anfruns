import { defineConfig, svgoOptimizer } from 'astro/config'
import react from '@astrojs/react'
import mdx from '@astrojs/mdx'
import sitemap from '@astrojs/sitemap'
import tailwindcss from '@tailwindcss/vite'
import svgr from 'vite-plugin-svgr'

import adminDevRoutes from './tools/admin/integration.mjs'

import { unified } from '@astrojs/markdown-remark'
import remarkMath from 'remark-math'
import rehypeKatex from 'rehype-katex'

// https://astro.build/config
export default defineConfig({
	site: 'https://denis-anfruns.dev',
	integrations: [
		react(),
		sitemap({
			i18n: {
				defaultLocale: 'es',
				locales: {
					es: 'es',
					en: 'en',
					ca: 'ca',
				},
			},
		}),
		mdx(),
		adminDevRoutes(),
	],
	markdown: {
		processor: unified({
			remarkPlugins: [remarkMath],
			rehypePlugins: [rehypeKatex],
		}),
		shikiConfig: {
			langAlias: {
				powerfx: 'vb',
			},
		},
	},
	prefetch: true,
	i18n: {
		defaultLocale: 'es',
		locales: ['es', 'en', 'ca'],
		routing: {
			prefixDefaultLocale: false,
		},
	},
	vite: {
		plugins: [tailwindcss(), svgr()],
		build: {
			rollupOptions: {
				external: ['/pagefind/pagefind.js'],
			},
		},
	},
	experimental: {
		svgOptimizer: svgoOptimizer()
	},
})
