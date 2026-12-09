# Rust Code Taste Reference

Apply these patterns when shaping Rust crate facades, module boundaries, builders, traits, errors, and tests.

## Visibility Matrix & Facade Discipline

Choose the narrowest visibility that matches real ownership:

| Visibility | Use For |
|---|---|
| `mod foo;` | Private implementation module; invisible outside parent. |
| `pub(super)` | Helper shared only with the immediate parent module. |
| `pub(crate)` | Internal wiring shared across sibling modules inside the crate. |
| `pub use foo::Bar;` | Curated facade symbol re-exported at the crate or subsystem root. |
| `pub mod foo;` | Intentional public namespace whose sub-items form a stable API surface. |

- Add `#![warn(unreachable_pub)]` at the crate root so `pub` items trapped inside private modules are flagged instead of misleading readers about what is actually exported.
- Prefer explicit named re-exports (`pub use inner::{Client, Config};`) over glob re-exports (`pub use inner::*;`). Named re-exports make the public API auditable in one file and prevent new internal helpers from leaking into semver.

## Builder Ergonomics & Future-Proofing

- **Consuming `self -> Self` builders**: Default choice for fluent one-shot construction (`ClientBuilder::new().timeout(d).build()`).
- **`&mut self -> &mut Self` builders**: Prefer when callers configure options conditionally across `if`/`for` branches without rebinding (the `std::process::Command` pattern).
- **`bon` derive macro**: Adopt when a struct has many optional fields and compile-time type-state validation pays for the proc-macro; skip for small 2–4 field configs.
- Mark pure constructors, builders, and value-returning combinators `#[must_use]` so accidentally discarded values fail at compile time.
- Mark public config/options structs and extensible enums `#[non_exhaustive]` when future minor releases may add fields or variants; pair with `Default` (or `new()` + `Default`) so callers construct valid baselines cleanly.

## Generics vs. Concrete Types

- **Avoid the BurntSushi / matklad `impl Into<T>` trap**: Accepting `impl Into<String>` or `impl AsRef<Path>` everywhere degrades type inference (especially with literals, `.into()`, and closures), clutters rustdoc signatures, and multiplies monomorphized codegen. Prefer concrete `&str`, `&Path`, or owned `String`/`PathBuf` unless polymorphism genuinely removes repetitive caller conversions.
- **Monomorphization guard**: When a public function legitimately accepts a generic (`pub fn open(path: impl AsRef<Path>) -> Result<File>`), delegate immediately to a non-generic private inner function (`fn open_inner(path: &Path) -> Result<File>`). Only the one-line conversion shim is monomorphized per caller type.

## Trait & Layer Composition

- **Backend + Layer split**: Separate the core capability trait from cross-cutting middleware (`FsBackend` + `FsLayer`, as in `tower` and `opendal`). Logging, metrics, caching, retries, and path confinement compose cleanly as layers instead of boolean flags inside one monolithic struct.
- **`IntoFuture` for fluent operations**: Implement `IntoFuture` on operation builders so callers write `client.read(path).range(0..1024).await?` without a redundant `.send().await?`.
- **Pull-based `accept().await -> Result<T, E>` and `recv().await -> Result<Option<T>, E>` over `Option<...>`**: Returning a typed `Result` on both `accept()` and streaming `recv()` preserves backpressure, keeps channel plumbing private, and never collapses transport, decode, timeout, and clean-close outcomes into `None`. Avoid one-shot `take_*() -> Option<...>` accessors on public session handles.

## Error Design

- **Scoped `#[non_exhaustive]` enum** (via `thiserror`): Best for focused libraries where callers match on specific failure variants (`NotFound`, `PermissionDenied`, `InvalidInput`) and inspect `#[source]` chains.
- **Opaque `Error` + `#[non_exhaustive]` `ErrorKind`**: Best for wide facades or multi-backend SDKs (`std::io::Error` / `opendal::Error` style) where exposing underlying dependency error types would break semver. Provide `.kind()`, `.is_retryable()`, and structured context without leaking internal crates.

## Test Stratification

| Layer | Location | Purpose |
|---|---|---|
| White-box unit tests | `src/**/mod.rs` (`#[cfg(test)]`) | Verify internal invariants, parsers, and state transitions directly. |
| Black-box integration tests | `tests/<subsystem>.rs` | Split by subsystem (<300–400 lines/file, e.g., `tests/handshake.rs`, `tests/flow_control.rs`) rather than one flat `tests/integration.rs`. Always `.await` and assert spawned-task `JoinHandle`s instead of discarding them with `let _ = ...`. |
| API contract tests | `tests/api_contracts.rs` | Compile-time assertions for `Send + Sync + Unpin`, trait-object safety, and public re-export stability. |
| Doctests | Crate root / `README.md` (`#![doc = include_str!("../README.md")]`) | Guarantee public examples stay compiling against the real facade (`cargo test --doc`). |
