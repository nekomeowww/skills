# `polish-repo-with-alint`

A composable skill suite for auditing, redesigning, and maintaining high-craft repositories — combining ecosystem scouting, idiomatic design imitation, PR review taste distillation, ephemeral-to-consolidated `alint` rules, and Recursive Self-Improvement (RSI) journaling.

## Skill Graph

```mermaid
flowchart LR
    FeatureWork["Normal Feature Work"] -->|logs friction| Journal[".agents/polish-repo/"]
    Journal --> HK["house-keeping"]
    Reviews["GitHub PR Reviews"] --> Mine["imitate-review-taste"]
    Mine --> Taste
    Mine --> Alint
    Mine --> Journal
    HK -->|re-scout| Scout["scouting-for-ecosystem"]
    HK -->|structural polish| Polish["polish-repo"]
    HK -->|unattended polish| PolishAuto["polish-repo-auto"]

    Polish --> Scout
    Polish --> Taste["imitate-code-taste"]
    Polish -->|ephemeral -> consolidate| Alint[".alint/ rules + AGENTS.md"]
    Polish -->|deferred debt| Journal

    PolishAuto --> Scout
    PolishAuto --> Taste
    PolishAuto --> Alint
    PolishAuto --> Journal
```

| Skill | Role | When to Use |
| :--- | :--- | :--- |
| [`scouting-for-ecosystem`](./scouting-for-ecosystem/SKILL.md) | Survey established libraries, idioms, and reference implementations | Before rewriting hand-rolled utilities or porting code from another language |
| [`imitate-code-taste`](./imitate-code-taste/SKILL.md) | Distill idiomatic APIs, module facades, and test stratification blueprints | When reshaping a monolith, hardening a public surface, or aligning code style |
| [`imitate-review-taste`](./imitate-review-taste/SKILL.md) | Distill recurring GitHub PR review comments & before/after fixes into rules and taste docs | When turning a reviewer's repeated PR feedback into `alint` rules, `references/<lang>.md`, or RSI entries |
| [`polish-repo`](./polish-repo/SKILL.md) | Interactive end-to-end polish loop with user boundary sign-off | When polishing a crate/package, fixing architectural debt, or authoring `alint` rules |
| [`polish-repo-auto`](./polish-repo-auto/SKILL.md) | Autonomous, zero-human-in-the-loop variant of `polish-repo` | When you want an unattended polish pass on an isolated branch with a full diff + benchmark report |
| [`house-keeping`](./house-keeping/SKILL.md) | Post-sprint triage of RSI journal entries, recent hotspots, and `alint` rule budget | After rapid feature shipping to clean up debt and consolidate/prune rules |

## Typical Workflows

### 1. Polishing a Module or Crate (`/polish-repo` or `/polish-repo-auto`)
1. **Cold first impression**: Run a zero-hint read-only pass on the target files to capture raw reading friction and API/module smells.
2. **Scout & imitate**: Run `scouting-for-ecosystem` to compare against strong community crates/libraries, then `imitate-code-taste` to design a clean facade, module boundaries, and test stratification.
3. **Refactor & verify**: Apply the structural changes and verify tests, linters, and benchmarks.
4. **Codify via `alint`**: Turn recurring smells into ephemeral probe rules, refine them against real code, and consolidate into the repo's permanent rule budget.

### 2. Distilling PR Review Taste (`/imitate-review-taste`)
1. **Fetch & cluster**: Export recent human PR review threads (`scripts/fetch-pr-reviews.sh`) and cluster recurring themes into repo-agnostic principles.
2. **Route by enforceability**: Keep deterministic syntax checks in native linters / `ast-grep` / `AGENTS.md`; draft semantic checks as ephemeral `alint` probe rules.
3. **Probe, reflect & consolidate**: Run `--no-cache` against real `before`/`after` snapshots and untouched sibling files, reflect on every hit, refine the prompt, then consolidate (merge, graduate down, promote with fixtures, or retire).

### 3. Post-Sprint Cleanup (`/house-keeping`)
1. **During fast sprints**: Log hurried workarounds and friction cheaply in `.agents/polish-repo/YYYY-MM-DD/<slug>.md` (RSI journal) instead of derailing feature work.
2. **At sprint end**: Run `house-keeping` to harvest active journal entries + top-churn sprint files, execute quick cleanups, dispatch deeper refactors to `polish-repo`, consolidate `.alint/_ephemeral/` probes, prune noisy/stale rules to stay within the 8–12 active rule budget, and archive resolved entries.

## References

- [`polish-repo/references/alint-architecture.md`](./polish-repo/references/alint-architecture.md) — Atomic rule design, runner selection (`basic-structured` vs `basic-coding-agent`), ephemeral probe lifecycle, and rule budget.
- [`polish-repo/references/adversarial-loop.md`](./polish-repo/references/adversarial-loop.md) — Isolated A/B worktree calibration loop.
- [`polish-repo/references/rsi-journal.md`](./polish-repo/references/rsi-journal.md) — RSI journal entry template and archiving conventions.
