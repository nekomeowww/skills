---
name: imitate-code-taste
description: >-
  Shape API design, module encapsulation, idiomatic style, and test
  stratification to match high-craft language conventions. Use when improving
  public surfaces, refactoring module boundaries, raising code readability, or
  invoking /imitate-code-taste.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# Imitate Code Taste

Code taste is structural, not cosmetic: narrow public surfaces, explicit ownership, composable seams, and stratified tests make a codebase legible to humans and agents alike. Design the public boundary first so refactoring simplifies callers instead of churning them.

## Workflow

### 1. Audit public surface vs. internal implementation

Map every exported symbol in the target package or crate—types, functions, traits/interfaces, re-exports, and error variants—against actual external callers and tests. Look for:

- Internal helpers or dependency types accidentally exposed at the boundary.
- Wide visibility (`pub`, exported structs/fields, wildcard re-exports) where narrower scope fits.
- Scattered `switch`/branching logic that belongs behind a trait or provider interface.
- Monolithic modules mixing I/O control flow with pure data/validation logic.

**Done when:** Every exported symbol is classified as intentional public API, accidental leak (narrow visibility), or candidate for facade/interface consolidation.

### 2. Load the language taste reference

Read the matching guide before designing changes:

- When working in Rust, read [`references/rust.md`](references/rust.md).
- When working in Go, read [`references/go.md`](references/go.md).
- When working in TypeScript, read [`references/typescript.md`](references/typescript.md).

**Done when:** The matching language reference is loaded and every rule applicable to the target module is noted.

### 3. Draft a concrete API & module blueprint before editing

Write a concise blueprint before modifying code. Drafting first catches leaky types and awkward ergonomics while changes are still cheap. Cover all six items:

1. **Facade & module tree**: Public entry point vs. private internal modules and visibility levels.
2. **Traits / interfaces / layers**: Seams separating core capabilities from cross-cutting middleware or backend providers.
3. **Builders, options & defaults**: Ergonomic construction, required vs. optional parameters, and sensible defaults.
4. **Error taxonomy**: Scoped recoverable error variants vs. opaque facade errors, plus cause chaining.
5. **Control flow vs. pure logic**: Where I/O orchestration ends and pure testable helpers begin.
6. **Test stratification**: White-box unit tests for invariants vs. black-box contract tests against the public API.

**Done when:** The blueprint specifies exact visibility boundaries, public signatures, error types, and test placement, resolving every leak identified in Step 1.

### 4. Apply cleanly and verify

Implement the blueprint in small, coherent edits. Keep behavior preserved unless the blueprint explicitly fixes an API contract bug. Run the language's compiler, strict linter, formatter, unit tests, integration/contract tests, and doctests/typechecks.

**Done when:** All refactored modules match the blueprint and the compiler, strict linter, unit/contract tests, and doctests pass with zero new warnings.

### 5. Capture recurring smells for compounding polish

Distill any repeatable structural smell or convention uncovered during the refactor so future changes enforce it automatically:

- Propose or update an `alint` rule when the pattern is statically checkable (for example: glob re-exports, `init()` side effects, deep imports bypassing package barrels).
- When running inside a `polish-repo` pass, log reusable taste lessons in `.agents/polish-repo/` (the RSI journal) so later iterations build on them instead of rediscovering the same boundary issues.

**Done when:** Every repeatable smell is recorded as an `alint` rule candidate or `.agents/polish-repo/` journal entry, or you explicitly state that no generalizable smell emerged.
