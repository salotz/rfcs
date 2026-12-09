# Plan index: RFC authoring

Ephemeral plan: YAML frontmatter as RFC metadata, catalog generated
from that, and pathless citations (`RFC 39`) instead of relative
markdown links.

Durable outcome is [RFC 003](../../../../rfcs/salotz.003_rfc-specs/README.md),
the RFC files, contributing docs, and the website catalog — not this
folder.

| File | Role |
|------|------|
| [plan.md](./plan.md) | Goals, phases, exit criteria |
| [decisions.md](./decisions.md) | Only Q&A inbox (`Q*`) |
| [checklist.md](./checklist.md) | Execution track |
| [process.md](./process.md) | Pointer to work-process |
| [../../todo.md](../../todo.md) | Owner index |

## Phase order

| # | Phase | Status |
|---|--------|--------|
| 0 | Plan + decisions | done |
| 1 | RFC 003, CUE, contributing | done |
| 2 | Frontmatter on every RFC README | done |
| 3 | Website: catalog, header, autolink | done |
| 4 | Strip handwritten index from repo README | pending |
| 5 | Replace cross-RFC path links with citations | pending |
| 6 | Close-out | pending |

## Protocol

- Do not cite `Q*` in RFC bodies, contributing, or the website.
- Q&A only in [decisions.md](./decisions.md).
- Chat: short ping of open ids.
  Operator writes under **Answer**.
- No git stage/commit unless asked.
- Plans are ephemeral.
  Lasting choices land in RFC 003 (and contributing).
