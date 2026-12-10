# RSI Journal Reference

The Recursive Self-Improvement (RSI) journal captures engineering friction the moment it happens—without derailing active feature work—so `house-keeping` and `polish-repo` can turn recurring pain into structural refactors and `alint` rules.

## Directory Convention

Store active entries in:

```text
.agents/polish-repo/YYYY-MM-DD/<slug>.md
```

- `YYYY-MM-DD`: date the friction was observed.
- `<slug>`: short kebab-case identifier describing the issue (e.g., `duplicate-retry-loop`, `monolithic-cli-parser`).
- Archive resolved entries under `.agents/polish-repo/archive/YYYY-MM-DD/<slug>.md` (or mark them resolved with the fixing commit SHA).

## Entry Template

Keep every entry concise (10–25 lines) and anchored to concrete evidence:

```markdown
# <Short Title>

- **Date:** YYYY-MM-DD
- **Commit / Permalink:** `<short-sha>` (or PR/branch ref)
- **Files / Lines:** `path/to/file.ext#L10-L45`, `path/to/other.ext#L120-L150`
- **Friction Type:** `hurried-impl` | `jump-around` | `repeated-pattern` | `api-smell` | `deferred-crate`

## Observation
Concrete description of what felt clunky, repetitive, or compromised, and why it slowed down reading or editing.

## Trigger Condition
Observable condition that should trigger revisiting this entry (e.g., "when a second caller needs streaming", "before cutting v1.0", "during next post-sprint house-keeping").

## Candidate `alint` Rule / Refactor
Brief sketch of the structural fix or atomic `rule.alint.toml` rule that would prevent this pattern from recurring.
```

## Friction Types

| Type | Meaning |
| :--- | :--- |
| `hurried-impl` | Working workaround shipped under time pressure that needs cleanup later. |
| `jump-around` | Reading or editing one behavior required bouncing across too many scattered files. |
| `repeated-pattern` | The same boilerplate or review pitfall appeared in multiple places (strong `alint` rule candidate). |
| `api-smell` | Awkward signature, leaky internal type, or confusing error contract spotted in passing. |
| `deferred-crate` | Hand-rolled utility that should be evaluated against ecosystem libraries via `scouting-for-ecosystem`. |

## Proactive Logging During Normal Feature Work

When working on an unrelated feature or bugfix:

1. Notice a rough edge, awkward boundary, or hurried compromise.
2. Spend at most 30 seconds writing a `.agents/polish-repo/YYYY-MM-DD/<slug>.md` entry with exact file paths and commit context.
3. Return immediately to the current task—stay focused on the user's request and leave the refactor for `house-keeping` or `polish-repo`.
