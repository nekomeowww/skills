---
name: polish-repo
description: >-
  Interactive end-to-end repository polishing loop: cold first-impression audit,
  ecosystem scouting, idiomatic API and module redesign, adversarial alint rule
  calibration, benchmark verification, and RSI journaling. Use when polishing a
  repository or crate, hardening a port or monolith, cleaning up architectural
  debt, or codifying repo taste into executable alint rules.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# Polish Repo

Interactive workflow for raising a repository's structural quality and codifying its taste into executable gates. Execute the six stages in order; stop only at explicit user confirmation points.

## 1. First-Impression Zero-Hint Audit (Optional Parallel Pass)

Before reading internal design docs or asking for context, dispatch a read-only subagent with zero hints to read the target package cold from its entry point.

- Prompt it to report: unclear module boundaries, surprising abstractions, excessive jump-around between files, and awkward public signatures.
- Keep the cold-read findings raw so familiarity bias does not erase real onboarding friction.

**Done when:** Cold-read friction notes are captured (or explicitly skipped because a fresh cold audit already exists for this commit).

## 2. Scout the Ecosystem

Invoke `scouting-for-ecosystem` to survey mature ecosystem crates/packages, standard idioms, and reference implementations for the target domain. If a current scout report already exists in the repo, read it instead of re-scouting.

**Done when:** Replace-vs-keep dependency decisions and reference idioms are documented for every hand-rolled subsystem in scope.

## 3. Refine Design & Confirm Boundaries

Invoke `imitate-code-taste` using the cold-read notes and scout report to produce a concrete blueprint covering:

- Public API surface and error types
- Module facade and internal visibility boundaries
- Stratified test layout (unit, integration, doctests, fixtures)

Present the blueprint—including any breaking changes or deferred items—to the user and obtain explicit confirmation before modifying production code.

**Done when:** User approves the target API, module boundaries, and test plan, and the refactor is implemented cleanly against that blueprint.

## 4. Adversarial `alint` Calibration Loop

Read [`references/alint-architecture.md`](references/alint-architecture.md) and [`references/adversarial-loop.md`](references/adversarial-loop.md) before authoring or editing any rules.

1. **Author atomic rules**: Write repo-agnostic `rule.alint.toml` files (15–35 lines each) targeting general design patterns rather than repo-specific symbols. Scope every rule via `[[config.group]]` `files` and `ignores` in `alint.config.toml` / `alint.audit.toml`.
2. **Choose the right runner**: Use `basic-structured` strictly for single-file provable checks; use `basic-coding-agent` with explicit read-budget guidance for cross-file caller, trait-bound, or facade checks.
3. **Add calibration fixtures**: Create `bad-*` and `good-*` fixture files with `// alint-expect` annotations. Start new rules at `severity = "warn"`.
4. **Run worktree A/B calibration**: Check out two isolated git worktrees from the same base commit:
   - **Control arm**: Apply direct review feedback without `alint` to establish the target diff and test baseline.
   - **Treatment arm**: Run a blind subagent given *only* `alint --no-cache` output in a loop, with zero human hints.
5. **Tighten until convergence**: Inspect every blind-subagent miss, speculation, or regression. Refine prompts, globs, or runner choice and re-run with `--no-cache` until the blind loop converges cleanly with zero regressions against Control.
6. **Maintain dual memory**: Record high-frequency pitfalls in `AGENTS.md` for session context while keeping `.alint/` executable rules active as the enforced gate.

**Done when:** Every new or modified rule passes `bad-*`/`good-*` fixtures with 0 FP, the blind Treatment worktree converges with 0 regressions vs Control, and `.alint/` rules are committed alongside any `AGENTS.md` updates.

## 5. Verify & Benchmark

Run the full verification matrix for the repository:

- Unit tests, integration tests, and doctests
- Deterministic static linters, type checks, and import-boundary tests
- Cross-platform checks (where the project targets multiple OSes)
- Performance benchmarks compared against the pre-polish baseline

Fix any functional failure or performance regression before continuing.

**Done when:** Every check in the verification matrix is green and benchmarks show zero regression.

## 6. Log RSI Journal

Read [`references/rsi-journal.md`](references/rsi-journal.md). For every hurried workaround, recurring jump-around pain, deferred crate replacement, or future rule candidate surfaced during this pass, write an entry under `.agents/polish-repo/YYYY-MM-DD/<slug>.md` with exact file paths, commit hashes, friction type, and a concrete revisit trigger.

**Done when:** All deferred rough edges are logged in `.agents/polish-repo/YYYY-MM-DD/` and a concise summary of changes, benchmarks, new `.alint/` rules, and journal entries is presented to the user.
