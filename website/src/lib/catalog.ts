import { parse as parseYaml } from 'yaml';
import { LINKS } from '../consts';

const RFC_FILES = import.meta.glob('../../../rfcs/**/*.md', {
	query: '?raw',
	import: 'default',
	eager: true,
}) as Record<string, string>;

export interface RfcIndexEntry {
	number: string;
	title: string;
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

/** Drop a leading ATX H1 so page chrome can own the title. */
export function stripLeadingH1(markdown: string): string {
	return markdown.replace(/^\s*#\s+.*\n+/, '');
}

function numberFromNexp(nexp: string): string {
	return nexp.match(/\.([0-9A-Z]+)/)?.[1] ?? '';
}

function asString(value: unknown, field: string, nexp: string): string {
	if (typeof value !== 'string' || !value.trim()) {
		throw new Error(`rfcs/${nexp}/README.md frontmatter ${field} must be a non-empty string`);
	}
	return value;
}

function splitFrontmatter(raw: string): { data: Record<string, unknown>; body: string } | null {
	const match = raw.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/);
	if (!match) {
		return null;
	}
	const parsed = parseYaml(match[1] ?? '');
	if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) {
		return null;
	}
	return { data: parsed as Record<string, unknown>, body: match[2] ?? '' };
}

function indexFromFrontmatter(nexp: string, data: Record<string, unknown>): RfcIndexEntry {
	const fmNexp = asString(data.nexp, 'nexp', nexp);
	if (fmNexp !== nexp) {
		throw new Error(`rfcs/${nexp}/README.md frontmatter nexp ${fmNexp} does not match directory`);
	}
	return {
		nexp,
		number: numberFromNexp(nexp),
		title: asString(data.title, 'title', nexp),
		status: asString(data.status, 'status', nexp),
		summary: asString(data.summary, 'summary', nexp),
	};
}

let cachedBundles: RfcBundle[] | undefined;

export function loadRfcBundles(): RfcBundle[] {
	if (cachedBundles) {
		return cachedBundles;
	}

	const byNexp = new Map<string, { pages: RfcPage[]; index?: RfcIndexEntry }>();

	for (const [vitePath, raw] of Object.entries(RFC_FILES)) {
		const parsed = parseRfcPath(vitePath);
		if (!parsed) {
			continue;
		}
		const slug = pageSlug(parsed.rel);
		const isReadme = slug === '';
		const sourcePath = `rfcs/${parsed.nexp}/${parsed.rel}.md`;
		const group = byNexp.get(parsed.nexp) ?? { pages: [] };

		if (isReadme) {
			const fm = splitFrontmatter(raw);
			if (!fm) {
				throw new Error(`${sourcePath} is missing YAML frontmatter`);
			}
			const index = indexFromFrontmatter(parsed.nexp, fm.data);
			group.index = index;
			group.pages.push({
				nexp: parsed.nexp,
				slug,
				rel: parsed.rel,
				title: index.title,
				href: hrefFor(parsed.nexp, slug),
				sourcePath,
				fileLabel: pageFileLabel(parsed.rel),
				body: fm.body,
				isReadme,
			});
		} else {
			group.pages.push({
				nexp: parsed.nexp,
				slug,
				rel: parsed.rel,
				title: humanizeRel(parsed.rel),
				href: hrefFor(parsed.nexp, slug),
				sourcePath,
				fileLabel: pageFileLabel(parsed.rel),
				body: raw,
				isReadme,
			});
		}

		byNexp.set(parsed.nexp, group);
	}

	const bundles: RfcBundle[] = [];
	for (const [nexp, group] of byNexp) {
		const readme = group.pages.find((page) => page.isReadme);
		if (!readme || !group.index) {
			throw new Error(`rfcs/${nexp}/README.md is missing or has invalid frontmatter`);
		}
		group.pages.sort((a, b) => a.sourcePath.localeCompare(b.sourcePath));
		const rest = group.pages.filter((page) => !page.isReadme);
		bundles.push({
			index: group.index,
			readme,
			pages: [readme, ...rest],
		});
	}

	bundles.sort((a, b) => {
		const an = Number.parseInt(a.index.number, 10);
		const bn = Number.parseInt(b.index.number, 10);
		if (an !== bn) {
			return an - bn;
		}
		return a.index.nexp.localeCompare(b.index.nexp);
	});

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

/** Map catalog RFC numbers without leading zeros (`39`) to nexp. */
export function rfcNumberToNexp(): Map<string, string> {
	const map = new Map<string, string>();
	for (const bundle of loadRfcBundles()) {
		const n = Number.parseInt(bundle.index.number, 10);
		if (Number.isFinite(n)) {
			map.set(String(n), bundle.index.nexp);
		}
	}
	return map;
}

export function sourceUrl(sourcePath: string): string {
	return `${LINKS.githubBlob}/${sourcePath}`;
}

export function treeUrl(nexp: string): string {
	return `${LINKS.githubTree}/rfcs/${nexp}`;
}
