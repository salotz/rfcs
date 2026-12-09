---
nexp: salotz.036_forge-issue-labels
title: "Forge Issue Labels"
status: draft
summary: "A small, opt-in vocabulary for labels on public forge issues and pull requests. Labels are grouped into independent axes (kind, impact, area, intake, disposition)."
---

# 036: Forge issue labels

## Motivation

Public forges expose a single flat list of labels.
Projects then mix ticket kind, product area, process state, and bot automation in that list.
Contributors cannot tell which labels are exclusive, which are optional, or which a robot owns.
Maintainers cannot triage without a private legend, especially when descriptions are empty.

A portable vocabulary lets a project adopt one legend instead of inventing a new bag per repository.
It also gives agents a closed set to apply when publishing tickets to a forge.

This RFC does not replace a local authoring store.
Plaintext issue files and directory kanban remain separate standards.

## Goals

- Name a default label set small enough for a typical public library.
- Split meaning into axes so a flat forge list still has rules.
- Require a one-line description for every human label.
- Keep GitHub default *kind* names so reporters recognize them.
- Quarantine bot labels so Dependabot (and similar) do not collide with triage.
- Leave board status and priority to other systems.

## Non-goals

This RFC is not:

- Priority, severity, or estimate labels
- Label colors, icons, or other forge UI chrome

## Principles

1. **Axes are independent.**
   Kind is not area.
   Intake is not disposition.
   A forge that only has a flat list still follows the assignment rules.
2. **Small default set.**
   Product-specific areas belong in a project profile, not in the portable vocabulary.
3. **Status is not a label.**
   Open, closed, and board column stay outside this vocabulary.

## Axes

Each human label belongs to exactly one axis.

### Kind

What sort of ticket this is.

At most one kind on a ticket.
After triage, open tickets that are not waiting on a reporter should have a kind.

### Impact

Whether accepting the ticket (or merging the pull request) is a Breakage in the RFC 002 sense.

At most one impact label.
The only default impact label is `breaking`.
Omit it when the change is Growth or Regression.

### Area

Where in the *project machinery* the work sits, not which product feature.

Zero or more area labels from the closed default set.
Project profiles may add more areas.
They must not add a second kind axis under area names.

### Intake

Whether the ticket is ready for a maintainer to work, or is soliciting help.

At most one intake label from the default set.
Intake may combine with a kind (for example `bug` plus `need-repro`).

### Disposition

Why a ticket was closed without the requested change, or as a duplicate.

At most one disposition label.
Usually applied when closing.
Kind may remain.

### Bot

Not a human axis.
Listed so reserved names are in the schema.
Humans must not apply bot-owned labels.
Query tools may ignore them when grouping triage.

## Default vocabulary

Portable *token* is kebab-case.
On GitHub, the *forge name* is the token unless noted.

Every human label has a description.
Paste that description into the forge.

### Kind labels

#### bug

Something does not match documented or reasonably expected behavior.

Use this even when the fix will look like a new feature.
Do not pair with `enhancement`.

#### enhancement

A requested Growth: new or extended behavior that is not a bug fix.

#### documentation

The work is documentation content (guides, examples, API docs, comments intended as docs).

Do not use this as an area tag on a `bug`.
If the *docs build* or publishing toolchain is broken, use `bug` and area `devex`.

#### question

A request for information.
Not a patch request.

If the project uses Discussions for questions, this label still applies when the question landed as an issue.

### Impact labels

#### breaking

Accepting this issue, or merging this pull request, requires existing callers or users to change.

Allowed on issues (intent) and on pull requests (this change).
Allowed with `bug`, `enhancement`, or `documentation`.
Do not apply to `question`.

### Area labels

#### distribution

Packaging, install, release artifacts, indexes (PyPI, conda, containers, version skew between forges).

#### devex

Contributor and maintainer toolchain: tests, lint, CI, local env, repo automation, docs *build*.

### Intake labels

#### need-repro

Not actionable until the reporter (or a maintainer) supplies a reproduction, logs, or missing facts.

Typical with `bug`.
Remove it when the report is complete.

#### help wanted

Maintainers would take a well-formed contribution.
The ticket is otherwise triaged.

GitHub forge name is `help wanted` (space), token `help-wanted`.

### Disposition labels

#### duplicate

Same request or report as another ticket.
Point at the surviving ticket in a comment.

#### invalid

Not a ticket this tracker will consider: spam, off-topic, or not about this project.

#### wontfix

In scope to understand, out of scope to do.
Matches the spirit of RFC 006 `WONTFIX` for *code*, but here it closes the *ticket*.

## Assignment rules

On a single forge issue or pull request:

1. At most one kind token.
2. After triage, an open non-intake-blocked ticket has exactly one kind.
3. At most one impact token.
4. `breaking` is omitted on `question`.
5. Zero or more area tokens, each from the adopted vocabulary (default or profile).
6. At most one intake token.
7. At most one disposition token.
8. Humans do not add bot-owned tokens.
9. Unlisted labels are a profile extension.
   They must declare an axis.
   They must not invent a sixth human axis that duplicates kind or status.

Unlabeled open tickets are untriaged.
That is allowed as a queue.
It is not a label named `untriaged`.

Pull requests use the same vocabulary.
A dependency robot may add reserved names on pull requests; that does not triage the PR.

## Naming

- New portable tokens: `^[a-z][a-z0-9-]*$`, no spaces, no axis prefix.
- GitHub default names that contain a space keep that spelling as the GitHub forge name (`help wanted`).
- Do not use `type:`, `area:`, or other prefixes in the default set.
- Token length should stay well under typical forge limits (GitHub: 50 characters).

## Profiles

A project may publish a *profile*: the default vocabulary plus extra area tokens, extra bot-reserved names, and forge-specific names.

A profile must not:

- Remove an axis
- Make kind multi-valued
- Reuse a bot-reserved name as a human label
- Encode board columns or priority as labels in the default sense of this RFC

## GitHub mapping

Informative.

Create one GitHub label per adopted human token (using the GitHub forge name).
Set the description to the text in this RFC.
Do not rely on GitHub default descriptions.

Leave GitHub default labels you are not adopting unused, or delete them, rather than redefining them to a different axis.

Milestones, projects, and assignees are not labels.

## Schemas

CUE types for tokens, axes, labels, assignment rules, and the default vocabulary are in [schemas](schemas/).
