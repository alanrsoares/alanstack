# Preferred Tools

Libraries Alan reaches for, by purpose. Sampled from modern TypeScript / Bun projects; legacy and experimental repos excluded.

**Always defer to target repo's `AGENTS.md`, `package.json`, neighboring code.** This file is for greenfield decisions and conflict resolution.

## Format

Each section lists:

- **Default** — use without thinking.
- **Acceptable** — used in specific repos for a reason; keep if present.
- **Avoid** — absent from modern repos; don't add.

## Runtime And Package Manager

- **Default**: Bun (`bun`, `bun run`, `bun test`, `bunx`).
- **Acceptable**: pnpm in monorepos already using it.
- **Avoid**: npm, yarn (except legacy lockfiles you cannot remove).

## HTTP Server

- **Default**: `Bun.serve()` for plain HTTP/services; **Hono** when routing/middleware grows.
- **Acceptable**: **Elysia** where repo already uses it.
- **Avoid**: Express, Koa, Fastify (Fastify only in Svelte projects).

## Validation

- **Default**: **Zod** at every IO boundary (HTTP, RPC, config, CLI args, persisted JSON, tool output).
- **Pair with**: `drizzle-zod` when repo has both Drizzle and Zod.
- **Avoid**: valibot, yup, ajv, typebox.

## Error / Result Model

- **Default**: **`neverthrow`** (`Result` / `ResultAsync`) at service, IO, business, API, DB, tool-handler boundaries. Migrating to **`@onrails/result`** (Alan's tagged-union alternative) where applicable.
- **Lint**: `eslint-plugin-neverthrow` for enforcement under ESLint; `@onrails/eslint-plugin` for onrails-shaped variant.
- **Maybe**: **`@onrails/maybe`** (`Maybe<T> = Result<T, None>`) for expected absence — copy shape only when repo already has it.
- **Avoid**: fp-ts, effect, purify-ts, true-myth. No second result library beside neverthrow/onrails.

## Pattern Matching

- **Default**: **`ts-pattern`** with `.exhaustive()` for owned tagged unions (job status, event type, message role, protocol discriminator).
- **Avoid**: ad-hoc `switch` chains over owned unions; `match-iz` or other alternatives.

## Database / ORM

- **Default**: **Drizzle** (`drizzle-orm` + `drizzle-kit`, optionally `drizzle-zod`).
- **Engine**: `bun:sqlite` for local/embedded; Postgres (`postgres` driver or `@neondatabase/serverless`) for hosted; `@libsql/client` only with Mastra/Turso.
- **Avoid**: Prisma, Kysely, Knex, Mongoose, raw `pg` (use `Bun.sql` or driver-of-record), `mysql2`.

## Cache / KV

- **Default**: none standard across repos. When needed: `Bun.redis` on Bun, else host's platform-native client (Cloudflare KV, Upstash).
- **Avoid**: `ioredis` — no modern repo uses it.

## Logging

- **Default**: **`pino` + `pino-pretty`** for service code.
- **Acceptable**: `console.*` for CLIs, scripts, small Bun.serve handlers.
- **Avoid**: winston, bunyan, consola, debug, signale. No new logging library. Structured logging → `pino`.

## Frontend Framework

- **Default**: **React 19** for web and webviews; **Ink + React** for terminal UIs.
- **Acceptable**: Svelte / SvelteKit, Lit, Lynx — intentional experiments only. Don't propose for new general-purpose project.
- **Avoid**: Vue, Solid, Preact in app code.

## Router

- **Default for new SPAs / Vite apps**: **TanStack Router**.
- **Default for SSR full-stack on Cloudflare**: **TanStack Start**.
- **Acceptable**: **React Router v7** when repo already uses it; **Next.js** App Router for content-first sites.
- **Avoid**: Wouter, Reach Router, `react-router` v6 in new code.

## Server State / Data Fetching

- **Default**: **TanStack Query** (`@tanstack/react-query`).
- **Acceptable**: Vercel AI SDK (`ai` + `@ai-sdk/react`) for chat/streaming UIs.
- **Avoid**: SWR, Apollo, urql, RTK Query, raw fetch in components.

## Client State

- **Default for new web apps**: **`@tanstack/react-store`**.
- **Acceptable**: **`zustand`** in repos already using it; **`unstated-next`** for small per-screen stores (older repos); **`@re-reduced/react`** (Alan's own reducer helper) in older reducer-heritage repos.
- **Avoid**: Redux, MobX, Jotai, Valtio.

## HTTP Client

- **Default**: native `fetch` (Bun + Workers + browser).
- **Acceptable**: **`ky`** for thin wrapper.
- **Avoid**: `axios`, `got` in new code (`got` lingers in a few CLI repos).

## Build Tool

- **Default**: **Vite** for SPA/library frontends; **Bun** for libraries/CLIs shipped via `bun build` or `tsup`.
- **Acceptable**: **`tsup`** for publishable TS libraries.
- **Default for SSR**: **TanStack Start** / **Next.js**, per Router.
- **Avoid**: Webpack, Rollup (direct), Parcel.

## Styling

- **Default**: **Tailwind CSS**.
- **Component variants**: **`@styled-cva/react`** (Alan's own wrapper) for typed variant-driven components, with **`@styled-cva/biome-plugin`** when repo lints with Biome. Fallback **`class-variance-authority` + `clsx` + `tailwind-merge`** (`cn` pattern) when `@styled-cva/react` absent.
- **Animations**: `tw-animate-css` in new shadcn projects; `tailwindcss-animate` in older ones (never mix in same repo).
- **Acceptable**: `daisyui` for quick prototypes; `@pandacss/dev` only where already present.
- **Avoid**: `styled-components`, `@emotion/*`, `vanilla-extract`, `unocss`.

## UI Component Library

- **Default**: **shadcn/ui** (`components.json` + `@radix-ui/*` primitives + `lucide-react` icons + `sonner` toasts + `vaul` drawer + `cmdk` command palette + `next-themes`).
- **Acceptable**: **`@base-ui/react`** primitives where project moved to Base UI.
- **Avoid**: MUI, Chakra, Ant Design, Mantine, NextUI.

## Forms

- **Default for new code**: **`@tanstack/react-form`**.
- **Acceptable**: **`react-hook-form` + `@hookform/resolvers/zod`** in older repos — keep if present.
- **Avoid**: Formik.

## Testing

- **Default for Bun packages**: **`bun:test`** (no dep; `@types/bun` provides types).
- **Default for non-Bun frontends**: **`vitest`** (+ `@testing-library/react`, `happy-dom`).
- **Property-based**: **`fast-check`** for algebraic laws, invariants, round-trip properties.
- **Compile-time type tests**: **`ts-expect`** (`expectType` / `TypeEqual`).
- **End-to-end**: **Playwright** when repo already has it.
- **Avoid**: Jest (except Expo's `jest-expo`), Mocha, Cypress.

## Lint / Format

- **Default**: **Biome** (`@biomejs/biome`) — all new repos, including monorepos with shared config. Over ESLint + Prettier whenever no existing repo to defer to.
- **Acceptable**: **ESLint** + **Prettier** + `@ianvs/prettier-plugin-sort-imports` + `prettier-plugin-tailwindcss` only when repo needs ESLint-only plugin Biome lacks, or already has one.
- **Do not switch** existing ESLint repo to Biome, or Biome to ESLint, unless task is that migration. Default applies to greenfield only.
- **Custom rules**: **GritQL Biome plugin** (`.grit` file registered in `biome.json`) over hand-rolled ESLint plugin, for any repo-specific rule to keep enforced. See [gritql-plugins.md](gritql-plugins.md).
- **Acceptable extras**: `knip` for dead-code detection; `husky` + `lint-staged` for pre-commit; `pretty-quick` as `lint-staged` alternative in Prettier-only repos.

## TypeScript Config

- **Default base**: `@tsconfig/strictest` in libraries and shared packages.
- **Rule**: strict TypeScript, no casual `any`, no unused symbols, no one-off rule disables without documented local reason.

## Desktop / Mobile Shell

- **Desktop default**: **Electrobun** + typed RPC to Bun-side data/service layer.
- **Acceptable**: **Tauri** only for non-Bun host integrations.
- **Mobile**: **Expo / React Native** only when mobile is stated goal.
- **Avoid**: Electron.

## AI SDKs

- **Agent framework**: **Mastra** (`@mastra/*`) for agentic systems.
- **Chat / streaming UIs**: **Vercel AI SDK** (`ai`, `@ai-sdk/react`).
- **Local inference**: **`ollama`** + matching `ollama-ai-provider-v2` adapter.
- **Model routing**: **`@openrouter/sdk`**; **`workers-ai-provider`** on Cloudflare.
- **Avoid**: direct `openai` / `@anthropic-ai/sdk` calls in app code — route via Vercel AI SDK or Mastra. `langchain` not in use.

## MCP

- **Default**: **`@modelcontextprotocol/sdk`** for servers and clients. Newer repos moving to split **`@modelcontextprotocol/client`** / **`@modelcontextprotocol/server`** v2 packages — match whichever repo has.
- **Acceptable**: **`@mastra/mcp`** when already inside Mastra agent.
- **Pattern**: terminate `ResultAsync` pipelines at MCP handler with repo-local `toToolResponseAsync()` helper.

## Codemods

- **Default**: **`ts-morph`** for one-off, programmatic, repo-wide TypeScript rewrites (renames, signature changes, import rewrites) — full type information, imperative API.
- **Acceptable**: **`jscodeshift`** only when repo already has other codemods on it.
- **Acceptable**: one-time GritQL rewrite (`biome check --write --unsafe`) when change fits Grit's pattern-match-and-replace model. See [gritql-plugins.md](gritql-plugins.md).
- Always on a branch. Diff result. Full verification before commit. Codemod = refactor at repo scale.

## Codegen And SDKs

- **OpenAPI → TS types**: **`openapi-typescript`**.
- **OpenAPI → client**: **`@hey-api/openapi-ts`**.
- **Rule**: regenerate via repo's existing scripts; generated SDK packages stay thin wrappers around generated types.

## Utility Belt

- **Dates**: **`date-fns`** (everywhere a date appears).
- **Functional helpers**: **`rambda`** when tiny FP utility helps; native + small named helpers first. Never `ramda` (legacy).
- **Shell scripting**: **`zx`** (Bun-compatible) for ad-hoc scripts; **`Bun.$`** for Bun-only.
- **CLI prompts/parsing**: **`commander`** for arg parsing; **`@clack/prompts`** for interactive prompts (supersedes `inquirer` — no sampled repo still uses it).
- **HTML scraping**: **`cheerio`** when scraping truly needed.
- **GitHub API**: **`@octokit/rest`**.
- **Animation**: **`framer-motion` / `motion`** only when motion actually required; not for static UIs.
- **Web3**: **`@solana/web3.js` + wallet-adapter + anchor** for Solana; **`viem` + `wagmi`** for EVM.

## Hosting / Platform

- **Default for full-stack**: **Cloudflare Workers** (Wrangler) with **TanStack Start** or **Hono**.
- **Acceptable**: **Vercel** for Next.js content sites; self-hosted Bun for services and MCP servers.

## Strong Defaults (Cross-Cutting)

Recurring "modern Alan stack" fingerprint:

```
Bun + Biome + neverthrow + Zod + ts-pattern + Drizzle + TanStack (Router/Query/Form/Store) + shadcn + Tailwind + @styled-cva/react + Vite + bun:test
```

In doubt and no `AGENTS.md` to defer to → assemble this stack.

## Categories With No Standard Default

No recurring choice across sampled repos. Decide deliberately; document in target repo's `AGENTS.md`:

- Cache / KV beyond `Bun.redis`
- Background job queue
- Email transport
- Object storage SDKs
- Telemetry / tracing (OTEL)
- Feature flags
