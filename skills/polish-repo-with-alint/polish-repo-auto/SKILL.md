---
name: polish-repo-auto
description: >-
  Autonomous, zero-human-in-the-loop repository polishing workflow: runs cold
  audit, ecosystem scouting, idiomatic API and module redesign, adversarial
  alint calibration in isolated worktrees, full verification and benchmarks, and
  RSI journaling without mid-loop pauses. Use when the user asks for an
  unattended, hands-off, or autonomous repo polish.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# Polish Repo Auto

Zero-human-in-the-loop variant of `polish-repo`. Runs end-to-end on a dedicated branch or worktree without pausing for mid-loop approvals, and delivers a verified diff, benchmark comparison, calibrated `.alint/` rules, and RSI journal entries.

## Guardrails for Autonomous Execution

- Work on a clean, dedicated branch or worktree so the entire pass is reviewable and reversible.
- Apply clear, non-breaking idiomatic improvements directly; when a public-API breaking change is ambiguous, preserve compatibility and record the proposed breaking change in the RSI journal instead of guessing.

## 1. Establish Baseline

Record the starting commit SHA, current test/lint status, and baseline performance benchmark numbers before editing any code.

**Done when:** Clean working branch created and baseline test + benchmark outputs recorded.

## 2. Cold Audit & Ecosystem Scout (Parallel)

Run two read-only passes in parallel:

- **Zero-hint cold audit**: dispatch a read-only subagent with no hints to read the target package from its entry point and list reading friction and jump-around pain.
- **Ecosystem scout**: invoke `scouting-for-ecosystem` (or read an existing current scout report).

**Done when:** Cold-read friction notes and replace-vs-keep ecosystem decisions are both collected.

## 3. Design & Implement Idiomatic Blueprint

Invoke `imitate-code-taste` to produce an idiomatic API, module facade, and stratified test blueprint, then implement the non-ambiguous improvements directly.

**Done when:** Refactored code compiles cleanly, internal types stay behind clean facades, and tests are stratified into clear unit/integration/doctest tiers.

## 4. Adversarial `alint` Calibration Loop

Follow [`../polish-repo/references/alint-architecture.md`](../polish-repo/references/alint-architecture.md) and [`../polish-repo/references/adversarial-loop.md`](../polish-repo/references/adversarial-loop.md):

1. Author atomic, repo-agnostic `rule.alint.toml` rules (15–35 lines) scoped via `[[config.group]]` `files` and `ignores`, choosing `basic-structured` for single-file provable checks and `basic-coding-agent` for cross-file checks.
2. Add `bad-*` / `good-*` calibration fixtures with `// alint-expect` and start new rules at `severity = "warn"`.
3. Run isolated Control vs Treatment git worktrees with a blind subagent looping on `alint --no-cache` until clean convergence with zero regressions, then remove temporary worktrees.
4. Add high-frequency pitfall notes to `AGENTS.md` while keeping `.alint/` rules active as the enforced gate.

**Done when:** Blind Treatment arm converges with 0 FP on fixtures and 0 regressions vs Control, and `.alint/` rules + fixtures are committed.

## 5. Full Verification, Cross-OS & Benchmarks

Execute the complete verification suite:

- Unit tests, integration tests, and doctests
- Static linters, type checks, and import-boundary tests
- Cross-platform checks (CI matrix or local cross-target checks where available)
- Performance benchmarks compared directly against the Step 1 baseline

Fix any test failure or benchmark regression before finalizing.

**Done when:** All checks pass and benchmark results show zero regression against baseline.

## 6. Log RSI Journal & Deliver Final Report

Follow [`../polish-repo/references/rsi-journal.md`](../polish-repo/references/rsi-journal.md) to write `.agents/polish-repo/YYYY-MM-DD/<slug>.md` entries for any deferred breaking changes, hurried patterns, or future rule candidates.

Deliver a single concise final report containing:
- Diff summary (modules reshaped, dependencies replaced, tests stratified)
- Before/after benchmark comparison table
- Added or updated `.alint/` rules and calibration outcome
- Links to all new `.agents/polish-repo/` journal entries
