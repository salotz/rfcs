---
nexp: salotz.039_schema-versioning
title: "Schema Versioning"
status: draft
summary: "Version strings for machine-readable documents and API resources (`group/v1alpha1`), distinct from product Growth Versioning (RFC 002) and from CUE/Go module majors. Defines alpha, beta, and stable generations, when to bump, and CUE types for the wire form."
---

# 039: Schema versioning

## Motivation

Projects mix three versioned things and then cannot say which one is unstable:

- the **product** (`0.1.0` on a binary and git tag)
- the **document / API resource** (`apiVersion` on JSON)
- the **schema module** (`salotz.info/foo@v0` in CUE, `github.com/…@v0` in Go)

RFC 002 already versions products (`B.R.G`, start at `0.0.0`).
It does not version wire documents.

Kubernetes-style `apps/v1` / `apps/v1alpha1` is the usual shape for resources and in general a great approach to interoperability guarantees.
However, this approach is only really formalized within the context of kubernetes.

This RFC intends to make these practices more general and drop-in for all kinds of projects that use schemas.

## Not this RFC

| Surface                        | Authority                                                     |
|--------------------------------|---------------------------------------------------------------|
| Product / binary / git tag     | [RFC 002](../salotz.002_semantic-changelog/README.md) `B.R.G` |
| CUE module path versions       | CUE modules (`salotz.info/foo@v0`)                            |
| Languagae module versions      | Go modules                                                    |
| `.appinfo/meta.toml` `version` | [RFC 030](../salotz.030_application-info/README.md)           |

Do not put those strings in `apiVersion`.
Do not use product `0.x` as a substitute for an unstable document generation.

This RFC does not generate code, JSON Schema `$id` URLs, or Kubernetes `GroupVersionKind` objects.
It versions the **string** products stamp on documents.

## Design Goals

### Schema Version Coexistence

There are multiple levels at which distinct entities are versioned and we explicitly keep them independent.
Schema versions may change over time and applications at a given version may support multiple generations.

A product at `0.0.0` MAY emit `wumpus/v1alpha1`.
A product at `1.2.0` MAY still emit `wumpus/v1alpha1` if the document is not frozen.
A CUE module at `@v0` MAY describe either `…/v1alpha1` or `…/v1`.

### Version String

This RFC both specifies a "practice" of schema versioning as well as a very minimal schema for specifying schema versions.
The goal is to mimic the Kubernetes approach.

Practice examples use a fictional repository and API group **wumpus**.
It is not a real project.

```text
<group>/<generation>
```

Examples:

```text
wumpus/v1alpha1
wumpus/v1beta1
wumpus/v1
yerk/v1alpha1
apps/v1
networking.k8s.io/v1
```

The group is required.
Bare `v1` is not an `apiVersion` under this RFC.

CUE types: [schemas](schemas/).
Module `salotz.info/rfcs/039_schema-versioning` (package `schemas`).

#### Group

A product or API group token:

- starts with `a–z`
- then `a–z`, `0–9`, and interior `.` or `-` (Kubernetes-style groups allowed)

`wumpus`, `yerk`, `apps`, `networking.k8s.io` are valid.
`Yerk`, `1foo`, and the empty string are not.

Prefer fully-qualified names and always publish the option of the fully qualified name even if the common short name is available.

For instance `foo`  is ambiguous but `foo.salotz.info` is fully qualified.

#### Generation

One of:

| Form       | Example    | Channel |
|------------|------------|---------|
| `vN`       | `v1`       | stable  |
| `vNalphaM` | `v1alpha1` | alpha   |
| `vNbetaM`  | `v1beta1`  | beta    |

`N` and `M` are integers ≥ 1 (no leading zeros).

Not valid: `v0`, `v1alpha`, `v1alpha0`, `v1.0`, `v1-alpha1`.

Do not use `v0` as a generation.
It collides in speech with CUE/Go `@v0`.
Unfinished work for a future stable `v1` is `v1alpha1`, then `v1alpha2` / `v1beta1`, then `v1`.

##### Channels

###### Alpha (`vNalphaM`)

First draft of generation `N`.
No compatibility promise.

Incompatible changes SHOULD bump `M` (`v1alpha1` → `v1alpha2`) so the string is a distinct identity.
In-place mutation without a bump is allowed only because nothing promises compatibility;
do not persist those documents as interchange.

Compatible growth does not bump `M`.
See [Clients](#clients).

New product schemas start here.

###### Beta (`vNbetaM`)

Intended complete for generation `N`.
Still allowed to break.

Wire breaks **should** bump `M`.
Prefer a short deprecation window when consumers already exist.

###### Stable (`vN`)

Compatibility promise for that major generation.

Additive optional fields are allowed only if the product declared the struct **open**.
Closed CUE definitions that gain a field are a break.

Wire breaks **must** start `vN+1` (usually as `v(N+1)alpha1`) or a new group.
Do not stamp `vN` to look finished.

## The Practice of Versioning

### Bumping

| Change                                         | What to bump                                                |
|------------------------------------------------|-------------------------------------------------------------|
| Rename/remove a JSON field on a wumpus document | document generation (alpha in place or `M`/`N` per channel) |
| New CLI flag, same JSON                        | product `G` (RFC 002), same `apiVersion`                    |
| CUE module import path / package split         | CUE module major, only if the import contract breaks        |
| First public binary, schema still moving       | product `0.R.G`, keep `…/v1alpha1`                          |

While product **B is 0**, RFC 002 records user-facing product breaks as regressions.
That does not make `…/v1` honest.
The document channel is independent.

### Clients

This section is how producers stamp `apiVersion` and how consumers should interpret it.
It follows Kubernetes API-change practice
([API changes](https://github.com/kubernetes/community/blob/master/contributors/devel/sig-architecture/api_changes.md)):
`M` is a **schema identity**, not a feature counter.

#### What a generation is not

`group/vNalphaM` (and `vNbetaM`, `vN`) names **which contract** the document claims.

It is not:

- a changelog of compatible growth
- a SemVer minor (`v1.2` is not a generation)
- a minimum product version
- a way to say “this document has the field we added last month”

`M` increments when the **wire identity** changes (incompatible schema or a named replacement of an unstable draft).
It does not increment because an optional field appeared.

Kubernetes examples are `v1beta1` → `v1beta2` → `v1`, each a distinct served type with conversion.
Additive fields stay on the **same** version (`v1` remains `v1`).

#### Writing documents

Stamp exactly one `apiVersion` on each document.
Do not invent `wumpus/v1.2` or bump `M` for compatible growth.

**Compatible growth** (optional field, same meaning for existing fields, old documents still valid):

- keep the same generation
- make the new field optional
- define a default so documents that omit it behave as before
- old producers MAY omit the field
- new producers MAY emit it

Closed CUE definitions that gain a field fail unify for old instances.
Treat that as a **break** unless the product declared the struct open.
JSON consumers that ignore unknown keys are not a license to close the CUE type and then extend it.

**Incompatible change** (rename, remove, change meaning, new required field, closed enum grows in a way old clients cannot ignore):

- alpha: SHOULD bump `M` (`v1alpha1` → `v1alpha2`).
  In-place mutation without a bump is allowed only because alpha has no compatibility promise;
  do not persist those documents.
- beta: MUST bump `M`. Prefer serving or documenting both generations long enough to migrate.
- stable: MUST start `vN+1` (usually `v(N+1)alpha1`) or a new group.

A product MAY emit several generations over its life.
A single file still carries one `apiVersion`.
There is no conversion hub unless the product builds one.

#### Reading documents

Dispatch on `group` and `generation`.

- Unknown `group`: reject (or ignore, if the product is a mixed stream and says so).
- Unknown `generation` of a known group: reject.
  Do not guess that `v1alpha2` is “like `v1alpha1` plus fields.”
- Known generation: apply that generation’s types.

Unknown **fields** on a known generation:

- if the product’s types are open, ignore extras
- if they are closed, reject

Do not treat a higher `M` or a later stable `N` as a drop-in superset without an explicit conversion.

#### Requiring a feature

A consumer that needs behavior an older document of the **same** generation might lack must not ask for a different `apiVersion`.

Prefer, in order:

1. **Field presence.**
   If the feature is an optional field, require it (or fail) on the document you have.
2. **Product version** ([RFC 002](../salotz.002_semantic-changelog/README.md)).
   “Need producer `>= 0.3.0`” when the capability is in the binary, not in the document shape.
3. **A new generation**, only if the feature cannot be optional without breaking old meaning.

Example: a wumpus document grows an optional `rooms` list.
Documents stay `wumpus/v1alpha1` (or `wumpus/v1` once stable).
A checker that needs `rooms` errors when the field is missing.
It does not require `wumpus/v1alpha2`.

Example: a field is renamed.
That is a new generation.
Readers of the old generation keep working on old files;
readers that only know the new generation reject the old `apiVersion`.

### Directory convention

When a repo keeps CUE (or other) types per generation, name the directory **exactly** the generation string:

```text
domain/v1alpha1/
domain/v1beta1/
domain/v1/
```

The CUE package clause should match when it is a valid identifier (`v1alpha1`).
Do not put two generations in one package.

This layout is optional.
A single-package module may pin `#APIVersion` to one string until a second generation exists.

## Relation to Kubernetes

The string shape matches Kubernetes API versions (`group/version`, `v1alpha1`).
This RFC does not adopt Kubernetes deprecation policy, feature gates, or storage versions.

Core Kubernetes `apiVersion: v1` (no group) is out of scope.
