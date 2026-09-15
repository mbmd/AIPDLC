# SOURCE_MAP — AI-GCE

> Declares where AI-GCE's raw output lives and how AI-DFE extracts it. Paths relative to `pdlc-ws/`. GCE runs inside the generated dev workspace.

**Package:** AI-GCE — AI-Driven Governance & Compliance Engine
**Schema:** `gce-data.schema.json` (this folder)
**Schema version:** 1.0.0
**Scope:** per-project (runs inside one dev workspace)

---

## Presence Check

| Check | Path | Meaning if absent |
|-------|------|-------------------|
| Marker exists | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.compliance-state.json` | `status: not-run` → GCE not initialized; payload `null` |

## Source Files

| # | Source path (relative to `pdlc-ws/`) | Holds |
|---|-------------------------------------------|-------|
| 1 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.compliance-state.json` | tier, score, phase, tier history, next-tier readiness, dashboard summary |
| 2 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/AGENT_REGISTRY.md` | active agents + tiers |
| 3 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/compliance-log/snapshots/` | latest audit snapshot |
| 4 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/drift-register.md` | CLOSED + WAIVED disposition entries, by domain, with `cause`/`timeToAmend` on amends (A6) |
| 5 | `projects/PRJ-{ABBREV}-{slug}/{slug}-management/rollup/compliance-rollup.md` — **set mode only** | Per-member guardrail-freshness rows and seeded-memory presence rows written by this engine's own Mode 5 pass |
| 6 | `projects/PRJ-{ABBREV}-{slug}/{slug}-management/rollup/learnings-rollup.md` — **set mode only** | Harvested learnings with their `promotionState` |
| 7 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/drift-coverage.md` | Scan Summary counts — governed elements, measured, unmeasured, scripted vs LLM-assessed, fidelity banner, findings by severity (artifact from) |

> **Sources 5 and 6 are this engine's own Layer-2 output, not a member's files.** Gather counts rows in artifacts Mode 5 already wrote; it never re-reads a member's guardrail stamp, memory file or mirror. Re-deriving them here would put a second producer on facts Mode 5 owns (`INV-L4-006` single writer) and could report a different answer than the roll-up the architect is looking at. **Both are absent in a single-workspace project**, and `setHealth` is then `null` — never a zeroed object.

> **Source 7 is a per-workspace artifact, unlike 5 and 6.** Every project has a `.governance/` folder, so `coverageSummary` is populated in single-workspace and set projects alike — it is `null` only when **no drift scan has ever run**. Gather copies the report's own counts; it never re-runs a comparator or recomputes coverage, because the scan that wrote the report is the only thing that knows what it could not measure.

## Field Extraction

| Field path (in `data`) | Source (#) | Extraction rule |
|------------------------|------------|-----------------|
| `projectName` | 1 | `.compliance-state.json` → `projectName` |
| `currentPhase` | 1 | → `currentPhase` |
| `complianceTier` | 1 | → `complianceTier` (1/2/3) |
| `startDate` | 1 | → `startDate` |
| `complianceScore` | 1 | → `complianceScore` (0-100 or null) |
| `lastAudit` | 1 | → `lastAudit` |
| `tierHistory[]` | 1 | → `tierHistory` array: `{ tier, activatedDate, activatedBy, scoreAtActivation }` |
| `nextTierReadiness` | 1 | → `nextTierReadiness`: `{ tier, criteriaMetCount, criteriaTotalCount, blockers[] }` |
| `dashboard.summary` | 1 | → `dashboard.summary` |
| `dashboard.scoreHistory[]` | 1 | → `dashboard.scoreHistory` array |
| `activeAgentCount` | 2 | Count of rows in AGENT_REGISTRY Active Agents table with Status=Active |
| `agents[]` | 2 | One object per active-agent row: `{ id, agent, type, trigger, tier, status }` |
| `lastAuditScore` | 3 | Latest snapshot → `score` (if present) |
| `lastAuditRating` | 3 | Latest snapshot → `rating` |
| `driftDispositions.byDomain[]` | 4 | Group all `CLOSED`/`WAIVED` entries by `domainTag`; count `disposition` values (`conform`/`amend`/`waive`; `retire` when present); for `amend` entries also count `cause` into `amendByCause` and compute `medianTimeToAmendDays` from each entry's `timeToAmend` duration. A domain with zero closed/waived entries is omitted from the array, not zero-filled. |
| `driftDispositions.totals` | 4 | Sum of `byDomain[].{conform,amend,waive,retire}` across all domains |
| `setHealth.guardrailFreshness` | 5 | Count member rows where the guardrail-freshness cell reads current → `current`; rows with a readable stamp → `measured`; rows reading `unmeasurable: no-stamp` → `unmeasured` (excluded from **both** `current` and `measured` — a control-plane omission is not a staleness figure). `null` when source 5 is absent. |
| `setHealth.seededSectionsPresentActive` | 5 | Count seeded headings across member rows: present **and** `status: active` → `presentActive`; also `missing` and `deprecated` separately (a deprecated heading is **not** present-active — it reads as covered while binding nobody). Headings on members reporting `no-emission-record` → `unmeasured`, excluded from both halves. `null` when source 5 is absent. |
| `setHealth.lessonsPromotedOverHarvested` | 6 | Count rows by `promotionState`: `promoted` / `declined` / `candidate`; harvested rows from members with recognisable dated entries → `harvested`. Members reporting `format-unrecognised` → `unmeasured`, excluded from both halves — *could not read* is never counted as *nothing to read*. **No target ratio** (see the schema description). `null` when source 6 is absent. |
| `coverageSummary.{governedElements,measured,unmeasured}` | 7 | Copy the Scan Summary table's *Governed elements in baseline*, *Measured*, and *Unmeasured* counts verbatim. **Never compute the percentage here** — the renderer divides, so the denominator stays visible (the same rule `driftDispositions` follows). `null` when the file is absent, i.e. no scan has ever run. |
| `coverageSummary.{scripted,llmAssessed}` | 7 | The *Scripted elements* and *LLM-assessed elements* rows, taking the first number of each `{n} of {N}` pair. These two split the same population as `measured`; a low `llmAssessed` is a design choice (four element types are assessed on purpose), never a coverage gap. |
| `coverageSummary.fidelity` | 7 | Map the report's **Coverage fidelity** header: ✅ Full → `full`, ⚠️ Degraded → `degraded`, ❌ Unknown → `unknown`. Report `unknown` as-is; do **not** silently upgrade it to `full` when the banner is missing — an unassessed scan is degraded, not clean. |
| `coverageSummary.{findingsHard,findingsAdvisory}` | 7 | The *Findings — HARD* and *Findings — ADVISORY* rows. |
| `coverageSummary.{scanMode,baselineVersion,scannedOn}` | 7 | The report header's **Scan mode** (`DFT__ quick/standard/deep` → `quick`/`standard`/`deep`), **Baseline version**, and **Generated** date. The mode travels with the counts because a quick scan measuring less than a deep one is expected, not drift. |

## Retention Policy

| Policy | Value |
|--------|-------|
| History retention | forever |

## Notes

- GCE is per-project scoped: one `gce-data.json` per project. `.compliance-state.json` is the authoritative source (structured JSON — easy to extract).
- The append-only JSONL compliance-log is NOT fully read (too large/high-churn); DFE reads only the latest snapshot summary. Consumers wanting the event stream read the log directly.
- `projectId` correlation: GCE keys its log events on `projectId` (read from the dev workspace's `workspace-rules.md`); DFE joins GCE data to a project via the dev-workspace path + that ID.

---

## AI-LENS Fields (AI_LENS_PROTOCOL §6.2)

> Present when the `AIG__` agent has produced AI governance results in `.governance/`.

| Field path (in `data`) | Source | Extraction rule |
|------------------------|--------|-----------------|
| `aiLens.aiFeatures[]` | `.governance/` AI governance result files (produced by `AIG__` agent) | For each AI feature governed, extract: `{ aiFeatureId, aigResult, aigObligations[], aigFindings[] }`. `aigResult` = overall pass/warning/fail. `aigObligations` = EU AI Act + RAI obligations identified. `aigFindings` = individual rule violations with severity. Empty array `[]` if `AIG__` has not run. |

> **Source:** `.governance/` folder — AI-specific governance result files produced by the `AIG__` (AIFLC AI Governance) agent.


## Automation-LENS Fields (AUTOMATION_LENS_PROTOCOL §6.2)

> Present when the `ATG__` agent has produced automation governance results in `.governance/`.

| Field path (in `data`) | Source | Extraction rule |
|------------------------|--------|-----------------|
| `automationLens.automationFeatures[]` | `.governance/` automation governance result files (produced by `ATG__` agent) | For each automation feature governed, extract: `{ automationFeatureId, atgResult, atgObligations[], atgFindings[] }`. `atgResult` = overall pass/warning/fail. `atgObligations` = audit, SoD, kill-switch, fail-safe, and control-class obligations identified. `atgFindings` = individual rule violations with severity. Empty array `[]` if `ATG__` has not run. |

> **Source:** `.governance/` folder — automation-specific governance result files produced by the `ATG__` (AIFLC Automation Governance) agent.
