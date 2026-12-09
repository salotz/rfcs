This is a repository with plain-text content that describes
mini-standards called RFCs (request for comments).

The actual content for each RFC is in the [rfcs](rfcs/) folder.
Each proposal `README.md` carries YAML frontmatter (`nexp`, `title`,
`status`, `summary`) per RFC 3.
The website catalog is generated from that metadata.
Do not treat the top-level [README](README.md) as the RFC index.

Agents should perform requested work processes which are documented in
[contributing](contributing/).

As an editor or agent making changes, follow the checklist in
[contributing/editing.md](contributing/editing.md) (link validation,
metadata completeness, spelling/grammar).

The Astro catalog mockup is [website/](website/).
Run its tooling from that directory (`mise run build`).
Do not copy RFC markdown into `website/src/`.
