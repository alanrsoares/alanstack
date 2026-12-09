---
name: alanstack-commit
description: "Write Conventional Commits per Alan's rules: required scope, subject ≤50 chars, imperative mood, body only when why is non-obvious, no AI attribution or emoji. Use for 'commit', staging changes, or after coding work that needs a commit message."
---

Conventional Commits, scope required. Why over what.

## Rules

**Subject:** `<type>(<scope>): <imperative summary>`
- **Scope always.**
- Imperative present: `add`, not `added`.
- ≤ 50 chars total. No period.
- Lowercase after colon, except proper nouns, paths, identifiers.
- `style` is rare in Biome repos; `chore` = anything not user-observable.

**Scope, by preference:**
1. Touched package shortname: `result`, `codemod`, `eslint-plugin`, `core`, `storage`, `agent-tools`, `dashboard`, `mcp-server`
2. Repo-wide infra: `repo`, `deps`, `ci`, `docs`
3. Feature/domain area (cross-package change): `auth`, `ingestion`, `graph`, `chat`

Repo `commitlint.config.cjs` defines `scope-enum` → use only those scopes.

**Body:** only when "why" not obvious from diff. Hard-wrap ≤ 100 cols (or per repo commitlint). Issues: `Refs #123` or `Closes #123`.

**Footer:** `BREAKING CHANGE: <what now breaks + migration>` when applicable. **Never** `Co-Authored-By: <bot>`, `🤖 Generated with …`, or any tool/agent attribution.

## Never include

- Emoji (unless commitlint requires `gitmoji`).
- "WIP" — squash first.
- Vague "address review comments" / "fix tests". Be specific: `fix(result): widen andThen accept Result|ResultAsync returns`.
- Marketing words: "powerful", "robust", "comprehensive".

## Example

```
fix(codemod): rewrite dynamic import() specifiers

Regex previously only matched static `from "x"` and `import "x"` lines.
Bun-style `await import("x")` is the actual call site in lazy-loaded
package entrypoints.
```

## Multi-package change

One logical change across packages → one commit per package (`feat(result): …`, `feat(codemod): …`). Easier revert; release-please bumps per package. Unrelated changes → separate commits.

## Workflow

1. `git config user.email`. Personal public repo → personal address, not work. Set per repo, not `--global`.
2. Read `git diff --staged`, not memory.
3. **Never** `--no-verify`, `--no-gpg-sign`, or `-c commit.gpgsign=false` unless user explicitly asked.

Principles: call the Skill tool with "alanstack".
