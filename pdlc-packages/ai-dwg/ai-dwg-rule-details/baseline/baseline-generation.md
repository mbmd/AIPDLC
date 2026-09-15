<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Baseline Generation — Governed Elements, Versioning, Archive

## Purpose

Defines how AI-DWG produces and versions the **baseline** — the DWG-owned snapshot of the workspace truth that drift governance (AI-GCE) measures reality against. DWG is the **sole writer** of the baseline. This file covers governed-element extraction from peer inputs, the `baseline-manifest.yaml` schema, monotonic versioning, and the archive structure.

**Output:**
- `pdlc-ws/projects/{projectId}/baselines/v{N}/baseline-manifest.yaml` — full governed surface at version N
- `pdlc-ws/projects/{projectId}/baselines/v{N}/snapshot-meta.yaml` — version metadata
- `pdlc-ws/projects/{projectId}/baselines/current/` — copy/pointer to latest (deployed to workspace)

**Condition:** Always (every generation produces v1; every re-baseline bumps the version).

**Grounding:** Implements `MIDFLIGHT_DRIFT_GOVERNANCE_DESIGN.md` §4. DWG generation side.

---

## MANDATORY: Stage Sub-Role — Systems Engineer + Audit Specialist

Systems Engineer (governed-surface modeling) layered with Audit Specialist (version integrity, immutable snapshots). ADDS a dimension — does NOT replace the primary role.

### Behavioral Shifts
- The baseline is the single source of truth reality is measured against — capture what MUST hold, not everything
- Version integrity is sacred — monotonic, immutable snapshots, never rewrite a superseded version
- Distinguish hard-governed (blocks gate) from advisory (informs) deliberately

### Anti-Patterns
- Do NOT let any package other than DWG write the baseline
- Do NOT mutate an archived version
- Do NOT over-govern — not every line is a governed element; pick the structural truths

---

## DWG as Sole Baseline Writer

**Rule: Only DWG writes the baseline.** When POLC/ADLC/UXD change the design, they update their artifacts; DWG detects the delta and re-versions as the sole custodian. One writer, one version counter, immutable prior snapshots.

---

## Governed Element Extraction (at Generation Time)

As DWG maps peer inputs → workspace, it also extracts **governed elements** — addressable design decisions with stable IDs that reality will be measured against.

| Source | Governed Element Type | Example | Locked? |
|--------|----------------------|---------|:-------:|
| AP `component-design.md` | `component-boundary` | Module boundaries from C4 L3 | hard |
| AP `technology-stack.md` | `technology-choice` | Primary language: TypeScript | hard |
| AP `api-architecture.md` | `api-contract` | REST versioning: URI path | hard |
| AP `data-architecture.md` | `data-model` | Schema/table structure | hard |
| AP `data-architecture.md` §System of Record (Step 3b) | `data-ownership` | `orders` is written only by BC-fulfilment | hard |
| AP `security-identity.md` | `security-pattern` | Auth mechanism, encryption | hard |
| AP `quality-attributes.md` | `nfr-threshold` | p95 < 200ms | hard |
| UXP design tokens | `design-token` | Token taxonomy | hard |
| PBP Tier 2 ACs | `acceptance-criteria` | Story ACs (EARS/G-W-T) | hard |
| PBP `po.outcomes[]` (per epic) | `outcome` | Expected KPI/hypothesis outcome for EPIC-003 | **advisory** (A2) |
| AP naming conventions | `naming-convention` | camelCase variables | advisory |

**Locked (`hard`)** = drift blocks a gate. **Advisory (`locked: false`)** = drift informs, never blocks.

Element IDs are stable and sequential per category: `ARCH-001`, `UX-001`, `PROD-001`, `ADV-001`.

### `delegationBoundary` — what `locked: false` permits (B1)

`locked` has always answered *does drift block a gate?* It now answers a second question at the same time, for one audience: **an external build engine reading the seeded surface asks whether a decision is settled or open to refinement**, and `locked: false` alone does not tell it where refinement stops.

**Every element derived from the Architecture Package that carries `locked: false` MUST also carry a `delegationBoundary`** — one sentence stating what may move and what may not:

```yaml
  - elementId: ARCH-007
    type: technology-choice
    description: "Persistence technology: PostgreSQL"
    source: ap/data-architecture.md
    locked: false
    delegationBoundary: "The persistence library and its access pattern may change;
                         the persistence boundary (which context owns which entity) may not."
```

**No new flag was added, deliberately** — a parallel `delegated:` boolean would create two fields that can disagree, and the first time they did nobody would know which was authoritative. Delegation *is* `locked: false`; the boundary is what makes it a decision instead of an omission.

| Situation | Result |
|---|---|
| AP-derived, `locked: true` | No boundary field. Settled. |
| AP-derived, `locked: false`, boundary present | Delegated within the stated edge |
| AP-derived, `locked: false`, **boundary absent** | **A generation error DWG reports rather than emits.** An unbounded delegation is not a decision, and shipping it into the seed tells an external engine it may do anything |
| Not AP-derived (`outcome`, PBP/UXP elements) | Out of scope — no boundary field. `outcome`'s advisory status is a product decision with its own rationale (A2) |

**Advisory elements are the case that clarifies the rule.** `ADV-001` (`naming-convention`) was already `locked: false`, meaning only *"we do not enforce this"*. With a boundary it now means *"we decided how far this may move"* — e.g. *"may deviate where an existing third-party interface dictates; may not introduce a third convention"* — which is a different and considerably more useful statement.

**Where it goes downstream:** under `buildProfile: aidlc`, both the mark and its boundary are seeded into the `aidlc/` tree for the external engine's inception stages to read (frozen contract §2b). It is a **feedforward** statement: the seed asks the engine to affirm a locked decision, and nothing in PDLC currently verifies that it did.

### The `outcome` Element (A2)

Extracted from `po.outcomes[]` (AI-POLC's epic-level hypothesis set — `data-schema/polc-data.schema.json`) at generation time, one `outcome` element per epic that has a complete hypothesis set:

| Field | Source |
|---|---|
| `epic` | `po.outcomes[].epicId` |
| `expectedOutcome` | `po.outcomes[].expectedOutcome` |
| `target` | `po.outcomes[].successCriterion` |
| `measurementSource` | `po.outcomes[].validationMethod` |
| `evaluationDate` | derived — the epic's release date + the validation method's normal observation window; the epic's own `killCriterion` is carried as an annotation, not a separate governed field |

**`locked: false` by default (advisory) — always, no exception this element type can be promoted out of.** An outcome miss informs the product owner and opens an Amend disposition; it does not block a developer's gate the way a `component-boundary` or `api-contract` miss does. An owner MAY promote a specific `outcome` element to `locked: true` for a given epic (e.g. a regulated KPI that must not silently drift) — this is a per-element owner choice recorded like any other baseline edit, never a type-wide default.

### The `data-ownership` Element (D5)

Extracted from the **System of Record** table AI-ADLC writes at Stage 9 Step 3b (`design/data-architecture.md`) — one element per entity that has a recorded system of record:

| Field | Source |
|---|---|
| `entity` | the entity's storage name (the table / collection the schema actually creates, not the domain label) |
| `ownedBy` | the single system-of-record `BC-*` |
| `writersAllowed` | the owner, plus any explicitly recorded exception |
| `readers` | the recorded reader contexts (informational — readers are never a violation) |

`locked: true` by default, like every other `data-architecture.md`-derived element. A context writing an entity it does not own is a structural violation of the design, not a style preference: two writers of one entity is the failure mode the system-of-record decision exists to prevent, and it fails silently until they disagree.

**Extracted only from the table, never from prose.** An entity AI-ADLC discussed but did not put in the System of Record table produces **no element** — and AI-GCE's coverage report names it as unmeasured rather than implying it was checked. Inventing an owner from a paragraph would put a guess into the governed surface with the same standing as a decision.

> **A candidate baseline never infers `data-ownership`, and the reason is not caution.** The candidate path derives ownership evidence from `tablesWritten` — the writers observed in the code. An ownership element inferred from the observed writers and then checked against those same writers **can never fail**: it would emit a confident `pass` for every entity, including ones with three writers, because whatever the code does becomes the declaration. That is worse than no check, since it manufactures a green result. `data-ownership` therefore joins `api-contract`, `design-token`, `acceptance-criteria`, `security-pattern` and `nfr-threshold` on the list a candidate baseline does not produce (see the Candidate Element Extraction table below). `tablesWritten` is still used — as the comparator's **evidence** on a designed baseline, where the declaration came from a human decision instead.

---

## baseline-manifest.yaml Schema

```yaml
# DWG Baseline vN — Governed Surface
---
baselineVersion: vN
projectId: PRJ-{ABBREV}-{YYYY}-{NNN}
storyStyle: {from polc-state.md — ears | invest | job-story | freestyle | hybrid}
platformTargets: [kiro, claude-code]        # from Config Gate Q2
dwgBuildVersion: {semantic}
peerInputs: [adlc, polc, uxd]               # which inputs present at generation
buildProfile: {spec-driven | aidlc | freestyle}   # derived governance signal; OMIT for manual/AI-assisted → GCE Standard mode. Does not change DWG output or the governed surface

# ─── Hard-Governed Elements (drift = BLOCK at gate) ───
governedElements:
  architecture:
    - elementId: ARCH-001
      type: component-boundary
      description: "Module boundaries from C4 L3"
      source: ap/component-design.md
      locked: true
  ux:
    - elementId: UX-001
      type: design-token
      description: "Design token taxonomy"
      source: uxp/design-tokens.md
      locked: true
  product:
    - elementId: PROD-001
      type: acceptance-criteria
      description: "ACs for SPEC-001"
      source: pbp/tier2/story-elaboration.md
      locked: true

# ─── Advisory Elements (drift = INFORM, no block) ───
advisoryElements:
  - elementId: ADV-001
    type: naming-convention
    description: "camelCase for variables"
    source: ap/technology-stack.md
    locked: false
  - elementId: OUT-001
    type: outcome
    description: "EPIC-003 expected outcome: lockout tickets drop below 15/week"
    source: pbp/po.outcomes[epicId=EPIC-003]
    expectedOutcome: "Lockout tickets < 15/week"
    target: "Lockout tickets drop below 15/week within 4 weeks of release"
    measurementSource: usage-signal
    evaluationDate: "{ISO — release date + observation window}"
    locked: false                               # always false by default; owner may promote per-element

# ─── Disposition Ledger (closure + retirement provenance) ───
dispositionLedger:
  - driftId: DRF-001
    disposition: amend            # conform | amend | waive | retire
    fromVersion: v1
    toVersion: v2
    element: ARCH-002
    rationale: "…"
    cause: design-wrong            # design-wrong | world-moved | requirement-changed — required when disposition == amend (§21.3); the disposing package supplies it in its digest-ready payload
  - driftId: DRF-021               # a context-scoped retirement
    disposition: retire
    scope: context                 # element (default, omitted) | context
    contextId: BC-legacy-billing
    removedElements: [ARCH-014, DATA-OWN-004, ADV-009]   # every element dropped, listed — never implied
    dependencyCheck: passed        # passed | waived-by-owner — see the four checks in AI-GCE's drift-register.md
    fromVersion: v7
    toVersion: v8
    rationale: "Replaced by BC-billing; last consumer migrated {date}"
    resolvedBy: AI-ADLC
    timestamp: {ISO}
    resolvedBy: AI-ADLC
    timestamp: {ISO}

# ─── Version History ───
previousVersions:
  - v1: { timestamp: "{ISO}", note: "Initial generation" }
---
```

### The optional `check:` block — what makes an element machine-checkable (F1/X10)

A governed element may carry an optional `check:` block: the **machine-checkable declaration** AI-GCE's scripted comparators read. It follows the precedent the `outcome` element set above — type-specific fields alongside the universal ones — and it is the difference between an element that is *described* and one that can be *measured*.

```yaml
governedElements:
  architecture:
    - elementId: ARCH-001
      type: component-boundary
      description: "Module boundaries from C4 L3"
      source: ap/component-design.md
      locked: true
      check:                                   # OPTIONAL
        modules: [payments, orders, catalog]
        allowedEdges: [payments->catalog]
```

**DWG populates it from the Architecture Package wherever the AP is specific enough**, and leaves it out where the AP speaks only in prose. It is never invented: a `check:` block asserts what the architecture decided, so a module list DWG cannot trace to a component-design document does not get written. The owning team may add or refine one later like any other baseline field.

**An element with no `check:` block is reported `unmeasurable` by AI-GCE — never `pass`.** That outcome is correct and it is informative: it says the governed surface described this element without saying what to compare against, and AI-GCE's coverage report names the element and the reason (`no-check-declaration`). The gap is in the baseline, not the code, and it is now visible rather than silently absent.

**Per-context glossary declaration on `naming-convention` (C7).** When AI-ADLC's `context-registry.md` carries `BC-*` rows and the per-context glossaries DDD-13 produces exist, DWG emits **one `naming-convention` element per bounded context** rather than one for the whole project, each scoped to that context's tree and carrying the two extra fields the comparator's ubiquitous-language half reads:

```yaml
  - elementId: ADV-{nnn}
    type: naming-convention
    description: "{Context name} keeps to its own ubiquitous language"
    source: ap/technology-stack.md
    locked: false
    check:
      convention: camelCase
      appliesTo: [src/{context-module}]      # this context's tree, not all of src
      context: BC-{slug}                     # enables the glossary half
      glossary: architecture/glossary        # the directory DDD-13 writes
```

**Both new fields are omitted when there is nothing to declare** — a project with no `BC-*` rows, or with no glossary directory, gets today's single project-wide `naming-convention` element with `appliesTo: [src]` and no `context:`/`glossary:`, and its comparator envelope is byte-identical to the pre-C7 output. The language half is opt-in *by the presence of the design artifacts that make it meaningful*, not by a flag.

**Per-type field reference:** `ai-gce/ai-gce-rule-details/templates/scripts/README.md` (the comparator that reads each block documents its own declaration). The three `llm-assessed` types — `acceptance-criteria`, `security-pattern`, `nfr-threshold` — plus `outcome` take no `check:` block, because no script reads one.

> **`storyStyle` + `platformTargets` + `buildProfile` are active fields.** `buildProfile` (`spec-driven` / `aidlc` / `freestyle`; omitted for manual/AI-assisted) is a *derived* downstream-governance signal — AI-GCE reads it for drift/gate cadence, and uses its default **Standard mode** when `buildProfile` is absent. It does NOT change the governed surface or DWG output; the generated workspace stays build-method-agnostic.

---

## Versioning Rules

| Rule | Description |
|------|-------------|
| Monotonic | v1, v2, v3, … only increments; never backward |
| Immutable snapshots | Once vN is superseded, it is archived and never mutated |
| Disposition-carrying | Every re-baseline carries a ledger entry (even Conform/Waive/retire) |
| Pin-on-detect | Drift entries pin the baseline version they were detected against |
| Deploy rule | Only the current (latest) version's governed surface is referenced by the deployed workspace |
| Per-document stamp | Every carried file gets a baseline stamp (see `baseline/document-stamping.md`) |

---

## Archive Structure

```
pdlc-ws/projects/{projectId}/
├── baselines/
│   ├── current/                    ← latest vN (governed surface the workspace uses)
│   ├── v1/
│   │   ├── baseline-manifest.yaml
│   │   └── snapshot-meta.yaml      ← { timestamp, note, trigger }
│   ├── v2/ …
│   └── v3/ …
└── {slug}-workspace/               ← generated dev workspace
```

**Note:** The full baseline archive lives on the **planning side** (`pdlc-ws/projects/`). The generated dev workspace carries only the *current* governed surface (referenced via `.governance/`). This keeps version history out of the shipped workspace while preserving it for reconciliation.

---

## What Triggers a Re-Version

(Full detail in `reconciliation/re-baseline.md`.)

| Trigger | Re-version? |
|---------|:-----------:|
| Platform target change | YES |
| Story style change (POLC) | YES |
| AP updated (architecture changed) | YES |
| PBP updated (epics/stories changed) | YES |
| UXP updated (design changed) | YES |
| Drift disposition (Conform/Amend/Waive) | YES |
| File retirement (peer-input drops a file) | YES (retire ledger entry) |

---

## Candidate Baseline Variant (R9)

A **candidate baseline** is a `baseline-manifest.yaml` built directly from code — no AP, PBP, or UXP required. It exists so AI-GCE can run its drift-comparison machinery against a repository that has no PDLC design at all (design item L5, the CTO wedge), and so a brownfield AI-ADLC session has a starting register instead of a blank one (R9).

**Still DWG's sole responsibility to write** (the rule above is unchanged) — a candidate baseline is generated either (a) as part of the standard flow, when `context-candidates.yaml` exists (Step 5b of `flows/brownfield-overlay.md`), or (b) standalone, when AI-GCE invokes this variant directly against a raw repository with no DWG workspace yet (the wedge path — see `ai-gce-rule-details/flows/brownfield-adoption.md` §Wedge Entry). Either way, only DWG's own logic (this file + `mapping/context-candidates.md`) produces it; AI-GCE only ever reads it.

### What Differs From a Designed Baseline

| Aspect | Designed baseline (above) | Candidate baseline |
|--------|---------------------------|---------------------|
| Source | AP / PBP / UXP artifacts | `context-candidates.yaml` + code scan (lockfiles, schema/migrations, CI config) |
| `locked` | `true` for governed elements (per the extraction table) | **Always `false`** — a candidate cannot be HARD; nothing here has been confirmed by a human |
| `provenance` field | Not needed (designed = the default assumption) | **`inferred-from-code`** on every element, no exceptions |
| Element granularity | Per AP artifact (one `component-boundary` per C4 L3 module) | Per candidate context (one `component-boundary` per `context-candidates.yaml` candidate) |
| Confidence | N/A (a design decision is a design decision) | Carried through from the candidate's own `confidence` field, as an element annotation |

### Candidate Element Extraction

| Governed Element Type | Source (candidate path) | Example |
|------------------------|---------------------------|---------|
| `component-boundary` | One per `context-candidates.yaml` candidate — its `folders` list | "CAND-001 boundary: `src/payments/`, `src/billing/`" |
| `technology-choice` | Lockfile / manifest scan (same detection `technology-choice`'s comparator already uses) | "TypeScript / Node.js (from `package.json`)" |
| `data-model` | Schema / migration files, grouped by the candidate that writes each table (from the candidate's `tablesWritten`) | "CAND-001 writes `payments`, `invoices`" |
| `infrastructure` | CI config / IaC files present in the repo | "GitHub Actions pipeline: build → test → deploy" |

No `api-contract`, `design-token`, `acceptance-criteria`, `security-pattern`, `nfr-threshold`, or `data-ownership` elements are ever inferred this way — those require a design decision (an AP, a UXP, or a PBP) that a candidate baseline, by definition, does not have. `data-ownership` is on this list for a second and sharper reason: it would be inferred from the observed writers and then checked against them, so it could only ever pass (see §The `data-ownership` Element). A candidate baseline's governed surface is intentionally narrower than a designed one.

### Candidate `baseline-manifest.yaml` Shape

```yaml
baselineVersion: v1
projectId: "{PRJ-{ABBREV}-{YYYY}-{NNN} if a project exists, else the repository path}"
provenance: inferred-from-code          # NEW field — absent entirely on a designed baseline
inferredFrom: context-candidates.yaml
candidateBaselineConfidence: {overall — the lowest confidence among contributing candidates}

governedElements:
  architecture:
    - elementId: ARCH-{nnn}
      type: component-boundary
      description: "{candidate proposedName} boundary"
      source: context-candidates.yaml#{candidateId}
      provenance: inferred-from-code
      confidence: {candidate's own confidence}
      locked: false                      # ALWAYS false on a candidate element
```

### Output Location (Wedge Path)

When invoked standalone (no project exists yet — the wedge), write to `{repositoryPath}/.governance-candidate/baselines/v1/baseline-manifest.yaml` — the same provisional, clearly-non-authoritative location `mapping/context-candidates.md` uses for `context-candidates.yaml` in this mode. This is deliberately **not** `.governance/` (AI-GCE's real output location) — a candidate baseline must never be mistaken for an installed compliance layer.

### Promotion to a Designed Baseline

When AI-ADLC later runs Stage 5 and confirms the candidates into `context-registry.md`, DWG re-baselines normally (a full-chain re-run once the AP exists) — this **supersedes** the candidate baseline exactly like any other re-version (Versioning Rules above: monotonic, immutable prior snapshot). The candidate version is archived, not deleted; the disposition ledger records the promotion (`disposition: conform`, since a confirmed boundary that matches its candidate is not a change, just a confirmation) as a permanent record that this project started from a code-derived baseline.

**Acceptance:** AI-GCE Mode 3, pointed at the candidate baseline, reports drift as ADVISORY findings only — see `ai-gce-rule-details/drift/element-comparators.md` §Extensibility for the enforcement-side guarantee that backs this.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `baseline/workspace-manifest-generation.md` | Manifest records `baselineVersion`; consumers read it |
| `baseline/document-stamping.md` | Every governed doc carries the version stamp |
| `reconciliation/re-baseline.md` | Handles the version bump on delta |
| (AI-GCE downstream) | Reads baseline governed elements to detect drift |
| `mapping/context-candidates.md` | Source of the candidate baseline's `component-boundary`/`data-model` elements (R9) |

---

## Output Validation

- [ ] `baseline-manifest.yaml` written to `baselines/v{N}/` with governed + advisory elements
- [ ] Element IDs stable and sequential per category
- [ ] hard vs advisory classification set per element
- [ ] `storyStyle` + `platformTargets` populated; `buildProfile` set when a discipline applies (`spec-driven`/`aidlc`/`freestyle`), omitted otherwise (→ Standard mode)
- [ ] `current/` points to latest version
- [ ] Prior versions archived immutably
- [ ] `snapshot-meta.yaml` records timestamp + trigger
- [ ] **Candidate baseline only:** every element carries `provenance: inferred-from-code` and `locked: false`; no `api-contract`/`design-token`/`acceptance-criteria`/`security-pattern`/`nfr-threshold`/`data-ownership` element is ever inferred; wedge-path output lands under `.governance-candidate/`, never `.governance/`
- **`delegationBoundary` (B1):** every AP-derived element with `locked: false` carries a boundary statement naming what may move **and** what may not; an unbounded delegation is reported as a generation error, never emitted; `locked: true` elements and non-AP-derived elements (`outcome`, PBP/UXP) carry no boundary field
- **Context retirement (J3):** a `disposition: retire` at `scope: context` lists **every** removed element ID explicitly (never "all elements of BC-x"), records the dependency-check result, and keeps the context's identity reserved — a retired `BC-*` slug is never reused for a different context
- **`naming-convention` per context (C7):** when `BC-*` rows and per-context glossaries both exist, one element per context carrying `context:` + `glossary:` and scoped to that context's tree; when either is absent, the single project-wide element with neither field — byte-identical to the pre-C7 output
- **`data-ownership` elements (D5):** one per entity in AI-ADLC's System of Record table, each naming exactly one `ownedBy` context; an entity absent from that table produces no element (and is reported unmeasured, not assumed owned); never extracted from prose
- **`outcome` elements (A2):** one per epic with a complete `po.outcomes[]` hypothesis set; always `locked: false` unless an owner explicitly promoted that specific element; an `amend`-disposition ledger entry always carries `cause`
