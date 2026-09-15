# Stage 2.2 — Shape (Layer 2)

> Phase 2 (Operate). Per-package JSON → one `{consumer-output}.json` per DEMAND. The consumer-tailored view.

## Purpose

Assemble each consumer's demanded output by cherry-picking, aggregating, and transforming data drawn from per-package JSON (Layer 1) — never from raw sources.

## Inputs

- `dfe-state.md` `demands.{name}` (the DEMAND spec).
- The relevant `{pkg}-data.json` files produced by gather (2.1).

## Logic

For each DEMAND in the `demands` registry:
1. For each demanded field, read its value from the declared source domain's `{pkg}-data.json`.
2. Apply the DEMAND's transform (pick, rename, aggregate across projects, compute a roll-up, etc.).
3. A missing source-domain value → field = `null` (graceful).
4. Wrap in the metadata envelope with `$package: "AI-DFE"` (demand outputs are DFE-owned aggregations) and `$schema` pointing at the DFE-owned demand/aggregation schema.
5. Validate against the DFE-owned schema (3.1). On failure → block, report, keep prior version.

## Output

One `{consumer-output}.json` per DEMAND, staged for distribution (2.3).

## Hard Rule

Layer 2 NEVER re-reads raw sources. If a needed value isn't in any `{pkg}-data.json`, it is `null` — DFE does not reach back into the source files to "fix" it. This guarantees exactly one extraction point per fact (Layer 1).

## Dashboard pane assembly (a family dashboard demand, where one is shipped)

The dashboard output (`dashboard-data.json`) is assembled entirely from Layer-1 `{pkg}-data.json` files per the demand's field map:

| Output (`data`) | From Layer-1 |
|-----------------|--------------|
| `projects[].packages[]` | each `{pkg}-data` state-derived `{ status, phase, progress, stage, blockers, artifacts }` |
| `projects[].mgmt` / `mgmtDetail` | `pilc/adlc/polc-data` register counts + detail |
| `projects[].po` | **`polc-data.data.po`** (copy 1:1 — POLC now emits the full pane) |
| `projects[].arch` | **`adlc-data.data.arch`** (copy 1:1) |
| `projects[].ux` | **`uxd-data.data.ux`** (copy 1:1) |
| `projects[].gce` | **`gce-data.data`** (copy relevant fields: `complianceTier`, `complianceScore`, `activeAgentCount`, `agents[]`, `nextTierReadiness`, `dashboard`) — `null` if GCE not run |
| `projects[].tge` | **`tge-data.data`** (copy relevant fields: `registerStats`, `riskSummary`, `depthLevel`, `observationHistory[]`) — `null` if TGE not run |
| `projects[].edges[]` | `flo-data.routes` (else canonical chain order) |
| `projects[].governance.gatePolicy` | `pilc-data.data.gatePolicy` (or `polc-data.data.gatePolicy` when PILC absent) — the project-wide policy, one value, not per-package |
| `projects[].governance.gateLatency[]` | See **Governance pane assembly** below |
| `projects[].governance.digestRatio` | See **Governance pane assembly** below |
| `projects[].governance.pendingDigests[]` | Every package's `pendingDigests[]`, concatenated with a `package` field added to each entry |
| `projects[].governance.driftDisposition` | **`gce-data.data.driftDispositions`** (copy 1:1 — GCE now emits the aggregation at Gather; see below for the A6 companion metric) — `null` if GCE not run or the register has no closed/waived entries yet |
| `projects[].governance.setHealth` | **`gce-data.data.setHealth`** (copy 1:1 — GCE counts at Gather from its own Mode 5 roll-ups) — `null` in a single-workspace project and `null` if Mode 5 has never run. See **Set Health** below |
| `projects[].governance.coverage` | **`gce-data.data.coverageSummary`** (copy 1:1 — GCE copies it at Gather from the drift-coverage report the scan itself wrote) — `null` if GCE not run **or** no drift scan has ever run. Populated in single-workspace and set projects alike, unlike `setHealth`. See **Coverage** below |
| `ideas[]` | **`ilc-data.data.ideas`** (enriched: lowercase `stage`, `brief`, `routeTarget`, `files[]`) |
| `ppm` | `ppm-data` summary (mapped to `{ totalProjects, dispatched, pending, strategicFit, topPriority }`) |
| `health` | aggregate over packages (`totalBlockers`, `stalledProjects`, `overallProgress`) |

- The `po`/`arch`/`ux` panes are a **direct copy** of the producing package's pane object — the rich shape was already built at gather (Layer 1). If a producer is absent/unrun, its pane is `null` (graceful; the renderer guards it).
- **Serialize with depth ≥ 20** so nested arrays/objects are not truncated to `@{…}` strings (ISS-014).

## Governance Pane Assembly (Gate Policy)

Unlike `po`/`arch`/`ux`, the governance pane is a genuine Layer-2 **aggregate** across every staged package's own `progress[]` (or equivalent) — no single package emits it whole, because gate policy is a project-wide concern, not one package's artifact.

1. **`gateLatency[]`** — for every package whose `{pkg}-data.json` carries a `progress[]` array with `approvedBy` populated (as of R-7 / 2026-09-11: all six staged packages — `pilc-data`, `adlc-data`, `uxd-data`, `polc-data`, `ilc-data`, `tge-data`; see each package's SOURCE_MAP "Gate-latency producer built" note), emit one entry per completed stage: `{ package, stage, gateTier, draftedOn, approvedOn, approvedBy }`. `gateTier` is read from the package's own core-file stage table (static, package-invariant — not per-project data; DFE ships a small lookup table per package, refreshed if a package's `gateTier` classification ever changes) rather than re-derived per project. A re-entrant stage (`gateTier: —`, e.g. AI-POLC Stages 14-16) never contributes an entry.
2. **`digestRatio`** — `(count of gateLatency[] entries where approvedBy == "policy") / (count of gateLatency[] entries with a non-null approvedBy)`, across ALL packages in `gateLatency[]` combined, for this project. `null` if the denominator is zero (nothing completed yet, or `gatePolicy: full`/absent for the whole project — a `full`-policy project's ratio is always 0, not `null`, once at least one gate has completed; `null` is reserved for "nothing to measure yet").
3. **`pendingDigests[]`** — concatenate every package's own `pendingDigests[]` (already read at Gather), tagging each entry with which package it came from.
4. **`gatePolicy`** — read once from whichever package originated it (AI-PILC normally; AI-POLC when PILC is absent) — never re-derived per package, since it is one project-wide value mirrored everywhere, not a per-package fact.

**Graceful degradation:** a project where every contributing package predates (no `gatePolicy` field anywhere) renders `projects[].governance` as `null` entirely — not a zeroed object — so the dashboard can distinguish "this project has never used gate policy" from "this project uses `full` with a 0 digest ratio."

## Amend / Conform / Waive Rate (A6, §21.3)

`projects[].governance.driftDisposition` (above) is a **direct copy** of `gce-data.data.driftDispositions` for a single workspace — no Shape-time aggregation needed, unlike `gateLatency`/`digestRatio`, because GCE now computes the per-domain counts itself at Gather (the source is one package's own register).

**Set mode (per-team topology).** When `workspace-set-manifest.yaml` is present, this project's `driftDisposition` is instead the **cross-workspace roll-up**: read each member's own `gce-data.json` (one gather pass per member — `operate/gather.md` §Notes) and sum `byDomain[]` counts across members, keyed by `domainTag` (not by team — a domain like `product` can span multiple teams' workspaces). `amendByCause` and `medianTimeToAmendDays` are re-derived across the pooled set of that domain's amend entries, not averaged per-member (a median-of-medians is not the median). A member whose mirror is stale (per AI-GCE's `cross-workspace-rollup.md`) contributes its last-known counts and is flagged `stale: true` on its contribution — never silently excluded.

**Rate presentation.** The renderer computes `amendRate = amend / (conform + amend + waive)` per domain from the raw counts above — DFE ships counts, never a pre-divided rate, so the denominator choice stays visible and re-derivable. Only `amendByCause.designWrong` counts against "the upfront design was wrong" per §21.3 — `worldMoved` and `requirementChanged` are legitimate amends that should not be read as design failures.

## Set Health — Guardrail Freshness, Seeded-Rule Survival, Promotion Yield (§21.3)

Three metrics that only exist for a **per-team set**, copied 1:1 from `gce-data.data.setHealth` (GCE counts them at Gather from the `rollup/` artifacts its own Mode 5 pass wrote — DFE never re-reads a member).

| Field | Is | Target | Reads |
|---|---|---|---|
| `guardrailFreshness` | members on the current `guardrailVersion` ÷ members **measured** | **100% at every Mode 5 pass** | *“Is everyone building against the same rules right now?”* |
| `seededSectionsPresentActive` | seeded memory headings still present **and** `status: active` ÷ seeded headings | **100%** | *“Are the rules we seeded still in force, or have they quietly gone?”* |
| `lessonsPromotedOverHarvested` | learnings with `promotionState: promoted` ÷ learnings harvested | **no target — deliberately** | *“How much of what teams learn becomes something the system enforces?”* |

**`lessonsPromotedOverHarvested` has no target on purpose, and giving it one would break the mechanism it measures.** Promotion is a human decision requiring a durable home (R8); a ratio to hit turns that decision into quota-filling, and the fastest way to raise the number is to promote learnings that should have stayed team-local — which grows the canonical guardrail set, which is the cognitive-load failure the scope ladder exists to prevent (TT-04). It is a **trend to look at**, not a number to move. A ratio that is near-zero over many passes is worth a conversation; so is one near 1.

**The denominators exclude what could not be measured, and the exclusions are reported.** `guardrailFreshness` divides by members that produced a **readable stamp** — a member reporting `unmeasurable: no-stamp` is excluded from both halves and counted in a companion `unmeasured` field. Folding it into the denominator would show a control-plane setup omission as a *staleness* problem and drag a real metric down for the wrong reason; folding it into the numerator would report an unmeasured member as fresh. Likewise `seededSectionsPresentActive` excludes members reporting `no-emission-record`, and `lessonsPromotedOverHarvested` excludes members reporting `format-unrecognised` — in each case the exclusion is a **named count**, never a silent one (`INV-L2-021` loud degradation, `INV-L2-025` coverage).

**Graceful degradation:** a single-workspace project renders `setHealth` as `null` entirely — not a zeroed object — so the dashboard can tell *“this project is not a set”* from *“this set is 0% fresh”*. Same distinction, and same reason, as the `governance` pane's own null rule above.

## Coverage — What the Scan Actually Measured (INV-L2-025)

`projects[].governance.coverage` is a **direct copy** of `gce-data.data.coverageSummary`. GCE reads it at Gather straight from the Scan Summary table of `.governance/drift-coverage.md`, the report the drift scan itself emits. Shape copies it across; it never recomputes coverage, because the scan is the only thing that knows what it could not measure.

**This pane answers a different question from every other governance figure.** The drift disposition counts answer *“what did we find?”*. Coverage answers *“what did we look at?”* — and without it, a clean drift report and a scan that silently measured nothing look identical.

| Field | Is | Reads |
|---|---|---|
| `measured` ÷ `governedElements` | the share of the baseline this scan actually returned a verdict on | *“How much of the design was checked?”* |
| `unmeasured` | elements that returned `unmeasurable` | *“What did the scan give up on?”* |
| `scripted` ÷ `measured` | the share computed by shipped scripts rather than assessed | *“How much of this is reproducible without a model?”* |
| `fidelity` | the report's own ✅ Full / ⚠️ Degraded / ❌ Unknown banner | *“Does the scan itself claim to be complete?”* |

**The renderer divides; DFE ships counts.** Same rule as `driftDispositions` — a pre-divided percentage hides which denominator was chosen, and the whole point of this pane is that the denominator is the interesting part.

**A low `llmAssessed` is not a coverage gap.** Four governed element types — acceptance criteria, security patterns, NFR thresholds and outcomes — are assessed rather than computed **on purpose**. They are measured; they are simply not scripted. Presenting `scripted` as the numerator of a quality ratio would read those deliberate design choices as failures.

**`fidelity: unknown` is never upgraded.** A scan that did not assess its own coverage is reported as degraded, not as clean. Treating a missing banner as ✅ Full would restore exactly the silence INV-L2-025 exists to end.

**Graceful degradation:** `coverage` is `null` when no scan has ever run — not a zeroed object. A zeroed object would say *“we scanned and covered nothing”*, which is a far more alarming and entirely different statement from *“we have not scanned yet”* (`INV-L2-021` loud degradation).

## MANDATORY: mgmtDetail Field-Alias Transform

The dashboard renderer (`renderMgmt()`) expects each register item to have `title` and `path`. The producer packages (PILC, POLC, ADLC) emit varying field names (`summary`, `description`, `lesson`, `risk`). Shape MUST normalise these into the dashboard contract.

### Required object shape per mgmtDetail item:

```json
{
  "id": "DEC-001",
  "title": "Event-driven architecture for integration layer",
  "status": "Approved",
  "path": "projects/PRJ-FLT-fleet-tracking/management_framework/Decision_Log.md",
  "owner": "Solutions Architect",
  "dueDate": "2026-07-01",
  "description": "Extended context (optional)"
}
```

### Field-alias rules (during Shape):

For each register type (`decisions`, `risks`, `changes`, `actions`, `issues`, `lessons`) across PILC, POLC, and ADLC data:

1. **`title`** — map from the first available source field:
   - `decisions[]` → use `summary` field
   - `risks[]` → use `risk` field
   - `changes[]` → use `description` field
   - `actions[]` → use `description` field
   - `issues[]` → use `description` field
   - `lessons[]` → use `lesson` field
   - If the item already has a `title` field → keep it (no override).

2. **`path`** — resolve from the register's known source file:
   - `decisions[]` → `projects/{project}/management_framework/Decision_Log.md`
   - `risks[]` → `projects/{project}/pip/08_Risk_Management/Risk_Register.md` (PILC) OR `projects/{project}/backlog/product-risk-register.md` (POLC)
   - `changes[]` → `projects/{project}/management_framework/Change_Log.md`
   - `actions[]` → `projects/{project}/management_framework/Action_Items.md`
   - `issues[]` → `projects/{project}/management_framework/Issue_Log.md`
   - `lessons[]` → `projects/{project}/management_framework/Lessons_Learned.md`
   - If the item already has a `path` field → keep it (no override).

3. **`owner`** / **`dueDate`** — pass through from the source if present; else omit (renderer guards).

4. **Roll-up counts** — `projects[].mgmt` = `{ decisions: N, risks: N, changes: N, actions: N, issues: N, lessons: N }` derived from the array lengths of the merged detail.

### Merge logic (multi-package registers):

The management_framework spine is shared. PILC contributes during initiation, ADLC during architecture, POLC during operations. Shape merges all contributors' register entries into one `mgmtDetail` per register type, deduplicated by `id`. When IDs conflict, the latest `lastUpdated` wins.

## MANDATORY: Artifact List Population from Progress

When a package's Layer-1 `{pkg}-data.json` has `progress[]` (stage-level) but an empty or missing `artifacts[]`, Shape MUST derive file-level artifacts from the progress array combined with the known deliverable catalog.

### Derivation rules:

For each package in each project:

1. If `artifacts[]` is already populated with objects → use as-is (apply the Artifact Object Transform above for any plain strings).
2. If `artifacts[]` is empty or `null`, AND `progress[]` exists with completed stages:
   - Look up the package's known deliverable list (from the family's published artifact catalog — see below).
   - For each known deliverable, determine status:
     - If the stage that produces it has `status: "Complete"` in `progress[]` → `"produced"`
     - If the stage is the current active stage → `"in-progress"`
     - Otherwise → `"pending"`
   - Set `path` from the output-root (Package output-root resolution table above) + the deliverable's file name.
   - Set `name` from the deliverable's display name.

### Per-package deliverable catalogs:

| Package | Known deliverables (file name → display name) |
|---|---|
| AI-ILC | `idea-register.md` → Idea Register, `evaluation-scorecard.md` → Evaluation Scorecard, `Approved_Idea_Brief.md` → Approved Idea Brief |
| AI-PILC | `01_Intake_Analysis.md` → Intake Analysis, `02_Requirements_Analysis.md` → Requirements Analysis, `03_Scope_Statement.md` → Scope Statement, `04_Feasibility_Assessment.md` → Feasibility Assessment, `05_Stakeholder_Register.md` → Stakeholder Register, `06_Risk_Register.md` → Risk Register, `07_Communication_Plan.md` → Communication Plan, `08_Business_Case.md` → Business Case, `09_Project_Charter.md` → Project Charter, `10_Resource_Plan.md` → Resource Plan, `11_Management_Framework.md` → Management Framework, `PROJECT_INITIATION_PACKAGE.md` → PIP Assembly |
| AI-POLC | `product-vision.md` → Product Vision, `roadmap.md` → Product Roadmap, `epics/` → Epic Definitions, `prioritization-scorecard.md` → Prioritization Scorecard, `sprint-backlog.md` → Sprint Backlog, `release-plan.md` → Release Plan, `acceptance-criteria.md` → Acceptance Criteria, `stakeholder-feedback.md` → Stakeholder Feedback, `definition-of-ready.md` → Definition of Ready, `definition-of-done.md` → Definition of Done, `product-risk-register.md` → Product Risk Register, `velocity-tracking.md` → Velocity Tracking, `retrospectives/` → Sprint Retrospectives, `PRODUCT_BACKLOG_PACKAGE.md` → Product Backlog Package |
| AI-UXD | `01_Research_Synthesis.md` → Research Synthesis, `02_Personas/` → Persona Profiles, `03_Journey_Maps/` → User Journey Maps, `04_Information_Architecture.md` → Information Architecture, `05_User_Flows/` → User Flow Diagrams, `06_Wireframe_Specifications/` → Wireframes, `07_Design_System/` → Design System, `08_Component_Library/` → Component Specifications, `09_Accessibility_Baseline.md` → Accessibility Baseline, `10_Prototypes.md` → Prototypes, `11_Usability_Test_Plan.md` → Usability Test Plan, `12_Usability_Results.md` → Usability Results, `13_Design_System_Docs.md` → Design System Docs, `14_Dev_Handoff/` → Dev Handoff Specs, `UX_DESIGN_PACKAGE.md` → UX Package |
| AI-ADLC | `01_Architecture_Vision.md` → Architecture Vision, `02_System_Context.md` → System Context (C4-L1), `03_Container_Diagram.md` → Container Diagram (C4-L2), `04_Technology_Stack.md` → Technology Stack, `05_Security_Identity.md` → Security Architecture, `06_Data_Architecture.md` → Data Architecture, `07_API_Architecture.md` → API Architecture, `08_Integration_Architecture.md` → Integration Architecture, `09_Infrastructure.md` → Infrastructure, `10_NFR_Specifications.md` → NFR Specifications, `11_Component_Diagrams.md` → Component Diagrams (C4-L3), `ADR/` → Architecture Decisions, `ARCHITECTURE_PACKAGE.md` → Architecture Package |

For folder-type deliverables (ending with `/`), generate a parent artifact object with nested `files[]` from the folder scan in Layer-1 data (if available).

### Non-negotiable rule:

An empty `artifacts[]` array for a package that has completed stages is a **shape bug** — it means the dashboard shows no documents for a package the user has fully run. The derivation MUST populate at least the stage-matched deliverables.

## MANDATORY: portfolioHealth Mapping

The dashboard renderer reads `D.portfolioHealth` to render a Portfolio Health section in the Stats tab (KPIs, per-project health table, alerts). Shape MUST produce this object when `ppm-data.json` is available.

### Source: `ppm-data.data`

### Mapping rules:

```
D.portfolioHealth = {
  lastRefreshed: ppm-data.$generatedOn,
  size: {
    active:  ppm-data.data.summary.active,
    paused:  ppm-data.data.summary.paused,
    retired: ppm-data.data.summary.retired
  },
  overallHealth: derive from project RAGs (all green → "healthy", any red → "at-risk", else "mixed"),
  kpis: {
    totalActive:      ppm-data.data.summary.active,
    overallProgress:  D.health.overallProgress (computed from packages),
    onTrack:          count of ppm-data.data.projects[] where healthRag == "green",
    atRisk:           count where healthRag == "amber",
    blocked:          count where healthRag == "red",
    totalBudget:      null (not tracked by PPM currently),
    budgetConsumed:   null,
    openRisks:        sum of all projects' risk counts from mgmt.risks,
    criticalRisks:    count of risks with status "Blocked" or severity "High"
  },
  projectHealth: ppm-data.data.projects[].map(p => {
    id:        p.projectId,
    name:      p.name,
    priority:  p.priority || "P" + index,
    health:    p.healthRag || "green",
    progress:  look up from projects[].progress (matched by projectId),
    budget:    "on-track" (default — no budget tracking yet),
    timeline:  "on-track" (default — derive from release dates when available),
    topRisk:   first open risk title from that project's mgmtDetail.risks[]
  }),
  alerts: derive from:
    - any project with healthRag == "red" → { type: "critical", description: "{name} is RED", action: "Review blockers" }
    - any project stalled > 7 days → { type: "warning", description: "{name} stalled", action: "Investigate" }
    - upcoming cadence events → { type: "info", description: ppm-data.data.cadence.nextPortfolioSync, action: "" }
    - if no alerts → [{ type: "info", description: "All projects healthy", action: "" }]
}
```

### Graceful degradation:

- If `ppm-data` is absent or `status: not-run` → `D.portfolioHealth = null` (renderer guards with `if (ph) {}`).
- If individual fields are null (budget, cadence) → use defaults/nulls as shown above.

## MANDATORY: Artifact Object Transform

The `packages[].artifacts` array in `dashboard-data.json` MUST contain **objects**, never plain strings. The dashboard renderer (`renderPM()`) accesses `.name`, `.status`, and `.path` on each item — plain strings produce `undefined` across the board.

### Required object shape per artifact:

```json
{
  "name": "01_Architecture_Vision.md",
  "status": "produced",
  "path": "projects/PRJ-FLT-fleet-tracking/architecture/01_Architecture_Vision.md"
}
```

### Transform rules (during Shape):

For each package in each project:

1. Read the `artifacts` field from the package's Layer-1 `{pkg}-data.json`.
2. **If items are already objects** with `name` and `status` → pass through (add `path` if missing using the output-root resolution below).
3. **If items are plain strings** (file names only) → transform each to an object:
   - `name` = the string value
   - `status` = derive from context:
     - File name matches a deliverable the package has produced (package status is `complete`, or the artifact's stage is marked done in `progress[]`) → `"produced"`
     - Package is `active` and artifact belongs to the current stage → `"in-progress"`
     - Otherwise → `"pending"`
   - `path` = resolve from the package's known output root (see table below) + the file name

### Package output-root resolution:

| Package code | Output root pattern (relative to `pdlc-ws/`) |
|---|---|
| AI-ILC | `ideas/{idea-folder}/` |
| AI-PILC | `projects/{project}/pip/` |
| AI-PPM | `portfolio/` |
| AI-POLC | `projects/{project}/backlog/` |
| AI-UXD | `projects/{project}/ux/` |
| AI-ADLC | `projects/{project}/architecture/` |
| AI-DWG | `projects/{project}/` (workspace root) |
| AI-GCE | `.governance/` |
| AI-TGE | `.governance/testing/` |
| AI-FLO | `routing/` |

When a package's output root or project context cannot be resolved → `path` = `null` (graceful; link won't work but name/status still display).

### Non-negotiable rule:

A plain-string artifact array is a **shape bug**. The schema (`dashboard-data.schema.json`) requires each item to be an object with at minimum `name` and `status`. DFE validation (3.1) will block the write if this contract is violated.

## `DAT__ aggregate`

`DAT__ aggregate` runs ONLY this stage (plus distribute), assuming per-package data is already fresh — a cheap way to refresh consumer views without re-gathering.
