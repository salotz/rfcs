# Development

Happy path for the RFC catalog site (Astro).

Run these from **this directory** (`website/`), not the RFC repo root.

## Bootstrap

```sh
sh .bootstrap/host-tool-check   # git + mise on PATH
mise trust .                    # once per clone if mise asks
mise install                    # node, pitchfork
mise run preload                # npm install
```

Prefer `mise run …` / `mise exec -- …` over assuming a pre-activated shell.

Home `~/.npm` is not used; npm cache is `.local/npm-cache` (gitignored).
Astro telemetry is disabled (`ASTRO_TELEMETRY_DISABLED`) so the CLI does not need `~/.config/astro`.

## Tasks

| Task | What |
| --- | --- |
| `mise run dev` | Foreground Astro dev server, [http://127.0.0.1:61020/](http://127.0.0.1:61020/) |
| `mise run up` | Same as `dev`, as a Pitchfork daemon |
| `mise run down` | Stop that daemon |
| `mise run status` | Is the daemon up? Actual port is in that listing if bump moved it. |
| `mise run build` | Static site into `dist/` |
| `mise run preview` | Serve the last `dist/` build |

This site **expects 61020** (host tranche `61020–61029` for [`personal/rfcs`](yerk://personal/rfcs)).
The Pitchfork namespace is the yerk replica id with `/` written as `.` (`personal.rfcs.master`), not the inner folder name `website`.
Inside this tree, short ids still work (`dev`).
If 61020 is taken, `up` bumps within the tranche (`61021` … `61029`) and injects `$PORT`.
Foreground `dev` / `preview` stay on 61020.

Do not enable Pitchfork shell auto-start. Agents do not start the daemon unless asked; they verify with `mise run build`. Prefer `mise run up` / `down` over raw `pitchfork` commands.

## Deploy

Production is GitHub Pages at [https://standards.salotz.info](https://standards.salotz.info).
See [deploy.md](./deploy.md) for the workflow, repo Pages settings, and Gandi DNS.

## Layout

| Path | Role |
| --- | --- |
| `src/pages/` | Routes (`index.astro` is homepage chrome, Markdoc intro, catalog) |
| `src/content/pages/` | Site Markdoc (`home.mdoc` is the homepage intro) |
| `src/lib/catalog.ts` | Loads `../rfcs/**/*.md` |
| `src/lib/markdown.ts` | GFM render and rewrite of in-repo links |
| `src/styles/global.css` | Tokens and page styles |
| `public/` | Favicon |

Proposal markdown stays in the RFC directories. This site does not copy it.

## Content

The homepage intro is [`src/content/pages/home.mdoc`](../src/content/pages/home.mdoc), not the repo README.
The catalog index (nexp, status, executive summary) comes from each proposal README's YAML frontmatter.
Each RFC directory's Markdown files become pages under `/rfcs/<nexp>/`.
Relative links to other RFCs are rewritten to those routes.
`schemas/` links go to GitHub.
