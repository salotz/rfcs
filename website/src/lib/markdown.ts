import GithubSlugger from 'github-slugger';
import { marked, type Tokens } from 'marked';
import { LINKS } from '../consts';

export interface MarkdownContext {
	nexp?: string;
}

function rewriteHref(href: string, ctx: MarkdownContext): string {
	if (
		!href ||
		href.startsWith('http://') ||
		href.startsWith('https://') ||
		href.startsWith('mailto:') ||
		href.startsWith('#')
	) {
		return href;
	}

	const [pathPart, hash = ''] = href.split('#');
	const path = pathPart ?? '';
	const suffix = hash ? `#${hash}` : '';

	const rfcFile = path.match(/(?:^|\/)rfcs\/([^/]+)\/([^#]+)$/);
	if (rfcFile) {
		return `${pageHref(rfcFile[1] ?? '', rfcFile[2] ?? '')}${suffix}`;
	}

	const sibling = path.match(/^\.\.\/([^/]+)\/([^#]+)$/);
	if (sibling) {
		return `${pageHref(sibling[1] ?? '', sibling[2] ?? '')}${suffix}`;
	}

	if (ctx.nexp && !path.startsWith('/')) {
		const local = path.replace(/^\.\//, '');
		if (local === 'schemas' || local.startsWith('schemas/')) {
			return `${LINKS.githubTree}/rfcs/${ctx.nexp}/schemas`;
		}
		if (local.endsWith('.md') || local === 'README.md') {
			return `${pageHref(ctx.nexp, local)}${suffix}`;
		}
	}

	return href;
}

function pageHref(nexp: string, file: string): string {
	const trimmed = file.replace(/^\.\//, '').replace(/\/$/, '');
	if (trimmed === 'README.md' || trimmed === 'README') {
		return `/rfcs/${nexp}/`;
	}
	if (trimmed.endsWith('/README.md')) {
		const dir = trimmed.slice(0, -'/README.md'.length);
		return `/rfcs/${nexp}/${dir}/`;
	}
	const withoutMd = trimmed.replace(/\.md$/, '');
	return `/rfcs/${nexp}/${withoutMd}/`;
}

function escapeHtml(value: string): string {
	return value
		.replaceAll('&', '&amp;')
		.replaceAll('<', '&lt;')
		.replaceAll('>', '&gt;')
		.replaceAll('"', '&quot;');
}

export function renderMarkdown(source: string, ctx: MarkdownContext = {}): string {
	const slugger = new GithubSlugger();
	const renderer = new marked.Renderer();

	renderer.heading = ({ text, depth, tokens }: Tokens.Heading) => {
		const inner = tokens?.length ? renderer.parser.parseInline(tokens) : escapeHtml(text);
		const id = slugger.slug(text);
		return `<h${depth} id="${id}">${inner}</h${depth}>\n`;
	};

	renderer.link = ({ href, title, tokens }: Tokens.Link) => {
		const next = rewriteHref(href, ctx);
		const inner = tokens?.length ? renderer.parser.parseInline(tokens) : escapeHtml(href);
		const titleAttr = title ? ` title="${escapeHtml(title)}"` : '';
		const external = next.startsWith('http://') || next.startsWith('https://');
		const rel = external ? ' rel="noreferrer"' : '';
		return `<a href="${escapeHtml(next)}"${titleAttr}${rel}>${inner}</a>`;
	};

	return marked.parse(source, {
		async: false,
		gfm: true,
		renderer,
	}) as string;
}
