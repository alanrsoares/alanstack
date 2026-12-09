---
name: alanstack-refactor
description: "Apply Alan's canonical TypeScript refactors: Promise<Result> → ResultAsync, switch → ts-pattern, null checks → Maybe, throws → Result, untyped IO → Zod. Use for 'refactor this', 'tighten this', or a review's refactor move."
---

Apply canonical refactors. One move per change: no `ts-pattern` migration mixed with `Maybe` introduction. No drive-by cleanup or formatting churn. Repo conventions override these defaults.

## Canonical moves

### Promise<Result<T, E>> → ResultAsync<T, E>

```diff
- async function fetchUser(id: string): Promise<Result<User, ApiError>> {
-   const res = await api.get(`/users/${id}`);
-   if (!res.ok) return err({ kind: "http", status: res.status });
-   return ok(await res.json());
- }
+ function fetchUser(id: string): ResultAsync<User, ApiError> {
+   return ResultAsync.fromPromise(api.get(`/users/${id}`), toApiError)
+     .andThen((res) =>
+       res.ok
+         ? ResultAsync.fromSafePromise(res.json())
+         : errAsync({ kind: "http" as const, status: res.status }),
+     );
+ }
```

Callers chain `.andThen` / `.map` / `.mapErr`. No `await` until boundary.

### switch / if-chain over owned union → ts-pattern .exhaustive()

```diff
- switch (event.type) {
-   case "message":   return renderMessage(event);
-   case "tool-call": return renderToolCall(event);
-   default: throw new Error(`unhandled: ${event.type}`);
- }
+ return match(event)
+   .with({ type: "message" },   renderMessage)
+   .with({ type: "tool-call" }, renderToolCall)
+   .exhaustive();
```

### Repeated null checks → Maybe<T>

```diff
- const row = await db.query(...);
- if (row == null) return null;
- if (row.deleted) return null;
- return mapRow(row);
+ return Maybe.fromNullable(await db.query(...))
+   .andThen((row) => row.deleted ? Maybe.none() : Maybe.some(row))
+   .match({ some: mapRow, none: () => null });
```

Absence becomes failure at next boundary:

```diff
- if (row == null) throw new NotFoundError(id);
+ return Maybe.toResult(Maybe.fromNullable(row), () => new NotFoundError(id));
```

### Throws in business logic → boundary-wrapped Result

Throws **only** inside the wrapper that produces a Result.

```diff
- export function parseConfig(raw: string): Config {
-   const data = JSON.parse(raw); // throws on bad input
-   if (!data.url) throw new Error("missing url");
-   return data as Config;
- }
+ export function parseConfig(raw: string): Result<Config, ConfigError> {
+   return Result.fromThrowable((s: string): unknown => JSON.parse(s), () => ({ kind: "json" as const }))(raw)
+     .andThen((data) => {
+       const parsed = ConfigSchema.safeParse(data);
+       return parsed.success ? ok(parsed.data) : err({ kind: "schema" as const });
+     });
+ }
```

Schema types `parsed.data`. No cast.

### Other moves

- **Untyped IO → Zod `safeParse` at boundary.** Every external surface: HTTP body, RPC payload, DB row → API mapping, file read, `process.env`, CLI arg.
- **Inline object type → named `type`** when shape repeats or sits in public signature. Single private call site is fine inline.
- **IIFE / immediate curried call → named helper** or intermediate value.
- **switch chain → `Record<Command, () => …>` dispatch table** when every key known and each branch is a call. Matching on shape or need exhaustiveness → `ts-pattern`.

## Never

- Never convert `Maybe.none()` to a throw. Absence is failure → convert to `Result` first.
- No `Maybe` for one isolated `??` fallback.
- No `ts-pattern` for `if (x == null)`, two-branch booleans, guard clauses.
- Never replace a `class` with methods by tagged union when repo's other domain classes are also classes.
- Never `await` a `ResultAsync` only to re-wrap. Chain `.andThen` to outermost boundary.

## Scaling beyond hand-editing

Move recurs in more than a few files → call the Skill tool with "alanstack", read its gritql-plugins reference. Same verification bar.

## Verification

Pure refactor: prove behavior unchanged with existing suite. No test covers path → first add `.spec.ts` for before-state, then refactor. Run sequence: call the Skill tool with "alanstack-qa".

Principles: call the Skill tool with "alanstack".
