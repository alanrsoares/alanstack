# Source Signals

Rules come from several private TypeScript / Bun repos: desktop, terminal, web, MCP/SDK, inference-sidecar surfaces. Repo names withheld. Each rule cluster names the *kind* of repo it came from.

## Repo categories

### Bun-workspace monorepo with `AGENTS.md` + strict TS

- Per-package scripts (`typecheck`, `lint`, `test`), root fanout via `bun run --filter`.
- `AGENTS.md` gives Bun-first conventions: `Bun.file` / `Bun.$` / `bun:sqlite` over `node:`; `~/` aliases for package-local imports; `.js` ESM extensions where runtime needs; workspace package imports across boundaries.
- Strict `tsconfig.base.json` (`noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`, `verbatimModuleSyntax`).
- Biome OR ESLint+Prettier — one per repo, never mix.
- Conventional Commits enforced via commitlint + husky.

### Service / SDK boundary repo

- Code review blocks `Promise<Result<…>>`. Rule: boundaries return `ResultAsync`.
- Commit history repeatedly reinforces this conversion plus chain simplification (removing IIFE patterns, collapsing nested `andThen`s, dropping intermediate `await`s).
- Core packages centralize result helpers, schemas, shared types.
- Security posture: validate at every external surface. Filter SSRF / network egress where code makes outbound HTTP calls. Secrets from env / config, never source. Map DTOs between persistence and API.

### Knowledge / data-platform repo

- Co-locates `Result`/`ResultAsync`, `Maybe`, `ts-pattern` as three distinct tools with documented separation:
  - `Result` for failable IO and parse paths.
  - `Maybe` for expected absence (cache miss, optional relation, no-match search, polling not-ready-yet). It is `Result<T, None>` with helpers (`fromNullable`, `match`, `compact`, `toResult`).
  - `ts-pattern` for exhaustive branches on owned tagged unions.
- `ResultAsync` chains span ingestion, storage, graph, web layers — boundaries terminate chain via small handler-local helpers.
- Biome is formatter/linter — broader style adapts to Biome rather than forcing ESLint.

### MCP / tool-handler repo

- Tool boundaries use `neverthrow` (or onrails-shaped equivalent) with repo-local `toToolResponseAsync()` (or similar) terminating `ResultAsync` pipelines at handler.
- SDK helpers wrap OpenAPI client responses into `Result` / `ResultAsync`, never expose raw `Response`.
- `ts-pattern` exhaustively matches protocol / API payload discriminators.
- Small handler bodies; logic and validation in `ResultAsync` chains.

### Older functional / reducer-heritage repo

- Looser historical edges: reducers, selectors, action creators, immutable transforms, ad-hoc composition, sometimes via `@re-reduced/react` (Alan's own reducer helper).
- Modern repos supersede with stricter no-`any`, explicit boundary validation, `ResultAsync` pipelines. Older patterns informative, not prescriptive — in doubt, mirror newer repos' shape.

## Refreshing signals

`scripts/derive-signals.sh` scans `package.json` manifests of real repos (deps, devDeps, workspace members, Bun `workspaces.catalog`). Reports actual tool use per category, plus unmapped packages appearing in several repos. Never edits this file or `preferred-tools.md`. Output is evidence: fold in by hand when documented default no longer matches what repos do. No arguments → scans `~/dev`; or pass repo paths.

## Backend vs frontend (cross-repo)

| Layer | Common tools |
| ----- | ------------ |
| Backend HTTP | `Bun.serve()`, Hono. No Express. Elysia only when already present. |
| Backend data | `bun:sqlite`, `Bun.sql`, `Bun.redis`, Drizzle |
| Frontend web | React 19, Vite, TanStack Router/Query/Start, shadcn + Tailwind |
| Frontend TUI | Ink + React, lightweight stores |
| Frontend styling | Tailwind + shadcn first; `@styled-cva/react` for typed variants |
| Lint | Biome OR ESLint+Prettier — match the target repo, never mix |
