# Repository Craft Skills

A composable suite of agent skills for auditing, redesigning, and maintaining high-craft repositories — combining ecosystem scouting, idiomatic design imitation, adversarial `alint` rule calibration, and Recursive Self-Improvement (RSI) journaling.

## Suites

### `skills/polish-repo-with-alint/`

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
    Polish -->|A/B calibration| Alint[".alint/ rules + AGENTS.md"]
    Polish -->|deferred debt| Journal

    PolishAuto --> Scout
    PolishAuto --> Taste
    PolishAuto --> Alint
    PolishAuto --> Journal
```

| Skill | Role | When to Use |
| :--- | :--- | :--- |
| `scouting-for-ecosystem` | Survey established libraries, idioms, and reference implementations | Before rewriting hand-rolled utilities or porting code from another language |
| `imitate-code-taste` | Distill idiomatic APIs, module facades, and test stratification blueprints | When reshaping a monolith, hardening a public surface, or aligning code style |
| `polish-repo` | Interactive end-to-end polish loop with user boundary sign-off | When polishing a crate/package, fixing architectural debt, or authoring `alint` rules |
| `polish-repo-auto` | Autonomous, zero-human-in-the-loop variant of `polish-repo` | When you want an unattended polish pass on an isolated branch with a full diff + benchmark report |
| `house-keeping` | Post-sprint triage of RSI journal entries and recent commit hotspots | After rapid feature shipping to clean up debt and promote recurring issues into rules |
| `imitate-review-taste` | Distill recurring GitHub PR review comments & before/after fixes into rules and taste docs | When turning a reviewer's repeated PR feedback into `alint` rules, `references/<lang>.md`, or RSI entries |

## Installation

Install the suite with your agent skill manager or copy the `skills/` directory into your agent's skill path:

```bash
# Using the skills CLI
npx skills add nekomeowww/skills

# Or clone and symlink a suite into your local skills directory
git clone https://github.com/nekomeowww/skills.git skills
ln -sfn "$(pwd)/skills/skills/polish-repo-with-alint/"* ~/.agents/skills/
```

## How the Adversarial `alint` Loop Works

Prose style guides rot when they rely on human memory alone, and bloated LLM linter prompts degrade into false-positive noise. `polish-repo` treats linter rules as tested code calibrated through an isolated A/B experiment:

1. **Atomic rules**: Write short (15–35 line), repo-agnostic `rule.alint.toml` files scoped via `[[config.group]]` `files` and `ignores`. Use `basic-structured` for single-file provable checks and `basic-coding-agent` for cross-file design checks.
2. **Isolated git worktrees**:
   - **Control arm**: Apply direct review feedback without `alint` to establish the target diff and benchmark baseline.
   - **Treatment arm (Blind probe)**: Run a blind subagent given *only* `alint --no-cache` output in a loop, with zero human hints.
3. **Tighten until convergence**: Audit every false positive, cross-file blind spot, or regression in the Treatment arm. Refine the rule prompt or runner until the blind loop converges cleanly with zero regressions against Control.
4. **Dual memory**: Document high-frequency pitfalls in `AGENTS.md` for session context while keeping executable `.alint/` rules active as the enforced gate.

See [`skills/polish-repo-with-alint/polish-repo/references/alint-architecture.md`](skills/polish-repo-with-alint/polish-repo/references/alint-architecture.md) and [`skills/polish-repo-with-alint/polish-repo/references/adversarial-loop.md`](skills/polish-repo-with-alint/polish-repo/references/adversarial-loop.md) for the full specification.

## How the RSI Journal Works

During fast feature sprints, stopping to refactor every rough edge kills momentum—yet forgetting them turns into permanent debt. The RSI journal bridges the two:

1. **Capture cheaply**: Whenever an agent ships a hurried workaround, hits repeated jump-around friction, or spots an API smell, it writes a short note to `.agents/polish-repo/YYYY-MM-DD/<slug>.md` with exact file paths, commit SHA, friction type, and a concrete trigger condition for revisiting.
2. **Triage post-sprint**: Running `house-keeping` reads all active journal entries alongside recent `git log` hotspots, executes safe quick cleanups, and routes deeper issues to `scouting-for-ecosystem`, `polish-repo`, or new `alint` rules.
3. **Compound and archive**: Resolved entries move to `.agents/polish-repo/archive/`, while recurring patterns become executable `.alint/` rules that protect every future PR.

See [`skills/polish-repo-with-alint/polish-repo/references/rsi-journal.md`](skills/polish-repo-with-alint/polish-repo/references/rsi-journal.md) for the entry template and conventions.
