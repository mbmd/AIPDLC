<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Context Registry

**Document Status:** {Draft / Review / Approved}
**Version:** {n.n}
**Date:** {YYYY-MM-DD}
**Author:** {Role}
**Core (ALWAYS at Stage 5).** Team columns added by `team-topologies`.

> Produced for **every** project at Stage 5 (Container Design) — this is what makes the context map real for any project, not only multi-team ones. This is the **authoritative** Bounded-Context ↔ Team ↔ Service ownership map and the source of the `BC-*` / `TEAM-*` / `SVC-*` identity. It is **machine-readable** — AI-POLC tags backlog with it, AI-UXD tags UX with it, and AI-DWG reads it to partition the workspace (team-granular, never per-service) when a team dimension exists. Pairs with `team-topology-map.md` when the `team-topologies` extension is active.

---

## 1. Correlation Key

| Key | Value |
|-----|-------|
| Project ID | {PRJ-{ABBREV}-{YYYY}-{NNN}} |
| Registry Version | {n.n} |

> The `BC-*` / `TEAM-*` / `SVC-*` identities below are **finer-grained correlation keys** that ride alongside the project-wide `projectId`. They are registered per `contracts/TRACEABILITY_CONTRACT.md` + `contracts/NAMING_AND_OWNERSHIP.md`.

---

## 2. Identity Register

| ID | Type | Name | Slug Source | Minted By | Origin |
|----|------|------|-------------|-----------|--------|
| BC-{slug} | bounded-context | {context name} | {container / context boundary → slug} | container-design (ALWAYS) | discovered (from a confirmed code-derived candidate) \| designed (architect-authored, no candidate) |
| TEAM-{slug} | team | {team name} | {team name → slug} | team-topologies, or declared ownership data (CODEOWNERS / MS-01) | n/a |
| SVC-{slug} | service | {service name} | {service name → slug} | microservices (if active) | n/a |

**Rules:** slugs are lower-case, hyphenated, and **stable once minted** (never re-slug mid-project). `BC-*` rows are minted from the confirmed container/context boundaries for every project — this row type is never empty. `TEAM-*` and `SVC-*` rows are added only when that data exists. Each `BC-*`/`SVC-*` maps to at most one owning `TEAM-*` when team data exists (TT-02). **`Origin` (R9):** every `BC-*` row states whether it traces to a confirmed `context-candidates.yaml` candidate (`discovered`) or was authored by the architect with no code-derived candidate to start from (`designed`) — `TEAM-*`/`SVC-*` rows carry `n/a`, origin applies only to bounded contexts.

---

## 3. Context Relationships

**Populated when:** the `programProfile` is `multi-team`, or this registry holds 2 or more `BC-*` rows (strategic design core — see `decomposition/ddd-strategic.md`). Left as a single-row "N/A — single bounded context" note otherwise.

| Upstream BC | Downstream BC | Relationship Pattern | Notes |
|-------------|----------------|-----------------------|-------|
| BC-{slug} | BC-{slug} | {Customer–Supplier / Conformist / Anticorruption Layer / Shared Kernel / Published Language / Separate Ways} | {ACL decision reference (ADR-{nnn}) if pattern = Anticorruption Layer} |

**Rules:** every pair of `BC-*` rows with an actual integration has exactly one named pattern; an Anticorruption Layer pattern always cites its ADR (DDD-07).

---

## 4. Per-Context Glossary

**Populated when:** Section 3 is populated (same activation condition).

| BC | Glossary |
|----|----------|
| BC-{slug} | `architecture/glossary/{BC-slug}.md` |

> Each linked glossary is the ubiquitous-language reference for that bounded context (C7) — one term, one meaning, inside that context's boundary.

---

## 5. Team → Context → Service → Contract Assignment (populated when team data exists)

| TEAM | Owns BC (1..N) | Owns SVC (1..N) | Publishes Contracts | Consumes Contracts (@ pinned version — producing team) |
|------|----------------|-----------------|---------------------|--------------------------------------------------------|
| TEAM-{slug} | BC-{slug}, BC-{slug} | SVC-{slug} | {contract ref} | {contract ref}@{version} (TEAM-{slug}) |

> A team owns **1..N** contexts/services; they all stay together as modules inside that team's ONE workspace downstream. This one-team-to-many mapping is exactly what AI-DWG splits on — **team granularity, never per-service**. If one team owns everything → single workspace (no split). Left as "N/A — no team data recorded" when no `TEAM-*` rows exist in Section 2.

---

## 6. Ownership Integrity Checks

- [ ] Every `BC-*` row has a minted identity from container-design (never empty)
- [ ] Every `BC-*` and `SVC-*` with a recorded owner has exactly one owning `TEAM-*` (TT-02 — no split ownership)
- [ ] Every `TEAM-*` in `team-topology-map.md` (if present) appears here, and vice versa
- [ ] Every consumed contract resolves to a contract published by some team in this registry (TT-10)
- [ ] Every consumed contract carries a pinned version
- [ ] Slugs are unique within each type and stable since minting

---

## 7. Downstream Consumption (informational)

| Consumer | Uses this registry to… |
|----------|------------------------|
| AI-ADLC | Ground strategic design (context relationships, ACLs, glossaries) and Stage 12 component design in the same `BC-*` identity |
| AI-POLC | Tag epics/stories with `Bounded Context` (BC-*), and `Owning Team` (TEAM-*) when team data exists, so backlog slices by context and, where applicable, by team |
| AI-UXD | Tag flows/journeys/wireframes with `BC-*` / `TEAM-*` so UX follows the owning context and team |
| AI-DWG | Partition the architecture + backlog + UX by `BC-*` / `TEAM-*`; scope one workspace per team when a team dimension exists; build the contract registry |
| AI-GCE | Derive CODEOWNERS + cross-workspace GOV-TT rules from context/team ownership |

---

*Generated by AI-ADLC · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
