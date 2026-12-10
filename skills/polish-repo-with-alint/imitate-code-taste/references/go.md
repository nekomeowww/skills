# Go Code Taste Reference

Apply these patterns when shaping Go repository layout, package boundaries, interfaces, configuration, concurrency, and verification.

## Vertical Component Layout

Organize packages around cohesive vertical components rather than horizontal technical layers (`models/`, `utils/`, `helpers/`):

- `cmd/<binary>/`: Thin entry point—flag/env parsing, wiring, signal handling, and graceful shutdown. Keep domain logic out of `cmd/`.
- `internal/<component>/`: Vertical slice owning its state, behavior, and tests. Keeps coupling local and prevents accidental external imports.
- `apis/`: Pure data schemas, wire/CRD types, and validation with zero I/O or runtime dependencies.
- `pkg/`: Strictly reusable external-facing packages with zero imports from `internal/`. If a package is only used inside this repo, keep it in `internal/`.

## Control Flow vs. Pure Data/Validation Split

Separate I/O orchestration (contexts, retries, network/disk calls, locks, state transitions) from pure computation (normalization, diffing, planning, validation).

- Pure functions take plain values and return values/errors—making them trivial to test with table-driven tests and `google/go-cmp` without mocks.
- Orchestrators read like a short, linear script calling pure helpers and narrow I/O boundaries.

## Provider Interfaces Over Scattered `switch`

When multiple files branch on a mode/backend enum (`switch cfg.Backend { case "s3": ... case "local": ... }`), replace the scattered switches with a small consumer-defined `Provider` interface (1–4 methods):

- Define the interface in the consuming package, not alongside the single concrete implementation.
- Select and wire the concrete provider once at construction time (`cmd/` or top-level factory).
- Keep concrete implementations small and self-contained so adding a new backend touches one wiring site instead of five files.

## Configuration via `options_<feature>.go` (No `init()`)

- Group typed option structs (`Complete()` / `Validate()`) or functional options (`WithTimeout`, `WithLogger`) per feature in `options_<feature>.go`.
- Avoid `init()` side effects and package-level mutable globals. Explicit constructor wiring makes startup order obvious, eliminates hidden coupling, and allows tests to run safely under `t.Parallel()`.

## Concurrency & Deterministic Testing

- **Structured concurrency**: Prefer `sourcegraph/conc` (for bounded pools and panic propagation) or `sync.WaitGroup.Go` / `errgroup` over fire-and-forget goroutines. Every spawned goroutine needs a clear owner and shutdown path.
- **Leak detection**: Wire `go.uber.org/goleak` (`goleak.VerifyTestMain(m)`) into concurrency-heavy packages so leaked workers or unclosed tickers fail CI immediately.
- **Deterministic virtual time**: Use `testing/synctest` (Go 1.25+) to test timers, backoffs, and concurrent state machines deterministically instead of `time.Sleep`.

## Quantitative Friction Metrics & High-Signal Linting

Measure structural health before and after refactoring rather than relying on intuition alone:

| Tool | Signal | Target Action |
|---|---|---|
| `gocognit` | Cognitive complexity per function. | Decompose functions exceeding 15–20 by extracting pure helpers or early returns. |
| `goda` | Package dependency graph (`goda graph`, `goda weight`). | Prune bloated transitive imports and untangle bidirectional/hub packages. |
| `callgraph` (`x/tools`) | Actual cross-package call paths. | Catch unexpected reach-throughs across component boundaries. |
| `go-arch-lint` | Architecture dependency rules. | Enforce directional arrows (`cmd` -> `internal` -> `apis`; `pkg` never imports `internal`). |

High-signal `golangci-lint` linters to enable:
`govet`, `staticcheck`, `errcheck`, `errorlint`, `exhaustive`, `gocognit`, `gosec`, `nilerr`, `noctx`, `revive`, `unconvert`, `wrapcheck` (at package boundaries), and `modernize`.
