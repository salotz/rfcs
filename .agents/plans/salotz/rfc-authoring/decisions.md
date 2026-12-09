# Decisions inbox: RFC authoring

Plan-local Q&A only.
Durable outcome: RFC 003, RFC files, contributing, website.
Do **not** cite `Q*` in those trees.

Work-process: write under **Answer**.
Set Status to `locked` when implementation should treat it as final.

## Open queue

_(none)_

## Locked

| ID | Topic |
|----|-------|
| Q1 | Match prose `RFC XXX`; no path hrefs |
| Q2 | In-corpus `RFC N`; IETF written `IETF RFC N` or URL |
| Q3 | Frontmatter: nexp, title, status, summary |
| Q4 | Index text → frontmatter `summary` |
| Q5 | Repo README is a normal README; no RFC list |
| Q6 | Keep body H1; metadata only in frontmatter + site |
| Q7 | RFC 003 is the durable spec; update it and related docs |
| Q8 | Same-RFC file links stay paths |

## Changelog

- 2026-12-09: opened Q1–Q8 from the authoring discussion (option B, YAML frontmatter, generated catalog, pathless citations).
- 2026-12-09: locked Q4–Q6 from chat (index summaries; trim README; keep H1).
- 2026-12-09: operator answers in this file for Q1–Q3, Q7, Q8; all locked; phase 1 started.

---

## Q1: Citation written form

Status: locked

### Prompt

How should one RFC name another in prose, without a filesystem path?

### Context

Relative links (`[RFC 002](../salotz.002_semantic-changelog/README.md)`)
are the wrong destination on the website, and the path shape changes
with the citing file (repo README vs `rfcs/*/README.md` vs a nested
page).
Option B: a citation the renderer binds per context.

### Answer

Match on the prose `RFC XXX` text.

### Notes

Authors write `RFC 39` or `RFC 039`.
Do not write markdown hrefs to other RFCs in this catalog.
Site autolinks that prose to `/rfcs/<nexp>/`.
GitHub stays plain text for these citations.
Nexp in backticks remains the identifier, not the citation form.

---

## Q2: IETF and non-catalog “RFC”

Status: locked

### Prompt

`RFC 22` is also an IETF document.
How do we avoid colliding with that, and with “this RFC” / “an RFC”?

### Answer

Use your lean and refer to IETF RFCs as you suggest.

### Notes

- In this corpus, `RFC` + digits means a **salotz** RFC in this repo
  when the number exists in the catalog.
- IETF (or any external RFC) is written `IETF RFC 2119` or a normal
  URL.
- Do not autolink `RFC` without a number, nor `this RFC`.
- Do not autolink inside fenced code or code spans.

---

## Q3: Frontmatter fields and status

Status: locked

### Prompt

YAML keys and status vocabulary for each proposal `README.md`.

Today RFC 003 requires `nexp`, `long name`, `executive summary` as
org-style list items.
Status exists only on the handwritten index (`DRAFT` everywhere).

### Answer

Notes look good.

### Notes

```yaml
---
nexp: salotz.039_schema-versioning
title: Schema Versioning
status: draft
summary: >
  Version strings for machine-readable documents and API resources
  (`group/v1alpha1`), distinct from product Growth Versioning (RFC 002)
  and from CUE/Go module majors.
---
```

- Keys: `nexp`, `title` (was long name), `status`, `summary` (was
  executive summary).
- Number is parsed from the nexp, not stored.
- `status` values for now: `draft`. Allow `active` and `superseded` in
  the schema so we do not paint ourselves in; do not invent a workflow
  in this plan.
- YAML lowercase; site displays `DRAFT`.

---

## Q4: Which summary text to migrate

Status: locked

### Prompt

Index blockquotes and in-file `executive summary ::` lines already
diverge.
Several in-file lines are stubs (003, 014, 030–033, 036, 039); the
index text is the better catalog copy.

### Answer

Use the index text for the summaries.

### Notes

Frontmatter `summary` gets the current index executive summary, not
the in-file stub.
One summary per RFC after that.

---

## Q5: Repo README has no RFC list

Status: locked

### Prompt

Operator: take the listing out of the README; generate the site
catalog from frontmatter.

GitHub Pages is not shipping in this plan.
Until it does, github.com readers lose the in-README catalog.

Should we also generate a markdown index, or is the site the only
list?

### Answer

Keep `README.md` but trim it down to a normal README.
Get rid of the RFC listing.
No generated markdown catalog.

### Notes

Repo README keeps the intro and a pointer at `rfcs/` (and later the
site URL).

---

## Q6: Body H1 vs GitHub-rendered YAML

Status: locked

### Prompt

GitHub’s markdown view does not treat YAML frontmatter as a metadata
card.
It may hide the block or show it poorly.
The current `nexp ::` list *is* visible on GitHub.

Keep a visible `# 039: Schema versioning` (or similar) in the body?

### Answer

Sure. Keep the body H1 (number + title).
Do not duplicate nexp/status/summary under the H1.

### Notes

- Keep a body H1 so GitHub and editors have a title.
- Prefer `# 039: Schema versioning` (number + title) so the rendered
  GitHub page still identifies the RFC if YAML is hidden.
- Those fields belong to frontmatter and the site header.

---

## Q7: RFC 003 is the durable spec

Status: locked

### Prompt

Where do frontmatter, status, and citations live after this plan is
deleted?

### Answer

Update the RFC 3 spec and anything else.

### Notes

- RFC 003 is the spec (required fields, status, citation rules).
- CUE in RFC 003 `schemas/` validates frontmatter shape.
- `contributing/editing.md` drops “add an index row”; check
  frontmatter instead.
- `AGENTS.md` stops calling the repo README the metadata index.
- Supporting pages (`glossary.md`, …) are not catalog entries and do
  not need this frontmatter.

---

## Q8: Same-RFC file links stay paths

Status: locked

### Prompt

Citations are for **other RFCs**.
Links to files in the same RFC directory (`implementation-advice.md`,
`schemas/`) are layout-relative and already rewritten on the site.

### Answer

Keep relative markdown links for same-RFC files.
External URLs stay normal markdown links.
Only intra-catalog RFC-to-RFC references become pathless citations.
