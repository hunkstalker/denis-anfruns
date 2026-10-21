/**
 * Injects the admin panel routes only while running `astro dev`.
 *
 * Keeping these routes out of the production build means `/admin` and
 * `/api/admin/*` do not exist in `dist`, the sitemap, or any deployment.
 */
export default function adminDevRoutes() {
	return {
		name: 'admin-dev-routes',
		hooks: {
			'astro:config:setup': ({ command, injectRoute }) => {
				if (command !== 'dev') return

				injectRoute({
					pattern: '/admin',
					entrypoint: './tools/admin/pages/index.astro',
					prerender: false,
				})
				injectRoute({
					pattern: '/api/admin/content',
					entrypoint: './tools/admin/pages/api/content.ts',
					prerender: false,
				})
				injectRoute({
					pattern: '/api/admin/update',
					entrypoint: './tools/admin/pages/api/update.ts',
					prerender: false,
				})
			},
		},
	}
}
