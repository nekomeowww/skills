# TypeScript Code Taste Reference

Apply these patterns when shaping TypeScript package barrels, domain types, options, error handling, and Vitest suites.

## Clean Package Barrel vs. Internal Modules

- Maintain `src/index.ts` as a curated, explicit public barrel using named exports (`export { Client, type ClientOptions } from "./client.js"`).
- Avoid `export *` across internal modules: wildcard barrels leak internal helpers into the public API, obscure breaking changes, and hurt tree-shaking.
- Group implementation files by feature/domain (`src/<feature>/` or `src/internal/`) and enforce encapsulation through `package.json` `"exports"` so downstream consumers cannot deep-import private modules.
- Separate value exports from `type` exports (`export type { ... }`) so `isolatedModules` / `verbatimModuleSyntax` builds stay clean and predictable.

## Discriminated Unions & Narrow Interfaces

- Model state machines, events, and protocol payloads as tagged discriminated unions (`{ kind: "pending" } | { kind: "ready"; value: T } | { kind: "failed"; error: DomainError }`) rather than flat objects full of optional booleans and nullable fields.
- Enforce exhaustiveness in `switch` statements with an `assertNever(x: never): never` helper so adding a new variant fails at compile time everywhere it must be handled.
- Accept narrow structural interfaces in parameters (only the fields/methods the function actually reads, marked `readonly`) and return concrete, well-named types.
- Use `unknown` instead of `any` at untrusted boundaries (JSON, env vars, IPC) and narrow once through a type guard or schema validator before entering core logic.

## Zero-Dep & Type-Safe Options

- Use plain `readonly` options objects with a single normalization function (`resolveOptions(input?: ClientOptions): ResolvedClientOptions`) so defaults live in one place rather than scattered `??` fallbacks.
- Use `satisfies` on lookup tables and constant configs to validate shape without widening literal keys or values.
- Prefer modern runtime primitives (`AbortSignal.timeout`, `structuredClone`, `Object.hasOwn`, `URL`, `Array.prototype.at`) over utility packages for basic tasks.

## Explicit Error Propagation

- Define typed error subclasses (`class StorageError extends Error`) with a stable `readonly code` string literal union and ES2022 `{ cause }` chaining so callers can branch reliably without parsing message strings.
- Never swallow errors silently in empty `catch {}` blocks; either handle a specific known error code or rethrow with added context.
- For expected, recoverable control-flow failures (validation, parsing, cache misses), prefer a lightweight discriminated `Result<T, E>` union (`{ ok: true; value: T } | { ok: false; error: E }`); reserve `throw` for unexpected or unrecoverable failures.

## Vitest Unit vs. Contract Tests

| Layer | Location | Purpose |
|---|---|---|
| White-box unit tests | Colocated `src/**/*.test.ts` | Fast tests for pure logic, state transitions, option normalization, and edge cases. |
| Black-box contract tests | Top-level `tests/*.contract.test.ts` | Import strictly from the package barrel (`../src/index.js` or package self-reference) to validate public ergonomics, runtime contracts, and exports. |
| Type contract tests | `*.test-d.ts` or `expectTypeOf` in Vitest | Pin public generic inference, discriminated-union narrowing, and `readonly` invariants against regressions. |
