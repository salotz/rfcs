import { LINKS } from '../consts';

const RFC_FILES = import.meta.glob('../../../rfcs/**/*.md', {
	query: '?raw',
	import: 'default',
	eager: true,
}) as Record<string, string>;

const README_FILES = import.meta.glob('../../../README.md', {
	query: '?raw',
	import: 'default',
	eager: true,
}) as Record<string, string>;

export interface RfcIndexEntry {
	number: string;
	title: string;
	anchor: string;
	nexp: string;
	status: string;
	summary: string;
}

export interface RfcPage {
	nexp: string;
	slug: string;
	rel: string;
	title: string;
	href: string;
	sourcePath: string;
	fileLabel: string;
	body: string;
	isReadme: boolean;
}

export interface RfcBundle {
	index: RfcIndexEntry;
	pages: RfcPage[];
	readme: RfcPage;
}

function readmeSource(): string {
	const values = Object.values(README_FILES);
	if (values.length !== 1) {
		throw new Error('expected exactly one repo README.md');
	}
	return values[0] ?? '';
}

function parseRfcPath(vitePath: string): { nexp: string; rel: string } | null {
	const match = vitePath.match(/\/rfcs\/([^/]+)\/(.+)\.md$/);
	if (!match) {
		return null;
	}
	const nexp = match[1];
	const rel = match[2];
	if (!nexp || !rel) {
		return null;
	}
	return { nexp, rel };
}

function pageSlug(rel: string): string {
	if (rel === 'README') {
		return '';
	}
	if (rel.endsWith('/README')) {
		return rel.slice(0, -'/README'.length);
	}
	return rel;
}

function hrefFor(nexp: string, slug: string): string {
	return slug ? `/rfcs/${nexp}/${slug}/` : `/rfcs/${nexp}/`;
}

function pageFileLabel(rel: string): string {
	return `${rel}.md`;
}

function humanizeRel(rel: string): string {
	const base = rel.endsWith('/README') ? rel.slice(0, -'/README'.length) : rel;
	const leaf = base.split('/').pop() ?? base;
	const spaced = leaf.replace(/-/g, ' ');
	return spaced ? spaced.charAt(0).toUpperCase() + spaced.slice(1) : leaf;
}

function headingTitle(markdown: string, fallback: string): string {
	const match = markdown.match(/^#\s+(.+)$/m);
	return match?.[1]?.trim() ?? fallback;
}

/** Drop a leading ATX H1 so page chrome can own the title. */
export function stripLeadingH1(markdown: string): string {
	return markdown.replace(/^#\s+.*\n+/, '');
}

function stripBlockquote(block: string): string {
	return block
		.split('\n')
		.map((line) => line.replace(/^>\s?/, ''))
		.join('\n')
		.trim();
}

export function parseIndex(readme: string): RfcIndexEntry[] {
	const chunks = readme.split(/^### /m).slice(1);
	const entries: RfcIndexEntry[] = [];
	for (const chunk of chunks) {
		const header = chunk.match(/^(\d+):\s+(.+?)\s+\{#(rfc-\d+)\}/);
		if (!header) {
			continue;
		}
		const number = header[1] ?? '';
		const title = header[2] ?? '';
		const anchor = header[3] ?? '';
		const nexp = chunk.match(/nexp\s*::\s*`([^`]+)`/)?.[1] ?? '';
		const status = chunk.match(/status\s*::\s*(\S+)/)?.[1] ?? 'UNKNOWN';
		const quoted = chunk.match(/Executive Summary:\s*((?:>.*\n?)+)/);
		const summary = quoted ? stripBlockquote(quoted[1] ?? '') : '';
		if (!nexp) {
			continue;
		}
		entries.push({ number, title, anchor, nexp, status, summary });
	}
	return entries;
}

export function repoIntroMarkdown(): string {
	const readme = readmeSource();
	const cut = readme.split(/^## Proposals\s*$/m)[0] ?? readme;
	return stripLeadingH1(cut).trim();
}

function loadPages(): RfcPage[] {
	const pages: RfcPage[] = [];
	for (const [vitePath, body] of Object.entries(RFC_FILES)) {
		const parsed = parseRfcPath(vitePath);
		if (!parsed) {
			continue;
		}
		const slug = pageSlug(parsed.rel);
		const isReadme = slug === '';
		const sourcePath = `rfcs/${parsed.nexp}/${parsed.rel}.md`;
		pages.push({
			nexp: parsed.nexp,
			slug,
			rel: parsed.rel,
			title: isReadme
				? headingTitle(body, parsed.rel)
				: humanizeRel(parsed.rel),
			href: hrefFor(parsed.nexp, slug),
			sourcePath,
			fileLabel: pageFileLabel(parsed.rel),
			body,
			isReadme,
		});
	}
	pages.sort((a, b) => a.sourcePath.localeCompare(b.sourcePath));
	return pages;
}

let cachedBundles: RfcBundle[] | undefined;

export function loadRfcBundles(): RfcBundle[] {
	if (cachedBundles) {
		return cachedBundles;
	}
	const index = parseIndex(readmeSource());
	const pages = loadPages();
	const byNexp = new Map<string, RfcPage[]>();
	for (const page of pages) {
		const list = byNexp.get(page.nexp) ?? [];
		list.push(page);
		byNexp.set(page.nexp, list);
	}
	const bundles: RfcBundle[] = [];
	for (const entry of index) {
		const group = byNexp.get(entry.nexp) ?? [];
		const readme = group.find((page) => page.isReadme);
		if (!readme) {
			continue;
		}
		const rest = group.filter((page) => !page.isReadme);
		bundles.push({
			index: entry,
			readme,
			pages: [readme, ...rest],
		});
	}
	cachedBundles = bundles;
	return bundles;
}

export function findBundle(nexp: string): RfcBundle | undefined {
	return loadRfcBundles().find((bundle) => bundle.index.nexp === nexp);
}

export function findPage(nexp: string, slug: string): RfcPage | undefined {
	const bundle = findBundle(nexp);
	return bundle?.pages.find((page) => page.slug === slug);
}

export function neighbors(nexp: string): {
	prev?: RfcIndexEntry;
	next?: RfcIndexEntry;
} {
	const all = loadRfcBundles();
	const i = all.findIndex((bundle) => bundle.index.nexp === nexp);
	if (i < 0) {
		return {};
	}
	return {
		prev: all[i - 1]?.index,
		next: all[i + 1]?.index,
	};
}

export function sourceUrl(sourcePath: string): string {
	return `${LINKS.githubBlob}/${sourcePath}`;
}

export function treeUrl(nexp: string): string {
	return `${LINKS.githubTree}/rfcs/${nexp}`;
}
