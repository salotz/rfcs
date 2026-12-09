# RFC website

Astro site in this directory. Homepage intro is Markdoc in `src/content/pages/`. RFC prose stays in `../rfcs/`.

## Pointers

- [README.md](./README.md): human hub
- [contributing/development.md](contributing/development.md): bootstrap → mise → npm → preview
- [contributing/deploy.md](contributing/deploy.md): GitHub Pages + Gandi DNS

## Tooling entrypoints

```sh
sh .bootstrap/host-tool-check
mise install && mise run preload
mise run dev
mise run build
```

Prefer `mise run` / `mise exec` so pins apply without shell activation.

Node is pinned in `mise.toml`. Language package manager is npm.
Pitchfork: namespace `personal.rfcs.master`, expect port **61020**.
Daemons: `mise run up` / `down` / `status`. Do not start the daemon unless asked.
