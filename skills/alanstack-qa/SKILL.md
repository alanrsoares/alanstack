---
name: alanstack-qa
description: "Verify a change with the repo's own scripts: lint + typecheck + smallest relevant tests, broadened for shared behavior. Use for 'verify', or when coding work needs proof before commit or PR."
---

Prove change does what it should. Run repo's own scripts. Report what ran, failed, changed.

## Operating loop

1. **Scope.** Changed files and owning package(s).
2. **Read scripts.** `package.json` at root and each touched package. Use actual `typecheck` / `lint` / `test` / `check` names; never invent commands.
3. **Narrowest suite first.** One package: `bun run --filter <pkg> typecheck && bun run --filter <pkg> lint && bun test <pkg-path>`.
4. **Broaden when needed** (table below) → root `bun check` (or equivalent).
5. **Report** pass/fail per step with test counts. No "working" claim without evidence.

## Keep output out of context

- Long run → log file: `bun run check > <scratch>/check.log 2>&1; echo exit=$?`, then `grep -nE 'error|✗|×|FAIL' <scratch>/check.log | head`.
- Stop at first stack frame under `node_modules`.
- Agents set `LEFTHOOK_OUTPUT=summary,failure` (in `~/.claude/settings.json` `env`) so git hooks print only failing jobs.

## What "verify" means by change type

| Change | Minimum | Broaden when |
|---|---|---|
| One file in one package | `tsc --noEmit` for that package + targeted `*.spec.ts` | spec didn't exist before — add one first |
| Multiple files, one package | package `check` script (typecheck + lint + test) | any file re-exported from the package |
| Multiple packages | root `check` script | always |
| Public API of a published package | root check + a downstream consumer's typecheck if reachable locally | always |
| `package.json` deps / lockfile | `bun install && bun check` from root | always |
| Generated client (OpenAPI, proto) | regen via existing script, then root check | always |
| DB schema / Drizzle migration | run migration locally + the package's integration tests + targeted handler smoke | always |
| Bun.serve / Hono route | start the dev server, call the route, check the response shape. **Do not** claim done from typecheck alone | always |
| Frontend visible behavior | start dev server, exercise the path in the browser, screenshot when relevant — typecheck/tests do not prove UX | always |

## Repo-specific patterns

| Repo shape | Verify command |
|---|---|
| `check` script calls `fanout` | `fanout --since <base>` for a scoped change; `bun run check` for a shared one |
| Python sidecar (FastAPI / inference / ML) | run Bun checks AND `uv run pytest` / `pytest` in the Python package |
| Frontend that already uses vitest | `bun run --filter <pkg> test` (vitest under the hood) |
| E2E | `bun run --filter <pkg> test:e2e` or Playwright — only when the change is user-facing |

## Reporting

```
qa: @onrails/result
  typecheck: ✗ src/compat/neverthrow.ts(259,36): TS2322 Result<unknown, unknown> not assignable to Result<T, unknown>
  lint:      not run (typecheck failed)
  test:      not run
verdict: needs fix in src/compat/neverthrow.ts:259
```

Green step format: `test: ✓ 44 passed, 0 failed, 10 spec files (18ms)`. Green run → `verdict: ready`.

Needed manual UI / server check not run → **say so explicitly**; cannot claim done.

## Never

- Never skip lint to shorten output.
- Never use `--no-verify`, `--no-gpg-sign`, or any hook-skipping flag unless user explicitly asked.
- Never run destructive scripts (`db:wipe`, `clean`, `reset`) as verification.

Principles: call the Skill tool with "alanstack".
