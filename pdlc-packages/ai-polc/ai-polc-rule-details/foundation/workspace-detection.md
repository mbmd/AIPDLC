<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Stage 1: Workspace Detection & Intake

**Phase:** Foundation
**Purpose:** Detect the operating mode (chain/standalone), establish context factors, scan for upstream changes, and determine the workflow's starting point.

---

## MANDATORY: Stage Sub-Role

None required — primary Product Owner persona is sufficient for workspace detection.

---

## Purpose

This is the orientation stage. Before any product work begins, AI-POLC must understand:
- What upstream input is available (chain mode) or absent (standalone)
- What context factors shape the product's governance needs
- Whether this is a cold start or a resume with upstream changes

---

## Depth Adaptation

| Depth | Behavior |
|-------|----------|
| **Minimal** | Quick scan, accept defaults for unknown context factors, proceed fast |
| **Standard** | Full scan, ask user for missing context factors, confirm mode |
| **Comprehensive** | Full scan + detailed exploration of each context factor's impact on governance |

**"Express"** is `Minimal` depth combined with `Gate Policy: risk-tiered` — a separate, per-project parameter, not a fourth depth level. See *How Depth Levels Work* § Express.

---

## Steps

### Step 1.1: Detect Operating Mode

Scan the workspace for upstream markers — the **default multi-project layout** (`pdlc-ws/projects/*/`) first, then legacy locations:

| Marker | If Found | Mode Implication |
|--------|----------|-----------------|
| `pdlc-ws/projects/*/pip/pilc-state.md` | PIP available | Chain (has project initiation context) |
| `pdlc-ws/projects/*/architecture/adlc-state.md` | AP available | Chain (has architecture context) |
| `pdlc-ws/projects/*/ux/uxd-state.md` | UXP available | Chain (has UX research context) |
| None of the above | No upstream | Standalone (POLC originates) |

**Active-project selection:** if more than one project is present, read `pdlc-ws/projects/PROJECTS.md` for the ★ active project and prompt the user to work on the active project or pick another (`OUTPUT_AND_STATE_CONTRACT.md` §8).

**Record** the mode in `polc-state.md`: `Mode: chain` or `Mode: standalone`

### Step 1.2: Extract Upstream Context (Chain Mode)

If upstream markers detected, read and extract:

**From `pilc-state.md` / PIP:**
- Project ID (correlation key), Project Handle, Project Root — **adopt unchanged, never re-mint**
- Project name
- Business objectives / scope statement
- Stakeholder register (names, interests, influence)
- Project-level risks
- Depth level used in PILC
- Scale (single team / multi-team / enterprise)
- **Delivery method + AI tool (if captured):** `Delivery Method` / `AI Tool` / `Team AI Maturity` — inherit when present; never re-ask what upstream already captured. Seeds the `## Velocity Model` (`strategy/delivery-method-timing.md`).

**From `adlc-state.md` / AP:**
- Architecture pattern (monolith / modular / DDD / microservices)
- Brownfield flag
- Tech debt assessment
- Bounded contexts (if DDD)
- Enabled extensions
- **Feasibility / cost-risk signal (if present in `Downstream Signals`):** per-epic / per-area **relative effort or complexity bands** (e.g., S/M/L/XL) + **technical-risk flags** — advisory, **NOT dollar estimates**. This is the Architecture→Product cost loop: it feeds re-prioritization in Stage 6 (e.g., informs WSJF Job Duration). Standalone-safe — absent → POLC prioritizes from value signals alone.

**From `uxd-state.md` / UXP:**
- Personas (user segments)
- Journey maps
- Research findings

### Step 1.3: Establish Context Factors

For each of the 13 context factors, determine the value:

| Factor | Auto-Detected From | If Not Detectable |
|--------|-------------------|-------------------|
| Architecture Pattern | `adlc-state.md` | Ask user |
| Team Topology | PIP or user | Ask user |
| Delivery Methodology | User | Ask user (🔴 Required) |
| Scale | `pilc-state.md` | Ask user |
| Product Maturity | User | Ask user (🔴 Required) |
| Market/User Type | User | Ask user (🔴 Required) |
| Regulatory/Compliance | AI-GCE presence + PIP risks | Ask user |
| Funding Model | User | Ask user (🟡 Optional — default: product) |
| Stakeholder Density | Stakeholder Register count | Ask user |
| Tech Debt Burden | `adlc-state.md` brownfield | Ask user (🟡 Optional — default: low) |
| Data-Driven Capability | User | Ask user (🟡 Optional — default: limited) |
| Release Strategy | User | Ask user (🟡 Optional — default: scheduled) |
| Outsourcing/Distribution | User | Ask user (🟡 Optional — default: co-located) |

At **Minimal** depth: ask only 🔴 Required; use defaults for 🟡 Optional.
At **Standard** depth: ask all, offer defaults.
At **Comprehensive** depth: ask all, explain impact of each.

> **Delivery method (velocity-model seed — not one of the 13 factors).** Also capture *how the product is built* — manual / AI-assisted / AI-driven / hybrid. Inherit from `pilc-state.md` when present; else ask per `strategy/delivery-method-timing.md` (Q-DM1..Q-DM4). **Manual is the default** and needs no AI-tool detail. This is kept separate from the *Delivery Methodology* factor (Scrum/Kanban/SAFe) and seeds the `## Velocity Model` section that drives dual-track timing at Stages 5/7. It is intentionally not added to the 13 governance factors above. The inherit-or-ask-once behaviour here is the `deliveryMethod` case of the shared project-parameter intake (`project-intake@1.0`, `contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md`): read state first, ask only if absent, never re-prompt.

> **Program profile, program type, and gate policy (PILC-absent fallback).** When AI-PILC is absent from the chain, AI-POLC is the shared-parameter originator for these three fields too. Inherit `Program Profile` / `Program Profile Source` / `Program Type` / `Gate Policy` from `pilc-state.md` when present (never re-ask); when absent, resolve each lazily at first touch via the same `project-intake@1.0` protocol — ask once, record to `polc-state.md`'s `## Program Profile` block (see `templates/polc-state.md`), never re-prompt. Defaults: `programProfile: single-team`, `programType: build`, `gatePolicy: full`. `programProfile` may still be auto-derived later by AI-ADLC at Stage 5 if it stays unset here. **`handoffMode` follows the same protocol here regardless of whether PILC is present** — it is elicited by whichever package the user runs first: read `Handoff Mode` (own state → `pilc-state.md` → `ilc-state.md` → spine latest row); present → continue; absent → ask once — *"When a package finishes, should AI-FLO start the next one for you in a fresh session, or present the hand-off and wait? Recorded once; change any time with `HND__ mode`; gates inside a package are unaffected."* — record a `POLC-D-NNN` Decision Log row (the authority) and mirror it to `polc-state.md`. Default `manual`.

### Step 1.4: Scan for Upstream Changes (Resume Only)

If `polc-state.md` already exists (resume session), run the session-start routine:

1. Check `ilc-state.md` for Route=feature (new feature brief?)
2. Check governance spine for new PILC-C entries since last read
3. Check `uxd-state.md` timestamp vs. recorded
4. Check AI-DLC build progress for changes since last review — resolved by contract, never a hardcoded folder name (R11): see `operations/acceptance-feedback.md` §Step 15.1

Present detected changes to user. User decides: process now or defer.

**Observation fidelity (R11).** Item 4's resolution is recorded here, not silently retried each session: write `Progress Read Fidelity: {✅ Full | ⚠️ Degraded | ❌ Unknown}` plus `Contract Version Read: {version or "n/a"}` into `polc-state.md` (`common/session-continuity.md` §Progress Read Fidelity — INV-L2-021 loud degradation, mirroring the pattern AI-TGE established in `ai-tge-rule-details/common/observation-fidelity.md`). `❌ Unknown` (never assessed) is treated as `⚠️ Degraded` by every consumer, never as `✅ Full`.

### Step 1.5: Determine Depth Level

Based on context factors, recommend a depth level:

| Signal | Recommended Depth |
|--------|------------------|
| Small product, low complexity, few stakeholders, clear intent | **Minimal** |
| Normal product, moderate complexity, standard team | **Standard** |
| Enterprise, multi-team, heavy compliance, high uncertainty | **Comprehensive** |

Present recommendation. User confirms or overrides.

### Step 1.6: Check for Brownfield

If user states an existing backlog exists (or files suggest one), flag brownfield mode:

- "I see you have an existing backlog. Would you like me to audit and adopt it under AI-POLC governance, or start fresh?"
- If brownfield: set a flag in state, adjust Phase 2 behavior (audit before decompose)

### Step 1.7: Initialize State File & Project Structure

Create `polc-state.md` in the project's `backlog/` folder with all established values.

- **Chain mode (predecessor exists):** adopt `projectId`, `projectHandle`, `projectRoot` from the predecessor marker (`pilc-state.md` / `adlc-state.md` / `uxd-state.md`) — never re-mint. `{project_root}` = the predecessor's project root; POLC output → `{project_root}/backlog/` (so `polc-state.md` is at `{project_root}/backlog/polc-state.md`).
- **Standalone mode (POLC originates):** POLC is originator-eligible (`OUTPUT_AND_STATE_CONTRACT.md` §7). Mint the family correlation key `PRJ-{ABBREV}-{YYYY}-{NNN}` (ask the user for name/abbreviation), create `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/`, and seed the `pdlc-ws/projects/PROJECTS.md` registry row (★ active). Output → `{project_root}/backlog/`.

**Contribute to the shared spine** at `{project_root}/management_framework/` (append-if-exists, create-if-absent) per `MANAGEMENT_FRAMEWORK_CONTRACT.md` v1.2.0 — project-qualified IDs `POLC-{ABBREV}-{TYPE}-{N}`. Update `pdlc-ws/projects/PROJECTS.md`: set this project's `POLC` column to `wip`.

> **Brownfield layout:** distinct from the existing-*backlog* audit in Step 1.6 — if POLC output already exists in an older flat layout, offer a one-time non-destructive restructure into `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/backlog/`, or operate in the standard location alongside the legacy output (never force-move existing files).

---

## Gate

**Gate 1 — Context Established:**

Present to user:
```
Context established:
• Mode: {chain | standalone}
• Depth: {minimal | standard | comprehensive}
• Key context: {2-3 most impactful factors}
• Upstream input: {what was found}
• Brownfield: {yes/no}

Proceed to Stage 2 (Product Vision & Goals)?
```

User must confirm before proceeding.

---

## Transition

→ **Stage 2: Product Vision & Goals** (Foundation continues)

---

*Detail file for AI-POLC Stage 1 | Phase: Foundation*
