---
nexp: salotz.003_rfc-specs
title: "RFC Specifications"
status: draft
summary: "Meta-specification for this RFC collection: YAML frontmatter (nexp, title, status, summary), how to name proposals, and how RFCs cite each other without filesystem paths."
---

# 003: RFC specifications

This RFC is the meta-specification for this collection.
It covers required metadata, proposal naming, file layout, status, and how one RFC cites another.

## Required metadata

Each proposal `README.md` starts with YAML frontmatter.
That object is the scrapeable record for catalogs and tools.
Do not repeat `nexp`, `title`, `status`, or `summary` as a list under the heading.

```yaml
---
nexp: salotz.003_rfc-specs
title: RFC Specifications
status: draft
summary: >
  Meta-specification for this RFC collection: YAML frontmatter
  (nexp, title, status, summary), how to name proposals, and how
  RFCs cite each other without filesystem paths.
---
```

The RFC number is the numeric field of the nexp.
Do not store it as a separate YAML key.

### nexp

The identifier for the RFC.
Names in nexps for RFCs have these fields: number (zero-padded), optional short name.
See [Naming RFC proposals](#naming-rfc-proposals).
Nexp form follows RFC 4.

### title

The long name without the numeric prefix.
A traditional human title such as `RFC Specifications`.

### status

Lowercase YAML.
Renderers may display it in uppercase.

| Value        | Meaning                                      |
|--------------|----------------------------------------------|
| `draft`      | Not frozen; the usual starting value         |
| `active`     | In use as written                            |
| `superseded` | Replaced by another RFC in this collection   |

This RFC does not define a workflow for moving between values.

### summary

TL;DR, at most 500 words.
This is the catalog blurb.
It is not a substitute for the body.

## Naming RFC proposals

RFC in the traditional usage is from a particular collection of
organizations.

This proposes a more decentralized process for community driven
proposals, formats, protocols, and best practices.

RFC names are prefixed with the online handle of whoever (or whatever
organization) takes ownership of it.
More formal namespace assignment could be considered later.
This RFC assumes good faith and that handles are fairly well
disambiguated.
People can then publish under means they control (a source repo).

For example, listings under the handle `salotz` look like
`salotz.XXX_short-name`.
`XXX` is typically digits 0-9.
There is no restriction on number or ordering.
A suggested strategy is to start at `001` and increase monotonically
through `999`.
Letters are allowed but must be capitalized.
The number must be unique within a namespace.
The `short-name` segment is optional.
If present, it should be memorable or descriptive.
Short names should also be unique; exceptions can be made.

## Proposal layout

Each RFC lives in a directory named after its nexp.
`README.md` is the proposal.
Supporting files (implementation advice, glossaries, schemas, examples)
sit beside that README.

Use a directory even for short RFCs so later files have a stable home.

Immediately after the frontmatter, the proposal has a single H1:

```markdown
# 003: RFC specifications
```

The heading is the zero-padded number, a colon, then the title in
sentence case.
Do not put nexp, status, or summary in that heading.

Supporting pages in the same directory are not catalog entries.
They do not need this frontmatter.

The proposal document is GitHub Flavored Markdown (GFM).
Do not rely on renderer-specific extensions (heading attribute ids,
inline HTML) for meaning.

## Citing other RFCs

Name another RFC in this collection as prose `RFC 39` (unpadded) or
`RFC 039` (zero-padded).
Do not use a markdown link whose destination is a filesystem path
(`../salotz.039_schema-versioning/README.md`).
Path hrefs are the wrong URL on a website, on GitHub, and in an editor.

In this collection, `RFC` plus digits means a salotz RFC here when
that number exists in the catalog.
HTML catalogs SHOULD turn those mentions into links to the proposal
page.
Do not autolink `RFC` without a number, `this RFC`, or text inside
fenced code or code spans.

An IETF document (or any RFC outside this collection) is written
`IETF RFC 2119` or given as a normal URL.

Links to files in the *same* RFC directory stay relative markdown
links (`[schemas](schemas/)`, `[glossary](glossary.md)`).
External URLs stay normal markdown links.

The nexp in backticks (`` `salotz.003_rfc-specs` ``) is the identifier.
It is not the citation form.

## Body

The rest of the body is not specified.
Write as you see fit, within the rules above.

## Schemas

CUE schemas for RFC nexps and frontmatter are in [schemas](schemas/).
They import name expressions from RFC 4.
`#ProposalLayoutSpec` is an RFC 33 layout for one RFC directory
(`README.md`, optional `schemas/`).
