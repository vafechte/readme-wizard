# Mermaid Architecture Diagram Templates

Optional architecture templates for `readme-wizard`. Insert an adapted diagram
into the `{{ARCHITECTURE_DIAGRAM}}` slot in `assets/readme-template.md` (typically
under "What is this?" or a short `### Architecture` subsection) — or skip Mermaid
entirely when the project is simple.

## When to Use and Rules

Add Mermaid **only** when it clarifies architecture or workflow that prose would
make harder to follow (typically non-trivial apps, services, libraries, CLIs, and
monorepos). **Skip it** for tiny scripts, single-function utilities, flat
documentation repos, and 1–2 module packages.

Rules:

- Use ` ```mermaid ` fenced blocks.
- Keep diagrams readable: ~5–12 nodes, clear top-level direction (`flowchart LR`
  or `flowchart TD`), descriptive IDs (`WebApp`, `APIGateway`, not `A`, `B`).
- Wrap labels containing spaces, parentheses, or punctuation in double quotes,
  e.g., `DB[("PostgreSQL")]`, `API["REST / tRPC API"]`.
- Derive nodes from real dependencies in `package.json`/`pyproject.toml`/etc. and
  real directories — do **not** invent microservices, queues, or databases the
  project doesn't use. Adapt the templates below to what's actually present.

## Templates

- [Web Application](#web-application) — browser frontend → backend API → data/cache/external services
- [Library / Framework](#library--framework) — public API entry point → core engine → internal modules → plugins
- [CLI Tool](#cli-tool) — terminal → CLI entrypoint → subcommands → core logic → filesystem/network
- [Backend Service / API](#backend-service--api) — clients → gateway/router → middleware → handlers → services → storage/jobs
- [Monorepo](#monorepo) — workspace `apps/` and `packages/` subgraphs with cross-package dependencies

### Web Application

````markdown
```mermaid
flowchart LR
    User["Browser / Client"] --> Web["Web Frontend (React / Vite)"]
    Web --> API["Backend API (Express / Fastify)"]
    API --> Auth["Auth Module"]
    API --> DB[("PostgreSQL Database")]
    API --> Cache[("Redis Cache")]
    API --> Ext["Third-Party APIs"]
```
````

Include `Cache`, `Ext`, or `Auth` only if the project actually uses them (derive
from real dependencies like `pg`/`prisma`, `redis`/`ioredis`, auth libraries, etc.).

### Library / Framework

````markdown
```mermaid
flowchart TD
    Consumer["Consumer Code / Public API"] --> Entry["Entry Point (index.ts)"]
    Entry --> Core["Core Engine"]
    Core --> M1["Module A (Parser)"]
    Core --> M2["Module B (Validator)"]
    Core --> M3["Module C (Formatter)"]
    M1 --> Plugins["Adapters / Plugins"]
    M2 --> Plugins
    M3 --> Plugins
```
````

Rename nodes to the project's real modules and entry points; omit `Plugins` if
the library has no plugin/adapter system.

### CLI Tool

````markdown
```mermaid
flowchart LR
    Shell["User Terminal"] --> CLI["CLI Entry (arg parser)"]
    CLI --> CmdA["Command: init"]
    CLI --> CmdB["Command: build"]
    CLI --> CmdC["Command: deploy"]
    CmdA --> Core["Core Logic"]
    CmdB --> Core
    CmdC --> Core
    Core --> FS[("Filesystem")]
    Core --> Git["Git / Remote API"]
```
````

Replace `init`/`build`/`deploy` with actual subcommands found in the code (add or
remove command nodes to match).

### Backend Service / API

````markdown
```mermaid
flowchart LR
    Clients["Clients (Web / Mobile)"] --> Gateway["API Server / Router"]
    Gateway --> Auth["Auth Middleware"]
    Gateway --> Handlers["Route Handlers / Controllers"]
    Handlers --> Services["Business Logic / Services"]
    Services --> DB[("Primary Database")]
    Services --> Queue["Background Jobs / Queue"]
    Queue --> Worker["Worker Process"]
    Worker --> DB
    Worker --> Storage[("Object Storage")]
```
````

Drop `Queue`/`Worker`/`Storage` unless background jobs or object storage exist in
the codebase.

### Monorepo

````markdown
```mermaid
flowchart TD
    subgraph Apps["apps/"]
        Web["web — frontend app"]
        API["api — backend service"]
        Docs["docs — documentation site"]
    end

    subgraph Packages["packages/"]
        UI["ui — shared components"]
        SDK["sdk — shared client"]
        Config["config — shared tooling configs"]
    end

    Web --> UI
    Web --> SDK
    API --> SDK
    Web --> Config
    API --> Config
```
````

Base subgraphs and edges on the actual `apps/*` and `packages/*` (or `services/*`,
`crates/*`) workspace packages and their cross-dependencies in each package
manifest. Rename subgraph titles to real workspace directories.
