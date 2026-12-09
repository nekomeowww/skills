# Benchmark: `polish-repo` / `polish-repo-auto` (Iteration 1)

Paired `with_skill` vs `without_skill` evaluation on an identical pre-refactor Rust crate snapshot (`boxide-rbep` + `boxide-exec` ported directly from an internal codebase), graded by 8 objective assertions and an independent 6-rule `alint` suite (`modal-qwen4/qwen/qwen4-35b-a3b`, `--rule-concurrency 32 --no-cache`).

| Metric | `without_skill` | `with_skill` | Delta |
|---|---:|---:|---:|
| Assertion pass rate | **12.5%** (1/8) | **75.0%** (6/8) | **+62.5%** |
| External `alint` diagnostics (6 rules) | 11 | **7** | **-4 (-36%)** |
| Facade-visibility diagnostics | 6 | **0** | **-6 (100% fixed)** |
| Module-cohesion diagnostics | 1 | **0** | **-1 (100% fixed)** |
| Calibrated `.alint/` rules + fixtures added | 0 | **3 rules + 6 fixtures** | +3 rules |
| Compile-time `Send + Sync` contract test | No | **Yes** (`tests/api_contracts.rs`) | Pass |
| RSI journal entries (`.agents/polish-repo/`) | 0 | **3** | +3 entries |
| `--release` benchmark verification | No | **Yes** (-9.9% RTT, 0 regression) | Pass |

## Iteration 2 Refinements Applied from Eval Findings
1. **`imitate-code-taste/references/rust.md`**: Explicitly required `Result<Option<T>, Error>` on streaming `recv()` and symmetric `accept().await -> Result<T, Error>` instead of `Option`-returning `take_*()` / `recv()`.
2. **`imitate-code-taste/references/rust.md`**: Explicitly required splitting `tests/` by subsystem (<300–400 lines/file) and awaiting/asserting background `JoinHandle`s in tests so spawned-task panics are never silently discarded.
