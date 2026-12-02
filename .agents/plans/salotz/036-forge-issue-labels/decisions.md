# Decisions inbox: 036 forge issue labels

Plan-local Q&A only.
Durable outcome: RFC 036.
Do **not** cite `Q*` in the RFC body or top-level README.

Work-process: write under **Answer**.
Set Status to `locked` when the RFC should treat it as final.
The first-go RFC already implements the **proposed** defaults below.

## Open queue

| ID  | Status   | Topic |
|-----|----------|-------|
| Q1  | proposed | nexp / short name |
| Q2  | proposed | Kind names: GitHub defaults vs RFC 002 words |
| Q3  | proposed | Kind exclusivity |
| Q4  | proposed | Area set |
| Q5  | proposed | `help wanted` and `good first issue` |
| Q6  | proposed | Prefixes (`type:bug`) vs bare names |
| Q7  | proposed | Wepy: informative profile only |
| Q8  | proposed | Stay DRAFT |
| Q9  | proposed | Colors out of scope |
| Q10 | proposed | Not RFC 020’s ticket-field interop RFC |
| Q11 | proposed | `documentation` is a kind, not an area |
| Q12 | proposed | `question` is a kind, not intake |
| Q13 | proposed | Bot-reserved `dependencies` / `python` |
| Q14 | proposed | `breaking` on issues and pull requests |

## Locked

_(none yet)_

## Changelog

- 2026-11-19: opened Q1–Q14 from the wepy label review; first-go RFC written to the proposed defaults.

---

## Q1: nexp / short name

Status: proposed

### Prompt

Keep `salotz.036_forge-issue-labels`, or prefer `issue-labels` / `oss-issue-labels`?

### Context

Number 036 is the next free salotz RFC id after 035.
Short name should stay memorable and unique.

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **keep `salotz.036_forge-issue-labels`**.
“Forge” distinguishes this from RFC 020 (in-repo files) and from local Denote cards.

---

## Q2: Kind names: GitHub defaults vs RFC 002 words

Status: proposed

### Prompt

Keep GitHub-familiar kind names (`bug`, `enhancement`, `documentation`, `question`), or use RFC 002 words (`repair`, `feature`, `clarity`)?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **GitHub defaults**.
RFC 002 remains the changelog/commit vocabulary.
Do not force contributors to learn Growth Versioning to file a ticket.

---

## Q3: Kind exclusivity

Status: proposed

### Prompt

At most one kind per ticket, or allow `bug`+`enhancement` as wepy does today?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **at most one kind**.
“Broken, and the fix is a feature” is still a bug until the contract is the new behavior.

---

## Q4: Area set

Status: proposed

### Prompt

Keep only `distribution` and `devex`, or add product areas (for wepy: HDF5, OpenMM, resampling)?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **only `distribution` and `devex` in the default vocabulary**.
Product areas are a per-project profile, not the portable set.

---

## Q5: `help wanted` and `good first issue`

Status: proposed

### Prompt

Keep unused `help wanted`?
Add `good first issue`?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **keep `help wanted` as optional intake; omit `good first issue` from the default set**.
Projects may add the latter locally.

---

## Q6: Prefixes vs bare names

Status: proposed

### Prompt

Bare GitHub names (`bug`, `need-repro`), or axis prefixes (`kind:bug`, `intake:need-repro`)?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **bare names**.
Axes live in this RFC and in the schema, not in the forge string.

---

## Q7: Wepy as informative profile only

Status: proposed

### Prompt

Is wepy an example mapping, or is the wepy set itself normative?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **informative profile**.
The default vocabulary is the spec.

---

## Q8: Stay DRAFT

Status: proposed

### Prompt

Index status `DRAFT` like the other salotz RFCs?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **DRAFT**.

---

## Q9: Colors out of scope

Status: proposed

### Prompt

Specify GitHub label colors, or leave color as forge UI chrome?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **colors out of scope**.

---

## Q10: Not RFC 020’s ticket-field interop RFC

Status: proposed

### Prompt

Is 036 only labels, leaving RFC 020’s promised “minimal forge ticket fields” to a later RFC?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **labels only**.
Title, body, assignees, milestones stay out.

---

## Q11: `documentation` is a kind, not an area

Status: proposed

### Prompt

Treat `documentation` as kind (GitHub default), or as an area alongside `devex` / `distribution`?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **kind**.
Docs-toolchain work is `devex`.
Docs-content work is kind `documentation`.

---

## Q12: `question` is a kind, not intake

Status: proposed

### Prompt

Is `question` a kind of ticket, or an intake state like `need-repro`?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **kind**.
`need-repro` is “this report is not actionable yet.”
A question is a complete request for information.

---

## Q13: Bot-reserved `dependencies` / `python`

Status: proposed

### Prompt

Reserve Dependabot names so humans never apply them, drop them from the human vocabulary, or keep `dependencies` as a human area?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **bot-reserved**.
Human dependency work uses kind plus body (and `distribution` when it is packaging).

---

## Q14: `breaking` on issues and pull requests

Status: proposed

### Prompt

Allow `breaking` on issues (intent) and pull requests (this change breaks), or PRs only?

### Answer

<!-- operator writes here -->

### Notes

Agent lean: **both**.
An issue can declare that the accepted fix will break users.
