---
name: readme-wizard
description: >-
  Use this skill whenever someone mentions README, wants to improve their repo's
  first impression, asks about shields.io badges, star history charts, contributor
  avatars, documentation tables, project structure trees, or mermaid architecture
  diagrams — even if they never say the word "README". Triggers on requests like
  "make my repo look professional", "add badges to my project", "show contributor
  avatars", "document the folder layout", "add a star history chart", "write a
  quick start", or "spruce up the landing page of my GitHub repo".
---

# README Wizard

Generate a new README or substantially improve an existing one so the repository
makes a strong, accurate first impression. Ground every claim in the actual
project files — never invent badges, commands, links, or license information.

Read references/readme-best-practices.md before writing. It covers structure, tone, project-type adaptation, and common pitfalls.

All paths below (`assets/...`, `references/...`) are relative to this skill's
directory.

## Project Detection

Start by running the bundled scanner script (executable, works on macOS and Linux
with portable bash + Python 3 stdlib, makes **no external API/network calls**):

```bash
scripts/scan_project.sh <project-dir>   # defaults to '.' when omitted
```

It prints JSON with:

- `name`, `description`, `license` — from manifests and LICENSE files (SPDX where detectable)
- `git_remote` — `"owner/repo"` derived from the git remote URL, or `""` if unavailable
- `git_remote_url` — full remote URL (useful for clone commands and GitHub links)
- `go_module` — module path parsed from `go.mod` (e.g., `github.com/owner/repo`; `""` for non-Go)
- `package_manager` — one of `npm`, `yarn`, `pnpm`, `pip`, `cargo`, `go`, `gradle`, `deno`, or `""`
- `ci` — detected CI entries with `provider`, `file` (for badge URLs), `path`, and `name`
- `social_links` — social profile/invite URLs found in local project files (`[]` if none)
- `tree` — top-2-level directory listing in repo-browser style (directories before
  files, alphabetized within each group, trailing `/` on directories, hidden files/
  folders and tool/build folders like `.git`, `.agents`, `.claude`, `node_modules`,
  `dist`, `build` excluded, root `.` omitted). Ready to paste directly into
  `{{STRUCTURE_TREE}}` without cleanup.

Anything not found is returned as `""` (strings) or `[]` (arrays). Treat the JSON
as a starting snapshot, not the whole story: read project files directly to verify
anything left empty or omitted, confirm real script names (`package.json` `scripts`,
`Makefile`, `pyproject.toml`, etc.) for Quick Start, and confirm social links before
keeping the `Connect` section.

Then read the repository files to verify and complete these project facts **before** writing anything:

- **Project name and description**: `package.json` (`name`, `description`),
  `pyproject.toml`/`setup.py`/`Cargo.toml`/`go.mod`, `README.md`, or the top-level
  directory name.
- **License**: `LICENSE`/`LICENSE.md`/`COPYING`, or the `license` field in the
  manifest. Map it to an SPDX identifier (e.g. `MIT`, `Apache-2.0`).
- **Git remote**: `git remote get-url origin` to extract the GitHub/GitLab owner
  and repo for badge URLs, contrib.rocks, star history, and links.
- **Default branch**: `git rev-parse --abbrev-ref HEAD` (or `git symbolic-ref
  refs/remotes/origin/HEAD` for the remote default, typically `main` or `master`)
  for CI badge branch parameters.
- **Package manager and ecosystem**: lockfiles and manifests — `package-lock.json`
  (npm), `yarn.lock` (yarn), `pnpm-lock.yaml` (pnpm), `bun.lockb`/`bun.lock` (bun),
  `requirements.txt` / `pyproject.toml` / `poetry.lock` / `uv.lock` (pip/poetry/uv),
  `Cargo.lock` (cargo), `go.mod` (go), `Gemfile` (bundler), `composer.json`
  (composer), `deno.json` (deno). Match the lockfile: don't suggest `npm` when a
  `pnpm-lock.yaml` is present.
- **Version**: the `version` field in the manifest or the latest git tag, and
  whether the package is actually published to its registry.
- **CI setup**: `.github/workflows/*.yml`, `.gitlab-ci.yml`, `.circleci/config.yml`,
  etc. Read workflow names and file names to build accurate CI badge URLs.
- **Real commands**: `scripts` in `package.json`, `Makefile`/`justfile` targets,
  `[project.scripts]` in `pyproject.toml`, CLI entrypoints, or docs, so Quick
  Start commands actually run.
- **Monorepo signals**: `pnpm-workspace.yaml`, `turbo.json`, `nx.json`,
  `lerna.json`, `[workspace]` in root `Cargo.toml`, `go.work`, or `workspaces` in
  root `package.json`.
- **Social links**: website, YouTube channel ID, Discord invite and server ID,
  X/Twitter handle, LinkedIn slug, Bluesky handle, or Twitch username in the
  manifest, repo metadata, or existing README. Only include social badges for
  links that genuinely exist.

If a fact cannot be verified in the repo, omit the badge or section rather than
guessing.

## Base Template: `assets/readme-template.md`

**Use `assets/readme-template.md` as the base structure** for `README.md`. Read it
in full after project detection, then:

1. **Replace placeholders with actual project data.** Fill every `{{PLACEHOLDER}}`
   marker with verified values from detection — never leave `{{...}}` in the final
   README. Specific slots:
   - `{{PROJECT_NAME}}` and `{{TAGLINE}}`: real project name and a specific,
     one-sentence value-proposition tagline (not marketing fluff).
   - `{{STATUS_BADGES}}` and `{{SOCIAL_BADGES}}`: rendered badges from
     `assets/badges.json` (see [Badge Guide](#badge-guide)).
   - `{{DESCRIPTION}}`, `{{FEATURES}}`: one tight 2–4 sentence paragraph on the
     problem it solves and who it's for, plus 3–6 concrete feature bullets
     grounded in the code (real flags, supported formats, built-in adapters).
   - `{{ARCHITECTURE_DIAGRAM}}`: an adapted Mermaid block from
     `assets/diagrams.md` for non-trivial projects, or removed entirely.
   - `{{PREREQUISITES}}`, `{{INSTALL_COMMAND}}`, `{{RUN_COMMAND}}`,
     `{{USAGE_EXAMPLE}}`: real prerequisites and copy-pasteable commands/snippets.
   - `{{STRUCTURE_TREE}}`: paste the `tree` output from `scripts/scan_project.sh`
     directly (already excludes hidden and build/dependency folders), or extend it
     to add one-line comments on key directories if helpful.
   - `{{DOCUMENTATION_ROWS}}`: Markdown table rows (`| [Title](path) | Description |`)
     linking only to docs/guides/examples that exist (verify by reading the file
     or listing the directory).
   - `{{CONTRIBUTING_TEXT}}` and `{{OWNER}}`/`{{REPO}}`: contribution guidance
     referencing `CONTRIBUTING.md` if it exists (or Issues page), plus real owner
     and repo in contrib.rocks and Star History URLs.
2. **Follow the template's conditional comments.**
   - The `## Connect` section has the HTML comment `<!-- Include this section ONLY
     if the project has social links. Remove it entirely if none exist. -->`.
     **Obey it**: include `Connect` only when real social links exist, otherwise
     delete the heading, its placeholders, and the comment so `Connect` never
     appears.
   - Remove contrib.rocks avatars on non-GitHub repos; omit Star History on
     private/tiny repos where it adds noise.
   - Strip all `<!-- ... -->` template instruction comments from the final README.
3. **Adapt rather than copy blindly.**
   - **Drop sections that don't apply**: not every project needs all 9 slots.
     Remove the Documentation table when fewer than two real docs exist (use a
     prose link instead), slim or omit Project Structure on tiny flat repos, and
     drop Star History or Mermaid for small utilities. Never keep a section just
     because it is in the template.
   - **Adjust tone to match the project type** (follow `references/readme-best-practices.md`
     → Adapting to Project Type):
     - *Libraries/frameworks*: Quick Start leads with package-manager install +
       a minimal import/call example against the real public API; contributor
       setup (`git clone`, `npm test`) belongs in a short Development note or
       Contributing.
     - *Web apps*: Quick Start walks through local setup (clone → install → `.env`
       if `.env.example` exists → real dev script); mention verified live demo
       URLs or real screenshot files only if they exist.
     - *Documentation repos*: make Documentation the centerpiece navigation
       index; Quick Start is reading the hosted docs + real local preview command
       if a docs generator exists; omit version badges and heavy app badges.
     - *Small utilities*: keep the whole README tight (~60–150 lines), show the
       fastest run/install command and top invocations, 1–3 badges, and skip heavy
       diagrams/tables/charts.
     - *Monorepos*: Quick Start uses workspace-aware root commands (`pnpm install`,
       `pnpm build`, `turbo run dev --filter=...` — only scripts that exist); add a
       Packages/Workspaces table mapping each workspace package and its README;
       keep Project Structure focused on workspace directories.
   - **Preserve real existing content**: when improving an existing README, keep
     accurate custom sections (roadmap, acknowledgements, security policy, code
     of conduct, benchmarks) by placing them logically (e.g., Roadmap/Security
     after Documentation, before Contributing) rather than deleting them.

### Quick Start Commands by Ecosystem

Verify script names against `package.json` `scripts` or target files — don't
assume `dev` or `start` exists. If `.env.example` exists, include copying it to
`.env` as a setup step.

- **npm**: `npm install <pkg>` (library) or `git clone ... && npm install && npm run <script>` (app)
- **yarn**: `yarn add <pkg>` or `yarn install && yarn <script>`
- **pnpm**: `pnpm add <pkg>` or `pnpm install && pnpm <script>`
- **bun**: `bun add <pkg>` or `bun install && bun run <script>`
- **pip**: `pip install <pkg>` / `python -m <module>` or venv + `pip install -e .`
- **uv**: `uv add <pkg>` / `uv run <command>`
- **poetry**: `poetry add <pkg>` / `poetry run <command>`
- **cargo**: `cargo add <pkg>` (library) or `cargo build --release` / `cargo run -- <args>` (binary)
- **go**: `go get <module>` (library) or `go run .` / `go install <module>@latest` (command)
- **make / just**: `make <target>` / `just <recipe>` when those targets exist in the Makefile/justfile

## Badge Guide

Badge URLs and link targets live in `assets/badges.json`, organized into three
categories:

- **`status`** — header badges: `license`, `version_npm`, `version_pypi`,
  `version_crates`, `version_release` (fallback for unpublished packages),
  `ci_github`, `ci_gitlab`, and `stars`. Use these for `{{STATUS_BADGES}}`.
- **`social`** — social profile badges: `youtube` (subscriber count), `discord`
  (member count), `twitter`, `linkedin`, `bluesky`, and `twitch`. Use these for
  `{{SOCIAL_BADGES}}` under `## Connect` (only when `Connect` is kept).
- **`extras`** — optional add-ons: `license_spdx` (non-GitHub license fallback),
  `contributors`, `issues`, `last_commit`, `npm_downloads`, `pypi_downloads`,
  `prs_welcome`, `docs`, `website`, and a `tech_typescript` tech-badge example.

How to use it:

1. **Read `assets/badges.json` before building badges.**
2. Each entry provides `alt`, `url`, `link`, and `notes` (some `notes` include
   alternative `url`/`link` formats — e.g., X branding for `twitter` or static
   badges for `twitch`). Follow the `notes` for prerequisites and ID formats.
3. **Substitute every `{{PLACEHOLDER}}` marker** (`{{OWNER}}`, `{{REPO}}`,
   `{{BRANCH}}`, `{{PACKAGE}}`, `{{CRATE}}`, `{{WORKFLOW_FILE}}`, `{{CHANNEL_ID}}`,
   `{{SERVER_ID}}`, `{{INVITE_CODE}}`, `{{HANDLE}}`, etc.) with verified values
   from project detection. Never leave `{{...}}` in a finished README, and
   URL-encode spaces in label text as `_` or `%20`.
4. Keep `style=for-the-badge` in every badge URL. Render each badge as a linked
   Markdown image using its `url`, `link`, and `alt`:

   ```markdown
   [![Alt text](URL)](LINK)
   ```

5. **Count and selection rules:**
   - **3–5 status badges is the sweet spot.** Prefer license, version, CI, and
     stars; drop whichever ones don't apply rather than padding with `extras`.
     If version and CI don't exist, 1–2 accurate badges is fine.
   - **Registry version badges** (`version_npm`, `version_pypi`, `version_crates`)
     require a published package; otherwise use `version_release` (if releases
     exist) or omit.
   - **GitHub-only badges** (`status` `license`/`stars`/`ci_github` and most
     `extras`) are omitted for non-GitHub repos without a GitHub mirror (except
     via `license_spdx` with an adjusted link).
   - **Social badges** go only in the `Connect` section (never mixed into the
     header status row) and only for profiles that genuinely exist. Omit
     `Connect` entirely when none exist.
   - **`extras`** are optional and should not push the header past 5 badges.

## Mermaid Diagrams

Mermaid templates live in `assets/diagrams.md` for five common project types:

- Web Application (frontend → API → data/cache/external services)
- Library / Framework (public entry → core engine → modules → plugins)
- CLI Tool (shell → CLI entry → subcommands → core logic → filesystem/network)
- Backend Service / API (clients → gateway → handlers → services → DB/queue/worker)
- Monorepo (`apps/` and `packages/` subgraphs with cross-package dependencies)

Read `assets/diagrams.md` when the project is non-trivial enough to benefit from
an architecture overview, pick the matching template, and adapt its node names,
subcommands, and edges to the real components and dependencies in the codebase —
never invent queues, caches, or services the project doesn't use. Put the adapted
` ```mermaid ` block into `{{ARCHITECTURE_DIAGRAM}}` in the template (or under a
short `### Architecture` subsection in "What is this?"). Keep diagrams to ~5–12
nodes with descriptive IDs and double-quoted labels for any label containing
spaces or punctuation. Omit the diagram (and remove `{{ARCHITECTURE_DIAGRAM}}`)
for small scripts, tiny utilities, and simple flat docs repos.

## Final Verification Checklist

Before finishing:

- [ ] README was built from `assets/readme-template.md` as the base structure,
      with placeholders filled from real project data and adapted (not copied
      blindly) to the project's type, tone, and size.
- [ ] No `{{...}}` placeholders and no template `<!-- ... -->` instruction
      comments remain in the final README.
- [ ] Hero is centered, uses the real project name and a specific tagline.
- [ ] All badges come from `assets/badges.json` (or verified custom formats), use
      `style=for-the-badge` and valid Markdown link wrappers, and total status
      badges ≤ 5.
- [ ] `## Connect` exists ONLY if real social links were found (with verified
      `social` badges); if none exist, the `Connect` heading and content are
      completely removed.
- [ ] Every Quick Start command matches the detected package manager and real
      scripts/targets.
- [ ] Project structure tree matches real directories (build/dependency dirs
      excluded), and the Documentation table only links to existing files/URLs
      (and is omitted or replaced by prose when fewer than two docs exist).
- [ ] contrib.rocks and Star History URLs use the real `owner/repo` (and are
      omitted when inappropriate for the project).
- [ ] Mermaid diagrams (if any) come from adapted `assets/diagrams.md` templates,
      parse cleanly, use quoted labels where needed, and reflect only real
      components/dependencies.
