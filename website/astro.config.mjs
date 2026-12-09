// @ts-check

import markdoc from '@astrojs/markdoc';
import { defineConfig } from 'astro/config';

// Local mockup and a future GitHub Pages project site share this config.
// Do not set `base` while previewing on loopback (it would prefix every
// asset). If this later ships at https://salotz.github.io/rfcs/, add
// `base: '/rfcs'` and `trailingSlash: 'always'` together.
export default defineConfig({
	site: 'https://salotz.github.io',
	trailingSlash: 'always',
	integrations: [markdoc()],
});
