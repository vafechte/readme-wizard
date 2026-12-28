# README Best Practices

Guidance for structuring, writing, and polishing a README generated or improved
by the `readme-wizard` skill. Ground every detail in real project files.

## Table of Contents

- [Structure and Order](#structure-and-order)
- [Writing Tone](#writing-tone)
- [Adapting to Project Type](#adapting-to-project-type)
- [Badge Best Practices](#badge-best-practices)
- [Common Pitfalls](#common-pitfalls)

## Structure and Order

### Why Section Order Matters

- **Hook above the fold**: within the first screenful a visitor should see the
  project name, a clear one-line value proposition, credibility badges, and (if
  helpful) a logo or real screenshot.
- **What before how**: explain *why the project exists* and *who it's for*
  ("What is this?") before demanding commands from the reader ("Quick Start").
- **Action before reference**: get the reader to a working install/run as fast as
  possible (Quick Start before Project Structure and Documentation table).
- **Progressive disclosure**: keep the README as the executive overview. Move long
  configuration reference tables, migration guides, and deep internals into
  `docs/` and link them in the Documentation table.
- **Community near the end**: Contributing, social links, and the star history
  chart close the page; never bury Quick Start beneath them.
- **Preserve real content**: when improving an existing README, keep accurate
  custom sections (roadmap, acknowledgements, security policy, code of conduct)
  rather than deleting them — place extra sections logically (e.g., Security and
  Roadmap after Documentation, before Contributing).

### Not Every Project Needs Every Section

Treat the section order in `assets/readme-template.md` as the default for a
standard open-source project, not a rigid checklist to satisfy at all costs:

- **No social links?** Omit the entire `Connect` section — never invent profiles.
- **Tiny script or internal tool?** A hero, 1-line description, and usage command
  can be the whole README. Skip Mermaid, Star History, contrib.rocks, and a
  Documentation table that would only link to itself.
- **No CI or unpublished package?** Omit CI and registry-version badges.
- **Flat repo (<10 files)?** A short prose list of key files is often clearer than
  a sparse tree.
- **Unpopular/new repo?** Star history and contributor widgets are fine to omit on
  brand-new or private projects where they add noise.

A shorter, 100% accurate README always beats a complete-looking README padded with
empty or fake sections.

## Writing Tone

Write in a confident, clear, direct voice. Speak to the user ("you"), lead with
outcomes, and back claims with specifics from the repo.

| Context | Bad (avoid) | Good (aim for) |
| --- | --- | --- |
| Tagline | "A next-generation cutting-edge solution for data." | "A zero-dependency CLI that converts JSON schemas into TypeScript types." |
| What is this? | "This is a README for my awesome project. It has many features and is easy to use." | "`fastcsv` parses and streams CSV files in Node.js without blocking the event loop. Use it to import multi-gigabyte exports without running out of memory." |
| Feature bullet | "• Blazingly fast performance" | "• Streams 1M+ rows with constant memory usage using backpressure-aware streams" (only if verified) |
| Quick Start intro | "Simply run the following commands below to get started quickly and easily:" | "Install from npm and run against a local CSV file:" |
| Contributing | "Feel free to do whatever you want lol." | "Bug reports and pull requests are welcome. Open an issue first for large changes so we can agree on the approach." |

Tone rules:

- Avoid hype filler ("revolutionary", "seamless", "blazingly fast", "world-class")
  unless a measured benchmark in the repo supports it.
- Avoid apologizing or hedging excessively ("I know this is messy, it's just a
  weekend hack"); state status factually ("Early preview: APIs may change before
  1.0").
- Use active verbs and concrete nouns ("Parses OpenAPI specs into Zod schemas",
  "Deploys static sites to Cloudflare Pages").

## Adapting to Project Type

First classify the project from its files, then adjust section emphasis and
commands:

### Libraries and frameworks (npm packages, PyPI packages, crates, Go modules)

- **Quick Start** leads with the package-manager **install** command
  (`npm install <pkg>`, `pip install <pkg>`, `cargo add <pkg>`, `go get <mod>`)
  followed by a minimal import/require + function call example that compiles
  against the real public API (check `src/index.ts`, `__init__.py`, `lib.rs`, etc.).
- Put contributor setup (`git clone`, install deps, `npm test`) in a short
  **Development** subsection or under Contributing, not ahead of consumer usage.
- **Badges**: registry version badge (npm/PyPI/crates) + license + CI + stars.
- **Documentation table**: prioritize API reference docs, guides, and examples.
- **Mermaid**: show the module/adapter architecture if the library has 3+ core
  internal modules; skip for single-function packages.

### Web apps (Next.js, React/Vite, SvelteKit, Django, Rails, Express apps)

- **Quick Start** targets a developer running the app locally:
  `git clone` → install with the detected package manager → copy `.env.example` to
  `.env` (if present) → run database migrations/seed only if real scripts exist
  (`npm run db:migrate`, etc.) → run the real dev script (`npm run dev`).
- Mention prerequisites (Node >= version from `engines`, Python version, Docker,
  PostgreSQL) from manifests and compose files.
- Link a live demo URL in the hero ("Live Demo" link or badge) **only if** a real
  deployment URL exists. Include screenshots only if real image files exist.
- **Mermaid**: show frontend → API → DB/external services architecture.

### Documentation repos (docs sites, knowledge bases, awesome lists, specs)

- The **Documentation table is the star of the README**: turn it into a complete,
  well-organized index linking to every major guide/section with concise
  descriptions.
- **Quick Start** means *how to read or preview the docs*: link the hosted docs
  site prominently; include local preview commands (`npm run dev`, `mkdocs serve`,
  `npx vitepress dev`) only if a docs site generator is configured.
- Keep the **Project Structure tree** focused on `docs/` topics so readers can
  navigate the repository directly.
- Omit library version badges, mermaid architecture diagrams (unless documenting
  an architecture itself), and heavy app-oriented badges.

### Small utilities (single-file scripts, micro-CLIs, dotfile tools, Bash/Python helpers)

- Keep the entire README concise — aim for roughly **60–150 lines** total.
- **Quick Start** shows the fastest real way to get and run it (`npx <tool>`,
  `pipx run <tool>`, `go install ...@latest`, or `curl`/`chmod +x` only when
  release artifacts exist) plus the 2–3 most common invocations.
- Badges: 1–3 max (e.g., license + release/version); skip CI/stars badges on tiny
  scripts unless already present and meaningful.
- Omit Mermaid diagrams, big Documentation tables (put flags in a compact usage
  block or link `--help`), and conditional extras unless requested.
- Still include a brief Contributing/license pointer if the repo is public.

### Monorepos (pnpm workspaces, Turborepo, Nx, Cargo/Go/uv workspaces, Lerna)

- **Quick Start** runs from the **repo root** using workspace-aware commands found
  in root `package.json` / `Makefile` / `turbo.json` (`pnpm install`,
  `pnpm build`, `pnpm test`, `turbo run dev --filter=<app>`).
- Add a **Packages / Apps overview** (table or annotated tree) listing each
  workspace under `apps/`, `packages/`, `services/`, or `crates/` with its purpose
  and link to its own `README.md` if one exists.
- **Project Structure tree** should highlight the workspace layout (`apps/`,
  `packages/`, `tooling/`, root config files) rather than listing every nested file.
- **Documentation table** links to root architecture/contributing docs plus
  per-package READMEs and workspace config docs.
- **Badges**: don't stack one version badge per package at the top — use a single
  GitHub release/license/CI/stars set (or per-package versions inside the packages
  table).
- **Mermaid**: use the Monorepo template in `assets/diagrams.md` showing real
  cross-package dependency edges derived from workspace manifests.

## Badge Best Practices

Exact URL templates (`{{PLACEHOLDER}}` markers included) live in
`../assets/badges.json` under the `status`, `social`, and `extras` categories. Use
`style=for-the-badge` and substitute every `{{...}}` placeholder with verified
values from project detection. Apply these principles when choosing and placing
badges:

- **3–5 status badges is the sweet spot.** License, version, CI, and stars usually
  cover it. Fewer (1–2) is better than padding with low-signal badges; never go
  above ~5 status badges in the header.
- **Keep styling uniform.** Every badge in the README uses
  `style=for-the-badge`. Don't mix `flat-square` or `plastic` badges into the same
  row — visual consistency is what makes the header look polished.
- **Group by purpose, not in one giant strip.** Keep 3–5 status badges together in
  or right below the centered hero. Put social badges in their own `Connect`
  section near the bottom (and omit `Connect` entirely if no social links exist).
- **Link every badge to a real destination.** Use linked Markdown image syntax
  (`[![Alt text](badge-url)](link-target)`) with descriptive alt text (`License`,
  `CI`, `npm version`), not bare images and not links to `example.com` or `#`.
- **Verify the backing entity exists.** A badge that renders "not found", "package
  not found", or "unknown" is worse than no badge. Check that the package is
  actually published on npm/PyPI/crates.io before adding its registry badge, and
  that the GitHub Actions workflow file exists (and matches `<workflow-file>`)
  before adding a CI badge. Prefer the GitHub release badge fallback if a project
  has releases/tags but isn't published to a package registry.
- **Match branch and workflow parameters to reality.** Use the repo's default
  branch (`main` or `master`) in `?branch=<branch>` and the exact workflow file
  name including extension (`ci.yml`).
- **Keep dynamic count badges working.** YouTube subscriber badges need a
  `UC...` channel ID (not `@handle`); Discord member-count badges need a numeric
  server ID and require the server's widget to be enabled. For platforms without
  reliable count endpoints (LinkedIn, Bluesky), use clean static branded badges
  with the correct logo and brand color rather than fake count URLs.
- **Avoid badge overload in monorepos and tiny tools.** In monorepos, show a
  single project-level badge set at the top and put per-package versions (if
  needed) in the packages table. In small utilities, 1–3 badges is plenty.

## Common Pitfalls

Watch for these failure modes and actively check your output against them:

1. **Placeholder text left in**
   - *Symptom*: `TODO`, `Lorem ipsum`, `<your-tagline>`, `<owner>/<repo>`,
     `{{OWNER}}` / `{{REPO}}` from `assets/badges.json`, or `[link to docs]`
     surviving in the finished README.
   - *Prevention*: After writing, scan the file for `<...>` tokens, `{{...}}`
     markers, `TODO`, `TBD`, `PLACEHOLDER`, and `example.com`. If a value is
     unknown, remove that element entirely instead of leaving a placeholder.
2. **Fabricated badges**
   - *Symptom*: npm version badge for an unpublished package, CI passing badge
     when `.github/workflows` is empty, guessed Discord server IDs, follower
     badges for invented handles, or generic "build passing" static badges.
   - *Prevention*: Only emit badges whose target entity you verified in the repo
     or manifest. Every `style=for-the-badge` URL must point to a real owner/repo,
     package, workflow file, channel ID, or profile.
3. **Outdated or wrong install commands**
   - *Symptom*: Suggesting `npm install` in a pnpm workspace, `yarn start` when
     `package.json` has no `start` script, `python setup.py install` on a modern
     `pyproject.toml` project, or referencing renamed scripts from an old README.
   - *Prevention*: Trust lockfiles over stale docs, cross-check every command
     against `package.json` `scripts`, `Makefile`, or manifest entry points, and
     verify `<pkg>` names against the manifest's `name` field.
4. **Generic descriptions**
   - *Symptom*: "A modern web application built with best practices", "A tool to
     make your life easier", or parroting back an empty manifest description.
   - *Prevention*: Read the actual entry points, routes, CLI commands, and
     dependencies to state concretely what it does, what inputs/outputs it handles,
     and what distinguishes it from alternatives.
5. **Overly long READMEs for simple projects**
   - *Symptom*: A 600-line README for a 50-line script, complete with architecture
     diagrams, 10 badges, contributor walls, roadmaps, and star history.
   - *Prevention*: Scale length and section count to project complexity. Use the
     small-utility guidance in [Adapting to Project Type](#adapting-to-project-type),
     omit non-essential sections, and link out to `docs/` for depth.
6. **Missing Quick Start sections**
   - *Symptom*: A beautiful hero and badges followed immediately by API reference
     or contributing rules, forcing users to hunt for how to install or run it.
   - *Prevention*: Always include a working path to try the project — install +
     minimal example for libraries, clone + run for apps, a docs link + local
     preview for doc repos — and place it right after "What is this?".
