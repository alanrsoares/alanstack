---
name: alanstack-test
description: "Write tests in Alan's TypeScript/Bun style: bun:test, ts-expect for types, fast-check for laws, it.each for closed branches, no first-party mocks. Use for 'write a test', new behavior needing coverage, or regression tests."
---

Test at right layer with right tool. No mocks for first-party code.

## Layers

| Layer | Tool | When |
|------|------|------|
| Compile-time types | `ts-expect` (`TypeEqual`, `expectType`) | Public type surface — inferred Ok/Err types, type predicates, alias equality, function-signature shape |
| Runtime laws / invariants | `bun:test` + `fast-check` | Algebraic laws (functor, monad), round-trips, idempotence, commutativity. Any property that holds for a whole space of inputs |
| Runtime closed branches | `bun:test` + `it.each` / `describe.each` | Format/serialisation rules, status mapping, primitive dispatch, falsy-value handling — finite enumerable cases |
| Runtime one-offs | `bun:test` plain `it` | Integration cases that don't generalise, regression tests for a specific bug, scenarios with bespoke setup |

"For all `x : X` …" → `fast-check`. "For each of these N cases …" → `it.each`. Else plain `it`.

## File layout

- `packages/<pkg>/test/<feature>.spec.ts` — runtime specs
- `packages/<pkg>/test/types.spec.ts` — compile-time type assertions (one per package)
- `packages/<pkg>/tsconfig.json` `include` **must** list `test/**/*.ts`. `bun test` transpiles without type-checking; excluding tests from `tsc --noEmit` silently ships broken type assertions.
- Naming: `*.spec.ts` unit, `*.integration.test.ts` integration, `*.smoke.test.ts` smoke. Match package's existing naming.
- No setup file, no `vitest.config`.

## `ts-expect`

`TypeEqual<X, Y>` = **exact equality**, for public type surface where inferred type is the contract. Plain `expectType<T>(value)` = **assignability**, fallback when contextual inference or currying makes exact equality brittle.

```ts
const success = ok(1);
expectType<TypeEqual<typeof success, Result<number, never>>>(true);

// @ts-expect-error — `ok(1)` is Result<number, never>; concat with string is invalid
ok(1).value + "x";
```

`// @ts-expect-error` for negative assertions, always with comment naming constraint.

## `fast-check`

One arbitrary per domain type per package, reused across files:

```ts
const arbResult: fc.Arbitrary<Result<number, string>> = fc.oneof(
  fc.integer().map((n) => ok<number, string>(n)),
  fc.string().map((s) => err<number, string>(s)),
);
```

Properties: algebraic laws, round-trips (`parse` → `serialise` → `parse`), idempotence, `Err`-side commutativity, invariants (length, ordering, schema validity).

Shrunk counterexample → `fc.assert(..., { seed: N })` only while reproducing; remove before merge.

## `it.each` tables

Every row has `label`; name test `"$label"`. Body one assertion if possible; branch only on `expected` shape, not input. `as const` when asserting literal types. Rows needing different setup or assertions → separate tables.

## Round-trip and conformance fixtures

For parser, codec, or any load-and-save path.

- Real samples as fixture files. Test load then save returns input. State byte-for-byte or after normalisation.
- Invalid fixtures each with expected error kind. Rejection for wrong reason must fail test.
- `it.each` over file list, case named by file.
- Add fixture for each bug before fixing it.
- Test that data the editor does not model survives load and save. Unknown attributes = usual loss.
- Grammar has fixed set of forms → add `fast-check` generator; keep fixtures for real-world samples.

## No mocks for first-party code

Function under test in this repo → **don't mock it**. Compose real thing.

Third-party dependency:

- Pure → call for real.
- IO with deterministic alternative (`bun:sqlite` in-memory, `tmpdir`) → real client against alternative.
- IO without one (network, real DB, real LLM) → thin adapter, inject fake. Or mark integration / smoke and gate.

Dependency injection over module-level patching. Repo already uses `mock.module()` → match, minimise scope.

## Coverage discipline

- Behavior change needs test. Compat / shim changes extend that surface's conformance spec (e.g. `packages/result/test/neverthrow-conformance.spec.ts`).
- Regression test names the fix in test name or short comment.

## `*.spec.ts` exceptions

- `any` allowed — biome `noExplicitAny` off for specs (wires `fast-check` arbitraries).
- `_unsafeUnwrap` / `_unsafeUnwrapErr` allowed in tests, blocked elsewhere by `@onrails/eslint-plugin`.
- Test helpers (`makeRow`, `fixture()`, builders) beside spec or in `test/helpers/`. Never ship from `src/`.

Run sequence: call the Skill tool with "alanstack-qa" (typecheck first, so `types.spec.ts` actually checks).

Principles: call the Skill tool with "alanstack".
