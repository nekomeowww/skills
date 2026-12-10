---
name: scouting-for-ecosystem
description: >-
  Scout libraries, crates, and gold-standard peer repositories before adopting
  dependencies or hand-rolling subsystems. Use when comparing ecosystem choices,
  evaluating third-party packages, auditing dependency manifests, or invoking
  /scouting-for-ecosystem.
license: MIT
metadata:
  author: nekomeowww
  version: "0.1.0"
---

# Scouting for Ecosystem

Evidence-based ecosystem scouting prevents two costly mistakes: hand-rolling solved infrastructure and adopting the first search result without seeing its transitive weight or runtime footguns. Every recommendation must come from real manifests, stdlib checks, and candidate source inspection rather than memory.

## Language References

Load the matching catalog before dispatching research subagents:

- When scouting Rust crates or systems tooling, read [`references/rust.md`](references/rust.md).
- When scouting Go modules or cloud-native services, read [`references/go.md`](references/go.md).

## Workflow

### 1. Decompose into concrete domains

Split the target module or feature into orthogonal problem domains (for example: path confinement, filesystem watching, PTY lifecycle, VT parsing, stream multiplexing, bounded caching). For each domain, record:

- Non-negotiable constraints (OS/arch matrix, async runtime, binary size, C/Zig toolchain tolerance, license).
- What the project's current language stdlib version already provides.
- Any direct or indirect dependency already present in the repo's manifest and lockfile (`Cargo.toml`/`Cargo.lock`, `go.mod`, `package.json`).

Checking the stdlib and lockfile first avoids adding a second library for a capability you already ship.

**Done when:** Every domain is listed with its hard constraints, stdlib coverage, and existing direct or transitive dependencies.

### 2. Scout peer manifests and candidate source in parallel

Launch parallel read-only `research` subagents—one per domain or tight domain cluster—to gather primary evidence:

1. **Peer manifest consensus**: Inspect real manifests (`Cargo.toml`, `go.mod`, `package.json`) across 10–15 gold-standard peer repositories solving the same problem in production. Consensus among mature peers filters out hype and abandoned crates better than download counts or blog posts.
2. **Candidate source inspection**: Read the public API and core implementation of the top 2–4 candidates per domain. Check maintenance cadence, unsafe/FFI or build-chain requirements, hidden background threads/goroutines, error ergonomics, and edge-case semantics.
3. **Stdlib / indirect-dep baseline**: Verify whether stdlib or an existing indirect dependency covers 80%+ of the requirement cleanly with a thin internal wrapper.

**Done when:** Every domain has peer-repo manifest counts, a stdlib/existing-dep assessment, and source-level notes for each shortlisted candidate.

### 3. Classify every candidate into a three-tier verdict

Assign every evaluated option—including stdlib and "hand-roll"—to exactly one tier with concrete evidence:

| Tier | Meaning | Required Detail |
|---|---|---|
| **Adopt Now** | Strong peer consensus, clean API fit, acceptable footprint, solves real complexity today. | Target version, integration seam (direct use vs. wrapped behind an internal trait/interface). |
| **Defer Until Trigger** | Viable option that is premature right now. Recording a trigger prevents blanket bans and lets future passes revisit on evidence. | Explicit observable trigger condition (e.g., "adopt when Windows support ships" or "adopt when scan workloads exceed 50k entries"). |
| **Trap / Avoid** | Carries a concrete footgun that outweighs its convenience. | Exact observed footgun (e.g., missing `state_formatted()`, leaked background goroutines with no `Close()`, Zig build-chain weight, mismatched cache eviction semantics). |

**Done when:** Every shortlisted candidate across every domain appears in the verdict table with a single tier, primary evidence, and its required detail (integration seam, trigger condition, or footgun).

### 4. Hand off with an actionable decision matrix

Present the consolidated decision matrix grouped by domain, followed by an ordered adoption sequence for all **Adopt Now** items. Keep **Defer Until Trigger** and **Trap / Avoid** entries compact so they can be copied into an ADR or repo journal.

Direct the next step cleanly:
- Hand off to `imitate-code-taste` to design the facade, trait/interface seams, and error taxonomy before wiring new dependencies into production code.
- If scouting was triggered inside a `polish-repo` pass, return the verdict matrix and adoption seams to `polish-repo` as the next execution batch.

**Done when:** The decision matrix has zero ambiguous "maybe" entries, every **Adopt Now** item names its integration seam, and the handoff target (`imitate-code-taste` or `polish-repo`) is stated explicitly.
