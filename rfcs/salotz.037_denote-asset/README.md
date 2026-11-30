# 037: Denote assets

- nexp :: `salotz.037_denote-asset`
- long name :: Denote sidecars and directory assets
- executive summary :: Extension to Denote supporting attachments to notes via sidecar folders and support for directory based assets.

## Motivation

[Denote](https://protesilaos.com/emacs/denote) gives one identity to one file.
That is the index: identifier, title, optional keywords, extension.

Some working sets are one entity that POSIX can only store as several files:
a set of photos, a compound document, a nested scratch tree.
Putting a second Denote identity on every leaf makes a bag of notes.
Leaving the files unnamed next to the parent makes them easy to orphan.

This RFC is the portable association protocol.
Stock Denote is unchanged.
It is encoded as the external CUE module `protesilaos.com/denote`, not as a competing RFC.

## Relationship to other work

- Stock Denote filename and canonical metadata:
  [external/denote](../../external/denote/) (`protesilaos.com/denote`)
- Directory layout encoding:
  [RFC 033](../salotz.033_dirshape/README.md) (dirshape)

## Sidecar

A sidecar is a directory whose **entire basename** is the parent note's identifier.
That identifier is stock Denote's ID: any unique string.
The default is compact local date-time (`YYYYMMDDTHHMMSS`).

It sits next to the note file (same parent directory).
It is not a Denote note.
Denote tools that recurse files should not treat it as a note.

```text
20261129T213200--directory-asset-layout-fixture__test.org
20261129T213200/
  …
```

Rules:

- One sidecar per note.
- Single level: a sidecar is not placed inside another sidecar.
- Children are file assets and/or directory assets only.
- The sidecar itself has no `_meta.toml`.

Move the note and the sidecar together.
Links from the note to children are relative `file:` links.

## File asset

A file asset is a Denote-named **file** (identifier, title, optional keywords, extension).

It may live in a sidecar or anywhere a note file may live.

The file extension is the encoding, not a second identity.
Files that share the Denote name and differ only in extension are the same abstract asset (for example a re-encode `png` to `jpeg`).

## Directory asset

A **directory asset** is one Denote identity whose on-disk form is a directory.

It may be a child of a sidecar or sit anywhere a note file may live (a first-class silo object).

Basename is a Denote file name **without an extension**:

```text
IDENTIFIER--TITLE/
IDENTIFIER--TITLE__KEYWORDS/
```

- No type keyword in the name.
- Title is required.
- Signature is omitted.
- Keywords are optional and must not convey type.

All contents of the directory are the *same* asset.
Sub-items must not have full Denote names.

Directory assets have **types**.
The default is `folder`.
See [Types](#types) for the types defined in this RFC.

`_meta.toml` is required only for a type other than `folder`.
Minimally it names the type:

```toml
type = "collection"
```

v1 required field: `type`.
Do not mirror identifier or title in this file.
The directory name remains the index.
Extra keys are allowed; v1 tools ignore them.

A Denote-named directory with no `_meta.toml` is a `folder`.
A `_meta.toml` with `type = "folder"` is allowed and means the same as omitting the file.

Reserved names at the directory root (not Denote names, not collection members):

- `_meta.toml`: type declaration (required for non-`folder` types)
- `README.md`: optional human description of this folder; not part of the type
- `_README.md`: use this if a type needs a readme as typed content, so it does not collide with `README.md`

`denote:DIRECTORY_ID` refers to the directory, not to a member.

Stock Denote indexes files, not directories.
Finding directory assets is a consumer problem.

## Types

This RFC defines a small set of built-in directory types.
A later RFC or a revision of this one should allow further types, declared inline or by import (for example a dirshape).

### Folder

Default type.
No `_meta.toml` is required.

The interior is an arbitrary tree.
Tools do not validate it.

`README.md` at the root remains optional and reserved (not a second identity).
Every other path is unconstrained.

A plan-shaped tree (`README.md`, `decisions.md`, numbered step files) is a folder.
There is no `plan` type in this RFC.

### Collection

`type = "collection"` is a **bag** of members.
`_meta.toml` is required.

Members are regular files named `N.ext`:

- `N` is a positive integer (unpadded preferred; leading zeros still parse as `N`)
- `ext` is a non-empty extension
- The same `N` with another extension is the same member (a variant), not a new one
- Members are bag keys, not display order

Not members (reserved or skipped):

- `_meta.toml`
- `README.md`
- `_README.md`
- Dotfiles

Any other file, and any subdirectory, is an error under this type.

Do not nest collections.
Do not put Denote-named notes inside a collection.

## Examples

Sidecar with one collection, one folder, and one file asset:

```text
20261129T213200--fixture__test.org
20261129T213200/
  20261129T213210--job-photos/
    _meta.toml          # type = "collection"
    README.md
    1.txt
    1.md
    2.txt
  20261129T213230--research-roadmap/
    README.md           # folder: no _meta.toml
    decisions.md
    0001-scope.md
  20261129T213250--clip-excerpt__document.txt
```

Top-level collection (no parent sidecar):

```text
20261129T215400--standalone-clip-bag/
  _meta.toml            # type = "collection"
  README.md
  1.txt
```

## Schemas

CUE types and dirshape specs are in [schemas](schemas/).
Consumers may check these layouts.
This RFC does not require a checker.
