# How AI-POLC (Product Ownership Life Cycle) Product Ownership Works

**Purpose:** Explains how AI-POLC transforms business intent into a governed, prioritized Product Backlog Package (PBP) — covering vision, epic decomposition, value-based prioritization, and the continuous backlog/acceptance exchange with AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) during delivery.

---

## What AI-POLC Does

AI-POLC is the single source of truth for WHAT gets built, in WHAT order, and WHY. It sits between strategic planning (AI-PILC (Project Initiation Life Cycle)) and implementation (AI-DLC), turning business goals into a structured, prioritized backlog that developers consume.

```
PIP (from AI-PILC) + AP (from AI-ADLC (Architecture Design Life Cycle))
        │
        ▼
┌─────────────────────────────────────────────────────────────────────┐
│  AI-POLC LIFECYCLE                                                    │
│                                                                      │
│  VISION → DISCOVERY → DECOMPOSITION → PRIORITIZATION → RELEASE      │
│                                                                      │
│  Produces: Product Backlog Package (PBP)                             │
│  Feeds: AI-DWG (Workspace Generator) (workspace enrichment) + AI-DLC (implementation)      │
└─────────────────────────────────────────────────────────────────────┘
        │
        ▼
PRODUCT BACKLOG PACKAGE (PBP)
├── Product Vision & Goals
├── PO Charter & Authority (RACI)
├── Epic Map (goal → epic → story)
├── Prioritized Backlog (value-ranked)
├── Release Plan (MVP/MMP slicing)
├── Definition of Ready / Done
├── Product Risk Register
└── polc-state.md (marker)
```

```mermaid
flowchart LR
    Input["PIP, AI-PILC + AP, AI-ADLC"] --> Lifecycle["AI-POLC LIFECYCLE<br/>VISION -> DISCOVERY -> DECOMPOSITION -><br/>PRIORITIZATION -> RELEASE"]
    Lifecycle --> PBP["Product Backlog Package (PBP)"]
    PBP --> DWG["AI-DWG (workspace enrichment)"]
    PBP --> DLC["AI-DLC (implementation)"]
```

---

## Identity and Scope

**Identity spine:** AI-POLC turns business intent into a prioritized, value-justified product backlog, and is the single source of truth for *what gets built, in what order, and why*.

**Inclusion rule:** If it answers "what/why/order" → AI-POLC owns it. If it answers "how/when-built/is-it-compliant" → it belongs to a sibling package (AI-ADLC, AI-DLC, AI-GCE (Governance & Compliance Engine)).

---

## The Two-Tier Activation Model

### Tier 1 — Always Active (the gap-filling delta)

Active regardless of chain context. Covers what AI-DLC's Inception phase does NOT:

| Capability | What It Produces |
|-----------|-----------------|
| Product Vision & Goals | Measurable business objectives the backlog serves |
| PO Charter & Authority | Decision boundaries, RACI, escalation paths |
| Product Discovery & Roadmap | Now/Next/Later strategic planning |
| Epic Decomposition | Goal → Epic mapping with acceptance criteria |
| Value-Based Prioritization | WSJF, MoSCoW, or value-effort scoring with rationale |
| Release & Increment Slicing | MVP/MMP scope definition + delivery groupings |
| Definition of Ready / Done | Quality gates flowing to AI-DWG and AI-GCE |
| Product Risk & Assumptions | Product-level risk register (not project-level — that's AI-PILC) |
| Traceability | Intent → Epic → Story → Release linkage |

### Tier 2 — User-Activated (full PO discipline)

For standalone use or teams wanting comprehensive product ownership:

| Capability | What It Adds |
|-----------|-------------|
| Stakeholder value mapping | Deep stakeholder-to-feature alignment |
| Outcome metrics & OKR tracking | Measure whether features deliver intended outcomes |
| Feedback loop governance | Structure for incorporating AI-DLC runtime feedback |
| Sprint-level refinement governance | Backlog grooming standards and ceremonies |
| Technical debt as backlog items | Surfaces architecture debt as prioritized work |

---

## Key Interactions

### AI-UXD (UX Design) → AI-POLC (Producer → Consumer)

AI-UXD produces personas and user journeys. AI-POLC consumes them to:
- Ground epics in real user needs (not abstract requirements)
- Validate prioritization against user journey pain points
- Ensure backlog covers all persona needs

### AI-POLC → AI-DWG (Enrichment)

AI-DWG reads the PBP to enrich workspace generation:
- `DEFINITION_OF_DONE.md` derives from AI-POLC's DoD
- Story structure informs project instructions
- Release structure informs milestone tracking

### AI-POLC ⇄ AI-DLC (Continuous Exchange)

During delivery, AI-POLC and AI-DLC exchange continuously:
- **POLC → DLC:** Stories with acceptance criteria, priority order, DoR compliance
- **DLC → POLC:** Implementation feedback (stories that need splitting, discovered complexity, technical debt)

```mermaid
flowchart LR
    POLC["AI-POLC"] -->|"stories + acceptance criteria,<br/>priority order, DoR compliance"| DLC["AI-DLC"]
    DLC -->|"implementation feedback:<br/>splitting needs, discovered complexity,<br/>technical debt"| POLC
```

This is the only bidirectional flow in the family — both packages read from and write to each other throughout delivery.

---

## Prioritization Framework

AI-POLC supports multiple prioritization methods (PO chooses):

| Method | Best For | Scoring |
|--------|----------|---------|
| **WSJF** (Weighted Shortest Job First) | Lean/SAFe environments | (Business Value + Time Criticality + Risk Reduction) / Job Size |
| **MoSCoW** | Fixed-scope projects | Must / Should / Could / Won't categorization |
| **Value-Effort Matrix** | Simple, visual prioritization | Value (1-5) vs. Effort (1-5) quadrant placement |
| **Custom** | Organization-specific framework | Configurable criteria and weights |

**Key rule:** Every prioritization decision includes recorded rationale. "Why is this #1 and that #5?" is always answerable.

---

## The Backlog Quality Gate: Definition of Ready

Before a story enters the "ready for development" state:

| Criterion | What's Checked |
|-----------|---------------|
| Acceptance criteria defined | Clear, testable conditions for "done" |
| Dependencies identified | What else must exist/be available |
| Value articulated | WHY this story matters (traced to goal/epic) |
| Size estimated | Story points or T-shirt size |
| Priority assigned | Position in the backlog with rationale |
| Risks noted | Known risks or assumptions |

Stories that don't pass DoR are sent back to refinement — they don't enter AI-DLC consumption.

---

## State and Continuity

`polc-state.md` tracks:
- Product Vision status (defined/draft)
- Epic map coverage (how many goals have decomposed epics)
- Backlog depth (stories elaborated vs. placeholder)
- Current release slice
- Active tier (1 or 2)
- Prioritization method in use
- Last refinement date

---

## Output: The Product Backlog Package (PBP)

```
{output-folder}/
├── polc-state.md                      ← Marker file
├── product-vision.md                  ← Vision, goals, success metrics
├── po-charter.md                      ← Authority, RACI, decision rights
├── product-roadmap.md                 ← Now/Next/Later strategic view
├── epic-map.md                        ← Goal → Epic decomposition
├── prioritized-backlog.md             ← Ranked stories with rationale
├── release-plan.md                    ← MVP/MMP slicing + increments
├── definition-of-ready.md             ← Quality gate for stories
├── definition-of-done.md              ← Quality gate for completion
├── product-risks.md                   ← Product-level risk register
└── management_framework/
    ├── Decision_Register.md
    └── Assumptions_Log.md
```

---

## The Outcome Loop: Every Epic Carries a Bet

An epic that passes AI-POLC's quality gate has always needed acceptance criteria — a testable definition of "built correctly." It has not always needed a stated answer to a different, harder question: "built correctly, but was it actually the right thing to build?" A feature can meet every acceptance criterion and still fail the product goal it was meant to serve, and nothing in a criteria-only backlog would ever notice.

AI-POLC closes that gap by requiring four fields on every epic, alongside its acceptance criteria:

| Field | What it captures |
|---|---|
| **Hypothesis** | What outcome is expected, and for whom |
| **Validation method** | How you'll know — an interview, a smoke test, a usage signal, an adoption metric, or a deliberately recorded **accepted risk** (a choice to proceed without evidence, stated honestly rather than left unexamined) |
| **Success criterion** | The result that confirms the hypothesis |
| **Kill criterion** | The result that means the bet was wrong and the approach should change |

This is required, not optional — an epic missing any of the four fails the same readiness gate that already checks for acceptance criteria. Once a release ships and the outcome becomes knowable, AI-POLC records what actually happened against what was expected. When the measured result misses the target, that divergence is treated exactly like any other design drift: it is flagged, routed back to product ownership, and resolved through the same Conform/Amend/Waive decision every other kind of drift uses (see *How Drift Intake Works*).

Tracked over time and across a project's decisions, the ratio of Amend-because-the-design-was-wrong to Amend-for-other-reasons (the world moved, or a stakeholder deliberately changed the requirement) becomes a single, honest measure of how often upfront design turned out to be mistaken — the number every product team wants and few ever compute, because nothing was recording the bet in the first place.

```mermaid
flowchart TD
    Epic["Epic: acceptance criteria +<br/>Hypothesis, Validation method,<br/>Success criterion, Kill criterion"] --> Ship["Release ships"]
    Ship --> Measure["Outcome becomes knowable,<br/>measured result recorded"]
    Measure --> Check{"Result matches<br/>the hypothesis?"}
    Check -->|"yes"| Confirmed["Bet confirmed"]
    Check -->|"no, misses target"| Drift["Treated as design drift:<br/>flagged, routed to product ownership,<br/>resolved via Conform/Amend/Waive"]
```

## Reading Delivery Progress by Contract, Not by Guessing

When AI-POLC is chained with AI-DLC, it needs to know what got built, what's blocked, and how fast the team is moving — the raw material for the acceptance-and-feedback stage above. Rather than assuming a fixed folder name for that information (which breaks the moment the build engine's own layout changes), AI-POLC resolves the current build method from the workspace's own declaration and reads that method's actual progress records. If the resolution fails — the declared location genuinely isn't there — AI-POLC says so plainly rather than quietly reporting stale or guessed numbers as if they were current. On a multi-team program, this read happens once per team, so progress is never attributed to the wrong owner.

---

## Related Documents

| Document | Location |
|----------|----------|
| How Chain Handoff Works | [`knowledge_docs/HOW_CHAIN_HANDOFF_WORKS.md`](HOW_CHAIN_HANDOFF_WORKS.md) |
| How to Run the Full Chain | [`knowledge_docs/HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) |
| How State Files Work | [`knowledge_docs/HOW_STATE_FILES_WORK.md`](HOW_STATE_FILES_WORK.md) |
| How Depth Levels Work | [`knowledge_docs/HOW_DEPTH_LEVELS_WORK.md`](HOW_DEPTH_LEVELS_WORK.md) |
| How to Initiate a Project | [`knowledge_docs/HOW_TO_INITIATE_A_PROJECT.md`](HOW_TO_INITIATE_A_PROJECT.md) |
| How Drift Intake Works | [`knowledge_docs/HOW_DRIFT_INTAKE_WORKS.md`](HOW_DRIFT_INTAKE_WORKS.md) |
| How AI-DLC v2 Support Works | [`knowledge_docs/HOW_AIDLC_V2_SUPPORT_WORKS.md`](HOW_AIDLC_V2_SUPPORT_WORKS.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-08 (added the outcome hypothesis/Amend-rate loop and the contract-based progress read) | Author: [Mohammad Maheri](https:/www.linkedin.com/in/mohammad-maheri-8399565b)*
