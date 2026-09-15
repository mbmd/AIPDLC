# SOURCE_MAP — AI-TGE

> Declares where AI-TGE's raw output lives and how AI-DFE extracts it. Paths relative to `pdlc-ws/`. TGE runs inside the generated dev workspace.

**Package:** AI-TGE — AI-Driven Test Governance Engine
**Schema:** `tge-data.schema.json` (this folder)
**Schema version:** 1.0.0
**Scope:** per-project (companion inside one dev workspace)

---

## Presence Check

| Check | Path | Meaning if absent |
|-------|------|-------------------|
| Marker exists | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/test/tge-state.md` | `status: not-run` → TGE not initialized; payload `null` |

## Source Files

| # | Source path (relative to `pdlc-ws/`) | Holds |
|---|-------------------------------------------|-------|
| 1 | `projects/PRJ-{ABBREV}-{slug}/{slug}-workspace/.governance/test/tge-state.md` | engine status, register stats, risk summary, depth, observation history |

## Field Extraction

| Field path (in `data`) | Source (#) | Extraction rule |
|------------------------|------------|-----------------|
| `mode` | 1 | Engine Status → `Mode` (Full Chain/Architecture Only/Brownfield/Observation Only) |
| `currentPhase` | 1 | Engine Status → `Current Phase` (Strategy/Observation/Complete) |
| `lastStageCompleted` | 1 | Engine Status → `Last Stage Completed` (1-12) |
| `lastUpdated` | 1 | Engine Status → `Last Updated` |
| `engineVersion` | 1 | Engine Status → `Engine Version` |
| `registerStats.commitmentsTracked` | 1 | Register Stats → `Total Commitments Tracked` |
| `registerStats.testsRequired` | 1 | Register Stats → `Tests Required (active)` |
| `registerStats.testsExisting` | 1 | Register Stats → `Tests Existing` |
| `registerStats.testsMissing` | 1 | Register Stats → `Tests Missing` |
| `registerStats.testsFailing` | 1 | Register Stats → `Tests Failing` |
| `registerStats.coverage` | 1 | Register Stats → `Coverage` (percent) |
| `riskSummary` | 1 | Risk Summary → `{ critical, high, medium, low, totalScored }` |
| `depthLevel.level` | 1 | Depth Level → `Level` |
| `depthLevel.totalScore` | 1 | Depth Level → `Total Score` (n/25) |
| `observationHistory[]` | 1 | Observation History table → `{ cycle, date, testsAdded, testsDeprecated, coverageBefore, coverageAfter }` |
| `gatePolicy` | 1 | Engine Status → `Gate Policy` row value (`full` default \| `risk-tiered`) |
| `challengeWindowOpenSince` | 1 | Engine Status → `Challenge Window Open Since` row value (ISO-date or `null`) |
| `pendingDigests[]` | 1 | Engine Status → `Pending Digests` row value, parsed into `{ stage, path }` objects; empty array if "none" |
| `progress[]` | 1 | Progress table → one object per row: `{ stage, name, status, completed, notes, approvedBy }`. `approvedBy` (`user` \| `policy`) is read from that stage's own artifact front matter (`GATE_PROTOCOL.md` §21.3); `null` for a completed stage whose artifact predates §21.3 adoption. |

## Retention Policy

| Policy | Value |
|--------|-------|
| History retention | forever |

## Notes

- TGE is per-project scoped: one `tge-data.json` per project. `tge-state.md` is rich and structured — DFE extracts the stats/risk/coverage summary.
- Individual artifacts (`test-register.md`, `coverage-report.md`, `defect-log.md`) are not fully extracted — the state file already aggregates their key counts.
- TGE carries `ownership: generated` provenance front-matter (`generatedBy: AI-TGE`).
- **Gate-latency producer built (R-7 / 2026-09-11).** The earlier note here was itself stale: `tge-state.md` already carried a per-stage **Progress** table (`common/session-continuity.md`) identical in shape to AI-PILC/AI-ADLC/AI-UXD's — the "single pointer" description did not match the shipped state file. What was genuinely missing, and is now added, is the `Gate Policy` / `Challenge Window Open Since` / `Pending Digests` rows in the Engine Status table (the earlier claim that these were "extracted since those are simple scalar/list fields" was true of the *rule*, not of any producer — the rows did not exist to extract). `progress[]` above now feeds AI-DFE's `gateLatency[]`/`digestRatio` aggregation (`ai-dfe-rule-details/operate/shape.md` "Governance Pane Assembly") alongside PILC/ADLC/UXD.

---

## AI-LENS Fields (AI_LENS_PROTOCOL §6.2)

> Present when the `AIQ__` agent has produced AI evaluation and drift results in `.governance/test/`.

| Field path (in `data`) | Source | Extraction rule |
|------------------------|--------|-----------------|
| `aiLens.aiFeatures[]` | `.governance/test/` AI evaluation result files (produced by `AIQ__` agent) | For each AI feature evaluated, extract: `{ aiFeatureId, aiqResult, aiqEvalScores, aiqDriftStatus, aiqFindings[] }`. `aiqResult` = overall pass/degraded/fail. `aiqEvalScores` = key-value evaluation metrics. `aiqDriftStatus` = stable/drifting/critical. `aiqFindings` = individual quality/drift findings with severity. Empty array `[]` if `AIQ__` has not run. |

> **Source:** `.governance/test/` folder — AI-specific evaluation and drift result files produced by the `AIQ__` (AIFLC AI Quality & Drift) agent.


## Automation-LENS Fields (AUTOMATION_LENS_PROTOCOL §6.2)

> Present when the `ATQ__` agent has produced automation verification results in `.governance/test/`.

| Field path (in `data`) | Source | Extraction rule |
|------------------------|--------|-----------------|
| `automationLens.automationFeatures[]` | `.governance/test/` automation verification result files (produced by `ATQ__` agent) | For each automation feature verified, extract: `{ automationFeatureId, atqResult, atqExceptionCoverage, atqLoopStatus, atqFindings[] }`. `atqResult` = overall pass/degraded/fail. `atqExceptionCoverage` = exception-path coverage (full/partial/minimal/none). `atqLoopStatus` = loop termination test (terminates/budget-exceeded/untested). `atqFindings` = individual quality findings (idempotency, retry, rollback, load, dead-letter). Empty array `[]` if `ATQ__` has not run. |

> **Source:** `.governance/test/` folder — automation-specific verification result files produced by the `ATQ__` (AIFLC Automation Quality) agent.
