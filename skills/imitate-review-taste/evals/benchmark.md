# `imitate-review-taste` A/B Benchmark (Iteration 1)

- **Eval**: `rc-pr-review-mining` (5 recent Go PRs with human review threads: #167, #195, #199, #225, #241)
- **Alint Model**: `modal-qwen4/qwen/qwen4-35b-a3b` (`--rule-concurrency 32 --no-cache`)
- **Setup**: Paired isolated git worktrees at the same `HEAD` (`85dc32bd`), identical prompt; only the treatment arm had `imitate-review-taste` loaded.

## Results Summary

| Metric | `without_skill` (Baseline) | `with_skill` (`imitate-review-taste`) | Delta |
|---|---:|---:|---:|
| Rubric Pass Rate | **62.5%** (5/8) | **87.5%** (7/8) | **+25.0%** |
| Uncovered Semantic Themes Captured | 3 / 5 | **5 / 5** | **+2** |
| Wasted LLM Rules on Deterministic Checks | 1 (`package foo_test`) | **0** (routed to `AGENTS.md`) | **-1** |
| Calibration Recall (`before` snapshots) | 100% (8/8) | **100%** (6/6) | 0 |
| Calibration FPR (`after` + untouched `HEAD`) | 0% (0/63) | **0%** (0/75) | 0 |
| Calibration Precision | 100% (8/8) | **100%** (9/9, incl. 3 bonus real TPs) | 0 |
| Held-out Generalization (6 untouched files) | — | **0 FP** on 4/5 rules; **2 real TPs + 1 strict note** on `external-provenance` | — |

## Key Findings

1. **Theme coverage & routing**: `with_skill` used `scripts/fetch-pr-reviews.sh` cleanly, captured all 5 uncovered semantic themes (`external-provenance`, `path-join`, `standard-paths-and-matching`, `explicit-variant-dispatch`, `shared-format-ownership`), and routed deterministic preferences (`package foo`, `make(map[K]V)`, `lo.Reduce`) to `AGENTS.md`. `without_skill` missed `path-join` and `shared-format-ownership`, and burned an LLM rule on deterministic `package foo_test`.
2. **Held-out generalization & actionable fix guidance**: Running the 5 `with_skill` rules on 6 untouched sibling files (`deno.go`, `zig.go`, `proto.go`, `gleam.go`, `python.go`, `node.go`) produced **0 false positives** across 4/5 rules and flagged 3 missing constant-site provenance citations in `deno.go:21` (`.deno-version`), `zig.go:20` (`.zig-version`), and `proto.go:22` (`.prototools`), each with line-accurate `evidence.suggestion` matching neighboring `Source:` permalink conventions.
3. **Refinements fed back into `SKILL.md`**:
   - Explicitly prefer `builtInAgent = "basic-structured"` for fast 35B MoE models (avoids `basic-coding-agent` stalls).
   - Explicitly require persisting compact `bad-*` / `good-*` calibration fixtures under `.alint/<domain>/<rule>/fixtures/` rather than only calibrating against ephemeral `/tmp/` snapshots.
   - Add a held-out untouched-file generalization check after snapshot calibration to tune boundary strictness before merging.
