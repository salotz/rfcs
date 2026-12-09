# Plan: RFC authoring (frontmatter, catalog, citations)

## Goal

RFCs stay GFM, readable as files.
The website is the hyperlinked reading surface.
Metadata is YAML frontmatter on each proposal, not a handwritten
index and not org-style `nexp ::` lists.

## Why now

Relative markdown links encode one destination.
GitHub, the Astro site, and a local editor want different URLs for the
same RFC.
The catalog is duplicated: body metadata, index blockquotes, and
status only on the index.
Index summaries already drift from in-file `executive summary ::`
lines (stubs on 003, 014, 030–033, 036, 039).

Operator already chose option B from the authoring discussion:
markdown canonical, written citations, no Markdoc source.

## In this work

- RFC 003: required frontmatter, status, citation convention
- CUE for that metadata
- Every `rfcs/*/README.md` converted
- Website catalog built from frontmatter
- RFC page header shows nexp, status, and related fields
- Site autolinks citations
- Repo `README.md` intro only (no `## Proposals` listing)
- Cross-RFC `](../salotz.…/README.md)` links rewritten to citations
- `contributing/editing.md`, `AGENTS.md`, website copy

## Out of this plan

- Markdoc as RFC source, or generating markdown from Markdoc
- Publishing GitHub Pages
- Autolinking on github.com (citations stay plain text there)
- Changing supporting-page filenames or schemas layout
- Staging or committing unless asked

## Approach

**Citations** name an RFC, they do not store a path.
The renderer binds `RFC 39` / `` `salotz.039_schema-versioning` `` to
`/rfcs/<nexp>/` on the site.
Same-folder files (`glossary.md`, `schemas/`) keep relative links;
those destinations share a layout on GitHub and the site.

**Frontmatter** is the scrapeable record (`nexp`, `title`, `status`,
`summary`).
Number is derived from the nexp.
The website header presents those fields the way the draft chip works
today.

**Catalog** comes from proposal files.
The repo README stops being the table of contents.

## Phases

0. Lock [decisions.md](./decisions.md). (done)
1. Spec: RFC 003, CUE, contributing. (done)
2. Convert each RFC README to frontmatter (summary from current index
   text). (done)
3. Website: parse YAML, drop README index parser, header, autolink. (done)
4. Strip `## Proposals` from the repo README; fix intro links.
5. Rewrite cross-RFC path links to citations.
6. Close-out: editing checklist, then delete this plan folder after
   promotion into RFC 003.

Execute one phase per “go” unless asked otherwise.

## Exit criteria

- Every proposal README has valid frontmatter; no `nexp ::` lists.
- Status lives on the RFC, not only on a listing.
- Site catalog and RFC headers are generated from that metadata.
- Intra-catalog citations do not use filesystem paths.
- Repo README has no handwritten RFC list.
- RFC 003 and contributing describe the rules without plan `Q*` ids.
