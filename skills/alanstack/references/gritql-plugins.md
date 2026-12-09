# GritQL Plugins And Codemods

Two automation tools, two jobs. No codemod when plugin will do; no hand-editing a pattern that recurs across repo.

- **GritQL Biome plugin** — `.grit` rule registered in `biome.json`, runs on every lint (CI, editor, pre-commit). For **quality-bar rule that stays enforced going forward** — pattern must never return.
- **Codemod** — one-off script rewriting repo once. For **mechanical migration**, e.g. renaming API or converting call pattern repo-wide. No enforcement needed after it lands.

## GritQL plugins

Biome repos only (see [preferred-tools.md](preferred-tools.md#lint--format)). Requires Biome with plugin support.

**Config** — register plugin path in `biome.json`:

```json
{
  "plugins": ["./biome/plugins/no-any.grit"]
}
```

Convention: plugin files under `biome/plugins/<rule-name>.grit` in target repo.

**Syntax essentials**:

- Default target language JavaScript; add `language js(typescript);` for TS-specific constructs, or `language css;` / `language json;` for those targets.
- CST-level node matching (not just snippet matching): add `engine biome(1.0)` above language directive.
- `` `code snippet` `` with `$name` captures pattern; `as $binding` names whole match; `where { ... }` attaches conditions and actions.
- `register_diagnostic(span, message, severity, fix_kind)` reports finding. `severity` is `hint | info | warn | error`.
- `$match => \`replacement\`` supplies rewrite. `fix_kind = "safe"` lets `biome check --write` apply automatically; omit or mark `"unsafe"` to require `--write --unsafe`. Rewrite without `fix_kind` defaults to unsafe.
- Most plugins only report (no rewrite). Quality bar easier to flag than auto-fix.

**Working example** (from Biome docs) — enforces quality bar's "no `any`" rule:

```
engine biome(1.0)
language js(typescript)

TsAnyType() as $any where {
    register_diagnostic(
        span = $any,
        message = "Don't use `any`. Use `unknown`, a specific type, or a generic instead.",
        severity = "error"
    )
}
```

**Other quality-bar rules worth prototyping** (syntax unverified — confirm against installed Biome version):

- `Promise<Result<...>>` return types (should be `ResultAsync<T, E>`).
- `throw` inside `*.service.ts` / `*.handler.ts`, outside wrapper call.

Skip GritQL for rules needing real type information (e.g. "is this actually a `Result`?") — Grit matches syntax, not inferred types. Use custom `ts-eslint` rule or code review instead.

Full syntax reference: [biomejs.dev/reference/gritql](https://biomejs.dev/reference/gritql/). Worked examples: [biomejs.dev/recipes/gritql-plugins](https://biomejs.dev/recipes/gritql-plugins/).

## Codemods

Defaults (`ts-morph`, `jscodeshift`): see [preferred-tools.md#codemods](preferred-tools.md#codemods).

One-time rewrite fitting Grit's pattern-match-and-replace model: run `.grit` rule once with `biome check --write --unsafe <path>`, then delete rule unless keeping it as standing rule. Each codemod on a branch. Diff result. Before commit, call the Skill tool with "alanstack-qa" to verify. Repo-wide rewrite needs same proof as hand-written refactor: behavior unchanged.
