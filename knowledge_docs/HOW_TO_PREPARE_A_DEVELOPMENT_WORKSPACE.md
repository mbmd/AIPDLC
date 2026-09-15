# How to Prepare a Development Workspace

**Purpose:** Practical guide for using AI-DWG (Workspace Generator) to transform an Architecture Package into a ready-to-code development workspace — complete with rule files, governance structure, folder layout, and operational tooling that AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) (or any development workflow) consumes.

---

## Who This Is For

Tech leads, DevOps engineers, or senior developers setting up a project's development environment. You have architecture decisions made and need them translated into a workspace structure where the team can start building — with governance baked in from day one rather than bolted on later.

---

## Before You Start

**You need:**
- AI-DWG installed in your AI workspace (see `ai-dwg/setup/INSTALL.md`)
- **Required:** An Architecture Package (AP) from AI-ADLC (Architecture Design Life Cycle) — or equivalent architecture documents
- **Optional enrichment:**
  - Product Backlog Package (PBP) from AI-POLC (Product Ownership Life Cycle)
  - UX Design Package (UXP) from AI-UXD

**You do NOT need:**
- An existing codebase (unless brownfield — Mode 3)
- CI/CD already configured (AI-DWG generates templates)
- Team agreements written (AI-DWG generates those from architecture)

---

## Choosing Your Mode

AI-DWG operates in four modes depending on your situation:

| Mode | When to Use | What Happens |
|------|------------|-------------|
| **Mode 1: Full Generation** | New project, no existing workspace | Generates everything from scratch |
| **Mode 2: Delta Reconciliation** | Architecture changed after initial generation | Updates only affected files, preserves team edits |
| **Mode 3: Brownfield Overlay** | Existing codebase needs governance | Adds steering/hooks/governance WITHOUT touching existing code |
| **Mode 4: Extension Enrichment** | ADLC extension activated after workspace exists | Adds extension-specific rules to existing files |

```mermaid
flowchart TD
    Start["What's your situation?"] --> M1{"New project,<br/>no existing workspace?"}
    M1 -->|"yes"| Mode1["Mode 1: Full Generation"]
    M1 -->|"no"| M2{"Architecture changed<br/>after initial generation?"}
    M2 -->|"yes"| Mode2["Mode 2: Delta Reconciliation"]
    M2 -->|"no"| M3{"Existing codebase<br/>needs governance?"}
    M3 -->|"yes"| Mode3["Mode 3: Brownfield Overlay"]
    M3 -->|"no"| M4["Mode 4: Extension Enrichment<br/>extension activated after workspace exists"]
```

**Most common:** Mode 1 for new projects. Mode 3 for teams adding governance to existing code.

---

## The Generation Process

### Mode 1: Full Generation (Step by Step)

**1. Input Detection**
- AI-DWG scans for `adlc-state.md` (AP marker)
- Optionally detects `polc-state.md` (PBP) and `uxd-state.md` (UXP)
- Reads enabled extensions from `adlc-state.md`

**2. Architecture Analysis**
- Extracts: containers, components, tech stack, API contracts, security model
- Maps container boundaries to folder structure
- Identifies which rule files are needed (conditional generation)

**3. Rule File Generation**
- Generates 19+ `rules/` files from architecture decisions:

| Rule File | Derived From |
|--------------|-------------|
| `workspace-rules.md` | Overall architecture + methodology |
| `tech-stack.md` | Technology Stack decisions + ADRs |
| `api-standards.md` | API Architecture document |
| `security-rules.md` | Security Architecture |
| `module-structure.md` | Container/Component Architecture |
| `data-standards.md` | Data Architecture |
| `testing-strategy.md` | Quality requirements + architecture |
| `naming-conventions.md` | Tech stack conventions + team standards |
| `error-handling.md` | API + integration architecture |
| `logging-observability.md` | Non-functional requirements |
| `role-isolation.md` | Team structure + security architecture |
| `session-governance.md` | Methodology decisions |
| `project-governance.md` | Management framework + approach |
| ... | (conditional files based on architecture) |

**4. Workspace Structure Generation**
- Creates folder hierarchy matching container/component architecture
- Generates `PROJECT_INSTRUCTIONS.md` (project context for AI sessions)
- Creates `DEFINITION_OF_DONE.md`, `TEAM_AGREEMENTS.md`, `CODEOWNERS`
- Generates `docker-compose.yml` (if containerized architecture)
- Creates CI/CD templates matching chosen platform

**5. Governance Framework**
- Initializes `management_framework/` with registers
- Creates `MANAGEMENT_FRAMEWORK.md` linking all registers

**6. Review and Approve**
- AI-DWG presents the generated workspace for your review
- You approve, request changes, or reject individual files

```mermaid
flowchart TD
    S1["1. Input Detection<br/>scan for adlc-state.md + optional PBP/UXP"] --> S2["2. Architecture Analysis<br/>extract containers, tech stack, contracts"]
    S2 --> S3["3. Rule File Generation<br/>19+ rules/ files"]
    S3 --> S4["4. Workspace Structure Generation<br/>folders, PROJECT_INSTRUCTIONS, CI/CD"]
    S4 --> S5["5. Governance Framework<br/>management_framework/ registers"]
    S5 --> S6["6. Review and Approve"]
```

---

## What You Get

```
{your-workspace}/
├── .kiro/
│   └── steering/                           ← 19+ rule files
│       ├── workspace-rules.md [marker]
│       ├── tech-stack.md
│       ├── api-standards.md
│       ├── security-rules.md
│       ├── module-structure.md
│       ├── data-standards.md
│       ├── testing-strategy.md
│       ├── naming-conventions.md
│       ├── error-handling.md
│       ├── logging-observability.md
│       ├── role-isolation.md
│       ├── session-governance.md
│       ├── project-governance.md
│       └── ... (conditional files)
├── PROJECT_INSTRUCTIONS.md                 ← Context for every AI session
├── DEFINITION_OF_DONE.md                   ← Quality criteria
├── TEAM_AGREEMENTS.md                      ← Team working standards
├── CODEOWNERS                              ← Code ownership mapping
├── docker-compose.yml                      ← Container orchestration (if applicable)
├── .github/ or .gitlab-ci/                 ← CI/CD templates
├── src/                                    ← Source structure matching architecture
│   ├── {container-1}/
│   │   ├── {component-a}/
│   │   └── {component-b}/
│   └── {container-2}/
│       └── ...
└── management_framework/                   ← Governance registers
    ├── MANAGEMENT_FRAMEWORK.md
    ├── Decision_Register.md
    ├── Change_Register.md
    ├── Issue_Register.md
    └── Lessons_Learned.md
```

---

## Conditional Generation

Not every file is generated for every project. AI-DWG uses triggers:

| Rule File | Generated When |
|--------------|---------------|
| `multi-tenancy.md` | AP contains multi-tenancy architecture |
| `event-sourcing.md` | Event Sourcing extension is active |
| `resilience-standards.md` | ≥3 external integrations OR Resilience extension active |
| `feature-flags.md` | Feature Flags extension is active |
| `frontend-standards.md` | AP contains frontend containers |
| `microservices.md` | Microservices extension is active |

If the architecture doesn't include these concerns, the files aren't generated — preventing bloat.

---

## Mode 3: Brownfield Overlay

For existing codebases, AI-DWG works differently:

1. **Scans existing workspace** — discovers current structure, existing configs, team conventions
2. **Generates governance only** — adds `rules/`, `PROJECT_INSTRUCTIONS.md`, and operational docs
3. **Preserves everything** — zero changes to existing source code, configs, or team files
4. **Adapts to existing structure** — rule files reference actual folder paths, not idealized ones
5. **Flags gaps** — identifies where existing codebase diverges from architecture (for future reconciliation)

**Key principle:** Brownfield overlay is non-destructive. It ADDS governance alongside your existing code — it never moves, renames, or modifies what's already there.

---

## Tips for a Clean Generation

1. **Let extensions inform generation.** If AI-ADLC activated DDD Tactical, AI-DWG generates domain-specific folder structure and bounded-context steering. Don't disable extensions between packages.

2. **Review `workspace-rules.md` carefully.** This is the master rule file — it sets the tone for all AI sessions in the workspace. Ensure it reflects your team's actual working style.

3. **Customize `TEAM_AGREEMENTS.md` after generation.** AI-DWG seeds it from architecture decisions, but real team agreements need team input. Edit the generated file — it has `ownership: hybrid` and your edits are preserved on re-derivation.

4. **Don't skip `PROJECT_INSTRUCTIONS.md`.** This file gives every AI-DLC session full project context. A rich project-instructions file means less repeated explanation in every chat session.

5. **Run Mode 2 when architecture changes.** If AI-ADLC revises an ADR or adds a container, run AI-DWG in Delta Reconciliation mode. It updates only affected rule files, preserving your customizations (the `<!-- custom -->` block pattern).

---

## The Governance Record Comes Back (the spine return)

Generation copies your project's governance registers — decisions, issues, risks, lessons — into the development workspace, so the build phase has somewhere to record them without reaching back into the planning folder. That copy is genuinely necessary: the development workspace is opened as its own root, and a session inside it cannot see the planning folder one level up.

It used to leave the planning-side record ending on the day the workspace was generated. **It no longer does.** On each reconciliation, entries written in the development workspace are appended back into the planning-side registers, so the planning record is the continuous story of the whole project.

Four properties are worth knowing, because they are what make it safe to run repeatedly:

- **Append-only.** Nothing already in the planning registers is edited, reordered or removed. Entries are added.
- **No renumbering, ever.** Every entry's ID already carries its project and phase, so a development-side ID cannot collide with a planning-side one. Nothing is renumbered on the way back — an ID that moved would break every reference already pointing at it.
- **Safe to run twice.** An entry already present is skipped. Running reconciliation again when nothing new has been written changes nothing at all.
- **Both copies stay.** The development workspace keeps its own registers and keeps writing to them. The return **adds** to the planning copy; it does not retire either one or make one authoritative over the other.

```mermaid
flowchart LR
    Dev["Development workspace registers<br/>decisions, issues, risks, lessons"] -->|"reconciliation: append-only,<br/>no renumbering, safe to re-run"| Planning["Planning-side registers<br/>continuous project story"]
```

Each returned entry records where it came from and when, so a reader of the planning registers can tell a planning-phase decision from a build-phase one without having to know the ID scheme.

If your project uses one workspace per team, the control plane also reports — per team — whether a return is outstanding, so you can see at a glance which teams' build-phase records have not yet come back.

---

## What Happens Next

Your workspace feeds the final layer:

| Next Package | What It Reads |
|-------------|--------------|
| **AI-GCE (Governance & Compliance Engine)** | All `rules/` files → derives enforcement rules + hooks |
| **AI-TGE (Test Governance Engine)** | Testing steering + architecture → derives test governance |
| **AI-DLC** | Rule files + hooks + project instructions → builds with governance |

AI-GCE detects the workspace by finding `rules/workspace-rules.md` (the marker).

---

## Related Documents

| Document | Location |
|----------|----------|
| How DWG Generation Engine Works | [`knowledge_docs/HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) |
| How Chain Handoff Works | [`knowledge_docs/HOW_CHAIN_HANDOFF_WORKS.md`](HOW_CHAIN_HANDOFF_WORKS.md) |
| How to Run the Full Chain | [`knowledge_docs/HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) |
| How to Design Architecture | [`knowledge_docs/HOW_TO_DESIGN_ARCHITECTURE.md`](HOW_TO_DESIGN_ARCHITECTURE.md) |
| Why Architecture Before Code Matters | [`knowledge_docs/WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md`](WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-08 (the spine return — build-phase governance entries now come back into the planning-side registers, append-only and safe to re-run) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
