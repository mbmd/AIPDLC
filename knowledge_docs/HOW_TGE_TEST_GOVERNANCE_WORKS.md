# How AI-TGE (Test Governance Engine) Test Governance Works

**Purpose:** Explains how AI-TGE's hybrid engine derives test requirements from architecture, maps them to a structured register, observes AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) execution for coverage, and scores test debt risk — governing WHAT must be tested without writing test code.

---

## What AI-TGE Does

AI-TGE is a hybrid test governance engine with two operational phases:
1. **Strategy Phase** — derive what tests MUST exist based on architectural commitments
2. **Observation Phase** — track what actually gets tested during AI-DLC execution

It answers: "Given what we designed, what MUST be tested? Is it being tested? What's the risk of gaps?"

```
ARCHITECTURE PACKAGE (from AI-ADLC (Architecture Design Life Cycle))
+ DEVELOPMENT WORKSPACE (from AI-DWG (Workspace Generator))
        │
        ▼
┌─────────────────────────────────────────────────────────────────────┐
│  AI-TGE STRATEGY PHASE (Stages 1-6)                                  │
│                                                                      │
│  Read AP → Derive Requirements → Classify → Prioritize → Register   │
└─────────────────────────────────────────────────────────────────────┘
        │
        ▼
TEST STRATEGY + TEST REGISTER (what MUST be tested)
        │
        ▼ (during AI-DLC delivery)
┌─────────────────────────────────────────────────────────────────────┐
│  AI-TGE OBSERVATION PHASE (Stages 7-12)                              │
│                                                                      │
│  Track execution → Map coverage → Score gaps → Report debt           │
└─────────────────────────────────────────────────────────────────────┘
        │
        ▼
COVERAGE REPORTS + DEBT SCORECARD + DEFECT LOG
```

```mermaid
flowchart TD
    Input["Architecture Package, AI-ADLC +<br/>Development Workspace, AI-DWG"] --> Strategy["AI-TGE STRATEGY PHASE, Stages 1-6<br/>Read AP -> Derive Requirements -><br/>Classify -> Prioritize -> Register"]
    Strategy --> Out1["Test Strategy + Test Register<br/>(what MUST be tested)"]
    Out1 -->|"during AI-DLC delivery"| Observation["AI-TGE OBSERVATION PHASE, Stages 7-12<br/>Track execution -> Map coverage -><br/>Score gaps -> Report debt"]
    Observation --> Out2["Coverage reports + debt scorecard + defect log"]
```

**Hard boundary:** AI-TGE governs tests — it does NOT write them. It identifies what must exist, tracks what does exist, and scores the risk of gaps.

---

## The Two-Source Model

Like AI-GCE (Governance & Compliance Engine), AI-TGE derives requirements from two sources:

### Source 1: Architecture-Derived (from AP)

Every architectural commitment implies test requirements:

| AP Artifact | Derived Test Requirements |
|------------|--------------------------|
| API contracts | Contract tests (consumer-driven), endpoint validation tests |
| Security architecture | Auth boundary tests, penetration test plan, injection prevention |
| Integration map | Integration tests for each external dependency |
| ADR decisions | Decision validation tests (does the implementation honor the decision?) |
| Performance NFRs | Performance/load test requirements |
| Data architecture | Data integrity tests, migration tests, consistency checks |
| Component boundaries | Unit tests at boundary interfaces |

### Source 2: Built-In Baseline (universal minimums)

Even without a rich AP, universal testing standards apply:

| Baseline Rule | What It Requires |
|--------------|-----------------|
| Every public function has a test | Minimum unit test presence |
| Error paths are tested | Not just happy-path coverage |
| Regression test for every bug fix | No bug recurs without a safety net |
| New endpoints have request validation tests | Input safety |
| Authentication flows are tested | Critical path coverage |
| Build must run tests | CI includes test execution |

---

## The Test Register

The central artifact — a structured inventory of ALL test requirements:

```markdown
# Test Register

| ID | Source | Requirement | Level | Type | Technique | Status | Risk |
|----|--------|-------------|-------|------|-----------|--------|------|
| TR-001 | API-Architecture §3.2 | GET /users returns paginated results | Integration | Functional | Architecture-Derived | Covered | - |
| TR-002 | Security Architecture §4.1 | JWT validation rejects expired tokens | Unit | Non-Functional | Architecture-Derived | Gap | High |
| TR-003 | Baseline B-003 | Error responses follow standard format | Unit | Functional | Baseline | Covered | - |
| TR-004 | ADR-005 (Event Sourcing) | Events are immutable after persistence | Integration | Structural | Architecture-Derived | Gap | Critical |
```

Each entry is classified on three ISTQB dimensions:
- **Level:** Unit / Integration / System / Acceptance
- **Type:** Functional / Non-Functional / Structural
- **Technique:** Architecture-Derived / Baseline / Story-Derived / Manual

---

## The Four Operating Modes

| Mode | Input Available | Behavior |
|------|----------------|----------|
| **Full Chain** | AP + DW + AI-DLC state | Full derivation + continuous observation |
| **Architecture Only** | AP only (no workspace yet) | Derive test strategy pre-implementation |
| **Brownfield** | Existing workspace + existing tests | Scan existing tests, map against requirements, find gaps |
| **Observation Only** | Active AI-DLC session | Track what's being tested in real-time, flag gaps |

```mermaid
flowchart TD
    Start["AI-TGE starts, auto-detects mode"] --> Check{"What's available?"}
    Check -->|"AP + DW + AI-DLC state"| Full["Full Chain:<br/>full derivation + continuous observation"]
    Check -->|"AP only"| ArchOnly["Architecture Only:<br/>derive strategy pre-implementation"]
    Check -->|"existing workspace + tests"| Brown["Brownfield:<br/>scan, map, find gaps"]
    Check -->|"active AI-DLC session only"| ObsOnly["Observation Only:<br/>track in real-time, flag gaps"]
```

Mode is auto-detected based on what's available — no manual configuration needed.

---

## Strategy Phase (Stages 1-6)

### Stage 1: Workspace Detection
- Detect AP (`adlc-state.md`), DW (`rules/workspace-rules.md`), AI-DLC state
- Determine operating mode based on what's found
- Read depth level from predecessor state

### Stage 2: Architecture Reading
- Parse all AP artifacts (API contracts, ADRs, security, integrations, components)
- Extract every testable commitment ("the system MUST...", "the API SHALL...")
- Catalog NFRs (performance, security, availability)

### Stage 3: Test Requirement Derivation
- Transform architectural commitments into test requirements
- Apply ISTQB taxonomy (Level × Type × Technique)
- Assign unique IDs (TR-NNN)
- Link each requirement to its source (traceability)

### Stage 4: Brownfield Assessment (if existing tests)
- Scan test directories for existing tests
- Map existing tests to derived requirements
- Identify: Covered (test exists) / Gap (no test) / Excess (test without requirement)
- Build baseline state

### Stage 5: Strategy & Pyramid Generation
- Design test pyramid proportions (unit > integration > system > acceptance)
- Set coverage thresholds per level
- Identify priority order (risk-first, not alphabetical)
- Produce the Test Strategy document

### Stage 6: Risk Scoring & Prioritization
Score each gap using four factors (1-5 each):

| Factor | What It Measures |
|--------|-----------------|
| Architectural Risk | How critical is this component to system integrity? |
| Blast Radius | If this breaks, how much else breaks? |
| Logic Complexity | How complex is the untested logic? |
| Change Frequency | How often is this code modified? |

**Risk Score = AR × BR × LC × CF** (max 625, presented as High/Medium/Low bands)

---

## Observation Phase (Stages 7-12)

Runs continuously alongside AI-DLC delivery:

### Stage 7: State Observation
- Monitor AI-DLC session artifacts (specs, code, tests produced)
- Detect when new tests are written

### Stage 8: Story Acceptance Mapping
- When AI-DLC implements a story, map its acceptance criteria to register entries
- Update coverage status (Gap → Covered when test confirmed)

### Stage 9: Coverage Reporting
- Periodic coverage reports: what's tested, what's not, trend over time
- Commitment-based coverage (not just line coverage): "75% of architectural commitments verified"

### Stage 10: Architecture Reconciliation
- When AP changes (AI-ADLC re-run), update register accordingly
- New requirements added, obsolete ones marked Deprecated
- Gap list refreshed

### Stage 11: Defect Logging
- Track defects found during delivery
- Correlate with test gaps ("this defect was in an untested area — confirming gap risk")
- Feed back into risk scoring (defect in an area → risk score increases)

### Stage 12: Debt Prioritization
- Produce Test Debt Scorecard: ranked list of test gaps by risk
- Recommend sprint allocation for test writing
- Track improvement over time

---

```mermaid
flowchart TD
    subgraph Strategy["Strategy Phase"]
        S1["1. Workspace Detection"] --> S2["2. Architecture Reading"] --> S3["3. Test Requirement Derivation"] --> S4["4. Brownfield Assessment"] --> S5["5. Strategy & Pyramid Generation"] --> S6["6. Risk Scoring & Prioritization"]
    end
    subgraph Observation["Observation Phase"]
        S7["7. State Observation"] --> S8["8. Story Acceptance Mapping"] --> S9["9. Coverage Reporting"] --> S10["10. Architecture Reconciliation"] --> S11["11. Defect Logging"] --> S12["12. Debt Prioritization"]
    end
    Strategy --> Observation
```

## Key Principle: Govern, Don't Write

AI-TGE tells you:
- ✅ "TR-004 requires an integration test for event immutability — currently a Gap with Critical risk"
- ❌ It does NOT write the test

The development team (via AI-DLC) writes tests. AI-TGE ensures the RIGHT tests get written for the RIGHT reasons, and tracks whether they actually exist.

---

## Output Artifacts

All artifacts are written under **`.governance/test/`** in your workspace root. AI-TGE is a
companion layer — it owns this dotfolder, keeps it independent of the build, and never writes
outside it (it never writes test code or any source file).

| Artifact | Purpose | Updated When |
|----------|---------|-------------|
| `test-strategy.md` | Test approach, pyramid, thresholds | Strategy phase (Stage 5) |
| `test-register.md` | Full register of requirements + status | Continuously (every observation cycle) |
| `coverage-report.md` | Current coverage state + trends | Periodically (configurable) |
| `debt-scorecard.md` | Ranked test gaps by risk | After risk scoring (Stage 6, 12) |
| `defect-log.md` | Defects found + gap correlation | When defects are reported |
| `tge-state.md` | Session continuity + mode + progress | After every stage |

> **Output location note.** The governance layer lives at `.governance/test/` (alongside the
> shared `.governance/agents/`). A former top-level `.tge/` folder was retired — if you have an
> older workspace, AI-TGE now reads and writes `.governance/test/`.

---

## Observation Fidelity — degraded runs are reported loudly

AI-TGE's Observation phase reads the build workspace to track what is actually being tested. When
the workspace layout is one it fully recognises, observation is complete. When it is not — for
example an unfamiliar folder shape where AI-TGE can only infer activity from file timestamps rather
than from real story-level coverage — the run is **degraded**.

The risk this guards against is a *silent* degradation: a coverage report that looks complete but
was derived from weak signal, with no warning. Observation Fidelity makes that impossible to miss.
A degraded run is declared as degraded in three places at once:

- **In the coverage report** — a fidelity banner states the run was degraded and why.
- **In the artifact itself** — the register/coverage records carry the reduced-fidelity marker.
- **In the state file** (`tge-state.md`) — so the next session, and any dashboard reading it, sees
  the degraded status rather than assuming full coverage.

The rule is fail-loud, never fail-silent: AI-TGE would rather tell you it could not see clearly than
report a confident number it cannot stand behind.

---

## Related Documents

| Document | Location |
|----------|----------|
| How Test Strategy Works | [`knowledge_docs/HOW_TEST_STRATEGY_WORKS.md`](HOW_TEST_STRATEGY_WORKS.md) |
| How GCE Derivation Pipeline Works | [`knowledge_docs/HOW_GCE_DERIVATION_PIPELINE_WORKS.md`](HOW_GCE_DERIVATION_PIPELINE_WORKS.md) |
| How ADLC Progressive Decomposition Works | [`knowledge_docs/HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md`](HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md) |
| Why Testing Strategy Matters | [`knowledge_docs/WHY_TESTING_STRATEGY_MATTERS.md`](WHY_TESTING_STRATEGY_MATTERS.md) |
| How to Run the Full Chain | [`knowledge_docs/HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-05 | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
