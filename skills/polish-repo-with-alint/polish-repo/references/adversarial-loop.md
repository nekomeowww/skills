# Adversarial `alint` Calibration Loop

A controlled A/B worktree protocol that tests whether `alint` rules actually guide an agent to clean, regression-free code without human hints.

## Worktree Setup

Create two isolated git worktrees from the exact same base commit so both arms start from identical code and leave the primary working tree untouched:

```bash
git worktree add ../cal-control -b cal/control <base-sha>
git worktree add ../cal-blind   -b cal/blind   <base-sha>
```

- **Control arm (`../cal-control`)**: Apply direct review feedback without running `alint`. Run the full test suite and benchmarks. This establishes the reference diff and quality bar.
- **Treatment arm (`../cal-blind`)**: Dispatch a blind subagent whose *only* feedback channel is `alint` output. Give it zero human hints, zero design notes, and zero references to the Control diff.

## Blind-Probe Execution Loop

In the Treatment worktree, run `alint` with a fast small model, high concurrency, and cache disabled:

```bash
alint --model <fast-small-model> --rule-concurrency 32 --no-cache
```

Loop steps for the blind subagent:
1. Run `alint` with `--no-cache` and capture all findings.
2. Fix reported issues directly in the Treatment worktree.
3. Run project tests to verify compilation and behavior.
4. Re-run `alint --no-cache` until 0 findings remain or 3 iterations elapse.

## Diagnostic Checklist for Blind-Probe Failures

Compare the Treatment diff against the Control diff and audit every discrepancy:

| Failure Mode | Symptom in Treatment Arm | Fix |
| :--- | :--- | :--- |
| **Cross-file contract blind spot** | `basic-structured` flags or breaks `#[must_use]`, `Send + Sync`, or trait bounds whose constraints live in another module. | Switch the rule to `basic-coding-agent` with read-budget guidance, or restrict the rule to locally provable checks. |
| **Leaf-module speculation** | Rule inspects a leaf file and speculates about what `lib.rs` / `index.ts` re-exports or exposes publicly. | Scope the rule to entry-point files via `[[config.group]]` `files`, or use `basic-coding-agent` to verify the facade. |
| **Test-directory glob miss** | Rule fires noisily on test fixtures, or misses `tests/` when checking test stratification. | Audit `[[config.group]]` `files` and `ignores` globs against the actual file list before re-running. |
| **Whack-a-mole nondeterminism** | Fixing finding A causes finding B to appear on the next `--no-cache` run, oscillating across iterations. | Remove overlapping/contradictory rules, sharpen the violation criterion, and verify stability over 2–3 consecutive `--no-cache` runs. |
| **Regression from ambiguous suggestion** | Blind agent silences a warning by swallowing errors, loosening visibility, or degrading performance. | Rewrite the rule prompt with an explicit positive target and state the invariants the fix must preserve. |

## Convergence Criteria

Calibration is complete only when all four conditions hold:

1. **Clean convergence**: Treatment arm reaches 0 `alint` findings in ≤3 iterations with `--no-cache`.
2. **Fixture precision & recall**: 100% expected triggers on `bad-*` fixtures (`// alint-expect`) and 0 findings on `good-*` fixtures.
3. **Zero regression vs Control**: Treatment arm passes the full test and benchmark suite without breaking public APIs, error semantics, or performance relative to Control.
4. **Cleanup**: Remove temporary calibration worktrees (`git worktree remove`) after extracting the calibrated rules and fixtures.

## Compounding Workflow

Grow rules progressively so signal compounds across repositories:

1. **PR diff (`--dirty`)**: Author and calibrate the rule against the current change set.
2. **Repo-wide (`alint.audit.toml`)**: Run across the full repository to measure real-world FP rate before promoting from `"warn"` to `"error"`.
3. **Cross-repo transfer**: Because rules are atomic and repo-agnostic, copy proven rules directly into shared rule packs for other repositories.
