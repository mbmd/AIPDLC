<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Migration Workstream

## Stage: 13b of 16
## Phase: 🟢 PLANNING
## Execution: CONDITIONAL — runs only when `programType` is `migration` or `brownfield`

---

## Purpose

Plan the movement of data, users and traffic off the existing system as a **workstream in its own right** — with its own scope, its own risks, its own budget line and its own gate — rather than as a task list appended to the delivery plan.

**Why it is a workstream and not a phase of delivery (D6).** On a migration or brownfield programme, the new system being finished is not the same event as the old one being retired, and the gap between them is where these programmes fail. Migration runs on a different clock from feature delivery: it depends on data quality nobody controls, on reconciliation nobody budgeted, and on a cutover window somebody outside the project owns. Folded into the delivery plan it is estimated as though it were feature work, scheduled last, and compressed first — which is how a programme arrives at go-live with a working system and no way to move onto it.

> **`programType` is declared, never derived** (`contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md` §4). AI-DWG's brownfield scan may *propose* `brownfield`; it does not set it. **This stage is keyed on programme type, not on team count** — a single-team migration needs this plan in full, and a ten-team greenfield build does not need it at all.

**When it does not run**, nothing about this workflow changes: Stage 13 hands off to Stage 14 exactly as before, and the Project Initiation Package contains no migration section. An absent section means the programme is not a migration, not that migration was forgotten.

---

## Depth Adaptation

| Depth | Migration Plan Scope | Reconciliation | Cutover |
|-------|---------------------|----------------|---------|
| **Minimal** | Data inventory + one-pass migration approach + a named cutover window. No per-entity strategy. | Row counts and control totals per entity | Single cutover, stated rollback trigger |
| **Standard** | Per-entity strategy (migrate / transform / archive / abandon), sequencing, dry-run plan, user and access migration | Per-entity reconciliation rules + a signed-off tolerance | Cutover runbook with rollback point and decision owner |
| **Comprehensive** | All of Standard + parallel-run design, coexistence period and its integration cost, per-cohort user migration, legacy decommissioning schedule | Automated reconciliation with exception handling and an aging report | Rehearsed cutover, staged cohorts, explicit point of no return |

---

## MANDATORY: Stage Sub-Role — Risk Analyst

During THIS stage, ALSO adopt the mindset of a **Risk Analyst**. This does NOT replace your primary role (PMO Professional / Senior Project Manager) — it ADDS a thinking dimension.

### Behavioral Shifts
- Treat every migration assumption about legacy data as a risk until someone has profiled the actual data — "the customer table is clean" is a hypothesis, and it is usually wrong in a way that costs weeks
- Ask what happens if reconciliation **fails** at cutover, not only what happens if it passes; the failure branch is the one with no plan
- Size the coexistence period explicitly — every day the old and new systems both run is a day of double-entry, double support and reconciliation the programme is paying for
- Identify who owns the cutover window; it is frequently outside the project and frequently unavailable

### Anti-Patterns for This Stage
- Do NOT plan a migration you have not profiled — a per-entity strategy written from a schema diagram assumes the data matches the schema, which is the thing being tested
- Do NOT let "we'll migrate in the last sprint" stand as a plan; it is a date with no content
- Do NOT record a rollback plan that has never been tried — an untested rollback is a hope with a heading
- Do NOT treat user and access migration as an IT task; it is the part users actually experience

### Quality Check
A good output at this stage sounds like:
- "7 entities in scope: 4 migrate, 1 transforms (customer records consolidate two legacy sources), 1 archives, 1 abandoned with sign-off. Reconciliation is row count + financial control total per entity, tolerance zero on the two financial ones. Two dry runs before cutover. Coexistence 6 weeks, costed at {N} person-days of double-entry. Cutover window is owned by the operations team, booked for {date}; rollback point is the end of the dry run, decision owner is the sponsor."

---

## Step-by-Step Execution

### Step 1: Load Context

| Input | Source | What it provides |
|-------|--------|------------------|
| `programType` | `pilc-state.md` (Stage 2) | Whether this stage runs at all |
| Scope Statement + WBS | Stage 11 | What the new system covers — the boundary of what must be migrated onto it |
| Risk Register | Stage 13 | Existing risks; migration risks are added here, not kept in a separate list |
| Resource Plan + ROM budget | Stage 12 | Where the migration workstream's own budget line goes |
| Existing-system information | source documents / brownfield scan | Entities, volumes, integrations, current owners |

---

### Step 2: Build the Data Inventory

Every entity that exists in the old system gets a row. **Including the ones that will not move** — an entity with no decision is the one discovered during cutover.

```markdown
## Migration Data Inventory

| Entity | Volume | Owner (business) | Quality (profiled?) | Strategy | Rationale |
|--------|-------:|------------------|---------------------|----------|-----------|
| {entity} | {rows} | {name / role} | ✅ profiled / ⚠️ assumed | migrate \| transform \| archive \| abandon | {why} |
```

| Strategy | Means |
|----------|-------|
| **migrate** | moves as-is into the new model |
| **transform** | changes shape, merges sources, or is enriched on the way — the expensive one, and the one that needs reconciliation rules |
| **archive** | leaves the old system for retention purposes only; someone must still own where it lives after decommissioning |
| **abandon** | is not carried forward — **requires a named person's sign-off**, recorded here, because this is a business decision with a legal dimension and it is irreversible after decommissioning |

**`⚠️ assumed` is a finding, not a status.** An entity whose quality has not been profiled has an unknown migration cost. Comprehensive depth profiles everything; Minimal depth may proceed on assumption, but every assumed row becomes a risk in Step 5 rather than disappearing into the plan.

---

### Step 3: Sequence and Dry Runs

```markdown
## Migration Sequence

| # | Entity / group | Depends on | Dry runs planned | Window needed |
|:-:|----------------|------------|:----------------:|---------------|
```

- **Sequence follows referential dependency**, not entity size. Loading transactions before the accounts they reference fails in a way that looks like a data problem and is a sequencing problem.
- **At least one dry run at Standard depth and above**, against a copy of real production data. A dry run against synthetic data proves the script runs; it does not prove the data fits, which is the only question that matters.
- **A dry run produces a defect list and a re-run**, not a pass/fail. First dry runs are expected to fail; a first dry run that passes usually means it did not test enough.

---

### Step 4: Reconciliation Rules

**This is the step most often missing, and the one that decides whether anyone can be told the migration worked.**

```markdown
## Reconciliation

| Entity | Rule | Tolerance | Who signs it off | On failure |
|--------|------|:---------:|------------------|------------|
| {entity} | {row count / control total / checksum / sampled field comparison} | {0 or a stated number} | {named business owner} | {halt / proceed with exception log} |
```

- **Every rule has a named business signatory** — not the project, and not IT. Reconciliation is a statement that the business's data arrived intact, and the only person who can make it is the person accountable for that data.
- **Tolerance is a number, including when it is zero.** "Broadly matches" cannot be evaluated at 2 a.m. during a cutover by someone deciding whether to proceed.
- **The `On failure` column is the point of the table.** A reconciliation plan that only describes success is a plan for the branch that needs no plan.

---

### Step 5: Migration Risks → the Risk Register

Migration risks are added to the **existing** Risk Register from Stage 13 with a `Migration` category — not held in a second register. One register, one review cadence, one set of owners; a parallel risk list is a list nobody reviews.

Minimum coverage, each scored P×I like any other risk:

- Legacy data quality worse than assumed (every `⚠️ assumed` row in Step 2 lands here)
- Cutover window unavailable, moved, or shorter than needed
- Reconciliation fails and the decision to proceed or roll back has no owner
- Coexistence period extends — the single most common migration overrun, because nothing forces it to end
- Legacy knowledge leaves with the people who hold it
- Rollback has never been executed

---

### Step 6: Cutover and Coexistence

```markdown
## Cutover

**Window:** {date/time} — **owned by:** {team outside the project, usually}   **Booked:** ✅ / ⚠️ not yet
**Point of no return:** {the step after which rollback is no longer available}
**Rollback trigger:** {the specific observable condition}   **Decision owner:** {named person, available during the window}
**Rollback tested:** ✅ on {date} / ⚠️ never

## Coexistence

**Duration:** {N} weeks   **Cost:** {double entry, reconciliation effort, support load — in person-days}
**Ends when:** {the observable condition, not a date}
**Who decides it has ended:** {named}
```

**The point of no return is stated as a step, not a time.** "After 4 a.m." is not actionable; "after the first write to the new system's ledger" is.

**Coexistence ends on a condition, with a named decider.** A coexistence period that ends "when everyone is comfortable" does not end. This is where migration programmes quietly become permanent dual-running arrangements, at full cost, with nobody having decided anything.

---

### Step 7: Decommissioning (Comprehensive depth, or whenever `abandon`/`archive` rows exist)

The old system's retirement is the migration's actual completion. Record what still has to be true before it can be switched off: retention obligations, archive location and its owner, integration consumers still pointed at it, licences that stop costing money on the day it goes.

**A migration plan with no decommissioning line has not finished planning** — it has planned to build the new system and to keep paying for the old one.

---

### Step 8: Present for Review

```markdown
## Review: Migration Workstream

**Programme type:** {migration | brownfield}

- Entities in scope: {N} — migrate {n} · transform {n} · archive {n} · abandon {n} ({n} abandonments signed off by {names})
- Profiled: {n} of {N} — **{n} still assumed**, each carried as a risk
- Dry runs planned: {n}   ·   Reconciliation rules: {n}, all with a named business signatory: {yes / no — list gaps}
- Cutover window: {date} — owned by {team}, booked {yes/no}   ·   Rollback tested: {yes / never}
- Coexistence: {N} weeks, costed at {N} person-days, ends on {condition}, decided by {name}
- Decommissioning: {planned / not yet — the old system has no retirement date}
- Migration risks added to the Risk Register: {n}

**Full workstream plan saved to:** `{output_path}`

---

**Your response:**
- (a) **Approve** — the migration workstream is planned; proceed to Stage 14
- (b) **Rescope** — entities or strategies need changing
- (c) **Strengthen reconciliation** — the rules or sign-offs are not sufficient
- (d) **Revisit cutover** — the window, rollback or coexistence plan needs work
```

---

## Gate

**This stage has a GATE. Scenario B (§21.10)** — AI asks the entity, quality and window questions → user answers → AI writes the draft → user reviews the file → approves.

The Migration Workstream Plan is written to its output path as `status: draft` **before** approval is requested. On approval, update to `status: approved` and log the decision.

**`gateTier`: `locked`.** The migration strategy sets a baseline that Stage 14's governance plan and every downstream package's assumption about the legacy system rest on — and unlike a resource estimate, it is not cheaply revised later: an `abandon` decision becomes irreversible the day the old system is decommissioned. It is tiered alongside Scope Definition (Stage 11) for the same reason.

**Do not request approval while any of these is open:** an entity with no strategy, an `abandon` with no named sign-off, a reconciliation rule with no signatory or no tolerance, or a cutover with no rollback decision owner. Each is a `_[USER-INPUT-NEEDED]_` marker, and §21 forbids requesting approval while one remains.

---

## Output Artifacts

| Artifact | Location | Purpose |
|----------|----------|---------|
| Migration Workstream Plan | `{pip_root}/migration-workstream-plan.md` | Inventory, sequence, reconciliation, cutover, coexistence, decommissioning |
| Risk Register (updated) | Stage 13's register | Migration risks, category `Migration` — one register, not two |
| Updated state file | `pilc-state.md` | Stage 13b complete; entity counts and cutover date recorded |

---

## Stage Completion Criteria

| Check | Pass Criteria |
|-------|---------------|
| Stage ran for the right reason | `programType` is `migration` or `brownfield`; otherwise this stage was skipped and no artifact exists |
| Inventory complete | Every legacy entity has a strategy; every `abandon` carries a named sign-off |
| Profiling honest | Unprofiled entities are marked `⚠️ assumed` **and** appear as risks — never quietly treated as clean |
| Reconciliation defined | Every migrated or transformed entity has a rule, a numeric tolerance, a named business signatory, and a stated on-failure action |
| Cutover owned | Window identified with its owning team; rollback trigger, decision owner and tested-status recorded |
| Coexistence bounded | Duration, cost, ending condition and the person who decides it has ended |
| Decommissioning addressed | A retirement path exists, or its absence is a recorded decision |
| Risks integrated | Migration risks live in Stage 13's Risk Register, not a parallel list |
| State updated | Stage 13b = complete |
