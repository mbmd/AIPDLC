# Multi-Project Output & State — Shared Cross-Package Contract

**Version:** 1.0.0
**Date:** 2026-06-17
**Author:** Maheri
**Authored under:** `#persona-process-designer` (lead) + `#persona-cto-architect` (support)
**Status:** ADOPTED (2026-06-17) — formalizes the multi-project output & state architecture for the family. Sibling-contract amendments (Management Framework, Dashboard Framework, Naming & Ownership) follow as companion edits; see §15.

> **Amendment (2026-06-22 — family-workspace prefix):** All runtime paths in this contract now nest under the family workspace `pdlc-ws/` (e.g. `pdlc-ws/projects/PRJ-…/`, `pdlc-ws/ideas/`, `pdlc-ws/portfolio/`). The IDE root contains `pdlc-ws/`; the `projects/`, `ideas/`, `portfolio/`, `data/` areas live inside it. See `FAMILY_STRUCTURE.md` PART 2 + the install-lock design.

> **Amendment (2026-07-30 — INT-1 shared integration surface):** adds `integrations/{target}/{in,out}/` at the project root (sibling of `management_framework/`) as a family-wide canonical, **opt-in**, create-if-absent surface for external-tool integration (§4a). **Derived + disposable** — deleting it loses no authoritative data. First consumer: AI-UXD ↔ Figma.

> **Amendment (2026-09-12 — runtime artifacts added by registered here):** §4's tree gains `orchestrator-view.md` and `_FLO_/` (with `handoffs/`) at the family-workspace root, `evidence-brief.md` under `pip/`, and the always-minted `context-registry.md` under `architecture/`; a new **§4b** defines the per-team set variant (`{slug}-management/` + `{slug}-workspaces/{team}/`) that replaces the single dev workspace when the topology is per-team or hybrid; §5 gains the matching area rows.
>
> **Why this amendment was needed, stated plainly:** these artifacts were built across and each package defined its own output path locally — but this contract, which `package-builder-rules.md` names as the file no package may define an output path without, did not carry them. A path defined only in the package that writes it is a path no consumer can look up, and the contract that is supposed to be consulted *first* was trailing the build. Every path added here was verified against its producing file before being written, not taken from a plan's description of it.

> **What this contract is:** the single source of truth for how the family organizes the output and state of **multiple projects in one workspace**. It defines the `projects/` layout, the per-project state model, the originator rule, the active-project pointer, and the spine carry-forward at the workspace-generation hinge.
>
> **This is a shared CONTRACT, not a package.** No package owns or orchestrates the others. Every per-project producer follows the same create-if-absent rules against shared artifacts (the per-project spine and the workspace registry).

---

## 1. Purpose

When more than one project runs in a single workspace, each package's output would otherwise pile up at the workspace root and mix with package machinery, the governance spine, and unrelated files. This contract introduces a **parent grouping (`projects/`) and a per-project umbrella** so that every project's outputs — across all packages — are nested, self-contained, and portable.

It ratifies, for the whole family, that **a workspace may hold many projects at once**. Each project moves through the chain independently; the only single-project property anywhere is the *generated dev workspace*, which is incidentally one project because it is one folder opened on its own.

---

## 2. Scope

- **Applies to:** every per-project artifact producer — **AI-PILC, AI-ADLC, AI-UXD, AI-POLC** (planning side) and **AI-DWG** (dev-workspace generator), plus the dev-workspace-side packages **AI-GCE** and **AI-TGE** which operate inside a generated workspace.
- **Idea stage (AI-ILC):** pre-project; produces *ideas*, not projects. It is out of the `projects/` model except that its approved-idea output seeds the first project producer. See §7.
- **Portfolio / orchestration (AI-PPM, AI-FLO):** registry-wide readers, not per-project operators. They are exempt from the active-project flow (§8) and are not originators (§7).

---

## 3. The Always-On Rule (Mandatory Structure)

The `projects/` structure is **mandatory in all conditions** — solo, single-project, and multi-project alike.

- There is **no flat-layout degradation**, **no adaptive activation**, and **no dual-mode branching**. A single package running on a single project uses the full `pdlc-ws/projects/{ProjectFolder}/` tree, the per-project spine, the per-project state file, and the workspace registry.
- "Standalone" means **"I do not require a predecessor to have run"** — it does **not** mean "I produce a different layout." A solo package produces the same structure as a chained one.
- This eliminates the "when does `projects/` activate?" question, removes any flat→`projects/` migration path, and keeps package logic free of mode conditionals.
- **Brownfield** is the one accommodation: if a user already has output in an older flat layout, standard brownfield detection applies — detect and offer a one-time, user-approved, non-destructive restructure, or honor an explicit user-chosen path. The `projects/` layout is the **default**, never a forced relocation.

---

## 4. Target Structure

> Illustrative project handles below (`PRJ-{ABBREV}-{slug}`) are placeholders. This contract defines WHAT must exist and WHERE it goes (always-on layout — §3).

```
{WORKSPACE-ROOT}/                                ◄ opened as the IDE root
│
└── pdlc-ws/                                    ◄ PDLC FAMILY WORKSPACE (all family output nests here)
    │
    ├── ideas/                                  ── AI-ILC (multi-idea funnel; pre-project)
    │
    ├── orchestrator-view.md                    ◄ session orchestrator's DERIVED view (INV-L4-017) — rebuilt from
    │                                              the markers on every rescan; no package reads or writes it;
    │                                              deleting it loses nothing
    ├── _FLO_/                                  ── AI-FLO routing territory (when installed)
    │   ├── flo-state.md · routing-table.md · routing-log.md · conflict-alerts/ · readiness-checks/
    │   └── handoffs/HO-{projectId}-{NNN}.md    ◄ hand-off records; only an elected `autonomous` mode
    │                                              lets one be acted on unasked (INV-L4-018)
    │
    ├── projects/                               ══ PROJECTS (multi-project) ══
    │   ├── PROJECTS.md                         ◄ registry + active pointer (§9)
    │   │
    │   ├── PRJ-{ABBREV}-{slug}/                 ◄ one project (★ may be the active project)
    │   │   ├── management_framework/           ◄ ONE per-project governance spine (§11)
    │   │   ├── pip/            ◄ AI-PILC  · pilc-state.md · evidence-brief.md · …
    │   │   ├── architecture/   ◄ AI-ADLC · adlc-state.md · context-registry.md (ALWAYS, Stage 5) · …
    │   │   ├── ux/             ◄ AI-UXD  · uxd-state.md · …
    │   │   ├── backlog/        ◄ AI-POLC · polc-state.md · …
    │   │   ├── integrations/   ◄ shared external-tool surface (opt-in; §4a) · integrations/{target}/{in,out}/
    │   │   │
    │   │   └── {slug}-workspace/               ══ DEV WORKSPACE (generated by AI-DWG)
    │   │       │                                  opened SEPARATELY in its own IDE to build
    │   │       ├── .governance/                ◄ AI-GCE + AI-TGE single home (engine, rules, hooks, agents, test)
    │   │       │   ├── engine/ai-gce/ · ai-tge/   ◄ companion cores (provisioned by DWG Q3)
    │   │       │   ├── workspace-manifest.yaml     ◄ discovery contract
    │   │       │   └── GOVERNANCE_INDEX.md         ◄ entry point
    │   │       ├── rules/                      ◄ canonical steering (DWG-generated; GCE reads)
    │   │       ├── management_framework/       ◄ spine CARRIED FORWARD (Option A, §12)
    │   │       └── src/ · tests/ · configs …   ◄ AI-DLC builds here
    │   │
    │   └── PRJ-{ABBREV2}-{slug2}/              ◄ another project, possibly at an earlier stage
    │       ├── management_framework/
    │       └── pip/  …
    │
    ├── portfolio/                              ── AI-PPM (when installed; cross-project)
    │
    └── data/                                   ── AI-DFE territory (bootstrapped at install)
```

---

### 4a. Shared Integration Surface — `integrations/` (INT-1)

External-tool integration is **not** duplicated inside each package. All packages share ONE standardized surface at the **project root**, a sibling of `management_framework/`:

```
pdlc-ws/projects/PRJ-{ABBREV}-{slug}/
└── integrations/                  ← shared external-tool surface (all targets, all packages)
    ├── README.md                  ← the in/out convention (create-if-absent)
    └── {target}/                  ← e.g. figma/ · storybook/ · penpot/ …
        ├── in/                    ← incoming: tool → package (an INPUT)
        └── out/                   ← outgoing: package → tool (a derived projection)
```

- **Family-wide canonical, opt-in.** The `integrations/{target}/{in,out}/` shape is defined once as a family-wide canonical pattern; **participation is opt-in** — only packages that need it wire it (today: AI-UXD ↔ Figma). AI-ILC (`pdlc-ws/ideas/`) and AI-PPM (`pdlc-ws/portfolio/`) never operate in the per-project tree, so they cannot reach it.
- **Structure family-owned; behavior package-owned.** This contract defines the folder shape, `in`/`out` semantics, and create-if-absent. Each package defines — in its OWN workflow — what it writes to `out/`, reads from `in/`, when, and in what format.
- **`in` / `out` semantics.** `out/` = forward *publish* (package → tool); `in/` = reverse *input* (tool → package, ingested as an input source — not drift).
- **Derived + disposable (invariant).** A package's own folder holds its information in full; the `integrations/` surface is always derived from it. **Deleting `integrations/` loses no authoritative data** — it regenerates on the next run (create-if-absent; never scaffolded empty).

---

### 4b. Per-Team Set Variant — `{slug}-management/` + `{slug}-workspaces/{team}/`

When AI-DWG generates a **per-team set** (`workspaceTopology ∈ {per-team, hybrid}` — reached either because the AI-ADLC `team-topologies` feature is active, or because `programProfile: multi-team` drove the profile-gated default), the single `{slug}-workspace/` in §4 is **replaced** by two siblings at the same level in the project folder. Everything else in §4 is unchanged.

```
pdlc-ws/projects/PRJ-{ABBREV}-{slug}/
├── {slug}-management/                 ══ LAYER 2 — control plane (one per set)
│   ├── workspace-set-manifest.yaml    ◄ AI-DWG is its sole writer; never placed inside an L3 workspace
│   ├── contracts/registry.yaml        ◄ AUTHORITATIVE contract registry (each L3 copy is read-only + pinned)
│   ├── team-topology-map.md · WORKSPACE_SET_CONTEXT_MAP.md
│   ├── members/{team}/                ◄ POLYREPO ONLY — local mirror per member, refreshed by CI; every
│   │                                     consumer resolves a member through `mirrorPath`, never a raw git URL
│   └── rollup/                        ◄ the ONLY thing AI-GCE Mode 5 writes (INV-L4-016)
│       ├── drift-rollup.md            ◄ AI-FLO discovers THIS instead of one member's register when the
│       │                                 topology is per-team/hybrid; member drift IDs are `DRF-{TEAM}-NNN`
│       ├── compliance-rollup.md · contract-conformance.md
│       └── learnings-rollup.md        ◄ method learnings harvested read-only from members; promotion is a
│                                         human decision and never drift (INV-L4-019)
│
└── {slug}-workspaces/{team}/          ══ LAYER 3 — one clean workspace per TEAM-* (never per service)
    ├── TEAM_CHARTER.md · rules/ · backlog/ · ux/ · architecture/ · src/ · CODEOWNERS
    ├── contracts/                     ◄ READ-ONLY pinned copy of what this team produces + consumes
    └── .governance/workspace-manifest.yaml   ◄ per-member manifest + `setMembership` back-pointer
```

- **One direction only.** Layer 2 **reads down** into members on a schedule; a member never pushes up, and no governance artifact is written into a member from above. A member unreachable at refresh is reported stale with its last-refreshed timestamp, never silently skipped.
- **The spine still returns.** The dev-side spine is reconciled back into the planning-side spine by **AI-DWG** (§11, §12) — append-only, idempotent, never renumbering an ID. AI-GCE Mode 5 only *reports* that a return is pending; writing it is outside its `rollup/` scope.
- **Structural integrity** of the set (custodianship, team-granular split, isolation, identity keys, shared design-system/accessibility, mirror integrity, roll-up ID namespacing) is fixed by `INV-L4-015`; Mode 5's placement and write scope by `INV-L4-016`.

> **Not a path: the gate digest.** Under `gatePolicy: risk-tiered` an `advisory` stage writes a **digest alongside its own artifact**, in that artifact's normal location — there is no separate digest folder. The digest is always written to disk and always listed (state file + governance data); a digest gate is never silent. See `GATE_PROTOCOL.md` §21.11.

---

## 5. Areas Reference

| Area | Path | Projects | Opened where | Marker(s) |
|------|------|:--------:|--------------|-----------|
| Ideas | `pdlc-ws/ideas/` | multi-idea | workspace IDE | `ilc-state.md` + per-idea folders |
| Project planning | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{pip,architecture,ux,backlog}/` | **multi** | workspace IDE | one `*-state.md` per package, per project |
| Dev workspace (single) | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/` | one folder = one project | opened **separately** in its own IDE | `.governance/workspace-manifest.yaml`, `.governance/engine/ai-gce/` |
| Set control plane (L2) | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{slug}-management/` | one per **set** (§4b) | workspace IDE | `workspace-set-manifest.yaml` |
| Team workspace (L3) | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{slug}-workspaces/{team}/` | one per `TEAM-*` (§4b) | each opened **separately** in its own IDE | `.governance/workspace-manifest.yaml` + `setMembership` back-pointer |
| Routing | `pdlc-ws/_FLO_/` | cross-project | workspace IDE | `flo-state.md` (+ `handoffs/HO-*`) |
| Orchestrator view | `pdlc-ws/orchestrator-view.md` | cross-project | workspace IDE | — (**derived**; rebuilt every rescan, deletable without loss) |
| Portfolio | `pdlc-ws/portfolio/` | cross-project | workspace IDE | `ppm-state.md` |
| Registry | `pdlc-ws/projects/PROJECTS.md` | index of all | workspace IDE | — (regenerable index) |
| Integrations | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/integrations/{target}/{in,out}/` | **multi** (opt-in) | workspace IDE | `integrations/README.md` (derived + disposable) |

> These are folders/areas, **not** zones. Every package (including AI-DWG) runs in the one multi-project workspace; a dev workspace is generated per project and opened separately to build.
>
> **A project has either the single dev workspace or the set, never both** — §4b's `{slug}-management/` + `{slug}-workspaces/{team}/` pair *replaces* `{slug}-workspace/` when the topology is per-team or hybrid.
>
> **Two of these rows are derived views, not sources.** `orchestrator-view.md` and the `integrations/` surface both regenerate from what the packages already hold; deleting either loses nothing. Everything else in this table is authoritative for something.

---

## 6. Naming Conventions

| Element | Rule | Example (illustrative) |
|---------|------|------------------------|
| Project folder | `PRJ-{ABBREV}-{slug}/` (short handle prefix + readable slug) | `PRJ-XYZ-web-portal/` |
| Canonical Project ID (metadata) | `PRJ-{ABBREV}-{YYYY}-{NNN}` — full key, in state files / workspace-rules / registry | `PRJ-XYZ-2026-001` |
| Slug | lower-case; spaces → hyphens; punctuation stripped | `web-portal` |
| Per-package output folder | role name | `pip/` · `architecture/` · `ux/` · `backlog/` |
| Dev workspace folder | `{slug}-workspace/` (distinct name for clean IDE logging) | `web-portal-workspace/` |
| Spine entry ID | **project-qualified, phase-prefixed:** `{PHASE}-{ABBREV}-{TYPE}-{N}` | `PILC-XYZ-D-1` · `ADLC-XYZ-C-2` |
| Integration surface | `integrations/{target}/{in,out}/` at the project root (sibling of `management_framework/`) | `integrations/figma/{in,out}/` |

- The **folder prefix** uses the short `PRJ-{ABBREV}` handle (a stable domain key exception); the **full** `PRJ-{ABBREV}-{YYYY}-{NNN}` remains the canonical correlation key in metadata.
- The project handle inside the spine ID (in addition to the per-project folder) makes any later cross-project reconciliation unambiguous even if rows are copied out of their folder.
- **Abbreviation-collision edge case:** if two projects in one workspace would share an abbreviation, disambiguate at that point (e.g. append the year/sequence to the folder). Not pre-solved.

---

## 7. Project Origination & the Originator Roster

A Project ID is minted **once**, at the first point a project takes shape, and is then **immutable** and adopted by every subsequent package (the correlation-key rule — mint early, write to marker, never re-mint).

**Originator rule (create-if-absent):** the **first originator-eligible package** to operate on a project mints `PRJ-{ABBREV}-{YYYY}-{NNN}` (asking the user for name/abbreviation), creates `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/`, seeds the per-project spine, and writes the registry row. Every later package **detects and adopts** the existing Project ID — it never re-mints.

| Package | Originator-eligible? | Reason |
|---------|:--------------------:|--------|
| **AI-PILC** | ✅ **Default originator** | Canonical chain entry; mints at intake when present |
| **AI-ADLC** | ✅ Eligible | Produces per-project artifacts; originates if run first |
| **AI-UXD** | ✅ Eligible | Produces per-project artifacts; originates if run first |
| **AI-POLC** | ✅ Eligible | Produces per-project artifacts; originates if run first |
| **AI-DWG** | ❌ Excluded | Generates a dev workspace *from* ADLC/POLC/UXD outputs — cannot originate a project from nothing; always operates on an existing project |
| **AI-ILC** | ❌ Excluded | Pre-project — produces idea IDs; the Project ID is minted when an idea routes to a project |
| **AI-GCE / AI-TGE** | ❌ Excluded | Operate inside the generated dev workspace, not the multi-project workspace |
| **AI-FLO** | ❌ Excluded | Produces no per-project artifacts (orchestrator/courier) |
| **AI-PPM** | ❌ Excluded | Portfolio aggregator — operates registry-wide, produces no per-project artifacts |

> This makes origination **a role any planning-side producer can fill** (PILC/ADLC/UXD/POLC) — not a hard PILC dependency — preserving solo use while guaranteeing the structure is always created.

---

## 8. Active-Project Pointer & Selection Flow

Exactly **one** project is `active` (the default target) at a time. Every per-project producer follows this flow on start:

```
1. Scan pdlc-ws/projects/*/ for the predecessor marker (§13).
2. Read pdlc-ws/projects/PROJECTS.md → identify the ★ active project.
3. Prompt: "Work on the active project {X}, or pick another?"  (default = active)
4. Operate inside the chosen project's folder; update its *-state.md + the registry row.
5. If the user switches active project, update the ★ pointer in PROJECTS.md.
```

**Exempt from this flow (registry-wide readers, not per-project operators):**
- **AI-FLO** — reasons over the *whole* registry to route/orchestrate; has no single active project; writes no per-project state.
- **AI-PPM** — operates portfolio-wide; reads/enriches the registry; produces portfolio-level output; not bound to the active pointer.

---

## 9. Workspace Registry — `pdlc-ws/projects/PROJECTS.md`

> **Detailed specification:** `PROJECTS_REGISTRY_SPEC.md` is the authority for the registry's full schema, field semantics, lifecycle operations, and regeneration. This section is the in-contract summary.

**Purpose:** the workspace-level index of all projects + the active pointer + per-package progress (a cross-project integrity index).

**Ownership:** shared, standalone artifact — every per-project producer maintains it (create-if-absent, append-if-exists — the same pattern as the spine). It is **not** owned by AI-PPM; PPM *enriches/reads* it when installed (graceful standalone).

**Not a state tier:** the registry is a **regenerable index** — rebuildable by scanning project folders. It holds no authoritative state of its own (§10).

**Scope:** workspace-local. If a project folder is exported elsewhere, the registry row stays behind; re-import re-registers it.

**Indicative schema:**
```markdown
# Projects Registry

Active project: ★ PRJ-{ABBREV}-{YYYY}-{NNN}

| Project ID            | Folder                  | Active | ILC | PILC | ADLC | UXD | POLC | Dev (DWG) |
|-----------------------|-------------------------|:------:|-----|------|------|-----|------|-----------|
| PRJ-{ABBREV}-2026-001 | PRJ-{ABBREV}-{slug}     |   ★    | ✓   | done | done | wip | wip  | generated |
| PRJ-{ABBR2}-2026-002  | PRJ-{ABBR2}-{slug2}     |        | ✓   | done | —    | —   | —    | —         |
```

---

## 10. State Model (Two-Tier, Per-Project)

The two state tiers both live **inside the project folder**, so a project is fully self-contained and portable (lift the folder → its spine + all package states move with it).

- **Tier 1 — per-project governance spine** (`pdlc-ws/projects/PRJ-{ABBREV}-{slug}/management_framework/`): the project's governance state (decisions, changes, issues, lessons), with project-qualified phase IDs (§6, §11).
- **Tier 2 — per-project package state files** (`pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{package}/*-state.md`): each package's workflow state for that project, doubling as the chain marker the next package detects.

**Not a state tier:** the workspace registry (`PROJECTS.md`, §9) is a regenerable index + active pointer. **There is no per-package global state file.**

### 10.1 Shared Project-Parameter Marker Fields (Delivery-Method, Program-Profile, Program-Type, Gate-Policy, Handoff-Mode)

> **Amendment (2026-09-03 — first registered parameter of the shared intake set):** the "captured once, inherited family-wide, never re-elicited downstream" pattern below is now generalized as the family-wide **project-parameter intake primitive** in `contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md` (`project-intake@1.0`). `deliveryMethod` is that contract's **first registered parameter and live reference implementation**; its storage authority remains **this section** (the per-project state markers). Other project-wide parameters (e.g. the AI-LENS `aiMode`, `questionMode`, `variant`, `familyFlow`) register there and follow the same ask-once resolution protocol, each naming its own storage authority. This section stays the storage authority for `deliveryMethod`; the intake contract unifies the resolution protocol across parameters.
>
> **Amendment (2026-09-07 — `programProfile` / `programType` / `gatePolicy` added):** three further shared parameters from the PDLC Improvement Design register their storage here, beside `deliveryMethod`, using the identical pattern.
>
> **Amendment (2026-09-08 — `handoffMode` added, owner ruling D-V2(c)):** a fifth shared parameter — the user's election of whether AI-FLO may execute inter-package hand-offs on its own — registers its storage here on the `gatePolicy` spine-row-plus-mirror pattern. It is elicited by whichever lifecycle package the user runs first and never re-asked.

The **delivery method** — how the product is built (`manual | ai-assisted | ai-driven | hybrid`) and, when an AI method is chosen, the **AI tool** — is an **optional shared project parameter**, captured once and inherited family-wide via the state markers (never re-elicited downstream):

- **Produced by:** AI-PILC (`pilc-state.md`, at inception) or AI-POLC (`polc-state.md` → `## Velocity Model`, when PILC is absent).
- **Inherited by:** AI-POLC (from `pilc-state.md`) for its velocity model + dual-track timing; and projected by AI-DWG into the dev-workspace `buildProfile` (`.governance/workspace-manifest.yaml`), which AI-GCE reads for drift-detection depth + gate cadence.
- **Fields:** `deliveryMethod`, `aiTool`, `teamAIMaturity` (POLC velocity model, planning surface); `buildProfile` (`spec-driven` / `aidlc` / `freestyle`, or omitted for manual/AI-assisted — the DWG-projected **build discipline**, distinct from the timing multiplier which never leaves the planning surface).
- **Distinct from** the `Delivery Methodology` context factor (agile framework: Scrum / Kanban / SAFe). **Optional** — when `buildProfile` is absent (manual / AI-assisted), AI-GCE uses its default **Standard mode** (full governance); governance never weakens without an explicit `freestyle` opt-in.

The **program profile, program type, and gate policy** are three further shared project parameters, captured once and inherited family-wide via the state markers, so single-team projects stay byte-identical to today's output:

- **`programProfile`** (`single-team` default / `multi-team`) — **produced by** AI-PILC (`pilc-state.md`, at inception) or AI-POLC (`polc-state.md`, when PILC is absent) when declared; **auto-derived** by AI-ADLC at Stage 5 (Container Design) when not yet declared and the Q4 justification test holds (decomposition ∈ {service-oriented, microservices, hybrid} ∧ ≥ 2 teams with recorded ownership data) — a **proposal with a confirmation**, recorded with a companion `programProfileSource: declared | derived` field, never applied silently and never auto-downgraded once declared `multi-team`. **Inherited by:** AI-ADLC, AI-DWG, AI-GCE, AI-PPM, AI-UXD, AI-TGE — every profile-gated conversion switches on this field (`INV-L2-024`).
- **`programType`** (`build` default / `cots` / `brownfield` / `regulated` / `data-ml` / `saas-platform` / `migration`) — **produced by** the same originator as `programProfile`; **declared only**, never derived (an AI-DWG brownfield-scan hint may be *proposed*, not applied). **Inherited by:** program-type-mode consumers (default stages, KPIs, comparators, gate tiers).
- **`gatePolicy`** (`full` default / `risk-tiered`) — a **user-directed policy** (Workflow-Discipline rule 3), so its authority is the **governance spine** `Decision_Log` row (`MANAGEMENT_FRAMEWORK_CONTRACT.md` §4, the `aiMode` precedent), **mirrored** into this state file so a package that cannot read the spine still sees the policy. **Inherited by:** every staged package's gate step.
- **`handoffMode`** (`manual` default / `autonomous`) — a **user-directed election** (Workflow-Discipline rule 3) of whether AI-FLO may *execute* the hand-off to the next package on its own once the current package's final gate is approved. Same authority pattern as `gatePolicy`: one spine `Decision_Log` row (latest row = current), **mirrored** into every lifecycle package's state file as `Handoff Mode` and into AI-FLO's `flo-state.md` project block. **Produced by** whichever lifecycle package the user runs first (AI-ILC records into `ilc-state.md` + the ideas spine; AI-PILC adopts it at Step 1b); later packages detect-and-adopt, never re-ask. **Inherited by:** AI-FLO (the only condition under which it starts a package session) and the family session orchestrator (activates the recorded target at the next session start). **Deliberately not projected** into AI-DWG's Layer-3 manifests — hand-off is a Layer-2, FLO-routed concern; the Layer-3 engines never hand off through FLO. Under `manual` (the default) every package's behaviour is byte-identical to before this field existed.
These four parameters extend the shared project-parameter intake set (§4 of `contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md`), following the same ask-once resolution protocol as `deliveryMethod` above.

---

## 11. Management-Framework Spine (Per-Project, Carried Forward)

- During planning there is **ONE consolidated spine** per project at `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/management_framework/`, with **project-qualified, phase-prefixed IDs** of the form `{PHASE}-{ABBREV}-{TYPE}-{N}` (e.g. `PILC-XYZ-D-1`). This extends the shared-spine contract's namespace with a project handle so multi-project workspaces never collide across projects. The `{N}` counter is assigned per the **ID Assignment Protocol** in `MANAGEMENT_FRAMEWORK_CONTRACT.md` §8 (scan-and-increment against the register file).
- This **amends** `MANAGEMENT_FRAMEWORK_CONTRACT.md`, whose ID format was `{PHASE}-{TYPE}-{NNN}`. See §15.
- When AI-DWG generates the dev workspace, the spine is **carried forward** (Option A) into `{slug}-workspace/management_framework/`. The dev-workspace packages (DWG/GCE/TGE) append there, because the dev workspace is opened on its own and cannot reach the planning-side spine one level up.
- Net: one continuous per-project record — the planning-side copy is the planning record; the dev-workspace copy is the live build-phase record.
- **Cross-hinge reconciliation — the spine return (implemented 2026-09-08, design mechanism R10).** The dev-workspace copy is reconciled back into the planning copy **append-only**, so the planning spine becomes the continuous record of the whole project instead of one that stops the day the dev workspace was generated. Mechanism: **AI-DWG** `reconciliation/spine-return.md`, run at Mode-2 reconciliation. Both copies keep existing and both stay writable by their own packages; the return **adds** to the planning copy and edits nothing. Project-qualified, phase-prefixed IDs (above) make it collision-free without renumbering, and matching on the full qualified ID makes a repeat pass a no-op. It runs in **every** topology — `single`, `per-team` and `hybrid` — because the two copies diverge in every project, not only in a set.
  - **Why AI-DWG and not AI-GCE:** AI-DWG already owns the carry-forward direction of this hinge, so one package owns both directions of one artifact pair (`INV-L4-006`); a dev-workspace AI-GCE cannot see the planning spine one level up (§12 opens the dev workspace as its own IDE root); and a Layer-2 AI-GCE running set governance is confined to writing `{slug}-management/rollup/` (`INV-L4-016`). In a set, AI-GCE's Mode 5 **reports** whether a return is pending per member (`flows/set-governance.md` Step 6c) — it makes the need visible; AI-DWG satisfies it.
  - *Historical note (kept deliberately):* this was recorded here from the contract's authoring until 2026-09-08 as **“Known edge (deferred): a planning-side change *after* dev started makes the two copies diverge → cross-hinge reconciliation/downstream-signaling. Deferred to a later version.”* It is retained so a reader of an older artifact that cites the deferral can see when and how it closed.

---

## 12. Dev Workspace Generation & Carry-Forward (Option A)

- **AI-DWG is multi-project.** For a selected project, it reads that project's planning outputs and generates that project's dev workspace at `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/`. Many projects can each have their own.
- The dev workspace is **opened as its own IDE root** (separate window), **never** copied to the planning root — this avoids `.kiro/` steering collision and re-cluttering.
- DWG **carries the spine forward** (§11). Switching the build project = open a different project's dev workspace. Regenerating after an upstream change = **delta reconciliation** — non-destructive, proposes changes, preserves the carried-forward spine. There is no lock and nothing to "re-bind."
- **External-path export** is a supported-but-not-default escape hatch: allowed **with a clear warning** that exporting outside the project folder **breaks the feedback loop** (reconciliation, spine carry-forward, and any parent-workspace process cannot reach it without manual intervention). When used, the project state stores a `devWorkspacePath` pointer so DWG can locate it; portability is weakened.

---

## 13. Marker Auto-Detection (Extended Scan Paths)

Detection is by **marker, never by hardcoded path**. Because outputs now nest under `projects/`, every per-project producer extends its predecessor-marker scan to include:

```
pdlc-ws/projects/*/{predecessor-package}/{predecessor}-state.md
../projects/*/{predecessor-package}/{predecessor}-state.md
```

in addition to its existing scan locations. Without this extension, nesting under `projects/` would defeat auto-detection.

---

## 14. Brownfield

Every per-project producer asks: "is there already output here in an older flat layout?" If so:
- detect it, and offer a **one-time, user-approved, non-destructive** restructure into `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/`, **or**
- operate in the standard `projects/` layout alongside the legacy output (never force-move existing files).

The `projects/` layout is the default *and the mandatory target* for new work. Existing human entries and IDs are never renumbered destructively.

---

## 15. Relationship to Sibling Contracts (Supersession Notes)

This contract is the source of truth for the `projects/` layout. It introduces the following dated amendments to its siblings (applied as companion edits):

| Sibling contract | Amendment |
|------------------|-----------|
| `MANAGEMENT_FRAMEWORK_CONTRACT.md` | "Project root" = `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/` in multi-project mode; spine entry ID changes from `{PHASE}-{TYPE}-{NNN}` to **project-qualified** `{PHASE}-{ABBREV}-{TYPE}-{N}`; spine is **carried forward** into the dev workspace at the DWG hinge. |
| `NAMING_AND_OWNERSHIP.md` | Adds the `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/` folder convention as a stable-domain-key exception; notes "project root" = the per-project folder. |
| `DASHBOARD_FRAMEWORK_CONTRACT.md` | Per-project dashboards live in each project's own `management_framework/dashboards/`; portfolio dashboards live at `pdlc-ws/portfolio/`. The prior single-root mutually-exclusive-modes framing is reconciled to many per-project spines + one portfolio area. |
| `TRACEABILITY_CONTRACT.md` | No change in single-family scope — `projectId` remains the correlation key, reinforced by this contract. (A second Family-ID tier is reserved for a future multi-family world and is out of scope here.) |

> Each sibling carries a dated amendment note pointing back to this contract — no silent divergence.

---

## 16. Boundaries (What This Contract Does NOT Do)

1. **Not a package.** It orchestrates nothing; it is a shared layout/state contract.
2. **Fixed standard layout.** The `projects/` structure and per-package output folders (`pip/`, `architecture/`, `ux/`, `backlog/`, `{slug}-workspace/`) are deterministic. Brownfield is the only accommodation for pre-existing layouts.
3. **Does not enforce compliance.** Runtime governance remains AI-GCE's responsibility, inside the dev workspace.
4. **Not portfolio governance.** Cross-project roll-up is AI-PPM; this contract only guarantees the registry + per-project structure PPM reads.
5. **Does not define drift detection.** The dev-workspace drift baseline is a deferred future feature (§17) and is not part of this rollout.

---

## 17. Deferred / Out of Scope

- **Drift-baseline feature** (the as-generated reference a dev workspace measures tampering against — form, placement, and who-checks). Deferred to a future version; not a dependency for this architecture.
- **Cross-hinge spine reconciliation** for late planning-side changes (planning spine vs carried-forward dev spine divergence). Deferred.
- **Abbreviation-collision disambiguation** (two projects, same abbreviation). Resolved when first encountered.
- **Multi-family / Family-ID tier.** This contract covers the single-family world. A second correlation tier and a cross-family registry topology are reserved for when a second family exists.

---

*Contract Version: 1.0.0 | Created: 2026-06-17 | Authored under #persona-process-designer + #persona-cto-architect*
