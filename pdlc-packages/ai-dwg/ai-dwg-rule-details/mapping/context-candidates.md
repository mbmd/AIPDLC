<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Mapping: Existing Code → Candidate Bounded Contexts (R9)

## Purpose

Derive **candidate bounded contexts, with evidence and a confidence score**, from an existing repository — no Architecture Package required. This is the mechanism behind design mechanism **R9 (baseline-from-code)**: it gives brownfield projects a starting register instead of a blank one, and it is what lets AI-GCE report "here's what your code already looks like" on a repository that has no PDLC design at all (the CTO wedge, design item L5).

**This file is never the final word.** It produces *candidates* — an architect (or, for the wedge path, whoever is looking at the report) always confirms, splits, or merges them before any `BC-*` identity is minted. No candidate here ever becomes a `context-registry.md` row without that confirmation (design decision #1 — evidence and confidence, never a verdict).

---

## MANDATORY: Mapping Sub-Role — Workspace Architect + Data Architect

Workspace Architect (folder/module structure, ownership signals) layered with Data Architect (schema-derived data ownership). ADDS a dimension — does NOT replace the primary DevOps/Platform Engineer role.

### Behavioral Shifts
- Cluster by evidence, never by guess — every candidate cites which signals produced it
- Treat a missing signal as a confidence penalty, not a blocker — a repo with no CODEOWNERS still yields candidates, just lower-confidence ones
- Flag shared-write tables as boundary questions, not silent mergers — two clusters writing the same table is exactly the kind of thing a human should decide about

### Anti-Patterns for This Mapping
- Do NOT mint an identity here — this file produces `context-candidates.yaml`, never `context-registry.md` directly
- Do NOT silently drop a signal that's missing — record it in the candidate's `missingSignals` list (INV-L2-021, loud degradation)
- Do NOT treat one strong signal as sufficient when the others contradict it — record the disagreement, lower confidence, let the human decide

---

## Invocation Contexts

This mapping runs in **two contexts**, both reading the same repository the same way:

1. **Full-chain path (design decision #4a).** As a pre-step inside AI-ADLC's Stage 5 (Container Design), when a brownfield repository is attached and no `context-candidates.yaml` exists yet for this project. See `ai-adlc-rule-details/decomposition/container-design.md` Step 1c.
2. **Wedge path (design decision #4b).** Invoked directly by AI-GCE — or by a human running this mapping standalone — against a repository that has **no PDLC design of any kind** (no AP, no DWG workspace). This is what makes the CTO wedge (design L5) v2-independent and demonstrable without ever running AI-ADLC first: point AI-GCE at a repo, and this mapping (together with the candidate-baseline variant in `baseline/baseline-generation.md`) is what produces something for AI-GCE to compare reality against. See `ai-gce-rule-details/flows/brownfield-adoption.md` §Wedge Entry.

Either way, the mapping itself does not care who invoked it or why — it reads a repository path and produces `context-candidates.yaml`. Nothing else about its logic changes between the two paths.

---

## The Four Evidence Signals

| # | Signal | What It Computes | Source |
|:-:|--------|-------------------|--------|
| 1 | **Folder / import-graph clustering** | Groups folders whose files import each other densely and import folders outside the group sparsely — a structural boundary candidate | Source tree + per-language import/require/use statements |
| 2 | **Git co-change frequency** | For each pair of top-level (or configurable-depth) folders, the fraction of commits that touch both — high co-change across a folder boundary is evidence the boundary is wrong, or that the two folders are one context | `git log --name-only` history (needs a non-shallow clone — see Loud Degradation) |
| 3 | **CODEOWNERS ownership** | Which folders/paths are owned by which team or individual, per the existing `CODEOWNERS` file | `CODEOWNERS` (root or `.github/`) |
| 4 | **Schema / migration write footprint** | Which module writes which database table, derived from ORM model definitions or migration files that name both a table and the module path that owns the migration | Schema files, migration files (per-stack: see stack table below) |

**How the signals combine into a candidate:** run clustering (signal 1) first — it produces the *candidate boundaries*. Signals 2–4 then **corroborate or contest** each candidate boundary; they do not independently propose new boundaries. A candidate whose folders also co-change densely with a folder outside the cluster, or whose CODEOWNERS entries span two different owners inside the same cluster, gets its confidence lowered and the specific contesting evidence recorded — never silently resolved either way.

---

## Confidence Scoring

| Confidence | Criteria |
|-----------|----------|
| **High** | Import-graph cluster is sparse at its boundary (few cross-cluster imports); co-change agrees (low cross-cluster co-change); CODEOWNERS agrees (one owner per cluster, or no CODEOWNERS present — absence is neutral, not contesting); no shared-table write across the boundary |
| **Medium** | Import-graph cluster holds, but one other signal contests it (e.g., a shared-write table, or a CODEOWNERS split within the cluster) |
| **Low** | Import-graph clustering itself is weak (dense cross-cluster imports), or two-plus signals contest the same boundary |

A candidate never rises above **Medium** confidence with any missing signal weighted as evidence — a missing signal only ever removes corroborating evidence, it can raise nothing.

---

## Per-Stack Signal Sources (import graph + schema)

Reuses the same stack recognition `technology-choice` already keys off (`drift/element-comparators.md`), so a repo already correctly identified for drift purposes needs no new detection:

| Stack | Import graph from | Schema/migration from |
|-------|-------------------|------------------------|
| JS / TS | `import`/`require` statements, resolved against `tsconfig.json`/`jsconfig.json` paths if present | Prisma/TypeORM/Sequelize schema or migration files |
| Python | `import`/`from … import` statements | Django/SQLAlchemy/Alembic models or migration files |
| Java | `import` statements, package structure | JPA/Hibernate entity annotations or Flyway/Liquibase migrations |
| Go | `import` statements, module paths | `sql` migration files (golang-migrate, goose) or GORM model tags |
| .NET | `using` statements, namespace structure | Entity Framework migrations or model annotations |
| Unsupported / unrecognized | — | — |

**Unsupported stack:** record it as a missing signal for that repository (both import-graph and schema-write signals become unavailable), fall back to folder clustering + CODEOWNERS + co-change only, and say so in the candidate's `missingSignals` list — never silently produce a lower-quality candidate without disclosing why.

---

## Loud Degradation (INV-L2-021)

| Missing / Degraded Signal | Effect | Disclosure |
|---|---|---|
| No `CODEOWNERS` file | Ownership signal absent (neutral, not contesting) | `missingSignals: [codeowners]` |
| Shallow git clone (no history, or history truncated below a useful window) | Co-change signal absent | `missingSignals: [co-change]`; candidate report states "run on a full clone for co-change corroboration" |
| No recognized schema/migration files | Data-write-footprint signal absent | `missingSignals: [data-write-footprint]` |
| Unsupported stack (import graph unavailable) | Import-graph clustering falls back to folder structure only (a materially weaker signal) | `missingSignals: [import-graph]`; confidence capped at Medium regardless of other signals |
| All four signals present but the repo is a true single-module monolith | Zero candidates split out — one candidate covering the whole repo, disclosed as such, not an error | `candidateCount: 1`, note "no internal boundary evidence found" |

Every candidate carries its `missingSignals` list even when empty (`missingSignals: []`) — an empty list is itself the disclosure that all four signals were available.

---

## Output Schema: `context-candidates.yaml`

Written to `{output_root}/context-candidates.yaml` — for the full-chain path, `{output_root}` is AI-ADLC's `architecture/` folder (per `contracts/OUTPUT_AND_STATE_CONTRACT.md`); for the wedge path (no AP, no project root yet), it is written to the repository root under `.governance-candidate/` (a clearly-provisional location, distinct from AI-GCE's real `.governance/`, so a later full-chain run never mistakes it for confirmed output).

```yaml
# Candidate Bounded Contexts — derived from code, not yet confirmed
---
generatedBy: AI-DWG
generatedVersion: "{version}"
generatedOn: "{ISO-date}"
repositoryPath: "{path}"
scanDepth: {full-clone | shallow-clone}
candidateCount: {n}

candidates:
  - candidateId: CAND-{nnn}
    proposedName: "{name derived from dominant folder — human-adjustable at confirmation}"
    folders: ["{path}", "{path}"]
    owners: ["{team-or-individual}"]              # from CODEOWNERS, or [] if absent
    tablesWritten: ["{table}"]                      # from schema/migration signal, or [] if absent
    coChangeCluster: ["{path}"]                     # folders this cluster co-changes with above a threshold, or [] if absent
    confidence: high | medium | low
    missingSignals: [codeowners, co-change, data-write-footprint, import-graph]   # empty list if none missing
    contestingEvidence: "{one line, e.g. 'CAND-002 also writes users table'}"     # omit if no contest

boundaryQuestions:
  - "{table or path}"    # shared writes / cross-cluster co-change flagged for the confirming architect
---
```

**Rules:** `candidateId`s are stable within one scan and never reused across a re-scan of the same repository for the same project (a re-scan may add new candidates or split/merge existing ones only at the human's direction — see Determinism below). Slugs are minted later, at confirmation (Stage 5 Step 8a in the full-chain path); this file carries human-readable names, not identities.

---

## Determinism (design principle 4 — "executable over narrated")

Two runs of this mapping on the same repository state (same commit, same clone depth) MUST produce identical `candidates` (same folders, same confidence, same evidence) — the four signals are computed deterministically (import-graph parsing, git log parsing, file reads), and the clustering/scoring rules above are followed exactly, never left to interpretation. The assistant executing this mapping performs the signal computation and clustering as a fixed procedure — it does not "decide" a boundary by judgment where the rules already specify one. (This determinism guarantee is the same discipline 's executable comparators formalize into runnable scripts; until that harness lands, this mapping is followed as a precise, non-negotiable procedure rather than a literal script — see the note below.)

> **On "scripted" (design decision #3):** the design calls clustering, co-change, CODEOWNERS parsing, and schema-writer mapping "scripted — the LLM interprets, never computes," matching the discipline `_EXECUTABLE_ENFORCEMENT.md` (X10) formalizes for drift comparators. runs before 's harness exists, so this mapping is authored as a fully deterministic, unambiguous procedure — every step above is a fixed computation, not a judgment call — so that can later wrap it in an actual executable script with zero behavior change. No package in this family ships literal script binaries today (Rule: packages are markdown-only); this file is written to the same bar will hold executable comparators to.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `flows/brownfield-overlay.md` | Calls this mapping (full-chain, DWG's own Mode 3) after its existing scan, when an AP exists |
| `ai-adlc-rule-details/decomposition/container-design.md` Step 1c | Calls this mapping (full-chain, ADLC's Stage 5 pre-step) when no AP exists yet but a repo is attached |
| `baseline/baseline-generation.md` (candidate baseline variant) | Consumes these candidates' folders/tables/owners to build the candidate `component-boundary`/`data-model` governed elements |
| `ai-gce-rule-details/flows/brownfield-adoption.md` §Wedge Entry | Invokes this mapping directly (wedge path) when no DWG workspace exists at all |
| `drift/element-comparators.md` | Comparators later evaluate the candidate baseline's `component-boundary` elements this mapping fed |

---

## Output Validation

- [ ] Every candidate cites its evidence (folders, owners, tables, co-change cluster) — never asserted without a source
- [ ] `missingSignals` present on every candidate, even when empty
- [ ] Confidence never exceeds what the signal agreement supports (Medium cap under any missing signal)
- [ ] Shared-write tables and cross-cluster co-change surface in `boundaryQuestions`, not silently resolved
- [ ] A true single-module monolith produces one disclosed candidate, not zero output
- [ ] Two runs against the same repository state produce identical output (determinism)

---

*Generated by AI-DWG · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
