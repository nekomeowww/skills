---
name: imitate-review-taste
description: >-
  Distill a reviewer's recurring PR review comments and their before/after fix
  commits from GitHub into reusable taste references, ephemeral-to-consolidated
  alint rules with bad/good fixtures, or RSI journal entries. Use when the user
  asks to mine/distill PR review comments, imitate or learn their code-review
  taste from GitHub PRs, turn repeated review feedback into alint rules, or
  invokes /imitate-review-taste.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# Imitate Review Taste

Extract recurring architectural and style taste from real GitHub PR review threads (`comment` + `diff_hunk` + follow-up fix commit) and turn them into durable, enforceable assets.

## Workflow

### 1. Fetch & Pair Review Threads
Run `scripts/fetch-pr-reviews.sh <owner/repo> [reviewer-login] [limit]` (uses `gh api`) to export recent inline review comments grouped by thread (`in_reply_to_id`).
- Keep threads where a human reviewer flagged a code/design issue and a follow-up commit resolved it.
- Discard pure acknowledgments ("LGTM", "Done"), typos, and one-off product-logic bugs.
- **Done when**: you have a structured list of `(pr, path, line, reviewer_comment, diff_hunk, resolution_reply_or_commit)` pairs.

### 2. Cluster into Latent Taste Themes
Group threads that express the same underlying principle—even across different files or PRs (for example: "Do we have libs for this?" + "Better parser lib?" → *Reuse vetted libraries before hand-rolling parsers/matchers*; "I thought we have these enums already?" → *Reuse existing typed enums instead of string constants*; "Other tools use this file too?" → *Give shared formats their own owner package*).
- Require **at least 2 independent occurrences** (or 1 explicit high-conviction architectural callout) before promoting a theme to a rule.
- Strip all repo-specific symbol names when stating the latent principle.
- **Done when**: each theme has a repo-agnostic principle, concrete local smell signals, and at least one real `(before, after)` pair from the PR history.

### 3. Route Each Theme to the Right Artifact
Never dump everything into `AGENTS.md`. Route each theme by enforceability:

| Theme Type | Target Artifact |
|---|---|
| **Deterministic syntax/API preference** (e.g., `make(...)`, `path.Join`, test package naming) | Native linter config (`golangci-lint`, `clippy`, `eslint`) first; only use `alint` if no deterministic rule exists. |
| **Semantic / architectural smell** (e.g., hand-rolled parser, duplicated enum strings, misplaced format owner) | Start as an **ephemeral probe rule** under `.alint/_ephemeral/<slug>/rule.alint.toml` (use `builtInAgent = "basic-structured"` for single-file provable checks, and `basic-coding-agent` only when cross-file evidence is genuinely needed). Only promote to permanent `.alint/<domain>/<rule>/` with persisted `bad-*` / `good-*` fixtures during consolidation. |
| **Broad language idiom or scouting habit** | Append a concise bullet to `imitate-code-taste/references/<lang>.md` (and optionally a 1-line pointer in `AGENTS.md`, while keeping `.alint/` as the enforced gate). |
| **Context-dependent / needs more data** | Log in `.agents/polish-repo/YYYY-MM-DD/<slug>.md` for `/house-keeping`. |

- **Done when**: every semantic candidate is drafted as a repo-agnostic ephemeral probe rule (zero repo-specific spoilers) and deterministic checks are routed to native linters or `AGENTS.md`.

### 4. Ephemeral Probe, Reflect & Consolidate
Follow the two-stage lifecycle in `polish-repo/references/alint-architecture.md` (and `adversarial-loop.md` for worktree calibration):
1. **Probe & reflect loop**: Run the `.alint/_ephemeral/` rules with `--no-cache` against both real `before`/`after` PR snapshots and 4–6 untouched sibling files. Have an agent read every finding in context, **critically judge whether each hit is a real problem or noise**, fix confirmed issues if appropriate, and refine the ephemeral rule prompt until recall is 100% on `before` and precision/guidance are satisfactory on real files.
2. **Consolidate under rule budget (8–12 active rules)**: Never let rules accumulate unchecked. For each stabilized ephemeral rule, choose one consolidation path:
   - **Merge** into an existing permanent `.alint/` rule (verify combined recall doesn't drop).
   - **Graduate down** to a deterministic tool (`ast-grep`, `semgrep`, `golangci-lint`, `clippy`) if the refined signal is syntactic.
   - **Promote** to `.alint/<domain>/<rule>/rule.alint.toml` with persisted `bad-*`/`good-*` fixtures and tight `[[config.group]]` globs at `"warn"` (retire/merge a stale rule if over budget).
   - **Retire** after a one-off repo sweep if it does not warrant permanent PR gating.
- **Done when**: `.alint/_ephemeral/` is emptied (every probe merged, graduated, promoted with persisted fixtures, or retired) and permanent rules remain within the repo's rule budget.
