<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension E3: Cross-Project Dependency Mapping

**Stages affected:** 4 (Cross-Project Prioritization), 7 (Roll-Up Ingestion)
**Adds:** Dependency graph, critical path, shared resource map, blocked-by detection

---

## Additional Steps for Stage 4 (after Step 4.6)

### Step 4.E3.1: Identify Dependencies

For each project, ask or detect:

```
BQ-{NN}: Cross-project dependencies

For each project, identify if it depends on or is depended upon by other portfolio projects:

| Project | Depends On | Depended Upon By | Shared Resources |
|---------|-----------|-----------------|-----------------|
| {A} | — | {B needs A's API} | Platform Team |
| {B} | {A — API delivery} | {C needs B's data model} | Platform Team, DBA |
| {C} | {B — data model} | — | DBA |

Confirm or adjust: [Accept / Modify]
```

### Step 4.E3.2: Build Dependency Graph

```markdown
## Portfolio Dependency Graph

```
{A} ──delivers API──► {B} ──delivers data model──► {C}
         │                        │
         └── shares Platform Team ─┘

{D} ──── independent (no dependencies) ────
{E} ──── independent (no dependencies) ────
```

### Dependency Types
| Type | Symbol | Meaning |
|------|:------:|---------|
| Finish-to-Start | → | B cannot start until A delivers |
| Shared Resource | ⇌ | Both compete for same resource |
| Data Dependency | ⤳ | B needs A's output as input |
| Infrastructure | ⊡ | B needs infrastructure A is building |
```

### Step 4.E3.3: Identify Critical Path

The longest dependency chain determines the portfolio's minimum timeline:

```markdown
## Portfolio Critical Path

Longest chain: {A} → {B} → {C}
Total duration: {sum of sequential durations}
Impact: Even if {D} and {E} are higher priority, {A} must complete first for {B}/{C} to proceed.

Critical path projects: {list — these cannot be paused without cascading delays}
```

### Step 4.E3.4: Prioritization Impact

Flag where dependencies constrain the prioritization:

```
⚠️ Dependency constraint on ranking:
   • {B} is ranked #1 but depends on {A} (ranked #3) — {A} must execute first or in parallel
   • Recommendation: Elevate {A} priority or sequence them explicitly

Options:
(a) Adjust ranking to reflect dependencies (A before B)
(b) Keep ranking but add sequencing constraint to dispatch
(c) Accept risk: start B and plan for A's delivery to arrive in time
```

---

## Dependency Graph (visual)

> Inter-project dependencies at a glance. The dependency table (Step 4.E3.1) and the ASCII graph (Step 4.E3.2) stay authoritative (DFE-extracted for the portfolio dashboard); this diagram is the human view. Solid arrows = finish-to-start / data delivery; dotted = shared-resource contention; unconnected nodes are independent.

```mermaid
flowchart LR
    A["{Project A}"] -->|"delivers API"| B["{Project B}"]
    B -->|"delivers data model"| C["{Project C}"]
    A -.->|"shares {resource}"| B
    D["{Project D}<br/>(independent)"]
    E["{Project E}<br/>(independent)"]
```

---

## Additional Steps for Stage 7 (after Step 7.4)

### Step 7.E3.1: Check Dependency Satisfaction

During roll-up ingestion, check if dependencies are being satisfied:

```markdown
## Dependency Status Check

| Dependency | Provider | Consumer | Status | Impact |
|---|---|---|:---:|---|
| {A} delivers API → {B} | {A}: 80% complete | {B}: waiting | 🟢 On track | {B} can start API work in 2 weeks |
| {B} delivers data model → {C} | {B}: 30% complete | {C}: waiting | 🟡 At risk | {C} start may slip 4 weeks |

Blocked projects: {list any projects blocked by undelivered dependencies}
```

### Step 7.E3.2: Cascade Alert

If a provider project deteriorates (🟢→🟡 or 🟡→🔴), alert for all consumers:

```
⚠️ Dependency cascade alert:
   {A} has slipped (now 🟡) — this affects:
   • {B}: blocked until {A} delivers API (was expected {date}, now {date})
   • {C}: indirectly blocked (depends on {B} which depends on {A})
   
   Portfolio impact: {C}'s timeline extends by {N} weeks
   Recommended: Investigate {A}'s blocker; consider resource injection
```

---

## Programme Cadence (C6) — profile-gated to `multi-team`

**This is deliberately lighter than a scaled agile framework.** No PI planning ceremony, no release train, no new roles. A programme with several teams whose work depends on other teams' work needs exactly three recurring moments, and each one is **derived from the dependency graph above** rather than scheduled because a framework says so. If the graph is empty, none of them are needed and none should be run.

### The three moments

| # | Moment | Frequency | Derived from | What it decides |
|:-:|--------|-----------|--------------|-----------------|
| 1 | **Increment planning** | once per increment (the programme's own planning horizon — commonly 6–12 weeks) | the dependency graph's **critical path** | which cross-project dependencies are committed for this increment, by whom, and by when |
| 2 | **Integration cadence** | the shortest interval at which two dependent projects can prove they still fit — often weekly | every **edge** in the graph | whether each committed dependency's contract still holds, before the consuming team builds further on it |
| 3 | **Cross-context release coordination** | at each release boundary | edges whose provider and consumer **release separately** | release order, and which contract versions ship together |

### Sizing each one from the graph — not from a template

- **No cross-project edges → no programme cadence at all.** Projects that do not depend on each other do not need to synchronise, and a standing meeting for them is pure cost. This is the case a framework adopted wholesale gets wrong.
- **The integration cadence is set by the shortest edge, not the average.** Two teams integrating monthly while a third needs weekly signal means the third is the constraint. Averaging produces a rhythm that is too slow for one pair and wasteful for the others.
- **Only edges that cross a release boundary need release coordination.** A provider and consumer that ship together have already coordinated by shipping.
- **A dependency with no named date is not on the cadence** — it is on the register as an unscheduled dependency, which is a finding for increment planning to resolve, not something to route around.

### The one output

```markdown
## Programme Cadence

**Increment:** {N} weeks, {start} → {end}   **Integration cadence:** {interval}   **Set by:** {the shortest edge — name it}

| Committed dependency | Provider | Consumer | Due | Contract | Integration proof | Release together? |
|----------------------|----------|----------|-----|----------|-------------------|-------------------|
| {edge} | {project} | {project} | {date} | {ref@version} | {the check that shows it still fits} | {yes / no — order} |

**Unscheduled dependencies** ({N}): {list} — no committed date; resolve at the next increment planning.
```

**"Integration proof" is a column, not a note.** A dependency that is coordinated in a meeting and never exercised between meetings is a dependency whose breakage is discovered at the release boundary. Where the programme runs per-team workspaces, the proof already exists: it is the consumer-owned contract test AI-TGE derives for that seam (`ai-tge/…/strategy/test-requirement-derivation.md` Step 4b), and the column should point at it rather than describe something new.

**Cadence changes are decisions, and belong in the governance spine** (`PPM-D-{NNN}`). A programme whose integration cadence quietly stretched from weekly to monthly has made a real change to how early it finds problems, and it should be as visible as any other portfolio decision.

---

*This extension makes invisible inter-project dependencies visible — preventing the #1 cause of portfolio-level schedule failure.*
