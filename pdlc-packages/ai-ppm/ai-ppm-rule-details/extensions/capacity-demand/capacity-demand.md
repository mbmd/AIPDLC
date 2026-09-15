<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension E4: Portfolio-Level Capacity & Demand

**Stages affected:** 3 (Strategic Alignment), 8 (Portfolio Dashboards)
**Adds:** Supply vs. demand visualization, over-allocation detection, capacity-constrained scheduling

---

## Additional Steps for Stage 3 (after Step 3.5)

### Step 3.E4.1: Build Resource Supply Model

Elicit available capacity from user:

```
Q-{NN}: What resource capacity is available for portfolio execution?

List key teams/roles and their available capacity (FTE or hours/week):

| # | Team / Role | Available FTE | Shared Across | Notes |
|---|-------------|:-------------:|---------------|-------|
| 1 | {e.g., Platform Team} | {N} | {projects using them} | {constraints} |
| 2 | {e.g., Senior Architect} | {N} | {projects} | {part-time} |
| 3 | {e.g., QA Team} | {N} | {projects} | {seasonal} |
```

### Step 3.E4.2: Build Resource Demand Model

From PIP resource plans (read via PILC — same layer, direct), aggregate demand:

```markdown
## Resource Demand (from PIPs)

| Team / Role | Project A | Project B | Project C | Total Demand | Supply | Gap |
|-------------|:---------:|:---------:|:---------:|:------------:|:------:|:---:|
| Platform Team | 3 FTE | 2 FTE | 1 FTE | 6 FTE | 4 FTE | -2 🔴 |
| Senior Architect | 0.5 | 0.5 | 0.3 | 1.3 FTE | 1 FTE | -0.3 🟡 |
| QA Team | 1 | 2 | 1 | 4 FTE | 5 FTE | +1 🟢 |
```

### Step 3.E4.2b: Platform Load Is Demand, Not Supply (C5)

The demand table above already lists "Platform Team" as a **supply** row — a shared resource that projects consume. That is correct for a platform team staffed as a service desk. It is **wrong** for a platform team that is running its own product backlog (AI-POLC `strategy/team-domain-planning.md` Rule 1b), and getting it wrong in that case is what causes the same platform team to be simultaneously over-allocated and unable to say what it is working on.

**The distinction, and how to tell which you have:**

| | Platform team as **pure supply** | Platform team as a **product team** |
|---|---|---|
| How it works | Requests arrive; people are allocated to projects | It has a backlog, a roadmap and outcomes; consuming teams are its users |
| Where it belongs here | a Supply row, as today | a Supply row **and** a demand *source* — its own roadmap consumes its capacity before any project gets any |
| Signal | no `team-topology-map.md`, or type is not `platform` | `team-topology-map.md` types it `platform` **and** it has epics in the backlog |

**When the second applies, record its own roadmap as a first-class demand column** before allocating what is left:

```markdown
## Resource Demand (from PIPs + platform roadmaps)

| Team / Role | Own roadmap | Project A | Project B | Total Demand | Supply | Gap |
|-------------|:-----------:|:---------:|:---------:|:------------:|:------:|:---:|
| Platform Team | 2 FTE | 3 FTE | 2 FTE | 7 FTE | 4 FTE | -3 🔴 |
```

**Why the `Own roadmap` column cannot be folded into the project columns.** Folded in, the platform team's own capability work looks like project work and is the first thing cut when contention appears — which is precisely how a platform decays while every individual decision looks reasonable. Held as its own column, cutting it is still available as option (b) below, but it is a **visible** choice with a named consequence rather than a rounding error.

**A platform team with a backlog and no `Own roadmap` figure is a gap to report, not a zero to assume.** Zero means the team has deliberately committed its whole capacity to project demand this period, which is a real and sometimes correct decision; blank means nobody asked.

**Enabling teams appear in neither table.** They are not supply (they do not take allocations) and not demand (they have no backlog). They appear in the topology's Enabling Engagement Register with their exit dates, and E4 names them in its exclusion note so their absence is legible.

### Step 3.E4.3: Identify Contention

```
⚠️ Capacity contention detected:

| Resource | Demand | Supply | Over-allocated By | Affected Projects |
|----------|:------:|:------:|:-----------------:|-------------------|
| Platform Team | 6 FTE | 4 FTE | 2 FTE (50% over) | A, B, C |

Options:
(a) Sequence projects to avoid overlap (extend timelines)
(b) Reduce scope of lower-priority projects
(c) Acquire additional capacity (hire/contract)
(d) Accept reduced velocity for all (shared allocation)

This contention MUST be resolved before dispatch (Stage 6).
```

---

## Additional Steps for Stage 8 (after Step 8.5)

### Step 8.E4.1: Capacity Dashboard Section

Add to portfolio-health-dashboard.md:

```markdown
## Resource Capacity & Demand (Extension E4)

### Supply vs. Demand

| Team / Role | Supply | Demand | Utilization | Status |
|-------------|:------:|:------:|:-----------:|:------:|
| {team} | {N FTE} | {M FTE} | {pct}% | {🟢≤85% / 🟡86-100% / 🔴>100%} |

### Over-Allocation Alerts

| Resource | Over By | Affected Projects | Risk |
|----------|:-------:|-------------------|------|
| {team} | {N FTE} | {list} | {timeline impact} |

### Capacity Trend

| Period | Avg Utilization | Trend |
|--------|:--------------:|:-----:|
| This month | {pct}% | {↑↓→} |
| Last month | {pct}% | — |
| 3-month trend | {direction} | — |

**Capacity health:** {Sustainable / Strained / Critical}
```

---

*This extension makes resource contention visible BEFORE it becomes a delivery crisis.*
