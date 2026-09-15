# How Chain Handoff Works

**Purpose:** Explains how AI-* Family packages hand off to each other — the detection mechanism, marker files, contract structure, and signal flow that enable packages to run independently yet compose into a seamless pipeline.

---

## What Chain Handoff Means

The AI-* Family is a pipeline where each package produces output that feeds the next. Chain handoff is the mechanism that makes this work: each package publishes a marker file, defines what it produces, and its successor knows exactly what to look for and where to find it.

```
AI-ILC (Idea Life Cycle) (optional)       AI-PILC (Project Initiation Life Cycle)              AI-ADLC (Architecture Design Life Cycle)              AI-DWG (Workspace Generator)              AI-GCE (Governance & Compliance Engine)
─────────────────       ───────              ───────              ───────              ───────
Marker: ilc-state.md    Marker: pilc-state.md   Marker: adlc-state.md   Marker: workspace-rules.md   Marker: .governance/hooks/
        │                       │                       │                       │
        └───── reads ──────────►│                       │                       │
                                └───── reads ──────────►│                       │
                                                        └───── reads ──────────►│
                                                                                └─── signal ──►
                                                                                        (AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle))
```

```mermaid
flowchart LR
    ILC["AI-ILC (optional)<br/>marker: ilc-state.md"] -->|"reads"| PILC["AI-PILC<br/>marker: pilc-state.md"]
    PILC -->|"reads"| ADLC["AI-ADLC<br/>marker: adlc-state.md"]
    ADLC -->|"reads"| DWG["AI-DWG<br/>marker: workspace-rules.md"]
    DWG -->|"signal"| GCE["AI-GCE<br/>marker: .governance/hooks/"]
    GCE -.->|"enforces on"| AIDLC["AI-DLC<br/>(external build engine)"]
```

---

## The Three Principles

### 1. Detection by Marker, Not by Path

Packages find their predecessor's output by looking for a **marker file** — a non-negotiable filename that identifies the output. They do NOT look for a specific folder path.

| Package Output | Marker File |
|---------------|-------------|
| AI-ILC | `ilc-state.md` |
| AI-PILC | `pilc-state.md` |
| AI-ADLC | `adlc-state.md` |
| AI-DWG | `rules/workspace-rules.md` |
| AI-GCE | `.governance/hooks/` folder with at least one `.json` hook file |
| Shared governance spine | `management_framework/MANAGEMENT_FRAMEWORK.md` |

**Why markers:** Users choose WHERE output goes. A team might put their architecture docs in `./docs/arch/` or `./architecture/` or even a sibling repo. The marker lets the next package find it regardless of path.

**Detection strategy (all packages follow this pattern):**
1. User provides path explicitly → use it
2. Scan common locations for the marker
3. Not found → ask user: "Where is the {predecessor} output?"

### 2. User Owns WHERE, Package Defines WHAT

The user decides folder locations. The package defines:
- Which marker file must exist
- Which output files are guaranteed
- Which state fields successors need

This separation ensures packages work across any folder structure, drive, or even separate repositories.

### 3. Graceful Standalone (OR-Input Pattern)

Every package in the chain works without its predecessor. If the predecessor's output isn't detected, the package falls back to accepting raw input directly:

| Package | With Predecessor | Without Predecessor |
|---------|-----------------|---------------------|
| AI-PILC | Reads AI-ILC Idea Brief | Accepts raw requirements in any format |
| AI-ADLC | Reads PIP from AI-PILC | Accepts requirements + charter directly |
| AI-DWG | Reads AP from AI-ADLC | Accepts any structured architecture docs |
| AI-GCE | Reads workspace from AI-DWG | Reads any workspace with `rules/` |

This means users can enter the chain at any point — not just the beginning.

---

## How a Handoff Works (Step by Step)

### Example: AI-PILC → AI-POLC (Product Ownership Life Cycle)

**1. AI-PILC completes and produces:**
- `pilc-state.md` (marker — contains project ID, status, depth, output structure)
- 12+ PIP artifacts (requirements, feasibility, charter, scope, risk, etc.)

**2. AI-POLC starts and runs detection:**
```
Scan for pilc-state.md:
  → ./project-initiation/pilc-state.md ← FOUND
```

**3. AI-POLC reads state file fields:**
- `Project ID: PRJ-ACME-2026-001` → Carried forward into `polc-state.md`
- `Status: Complete` → Full PIP handoff confirmed
- `Workflow Depth: Standard` → Indicates content richness
- `Output Structure: numbered` → Tells POLC which naming pattern to expect

**4. AI-POLC reads guaranteed output files:**
- Project Charter → extracts objectives, scope, constraints
- Scope Statement → extracts boundaries, WBS for epic decomposition
- Risk Register → inherits delivery risks
- Stakeholder Register → inherits stakeholder landscape for prioritization

**5. AI-POLC adapts its behavior:**
- Full PIP available → minimal questions needed (most context already captured)
- Depth inherited → POLC calibrates to same depth level

```mermaid
sequenceDiagram
    participant PILC as AI-PILC
    participant State as pilc-state.md
    participant POLC as AI-POLC

    PILC->>State: Writes marker + 12+ PIP artifacts
    POLC->>State: Scans common locations, finds pilc-state.md
    State-->>POLC: Project ID, Status, Depth, Output Structure
    POLC->>State: Reads guaranteed outputs<br/>(Charter, Scope, Risk, Stakeholder Register)
    Note over POLC: Adapts behavior: full PIP available<br/>means fewer questions, depth inherited
```

---

## Who Starts the Next Package

The steps above describe how the successor **finds and reads** its predecessor's output. A separate question is who **starts** that successor's session, and you decide it once, at the beginning.

| Hand-off mode | What happens when a package finishes | How it is set |
|---|---|---|
| **`manual`** (default) | AI-FLO writes a hand-off record and surfaces it. **You** open the next package when you're ready. | Nothing to do — this is how the chain behaves unless you say otherwise. |
| **`autonomous`** | AI-FLO starts the next package for you, in a **fresh session**, announced on the first line. | The first lifecycle package you run asks once; your answer is recorded as a decision in the project's governance spine and never re-asked. `HND__ mode manual` reverses it at any package boundary. |

**The election changes who opens the session — nothing else.** Detection is still by marker, the successor still reads the same guaranteed outputs, and every stage gate inside every package still waits for you. AI-FLO will not start a successor if the predecessor's final gate was not approved, if the target is not installed, if a hold or conflict is open, or if any HARD drift is unresolved.

**Standalone use is unaffected.** A package run on its own never needs a hand-off record, and the chain works end to end with AI-FLO absent — in which case every hand-off is manual by construction.

---

## The Contract Structure

Every package in the chain has a "Chain Contract" section in its core file defining:

### I Read (Predecessor)

| Field | Purpose |
|-------|---------|
| Predecessor name | Which package's output to look for |
| Marker file | The filename to detect |
| Detection strategy | How to find it (explicit → scan → ask) |
| Required fields | What state file fields must exist |
| What to read | Specific files/data consumed from predecessor output |
| Graceful degradation | What happens if predecessor output is absent |

### I Produce (Successor)

| Field | Purpose |
|-------|---------|
| Successor name | Who consumes this package's output |
| Marker file | What this package's marker is |
| Output location | Where output goes (user-chosen) |
| Guaranteed files | Files that the successor can depend on existing |
| State file fields | Data the successor reads from the marker |
| Signal format | How this package notifies downstream (if applicable) |

---

## Downstream Signaling

When a generator/engine updates workspace files that a downstream package depends on, it signals the successor to re-derive:

```
⚡ DOWNSTREAM SIGNAL
   From: AI-DWG
   To: AI-GCE
   Event: steering-files-updated
   Affected files: [list of changed rule files]
   Action required: Re-derive rules for changed files
```

| Source | Signals | When |
|--------|---------|------|
| AI-DWG | AI-GCE | After generation or reconciliation (rule files changed) |
| AI-ADLC | AI-DWG | After architecture change (AP artifact updated) |
| AI-PILC | — (no signal) | PIP is a one-time handoff; no reconciliation |

```mermaid
sequenceDiagram
    participant DWG as AI-DWG
    participant GCE as AI-GCE

    DWG->>GCE: DOWNSTREAM SIGNAL<br/>event: steering-files-updated<br/>affected files: [list]
    Note over GCE: Action required:<br/>re-derive rules for the changed files
```

---

## Multi-Input Convergence (AI-DWG)

AI-DWG is unique: it reads from THREE parallel predecessors:

| Input | Producer | Required? | Marker |
|-------|----------|:---------:|--------|
| Architecture Package | AI-ADLC | ✅ Required | `adlc-state.md` |
| Product Backlog Package | AI-POLC | ⚪ Optional | `polc-state.md` |
| UX Design Package | AI-UXD | ⚪ Optional | `uxd-state.md` |

AP is the generation core. PBP and UXP are additive enrichment — when present they sharpen specific outputs, when absent the generator proceeds with no loss of core function.

```mermaid
flowchart LR
    AP["Architecture Package<br/>AI-ADLC — required"] --> DWG["AI-DWG"]
    PBP["Product Backlog Package<br/>AI-POLC — optional"] --> DWG
    UXP["UX Design Package<br/>AI-UXD — optional"] --> DWG
```

---

## The Project ID — Family-Wide Correlation Key

AI-PILC mints a **Project ID** (`PRJ-{ABBREV}-{YYYY}-{NNN}`) at Stage 1 that follows the project through the entire chain:

```
AI-PILC mints: PRJ-ACME-2026-001
    → pilc-state.md carries it
    → AI-ADLC reads it, copies to adlc-state.md
    → AI-DWG reads it, embeds in PROJECT_INSTRUCTIONS.md
    → AI-PPM (Project Portfolio Management) uses it for portfolio roll-up
    → AI-FLO (Flow Orchestrator) uses it for routing decisions
```

```mermaid
flowchart LR
    PILC["AI-PILC mints:<br/>PRJ-ACME-2026-001"] --> State1["pilc-state.md carries it"]
    State1 --> ADLC["AI-ADLC reads it,<br/>copies to adlc-state.md"]
    ADLC --> DWG["AI-DWG reads it,<br/>embeds in PROJECT_INSTRUCTIONS.md"]
    DWG --> PPM["AI-PPM uses it<br/>for portfolio roll-up"]
    DWG --> FLO["AI-FLO uses it<br/>for routing decisions"]
```

This ID enables:
- Cross-package traceability (follow an initiative through the pipeline)
- Portfolio management (AI-PPM groups by project ID)
- Audit trail (all governance events tagged to one project)

---

## Format Tolerance

Packages support multiple output structures from their predecessors:

| Structure | Example | Supported By |
|-----------|---------|--------------|
| Numbered | `01_Architecture_Vision.md` | All successor packages |
| Phase-folder | `foundation/architecture-vision.md` | All successor packages |
| Flat | `pilc-docs/inception/*.md` | All successor packages |
| Custom | Any user-chosen layout | Via marker detection |

Detection uses filename patterns (`*Architecture_Vision*`) rather than exact paths, making it structure-agnostic.

---

## Cross-Repo Support

Predecessor output can be in a completely different location:
- Different folder on the same drive
- Different drive
- Different repository (checked out locally)
- A shared network path

As long as the marker file can be found, the chain works. The user provides the path, and the successor package scans from there.

---

## Related Documents

| Document | Location |
|----------|----------|
| AI-PILC chain contract | [`ai-pilc/ai-pilc-rules/core-workflow.md`](../pdlc-packages/ai-pilc/ai-pilc-rules/core-workflow.md) (§ Chain Contract) |
| AI-ADLC chain contract | [`ai-adlc/ai-adlc-rules/core-workflow.md`](../pdlc-packages/ai-adlc/ai-adlc-rules/core-workflow.md) (§ Chain Contract) |
| AI-DWG chain contract | [`ai-dwg/ai-dwg-rules/core-generator.md`](../pdlc-packages/ai-dwg/ai-dwg-rules/core-generator.md) (§ Chain Contract) |
| AI-GCE chain contract | [`ai-gce/ai-gce-rules/core-engine.md`](../pdlc-packages/ai-gce/ai-gce-rules/core-engine.md) (§ Chain Contract) |
| Family Structure | [`FAMILY_STRUCTURE.md`](../pdlc-packages/FAMILY_STRUCTURE.md) |
| Naming & Ownership | [`contracts/NAMING_AND_OWNERSHIP.md`](../pdlc-packages/contracts/NAMING_AND_OWNERSHIP.md) |

*Knowledge Document | Created: 2026-06-11 | Updated: 2026-06-13 | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
