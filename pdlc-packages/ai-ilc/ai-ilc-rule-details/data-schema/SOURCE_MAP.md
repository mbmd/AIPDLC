# SOURCE_MAP — AI-ILC

> Declares where AI-ILC's raw data lives and how AI-DFE extracts it. Paths relative to `pdlc-ws/`. ILC is the pre-project ideas funnel.

**Package:** AI-ILC — AI-Driven Idea Life Cycle
**Schema:** `ilc-data.schema.json` (this folder)
**Schema version:** 1.0.0
**Scope:** family (ideas funnel — pre-project)

---

## Presence Check

| Check | Path | Meaning if absent |
|-------|------|-------------------|
| Marker exists | `ideas/ilc-state.md` | `status: not-run` → all payload fields `null` |

## Source Files

| # | Source path (relative to `pdlc-ws/`) | Holds |
|---|-------------------------------------------|-------|
| 1 | `ideas/ilc-state.md` | current idea workflow state, status, stage, score, route |
| 2 | `ideas/idea-register.md` | all ideas (the funnel view — one row per idea) |
| 3 | `ideas/{NNN}-{slug}/` | per-idea deliverable folder — Approved/Feature Idea Brief + supporting files (→ `ideas[].files`, `ideas[].brief`) |

## Field Extraction

| Field path (in `data`) | Source (#) | Extraction rule |
|------------------------|------------|-----------------|
| `currentIdea.name` | 1 | Workflow State → `Idea Name` |
| `currentIdea.id` | 1 | Workflow State → `Idea ID` (NNN) |
| `currentIdea.status` | 1 | Workflow State → `Status` (Captured/Shaped/Evaluated/Scoped/Approved/Routed/Parked/Rejected) |
| `currentIdea.stage` | 1 | Workflow State → `Current Stage` (1-6) |
| `currentIdea.domain` | 1 | Workflow State → `Domain Detected` |
| `currentIdea.route` | 1 | Workflow State → `Route` (pending/new-project/change-request/feature-backlog) |
| `currentIdea.briefFile` | 1 | Workflow State → `Brief File` |
| `currentIdea.created` | 1 | Workflow State → `Created` |
| `currentIdea.lastUpdated` | 1 | Workflow State → `Last Updated` |
| `currentIdea.score` | 1 | Score section → `{ problemClarity, userNeed, strategicFit, differentiation, feasibility, reusability, chainValue, total }` (n/35) |
| `ideas[]` | 2, 3 | One object per register row → `{ id, name, stage, status, score, scoreMax, decision, domain, depth, route, routeTarget, brief, created, lastUpdated, files[] }`. **`stage` is LOWERCASE** (renderer filters on it) — derive from the register `Status` (e.g. `Routed`→`routed`); keep `status` (PascalCase) for back-compat. `score`/`scoreMax` split the `n/35` value into numbers. `routeTarget` = the routed Project ID / backlog target. `brief` = one-line description from the register row (or the idea brief's summary). `files[]` = per-idea deliverables in `ideas/{NNN}-{slug}/` as `{ name, path, status }` objects (exclude `ilc-state.md`, shared `idea-register.md`). |
| `counts.total` | 2 | Count of register rows |
| `counts.approved` | 2 | Count where status = Approved/Routed |
| `counts.rejected` | 2 | Count where status = Rejected/Parked |
| `currentIdea.gatePolicy` | 1 | Configuration table → `Gate Policy` row value (`full` default \| `risk-tiered` \| `n/a`) |
| `currentIdea.handoffMode` | 1 | Configuration table → `Handoff Mode` row value (`manual` default \| `autonomous`). **Producer added 2026-09-12 (§2a R-9)**, grouped with `Gate Policy` in the Configuration table rather than the Workflow State table this row originally (and incorrectly) claimed; the field previously did not exist anywhere in `ilc-state.md` despite this package's own `common/session-continuity.md` describing it. |
| `currentIdea.challengeWindowOpenSince` | 1 | Configuration table → `Challenge Window Open Since` row value (ISO-date or `null`) |
| `currentIdea.pendingDigests[]` | 1 | Configuration table → `Pending Digests` row value, parsed into `{ stage, path }` objects; empty array if "none" |
| `currentIdea.progress[]` | 1 | Completed Stages table → one object per row: `{ stage, name, completed, keyOutput, approvedBy }`. `approvedBy` (`user` \| `policy`) is read from that stage's own artifact front matter (`GATE_PROTOCOL.md` §21.3); `null` for a completed stage whose artifact predates §21.3 adoption, and always `user` when `currentIdea.gatePolicy` is `n/a` (Stage 5 is ILC's only `locked` gate — see `core-workflow.md` WORKFLOW STAGE INDEX — so a digest gate can only ever be Stages 1-4). |

## AI-LENS Fields (AI_LENS_PROTOCOL §6.2)

> Present only when the idea carries an AI posture (set during shape stage via the AI-LENS Resolution Protocol).

| Field path (in `data`) | Source (#) | Extraction rule |
|------------------------|------------|-----------------|
| `aiLens.aiPosture` | 3 | Idea Brief front-matter `aiPosture` (from the AI Posture block): `no-ai`, `opportunity`, `augmented`, or `native`. `null` if the field is absent (idea pre-dates AI-LENS or is not AI-relevant). |
| `aiLens.aiCapabilitySignal` | 3 | Idea Brief front-matter `aiCapability` — high-level capability type from the AI-LENS taxonomy (e.g. `generation`, `recommendation`). `null` if not set. |
| `aiLens.aiFeatureId` | 3 | Idea Brief front-matter `aiFeatureId` — stable thread identifier (`AIF-{NNN}`). Minted at shape stage if the idea is AI-specific; `null` otherwise. |

---

## Retention Policy

| Policy | Value |
|--------|-------|
| History retention | forever |

## Notes

- ILC is family-scoped at the funnel level: one `ilc-data.json` listing all ideas + the current idea's detail.
- `ilc-state.md` tracks the *current* idea workflow; `idea-register.md` is the full funnel. DFE reads both — the register for the portfolio-of-ideas view, the state for the active idea.
- Idea IDs (NNN) are not Project IDs — ILC mints ideas, not projects. Approved ideas route to AI-PILC/AI-POLC where a Project ID is later minted.
- **Dashboard Ideas funnel (ISS-003):** the dashboard filters the funnel by **lowercase `stage`** (`captured|shaped|evaluated|scoped|approved|routed|parked|rejected`) and reads `idea.brief`, `idea.routeTarget`, and `idea.files[]`. DFE emits `stage` as the lowercase form of the register `Status`, splits `score`/`scoreMax` from `n/35`, and lists per-idea deliverables as `files[]` objects. (Supersedes the earlier counts-only/PascalCase-status projection — the funnel was empty when the renderer received `status` instead of lowercase `stage`.)
- **Gate-latency producer built (R-7 / 2026-09-11).** `ilc-state.md`'s Configuration table gained `Gate Policy` / `Challenge Window Open Since` / `Pending Digests` rows (they did not exist before, despite being described in this package's own `common/session-continuity.md` prose since). `currentIdea.gatePolicy` is normally `n/a` because ILC runs before intake and there is usually no `pilc-state.md`/`polc-state.md` to mirror — that is a fact about ILC's position in the chain, not a gap. `progress[]` above now feeds AI-DFE's `gateLatency[]`/`digestRatio` aggregation alongside PILC/ADLC/UXD/TGE.


## Automation-LENS Fields (AUTOMATION_LENS_PROTOCOL §6.2)

> Present only when the idea carries an Automation posture (set during shape stage via the Automation-LENS Resolution Protocol).

| Field path (in `data`) | Source (#) | Extraction rule |
|------------------------|------------|-----------------|
| `automationLens.automationPosture` | 3 | Idea Brief front-matter `automationPosture` (from the Automation Posture block): `manual`, `assisted`, `attended`, or `unattended`. `null` if the field is absent (idea pre-dates Automation-LENS or is not automation-relevant). |
| `automationLens.automationPatternSignal` | 3 | Idea Brief front-matter `automationPattern` — high-level pattern type from the Automation-LENS §5 taxonomy (e.g. `workflow-orchestration`, `routing-assignment`). `null` if not set. |
| `automationLens.automationFeatureId` | 3 | Idea Brief front-matter `automationFeatureId` — stable thread identifier (`AUTO-{NNN}`). Minted at shape stage if the idea is automation-specific; `null` otherwise. |
