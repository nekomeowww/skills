---
name: house-keeping
description: >-
  Post-sprint repository triage and cleanup: harvests .agents/polish-repo/ RSI
  journal entries and recent sprint commits, runs a cold first-impression scan
  on the heaviest changed files, triages debt into quick cleanups, re-scouting,
  API polish, or alint rule consolidation, and archives resolved entries. Use
  after rapid feature shipping, at sprint end, or when invoked as
  /house-keeping.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# House-Keeping

Post-sprint triage workflow that converts hurried sprint residue and RSI journal notes into cleanups, targeted refactors, and durable `alint` rules.

## 1. Harvest Sprint Context

1. Read every active entry under `.agents/polish-repo/` (excluding `archive/`).
2. Inspect `git log` over the recent sprint window (e.g., last 1–2 weeks or since the last release/tag) to rank the heaviest changed files by churn and line growth.

**Done when:** Active journal entries and top-churn sprint files are listed together.

## 2. Cold First-Impression & Complexity Scan

Select the heaviest changed files from Step 1 and run:

- A quick zero-hint read-only subagent pass capturing raw reading friction, jump-around pain, and unclear boundaries.
- Quantitative complexity and size checks where repository tooling supports them (file line counts, oversized functions, cyclomatic complexity, module fan-out).

**Done when:** Every top-churn file has both cold-read friction notes and basic size/complexity signals.

## 3. Triage into Four Buckets

Sort every journal entry and scan finding into exactly one bucket:

| Bucket | Criteria | Action |
| :--- | :--- | :--- |
| **Quick Cleanups** | Safe, local, non-breaking fixes (dead code, naming drift, minor duplication, stale comments). | Execute immediately and verify tests + linters pass. |
| **Re-Scout Needed** | Hand-rolled utility or aging dependency that may have a stronger ecosystem replacement. | Invoke `scouting-for-ecosystem` (or queue a scoped scout task). |
| **API / Module Polish** | Structural debt, leaked internal types, tangled modules, or weak test stratification. | Hand off to `polish-repo` (interactive) or `polish-repo-auto` (autonomous). |
| **Codify as `alint` Rule** | Recurring pitfall observed ≥2 times across journal entries or sprint commits. | Draft an ephemeral probe rule under `.alint/_ephemeral/<slug>/`, run the read-reflect-refine loop, then consolidate under the repo's rule budget. |

### 3b. Consolidate `alint` Rules (Rule Budget: 8–12 Active Rules)

Audit both `.alint/_ephemeral/` probes and existing permanent `.alint/` rules against [`../polish-repo/references/alint-architecture.md`](../polish-repo/references/alint-architecture.md):
- **Consolidate ephemeral probes**: Merge into an existing rule, graduate down to a deterministic linter (`ast-grep` / `golangci-lint` / `clippy`), promote with persisted `bad-*`/`good-*` fixtures and tight globs, or retire after a one-off sweep.
- **Prune permanent rules**: Merge overlapping rules and retire/downgrade stale rules that produce noise or no longer catch real issues so `alint.config.toml` stays within the 8–12 active rule budget.

Log any newly discovered deferred items as fresh entries under `.agents/polish-repo/YYYY-MM-DD/<slug>.md` following [`../polish-repo/references/rsi-journal.md`](../polish-repo/references/rsi-journal.md).

**Done when:** Quick cleanups are applied and verified, every remaining item has an assigned bucket and next step, and any new findings are journaled.

## 4. Archive Resolved Entries

For every `.agents/polish-repo/YYYY-MM-DD/<slug>.md` entry resolved by this pass (or by earlier commits in the sprint):

- Append a `Resolved: <short-sha>` line and move the file into `.agents/polish-repo/archive/YYYY-MM-DD/<slug>.md`.
- Leave unresolved entries in place with updated trigger conditions if priorities shifted.

**Done when:** Active `.agents/polish-repo/` contains only open items, and the user receives a concise triage summary covering completed quick cleanups, archived entries, and recommended follow-ups.
