# Deploy

The catalog is a static Astro build of [`website/`](../), published with
GitHub Pages from GitHub Actions.

Production URL: [https://standards.salotz.info](https://standards.salotz.info)

The personal homepage already occupies the apex
([https://salotz.info](https://salotz.info)). This site uses a **subdomain**
so those A records and Gandi mail MX stay untouched.

## What ships

[`.github/workflows/deploy.yml`](../../.github/workflows/deploy.yml) runs on
push to `master` (and on **Actions → Deploy website → Run workflow**).

It installs Node in `website/`, runs `npm run build`, and uploads `website/dist/`
to GitHub Pages. RFC markdown is read from [`rfcs/`](../../rfcs/) at build
time; do not copy it into `website/src/`.

## GitHub repository settings

Do this **before** adding DNS for the subdomain. Adding DNS first, without
the domain attached to this repo, leaves the name open to takeover.

1. Push `master` so the workflow file is on GitHub.
2. Open [salotz/rfcs → Settings → Pages](https://github.com/salotz/rfcs/settings/pages).
3. **Source:** GitHub Actions (not “Deploy from a branch”).
4. **Custom domain:** `standards.salotz.info` → Save.
   GitHub may warn until DNS exists; that is expected.
5. After DNS answers (below), tick **Enforce HTTPS**. The certificate can
   take up to 24 hours the first time.
6. First deploy creates a `github-pages` environment. If the deploy job
   waits for review, approve it under
   [Settings → Environments](https://github.com/salotz/rfcs/settings/environments).

Optional but recommended: verify `salotz.info` on the GitHub account at
[github.com/settings/pages](https://github.com/settings/pages) so nobody else
can attach your names. GitHub shows a `TXT` record to add at Gandi
(`_github-pages-challenge-salotz` on the apex). Wait until it shows verified,
then continue.

Do **not** set the custom domain to `salotz.info` or `www.salotz.info`. Those
already serve the homepage from another Pages site.

## DNS at Gandi

Nameservers are Gandi (`ns-*-{a,b,c}.gandi.net`). Edit records in the Gandi
admin: domain **salotz.info** → **DNS Records**.

Add **one** record:

| Type | Name | Value | TTL |
| --- | --- | --- | --- |
| `CNAME` | `standards` | `salotz.github.io.` | default (10800 is fine) |

Notes:

- Name is only the subdomain label (`standards`), not `standards.salotz.info`.
- Target is `salotz.github.io` (with a trailing dot if Gandi asks). **Not**
  `salotz.github.io/rfcs` and **not** the `*.pages.github.io` host shown in
  the repo Pages settings.
- Leave apex `A` records, `www` `CNAME`, and MX (`spool.mail.gandi.net` /
  `fb.mail.gandi.net`) alone. Those are the homepage and mail.
- Do not add a wildcard (`*.salotz.info`).

If you later want a different hostname, change this `CNAME`,
[`public/CNAME`](../public/CNAME), `site` in
[`astro.config.mjs`](../astro.config.mjs), and the Pages custom domain
together.

## Check it

DNS can take a few minutes to a few hours (Gandi TTLs here are 3 hours).

```sh
dig standards.salotz.info +nostats +nocomments +nocmd
```

You want a `CNAME` to `salotz.github.io`, then GitHub Pages `A` records.

Then:

```sh
curl -sI https://standards.salotz.info/
```

Expect `200` and `server: GitHub.com`. Until HTTPS is ready, `http://` may
work first.

## After it is live

- Catalog URL: [https://standards.salotz.info](https://standards.salotz.info)
- GitHub will redirect `https://salotz.github.io/rfcs/` to the custom domain
  once the domain is attached.
- Local preview is unchanged: from `website/`, `mise run dev` on
  [http://127.0.0.1:61020/](http://127.0.0.1:61020/).
