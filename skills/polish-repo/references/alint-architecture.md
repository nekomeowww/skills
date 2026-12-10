# `alint` Architecture Reference

Distilled lessons from multi-repo `alint` deployments. Follow these patterns so semantic lint rules stay fast, low-noise, and maintainable.

## Why Legacy Monolithic Rules Rot

Monolithic JS/TS rule configs stuffed with 250-line prose rubrics and long few-shot examples systematically degrade into ~5% true positives and ~88% false positives. Models lose focus across sprawling criteria and hallucinate violations by pattern-matching incidental examples.

**Replacement standard:**
- Keep each `rule.alint.toml` atomic and focused on one invariant (15–35 lines).
- Write repo-agnostic rules describing the general structural pattern; keep repo-specific symbol names out of rule prompts so rules stay transferable and never overfit.
- Express criteria positively and falsifiably: state what constitutes a concrete violation and what valid code looks like.

## Dual Config Split

Separate fast PR gating from deep periodic sweeps:

| Config | Purpose | Typical Invocation | Rule Selection |
| :--- | :--- | :--- | :--- |
| `alint.config.toml` | PR gate on changed files | `alint --dirty` | High-precision, fast rules (`basic-structured` or tightly budgeted `basic-coding-agent`) |
| `alint.audit.toml` | Periodic repo-wide audit | `alint -c alint.audit.toml` | Full rule set including slower cross-file architectural checks and newly incubating `"warn"` rules |

## Two-Tier Plugin Layout

Organize rules by ownership scope:

- **Repo-wide rules**: `.alint/<domain>/<rule>/rule.alint.toml` (e.g., `.alint/errors/swallowed-result/rule.alint.toml`, `.alint/api/leaked-internal-type/rule.alint.toml`).
- **Co-located package rules**: `<pkg-root>/.alint/<rule>/rule.alint.toml` for invariants specific to one crate, service, or package.

## Runner Selection

Match the runner to the evidence boundary required to prove a violation:

| Runner | Use When | Constraints & Guidance |
| :--- | :--- | :--- |
| `basic-structured` | The violation is **100% provable from a single file** (local error handling, missing local guards, redundant wrappers, non-idiomatic local idioms). | Fast and cheap; supports high `--rule-concurrency`. Keep cross-file claims out of `basic-structured` prompts—the runner cannot see other files and will speculate. |
| `basic-coding-agent` | Proving the violation requires **cross-file evidence** (caller inspection, `pub` re-export facades, trait bounds like `Send + Sync`, `#[must_use]` propagation, module coupling). | Include explicit read-budget guidance in the prompt (e.g., "inspect only the target file, its direct entry point, and up to 3 callers") so execution stays bounded. |

## Scoping & Cache Hygiene

- **Scope strictly in config groups**: Define `files` and `ignores` globs inside `[[config.group]]` entries in `alint.config.toml` / `alint.audit.toml`. Omit `includeFiles` inside individual `rule.alint.toml` files so every rule remains reusable across directory layouts.
- **Bypass cache during calibration**: Always pass `--no-cache` (or remove `.alintcache`) whenever iterating on rule prompts, globs, or fixtures. Stale cache entries mask prompt regressions and create false confidence.

## Fixtures & Severity Promotion

Every rule ships with minimal calibration fixtures:

- Place `bad-*` fixtures (must trigger, annotated with `// alint-expect`) and `good-*` fixtures (must produce zero findings) beside the rule or in a dedicated fixture directory.
- Start every new rule at `severity = "warn"`.
- Promote a rule to `severity = "error"` only after it achieves **measured 0 FP** across real PRs and passes blind-probe calibration.

## Pairing with Deterministic Checks

Reserve `alint` for semantic taste and design invariants that static tools cannot reliably capture. Push deterministic invariants to deterministic tools:

- Formatting, unused code, and syntax lints → compiler lints (`clippy`, `eslint`, `ruff`, etc.).
- Module/layer import boundaries → deterministic AST linters or architectural unit tests.
- Type/trait contracts (`Send + Sync`, `#[must_use]`, exhaustive matches) → compile-time assertions and static tests.

## Dual Memory (`AGENTS.md` + `.alint/`)

When a pitfall recurs often enough to document in `AGENTS.md`, keep its `.alint/` rule active. `AGENTS.md` informs agents upfront to reduce churn; `.alint/` enforces the invariant mechanically at review time. Treat `AGENTS.md` as guidance and `.alint/` as the gate.

## Ephemeral Probe Rules & Consolidation (Rule Budget)

Because LLM lint cost scales as `files × rules` and even a 1% FPR compounds across dozens of rules, **never commit a freshly drafted rule straight into the permanent PR gate**. Use a two-stage lifecycle:

### Stage 1: Ephemeral Probe → Read, Reflect & Refine
1. **Draft cheaply**: Place experimental rules in `.alint/_ephemeral/<slug>/rule.alint.toml` (gitignored or kept out of `alint.config.toml`) and run them with `--no-cache` against target packages or the repo. Use TOML literal multiline strings (`'''...'''`) for prompts containing backslashes (e.g., Windows paths or regexes) so TOML parsing does not fail.
2. **Lockfile hygiene**: Running `alint plugin install -c .alint/_ephemeral/alint.toml` overwrites the repo root's `.alint/plugins/lock.json` and wipes permanent plugin entries. Always restore `.alint/plugins/lock.json` (`git checkout -- .alint/plugins/lock.json` or re-run `alint plugin install`) as soon as ephemeral probing finishes.
3. **Read & reflect on every hit**: Have an agent inspect each finding in its real code context and critically judge whether it is a genuine defect/taste violation or noise—do not blindly fix or blindly accept.
4. **Refine the rule itself**: Fix confirmed real issues across the codebase, tighten the ephemeral rule's criteria and `evidence.suggestion` to eliminate false positives, and re-run `--no-cache` until precision and recall are satisfactory.

### Stage 2: Consolidation (Rule Budget: 8–12 Active Rules)
Keep permanent `alint.config.toml` rules bounded at **8–12 active rules** (soft ceiling ~15). When persisting `bad-*`/`good-*` fixtures under `.alint/<domain>/<rule>/fixtures/`, add `.alint/**/fixtures/**` to top-level `ignores` in `alint.config.toml` so unrelated permanent rules do not fire on intentional `bad-*` fixtures, and include the fixture path explicitly only in that rule's calibration group/run. Once an ephemeral rule stabilizes, consolidate it into exactly one outcome:

| Outcome | When to Choose | Action |
| :--- | :--- | :--- |
| **Merge** | Overlap with an existing rule (e.g., a blind spot or missing signal). | Add the signal to the existing rule and verify combined recall on fixtures does not drop. |
| **Graduate down** | The refined check turned out to be purely syntactic/structural. | Replace with a deterministic rule (`ast-grep`, `semgrep`, `golangci-lint`, `clippy`, `eslint`) and delete the ephemeral rule. |
| **Promote** | Genuinely semantic, cross-cutting, and proven low-noise on real files. | Move to `.alint/<domain>/<rule>/rule.alint.toml` with persisted `bad-*`/`good-*` fixtures and tight `[[config.group]]` globs. If over budget, merge or retire a stale rule first. |
| **Retire** | One-off repo sweep (all occurrences already fixed) or too narrow/noisy for every PR. | Delete the ephemeral rule; optionally keep a 1-line note in `.agents/polish-repo/` or `imitate-code-taste/references/<lang>.md`. |
