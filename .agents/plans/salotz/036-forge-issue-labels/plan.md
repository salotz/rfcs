# Plan: RFC 036 forge issue labels

## Goal

A portable, opt-in vocabulary for labels on public forge issues and pull requests.
Small enough to triage OSS intake.
Explicit about axes so GitHub’s flat label list does not hide mixed meanings.

Wepy is the first informative profile, not the spec.

## Why now

Wepy’s live labels are a decent starting bag with empty descriptions, mixed axes, and Dependabot names in the same namespace.
RFC 020 deferred forge interop fields.
Local Denote kanban already forbids copying GitHub labels into cards.
This RFC fills the forge-side hole only.

## In this replica

- `rfcs/salotz.036_forge-issue-labels/README.md`
- `rfcs/salotz.036_forge-issue-labels/schemas/`
- Index row in the repo `README.md`

## Out of this plan

- Bidirectional forge sync
- Local Denote card fields
- Issue templates, stale bots, Discussions as required process
- Implementing the vocabulary on wepy GitHub (separate wepy work)
- Staging or committing unless asked

## Phases

0. First-go RFC, schema, and index (this session).
1. Operator locks or edits [decisions.md](./decisions.md).
2. Revise the RFC and schema to match locks.
3. Close-out: confirm index, editing checklist, then delete this plan folder after promotion.

## Exit criteria

- RFC 003 metadata present (nexp, long name, executive summary).
- Default vocabulary named, described, and encoded in CUE.
- Axes and assignment rules stated in prose.
- Related RFCs cited without merging their jobs.
- Open questions only in `decisions.md`, not as `Q*` in the RFC.
