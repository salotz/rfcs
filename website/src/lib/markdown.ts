import GithubSlugger from 'github-slugger';
import { marked, type Tokens } from 'marked';
import { LINKS } from '../consts';

export interface MarkdownContext {
	nexp?: string;
	/** Catalog RFC numbers without leading zeros (`39`) → nexp. */
	rfcByNumber?: Map<string, string>;
	/** Parse as inline markdown (no wrapping `<p>`). */
	inline?: boolean;
}

function splitKeep(source: string, pattern: RegExp): { text: string; protect: boolean }[] {
	const parts: { text: string; protect: boolean }[] = [];
	const re = new RegExp(
		pattern.source,
		pattern.flags.includes('g') ? pattern.flags : `${pattern.flags}g`,
	);
	let last = 0;
	for (const match of source.matchAll(re)) {
		const index = match.index ?? 0;
		if (index > last) {
			parts.push({ text: source.slice(last, index), protect: false });
		}
		parts.push({ text: match[0], protect: true });
		last = index + match[0].length;
	}
	if (last < source.length) {
		parts.push({ text: source.slice(last), protect: false });
	}
	return parts;
}

function mapUnprotected(source: string, transform: (text: string) => string): string {
	const fences = splitKeep(source, /```[\s\S]*?```/);
	return fences
		.map((part) => {
			if (part.protect) {
				return part.text;
			}
			const codes = splitKeep(part.text, /`[^`\n]+`/);
			return codes
				.map((code) => {
					if (code.protect) {
						return code.text;
					}
					const links = splitKeep(
						code.text,
						/!\[[^\]]*\]\([^)]*\)|\[[^\]]*\]\([^)]*\)/,
					);
					return links
						.map((link) => (link.protect ? link.text : transform(link.text)))
						.join('');
				})
				.join('');
		})
		.join('');
}

/** Turn prose `RFC 39` / `RFC 039` into site links when the number is in the catalog. */
export function autolinkRfcMentions(
	source: string,
	rfcByNumber: Map<string, string>,
): string {
	if (rfcByNumber.size === 0) {
		return source;
	}
	return mapUnprotected(source, (text) =>
		text.replace(/\bRFC\s+(0*[0-9]+)\b/g, (full, digits: string) => {
			const nexp = rfcByNumber.get(String(Number.parseInt(digits, 10)));
			if (!nexp) {
				return full;
			}
			return `[${full}](/rfcs/${nexp}/)`;
		}),
	);
}

function rewriteHref(href: string, ctx: MarkdownContext): string {
	if (
		!href ||
		href.startsWith('http://') ||
		href.startsWith('https://') ||
		href.startsWith('mailto:') ||
		href.startsWith('#') ||
		href.startsWith('/')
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

	const withCitations = ctx.rfcByNumber
		? autolinkRfcMentions(source, ctx.rfcByNumber)
		: source;

	const options = {
		async: false as const,
		gfm: true,
		renderer,
	};

	if (ctx.inline) {
		return marked.parseInline(withCitations, options) as string;
	}

	return marked.parse(withCitations, options) as string;
}
