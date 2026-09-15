# AI-FLO — PDLC Family Overlay

> **Purpose:** Family-specific routing behaviors for PDLC that FLO's universal core engine does not contain. Loaded when FLO operates on the PDLC family (detected via `FAMILY_INTERFACE.md` family: PDLC).

---

## PDLC-Specific Entity Type

PDLC's primary entity is a **project**, identified by `projectId` (format: `PRJ-{ABBREV}-{YYYY}-{NNN}`). This maps to the universal `entityId` field in markers.

Secondary entity: **idea** (from AI-ILC), identified by `ideaId`. Ideas transform into projects at AI-PILC (lineage: `derivedFrom: {ideaId}`).

---

## PDLC Dispatch Model (PPM -> Project Layer)

PDLC uses AI-PPM (portfolio engine) to authorize entity flow. When AI-PPM produces a dispatch authorization (`DA-*.md`), FLO reads it as a routing trigger:

**What FLO reads:**
- `pdlc-ws/portfolio/ppm-state.md` — portfolio state marker
- `dispatch-authorizations/DA-*.md` — per-entity authorization (carries entityId + constraints)

**What FLO does:**
- On detecting a new `DA-*.md`: register the entity in `flo-state.md` with initial position = first edge from PILC
- Apply any constraints from the authorization (e.g., skip list)
- Alert operator: "New entity authorized: {entity-id}. Initial routing targets: {edges from bindings}"

> This is an **overlay trigger** — the core engine's `advance` command does the actual routing. The overlay just defines how PDLC entities enter the graph.

---

## PDLC Skip Profiles

PDLC supports per-entity skip profiles (e.g., "backend service — skip AI-UXD"):

```yaml
# In flo-state.md entity entry:
skip: [AI-UXD]    # edges to these packages are suppressed for this entity
```

**Effect on gate matching:** When `check` evaluates outbound edges, skipped packages are excluded. The entity advances to the next non-skipped edge.

**How set:** Operator command: `override [entity-id] skip [package]` or from PPM dispatch authorization constraints.

---

## PDLC Fan-In Specifics

From `FAMILY_BINDINGS.md`:

| Consumer | Waits For | Gate Behavior |
|----------|-----------|---------------|
| AI-DWG | AI-ADLC + AI-POLC + AI-UXD | All-3 required (AP mandatory; PBP/UXP = enrichment) |
| AI-POLC | AI-PILC + AI-ADLC + AI-UXD | Accept-any (enrichment from each) |
| AI-PPM | AI-ILC + AI-PILC | Accept-any (registers both ideas and projects) |

**Refinement:** For AI-DWG's fan-in, AI-ADLC is mandatory (gate step 4 BLOCK if absent); AI-POLC and AI-UXD are optional (gate step 5 DEGRADE). This is already encoded in AI-DWG's gate contract — FLO reads it naturally.

---

## PDLC Marker Sources

| Package | Marker | Entity Field |
|---------|--------|-------------|
| AI-ILC | `ilc-state.md` | `ideaId` |
| AI-PILC | `pilc-state.md` | `projectId` |
| AI-ADLC | `adlc-state.md` | `projectId` |
| AI-UXD | `uxd-state.md` | `projectId` |
| AI-POLC | `polc-state.md` | `projectId` |
| AI-DWG | `dwg-state.md` | `projectId` |
| AI-GCE | `gce-state.md` | `projectId` |
| AI-TGE | `tge-state.md` | `projectId` |
| AI-PPM | `ppm-state.md` | `projectId` |
| AI-DFE | `dfe-state.md` | — (family-scoped) |

---

## PDLC Roll-Up (to PPM)

When AI-PPM requests a portfolio roll-up, FLO compiles:
- All tracked project entities, their current positions, and days-in-stage
- Any active conflicts or holds
- Entities ready to advance but awaiting operator confirmation

This is a **read** from `flo-state.md` — no family-specific logic needed beyond knowing PPM is the consumer.

---

## PDLC Governance Spine Integration

PDLC uses a shared governance spine (`management_framework/`). FLO appends:
- `FLO-D-NNN` — Routing decisions (overrides, holds, releases)
- `FLO-I-NNN` — Flow issues (conflicts, stalls)

Routine hops logged ONLY in `routing-log.md` — not in the spine.

---

## Drift Routing (Midflight Drift Governance)

AI-GCE detects midflight design drift and logs it to `.governance/drift-register.md`. FLO routes each drift entry to the owning package by its `domainTag`. FLO carries and routes — it never interprets or disposes the drift.

```yaml
# Drift routing — domain tag → target package
driftRouting:
  architecture: AI-ADLC
  data: AI-ADLC
  infrastructure: AI-ADLC
  ux: AI-UXD
  product: AI-POLC
# No `governance` route — GCE's own governance layer is not a DWG baseline element,
# so it cannot drift; stale/edited rules are handled by GCE re-derivation, not drift.
```

**Behavior:** on `DFT__ route` (or automatically during `advance` pre-check), FLO reads the register **read-only** (via `manifest.files.driftRegister`), reads each OPEN entry's **envelope** (`driftId`+`domainTag`+`status`), resolves `domainTag` → target, and records the brokering decision in its own `.flo/routing-log.md`. When the owning package asks (inbox pull), FLO hands it the drift **address** — never the body. Unresolved HARD drift blocks gate advance via conflict **C10** (flag-and-hold). Advisory drift is not brokered unless `DFT__ route advisory`. Full logic: `route/drift-routing.md`.

> FLO **never writes** the drift register — GCE is the sole writer (INV-L4-006). FLO reads the envelope read-only and records brokering only in its own `.flo/routing-log.md`. Drift state reconciles to GCE **only through the versioned baseline** (DWG writes `vN+1`; GCE reads it to close entries).

> **Requested changes ride the same routes — no new route (X12).** A team asking for a locked element to change (`ai-dwg/…/mapping/team-charter-generation.md` §Asking for a Change) produces a register entry marked `origin: request` instead of `origin: detection`. **FLO does not read `origin` and must not branch on it:** the envelope it routes on is still `driftId` + `domainTag` + `status`, and a requested architecture change goes to AI-ADLC through the `architecture` route exactly as a detected one does. The `driftRouting` map above is therefore complete as written and needs no `request` entry. This is deliberate — a separate route for requests would create a second queue with its own cadence and its own owner, and requests, being the half nobody is forced to answer, are the half that would wait in it.

> **Set mode (R2).** The `driftRouting` map above is unchanged in a per-team set — routes are still by `domainTag`, never by team. What changes is only WHERE the register lives: in `per-team`/`hybrid` topology it is the Layer-2 roll-up (`{slug}-management/rollup/drift-rollup.md`, written by AI-GCE Mode 5), carrying one extra envelope field (`team`) so FLO's routing decision can note which member a drift entry came from. FLO still never writes it — see `route/drift-routing.md` §Discovery for the full resolution rule.

---

## Hand-off Mode (Elected FLO Hand-off)

PDLC records the user's `handoffMode` election as a shared project parameter (`contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md`; storage `OUTPUT_AND_STATE_CONTRACT.md` §10.1). FLO **reads** it; the lifecycle packages elicit it (whichever the user runs first). This section says only *where* — the mechanism is the core's `route/handoff-execution.md` Step 2a.

```yaml
handoffMode:
  read-from:                                   # first hit wins; absent everywhere → manual
    - "{project_root}/pip/pilc-state.md"       # Handoff Mode row (originator, usual case)
    - "{project_root}/backlog/polc-state.md"   # when PILC is absent
    - "{project_root}/architecture/adlc-state.md"
    - "{project_root}/ux/uxd-state.md"
    - "pdlc-ws/ideas/ilc-state.md"             # pre-project: an idea's election, adopted by PILC at Step 1b
  authority: "{project_root}/management_framework/Decision_Log.md"   # latest handoffMode row = current
  election-row-prefix: FLO-D                   # when HND__ mode runs in a FLO session; else the active package's {PHASE}-{ABBREV}-D-{N}
  record-path: "_FLO_/handoffs/HO-{projectId}-{NNN}.md"
  orchestrator-hook: session-orchestrator.md § Hand-off Intake   # reads an open record at session start
```

**PDLC specifics.** (a) Elected hand-offs apply to the Layer-2 lifecycle chain only — ILC → PILC → {ADLC, UXD, POLC} → DWG, and PPM dispatch entry. AI-GCE / AI-TGE activate inside the generated Layer-3 workspace, not through FLO here, so `handoffMode` is deliberately **not** projected into DWG's manifests. (b) A fan-in target (AI-DWG) starts autonomously only once its readiness check is satisfied; until then it is a hold, as today. (c) An idea's `ilc-state.md` election carries into the project spine when AI-PILC adopts it (its Step 1b) — after that the project spine's latest row is the authority, exactly as for `gatePolicy`.

---

## Data Refresh Signal Policy

Governs whether FLO emits data-refresh signals to AI-DFE when a PDLC project advances (per `ai-dfe-rule-details/contracts/SIGNAL_CONTRACT.md`). Read by FLO Position-Tracking Step 7 + Handoff Step 5b.

```yaml
dfeRefreshGranularity: stage-advance    # gate-only | stage-advance | off
```

**PDLC = `stage-advance`.** PDLC's early packages (AI-ILC, AI-PILC, AI-POLC) update their `*-state.md` `stage` field at each internal gate, so `stage-advance` gives the dashboard **real-time funnel progression** (e.g., ideas moving through the ILC funnel) rather than only a final "complete" tick. Each signal still triggers only a **scoped** refresh of the one advancing package, and DFE dedups same-package/same-timestamp signals, so the extra frequency stays cheap.

| Value | FLO emits when… |
|-------|-----------------|
| `gate-only` | a marker `status` changes to `complete` |
| `stage-advance` **(PDLC)** | any `stage`/`status` field change within a running package |
| `off` | never |

---

*PDLC overlay for AI-FLO | Loaded when family: PDLC detected | Author: Maheri*
