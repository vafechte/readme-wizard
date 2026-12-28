<!-- README Wizard base template. Replace every {{PLACEHOLDER}} with verified project data from project detection (and assets/badges.json, assets/diagrams.md). ADAPT, don't copy blindly: delete sections/subsections that don't apply, adjust tone to the project type, and REMOVE all <!-- ... --> authoring comments like this one from the final README. -->

<div align="center">
  <h1>{{PROJECT_NAME}}</h1>
  <p><strong>{{TAGLINE}}</strong></p>

  {{STATUS_BADGES}}
</div>

<!-- Optional: add a verified <img> logo inside the hero div above <h1> ONLY if a real logo file exists in the repo. -->

## What is this?

{{DESCRIPTION}}

{{FEATURES}}

<!-- Optional architecture overview: for non-trivial multi-component projects, replace {{ARCHITECTURE_DIAGRAM}} with an adapted Mermaid block from assets/diagrams.md (or a `### Architecture` subsection with one). For tiny scripts or simple libraries, remove {{ARCHITECTURE_DIAGRAM}} entirely. -->
{{ARCHITECTURE_DIAGRAM}}

## Quick Start

{{PREREQUISITES}}

<!-- Fill {{INSTALL_COMMAND}} and {{RUN_COMMAND}} with real commands using the detected package manager and real scripts/targets (don't assume `dev` or `start` exists). If `.env.example` exists, include copying it to `.env` as a step. For libraries, show install + usage rather than git clone + dev server. Delete any line or block below that doesn't apply. -->

```bash
{{INSTALL_COMMAND}}
```

```bash
{{RUN_COMMAND}}
```

<!-- {{USAGE_EXAMPLE}}: replace with a minimal usage snippet (a fenced code block in bash, ts, python, rust, etc., or CLI invocation) grounded in the real public API. -->
{{USAGE_EXAMPLE}}

## Project Structure

<!-- Derive {{STRUCTURE_TREE}} from the real filesystem (exclude node_modules, .git, dist, target, .venv, __pycache__, etc.) with one-line comments on key entries. Omit or shorten to prose for tiny flat repos. -->

```text
{{STRUCTURE_TREE}}
```

<!-- Optional for monorepos: add a `## Packages` or `### Workspaces` table here (Name | Purpose | README link) derived from workspace manifests. -->

## Documentation

<!-- Only link to files or URLs that exist (verify with file reads or directory listing). Fill {{DOCUMENTATION_ROWS}} with `| [Title](path) | Description |` rows. If fewer than two distinct docs exist and there's no hosted docs site, replace this table with a short prose link or drop the section. For documentation repos, make this table a complete index of major guides. -->

| Guide | Description |
| --- | --- |
{{DOCUMENTATION_ROWS}}

## Contributing

{{CONTRIBUTING_TEXT}}

<!-- Include the contrib.rocks avatars below ONLY for public GitHub repos (substitute real {{OWNER}} and {{REPO}}). Remove the avatar block otherwise. -->

<a href="https://github.com/{{OWNER}}/{{REPO}}/graphs/contributors">
  <img src="https://contrib.rocks/image?repo={{OWNER}}/{{REPO}}" alt="Contributors" />
</a>

<!-- Include this section ONLY if the project has social links. Remove it entirely if none exist. -->
## Connect

<!-- Build {{SOCIAL_BADGES}} from the `social` templates in assets/badges.json with `style=for-the-badge`, linked to verified destinations. -->

{{SOCIAL_BADGES}}

<!-- Star History footer: recommended for public GitHub repos. Omit for private, non-GitHub, or tiny repos where it adds noise. Remove {{OWNER}}/{{REPO}} by substituting real values if kept. -->

<div align="center">

<a href="https://star-history.com/#{{OWNER}}/{{REPO}}&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos={{OWNER}}/{{REPO}}&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos={{OWNER}}/{{REPO}}&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos={{OWNER}}/{{REPO}}&type=Date" />
  </picture>
</a>

</div>
