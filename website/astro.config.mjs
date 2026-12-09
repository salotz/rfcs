// @ts-check

import markdoc from '@astrojs/markdoc';
import { defineConfig } from 'astro/config';

// Production is GitHub Pages at https://standards.salotz.info (see contributing/deploy.md).
// Do not set `base`: the custom domain is served at `/`, and loopback preview
// uses the same root. A github.io project URL would need `base: '/rfcs'`.
export default defineConfig({
	site: 'https://standards.salotz.info',
	trailingSlash: 'always',
	integrations: [markdoc()],
});
