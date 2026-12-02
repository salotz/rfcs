# Plan index: 036 forge issue labels

Ephemeral plan: first draft of RFC 036 (forge issue label vocabulary) plus CUE schema.

Dogfood source: [wepy GitHub labels](https://github.com/ADicksonLab/wepy/labels).
Durable outcome is the RFC tree, not this folder.

Replica: `yerk://personal/rfcs/036-forge-issue-labels`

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
| 0 | Draft RFC + schema + index | done (first go) |
| 1 | Lock decisions | in progress |
| 2 | Revise RFC to match locks | pending |
| 3 | Close-out | pending |

## Protocol

- Do not cite `Q*` in the RFC body or top-level README.
- Q&A only in [decisions.md](./decisions.md).
- Chat: short ping of open ids.
  Operator writes under **Answer**.
- No git stage/commit unless asked.
- Plans are ephemeral.
  Lasting choices land in the RFC (and ADRs if any).
