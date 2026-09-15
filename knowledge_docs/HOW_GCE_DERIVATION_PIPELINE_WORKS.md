# How the AI-GCE (Governance & Compliance Engine) Derivation Pipeline Works

**Purpose:** Explains how AI-GCE reads a development workspace and derives a tailored compliance enforcement layer — the two-source model, five operating modes, three-tier progressive compliance, and how rule files become automated hooks and rules.

---

## What AI-GCE Does

AI-GCE is an adaptive governance engine. It reads the development workspace produced by AI-DWG (Workspace Generator) (or any workspace with `rules/` files) and generates:
- **Rules** (`.governance/rules/`) — numbered, binary-enforceable compliance rules
- **Hooks** (`.governance/hooks/`) — automated enforcement triggers that fire on IDE events
- **Agents** (`.governance/agents/`) — process governance agents triggered at workflow milestones
- **Compliance logging** (`.governance/compliance-log/`) — append-only audit trail

```
DEVELOPMENT WORKSPACE (from AI-DWG)
├── rules/ (19+ rule files)
├── DEFINITION_OF_DONE.md
├── TEAM_AGREEMENTS.md
├── CODEOWNERS
├── docker-compose.yml
└── {source structure}
        │
        ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  AI-GCE DERIVATION ENGINE                                                │
│                                                                          │
│  ┌──────────────────────────┐    ┌───────────────────────────────────┐  │
│  │  SOURCE 1: Steering      │    │  SOURCE 2: Built-In Baseline      │  │
│  │  (project-specific)      │    │  (AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) methodology floor)       │  │
│  │                          │    │                                    │  │
│  │  Read rules/*   │    │  10 universal rules that apply    │  │
│  │  Derive tailored rules   │    │  to ANY project regardless of     │  │
│  │  for THIS project        │    │  what steering says               │  │
│  └────────────┬─────────────┘    └──────────────┬────────────────────┘  │
│               │                                  │                       │
│               └──────────── COMBINE ─────────────┘                       │
│                              │                                           │
│                              ▼                                           │
│               Rules + Hooks + Agents + Compliance Log                    │
└─────────────────────────────────────────────────────────────────────────┘
        │
        ▼
COMPLIANCE ENFORCEMENT LAYER (installed into workspace)
├── .governance/hooks/ (14+ automated hooks)
├── .governance/agents/ (process governance agents)
├── .governance/rules/ (numbered rule files)
├── .governance/compliance-log/ (audit trail schema)
├── .governance/COMPLIANCE_README.md
├── .governance/AGENT-GUIDE.md
├── .governance/AGENT_REGISTRY.md
└── .compliance-state.json (tier tracking)
```

```mermaid
flowchart TD
    Workspace["Development workspace, from AI-DWG<br/>rules/, DEFINITION_OF_DONE.md,<br/>TEAM_AGREEMENTS.md, CODEOWNERS, ..."] --> Engine["AI-GCE DERIVATION ENGINE"]
    S1["Source 1: Steering, project-specific<br/>tailored rules for this project"] --> Engine
    S2["Source 2: Built-in baseline, universal<br/>10 rules that apply to any project"] --> Engine
    Engine --> Combine["COMBINE: rules + hooks + agents + compliance log"]
    Combine --> Layer["Compliance enforcement layer<br/>installed into the workspace"]
```

---

## The Two-Source Derivation Model

AI-GCE generates rules from TWO sources that combine:

### Source 1: Rule Files (Project-Specific)

The `rules/` files + operational docs produced by AI-DWG. These are the primary input — rules derived from them are TAILORED to this project's architecture decisions, technology, and team agreements.

**If steering is silent on a topic:** That category gets baseline-only rules.
**If steering contradicts baseline:** Steering WINS (the project has authority).

### Source 2: Built-In Governance Baseline (Universal)

Ten methodology constants that apply to ANY AI-DLC project regardless of rule content:

| Baseline Rule | Category | Always Enforced |
|--------------|----------|:---------------:|
| Spec/design must exist before implementation code | GOV-SESSION | ✅ |
| Never "vibe code" — all code follows steering | GOV-SESSION | ✅ |
| Author ≠ Approver for code review | GOV-ROLE | ✅ |
| No direct push to main/protected branches | GOV-DEVOPS | ✅ |
| Tests must pass before merge | GOV-CICD | ✅ |
| No hardcoded secrets in source | SEC | ✅ |
| Database migration must have rollback method | GOV-DEVOPS | ✅ |
| One task at a time in AI sessions | GOV-SESSION | ✅ |
| Compliance log is append-only | GOV-LOG | ✅ |
| Critical exception bypass requires different person | GOV-LOG | ✅ |

**Why two sources:** Architecture rules are 100% rules-derived (no steering = no rule). But governance rules have universal minimums — "never push to main" is true for ANY project. A team that didn't run the full chain still gets governance value from the baseline floor.

### Resolution Rule

```
IF steering provides SPECIFIC rules → Derive from steering (overrides baseline)
IF steering is SILENT                → Apply baseline only
IF steering CONTRADICTS baseline     → Steering WINS
IF steering is ABSENT entirely       → Baseline only (universal governance floor)
```

```mermaid
flowchart TD
    Topic["Rule category"] --> Check{"What does steering say?"}
    Check -->|"provides specific rules"| Steering["Derive from steering<br/>overrides baseline"]
    Check -->|"silent"| Baseline["Apply baseline only"]
    Check -->|"contradicts baseline"| StWins["Steering wins"]
    Check -->|"absent entirely"| BaselineOnly["Baseline only<br/>universal governance floor"]
```

---

## Five Operating Modes

| Mode | Trigger | What Happens |
|------|---------|-------------|
| **1. Full Generation** | No `.governance/hooks/` exists; user requests compliance | Read workspace → derive all rules + hooks + agents |
| **2. Re-Derivation** | Hooks exist; steering updated | Diff → selectively regenerate affected rules/hooks |
| **3. Brownfield Adoption** | `brownfield-patterns.md` exists; no baseline yet | Scan existing code → baseline violations → enforce on new code only |
| **4. Tier Activation** | `.compliance-state.json` exists; readiness criteria met | Activate next compliance tier → expand enforcement scope |
| **5. Set Governance** | A workspace-set manifest is present at the install root (a multi-team project's control plane) | Read every team's workspace down (through a locally mirrored copy for a separate-repo team) → compare against the shared topology and contract registry → write one cross-team roll-up. No team's workspace is written by this mode, and it never blocks a developer — it observes and informs. |

Mode is detected automatically from workspace state and user intent. Modes 1–4 run inside a single team's own workspace; Mode 5 runs from a different location entirely — the control plane that oversees a whole set of team workspaces (see **How a Multi-Team Program Is Governed**, below).

```mermaid
flowchart TD
    Start["AI-GCE runs"] --> Detect{"Workspace state / user intent?"}
    Detect -->|"no hooks exist yet"| M1["Mode 1: Full Generation<br/>derive all rules + hooks + agents"]
    Detect -->|"hooks exist, steering updated"| M2["Mode 2: Re-Derivation<br/>diff, selectively regenerate"]
    Detect -->|"brownfield-patterns.md exists,<br/>no baseline yet"| M3["Mode 3: Brownfield Adoption<br/>baseline existing violations,<br/>enforce on new code only"]
    Detect -->|".compliance-state.json exists,<br/>readiness criteria met"| M4["Mode 4: Tier Activation<br/>expand enforcement scope"]
    Detect -->|"workspace-set manifest present<br/>at the control plane"| M5["Mode 5: Set Governance<br/>cross-team roll-up, never blocks"]
```

---

## The Three-Tier Progressive Compliance Model

Enforcement is never big-bang. Every deployment follows progressive activation:

```
TIER 1 (Day 0)               TIER 2 (Sprint 2+)          TIER 3 (Pre-Release)
──────────────                ──────────────────           ────────────────────
Structure & naming            Governance & roles           Full audit & security
Basic phase gates             Steering quality             Change management
Project-init agent            DevOps rules                 All phase gates
Starter hooks (4-6)           Full hook set (10+)          Compliance reporting

Score target: 60-70%          Score target: 80-90%         Score target: 92%+
Effort: 30 min                Effort: 1 hour              Effort: 2 hours
```

```mermaid
flowchart LR
    T1["Tier 1, Day 0<br/>structure & naming, basic gates,<br/>starter hooks 4-6<br/>target 60-70%"] --> T2["Tier 2, Sprint 2+<br/>governance & roles, steering quality,<br/>full hook set 10+<br/>target 80-90%"]
    T2 --> T3["Tier 3, Pre-Release<br/>full audit & security,<br/>change management, all phase gates<br/>target 92%+"]
```

### Tier Readiness Criteria

**Tier 2 requires:** Tier 1 active, ≥1 sprint completed, CI pipeline exists, ≥2 contributors, ≥4 rule files, Tier 1 audit score ≥ 70%

**Tier 3 requires:** Tier 2 active, release candidate exists, deployment target defined, external stakeholders identified, Tier 2 audit score ≥ 85%, no open 🔴 Critical remediations

---

## Full Generation Flow (Mode 1)

### Step 1: Read Workspace

Load ALL rule files + supporting artifacts. Catalog:
- Technology stack (from `tech-stack.md`)
- Module paths (from `module-structure.md` + folder scan)
- API style (from `api-standards.md`)
- Security model (from `security-rules.md`)
- Test expectations (from `testing-strategy.md`)
- Multi-tenant status (presence/absence of `multi-tenancy.md`)
- Extensions active (presence of `event-sourcing.md`, `feature-flags.md`, etc.)

### Step 2: Determine Applicable Rules

Map each rule file to its rule category. The engine generates rules in two groups:

**Always-generated (architectural):** Architecture compliance, API-first, Security, Data governance, Module boundaries, Naming, Error handling, Logging, Sensitive data, Domain context

**Always-generated (non-architectural):** Phase gates, Sprint governance, Session methodology, PR governance, CI/CD gates, Role isolation, Team topology, DevOps, Steering governance, Compliance log

**Conditionally-generated:** Tenant isolation, API versioning, Resilience, Tracing, Performance, Workflow, Frontend, Event sourcing, Feature flags, MCP governance

### Step 3: Generate Rules (Two-Source Combined)

For each rule category:
1. Apply baseline rules (universal floor)
2. Read relevant rule file(s)
3. Extract decisions, constraints, patterns, paths, agreements
4. Translate into numbered rules with severity, verification steps, file patterns
5. Tag each rule with its compliance tier (1, 2, or 3)

### Step 4: Generate Hooks

For each hook, populate templates with:
- File patterns derived from `tech-stack.md` (technology-specific globs)
- Folder paths from `module-structure.md` (actual project paths)
- Rule IDs from Step 3
- DoD criteria from `DEFINITION_OF_DONE.md`
- Module ownership from `CODEOWNERS`

**Hook debounce strategy:**
- **Tier A (fileEdited):** Security-critical — fire immediately on every save (secrets, tenant isolation, migrations)
- **Tier B (agentStop):** Advisory — fire only on final state (naming, coverage, documentation)

### Step 5: Install Output

All output installed into the workspace:
- `.governance/hooks/` — automated enforcement hooks
- `.governance/agents/` — process governance agents
- `.governance/rules/` — full rule set
- `.governance/compliance-log/` — logging infrastructure
- `.compliance-state.json` — tier tracking

---

## Key Design Principles

| Principle | Implementation |
|-----------|---------------|
| Silent when compliant | Zero **findings** on success — noise kills adoption. Never silent about **coverage**: every scan still reports what it measured and what it could not (see below) |
| Computed, not judged, wherever possible | Where a fact is mechanically decidable, a shipped script decides it and the engine only interprets the result — so the same workspace yields the same verdicts every time |
| Every action logged | JSONL compliance events with timestamp, rule, result, evidence |
| Technology-specific hooks | File globs derived from actual tech stack, not generic `*.*` |
| Phase-aware enforcement | Rules only fire when applicable to current project phase |
| Customizations survive | `<!-- custom -->` markers preserved during re-derivation |
| Brownfield first-class | Baseline existing violations as tech debt; enforce on new code only |
| Enforceable or not a rule | MUST/NEVER with binary pass/fail — no "consider" or "should" |

### "Silent when compliant" — the half of it that changed

The tenet is about **findings**, and as a rule about findings it is unchanged: a passing check still produces no output, because a governance layer that talks when nothing is wrong is one people learn to ignore.

What it was never meant to cover is **coverage**. A scan that measured everything and found nothing, and a scan that could measure almost nothing, used to produce the same reassuring quiet — and quiet is exactly how you read "all clear". Those two are now distinguishable: findings stay silent on success, while every scan writes a per-element coverage record naming anything it could not measure and why.

The two ideas sit together more comfortably than they first appear. *Nothing to report* is a result. *Nothing measured* is the absence of one. Only the first has earned silence.

---

## Re-Derivation (Mode 2)

When rule files are updated (e.g., after AI-DWG reconciliation):

1. Detect which rule files changed
2. Map changes to affected rule categories
3. Regenerate ONLY affected rules and hooks
4. Preserve team customizations (`<!-- custom -->`)
5. Signal completion (no further downstream — AI-GCE is the terminal node)

---

## How a Multi-Team Program Is Governed (Mode 5)

A project built as a set of team-aligned workspaces has a **control plane** — one shared folder that holds the workspace-set manifest, the authoritative contract registry, and a cross-team roll-up. AI-GCE, installed once directly into that control plane, runs in **Set Governance** mode automatically the moment it sees the set manifest there.

What it does, every time it runs:

1. **Reads every team's workspace down.** A team whose workspace lives in the same repository is read directly; a team whose workspace lives in its own separate repository is read through a locally kept, automatically refreshed copy — from AI-GCE's point of view the two look identical.
2. **Checks the set, not just one team.** It looks for things no single team's own compliance layer can see: a team publishing a breaking change to a shared contract, a team quietly importing another team's source code instead of going through the published contract, or a dependency that no longer matches the collaboration style the teams agreed to.
3. **Writes one roll-up.** The result is a compliance summary, a drift summary, and a contract-conformance summary — written only into the control plane. No team's own workspace is ever touched by this mode.
4. **Never blocks.** Set Governance informs the people responsible for the whole program; it has no authority to stop a developer inside any one team's workspace. Each team's own compliance layer (Modes 1–4, installed separately inside that team's workspace) is what enforces rules for that team.

```mermaid
flowchart TD
    S1["1. Reads every team's workspace down<br/>direct, or via a mirrored copy for separate repos"] --> S2["2. Checks the set, not just one team:<br/>breaking changes, quiet cross-imports,<br/>collaboration-style drift"]
    S2 --> S3["3. Writes one roll-up:<br/>compliance + drift + contract-conformance<br/>into the control plane only"]
    S3 --> S4["4. Never blocks:<br/>informs the program owners;<br/>each team's own layer still enforces locally"]
```

See **How Team-Aligned Workspaces Work** for the full picture of how a project gets built as a team set in the first place.

---

## Related Documents

| Document | Location |
|----------|----------|
| Core generator | [`ai-gce/ai-gce-rules/core-engine.md`](../pdlc-packages/ai-gce/ai-gce-rules/core-engine.md) |
| Workspace reading guide | [`ai-gce/ai-gce-rule-details/common/workspace-reading-guide.md`](../pdlc-packages/ai-gce/ai-gce-rule-details/common/workspace-reading-guide.md) |
| Generator files (23) | [`ai-gce/ai-gce-rule-details/generators/`](../pdlc-packages/ai-gce/ai-gce-rule-details/generators/) |
| Re-derivation logic | [`ai-gce/ai-gce-rule-details/re-derivation/`](../pdlc-packages/ai-gce/ai-gce-rule-details/re-derivation/) |
| Hook templates | [`ai-gce/ai-gce-rule-details/templates/hooks/`](../pdlc-packages/ai-gce/ai-gce-rule-details/templates/hooks/) |
| Agent templates | [`ai-gce/ai-gce-rule-details/templates/agents/`](../pdlc-packages/ai-gce/ai-gce-rule-details/templates/agents/) |
| Agent Governance Contract | [`contracts/AGENT_GOVERNANCE_CONTRACT.md`](../pdlc-packages/contracts/AGENT_GOVERNANCE_CONTRACT.md) |
| Family Structure | [`FAMILY_STRUCTURE.md`](../pdlc-packages/FAMILY_STRUCTURE.md) |
| How Team-Aligned Workspaces Work | [`HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) |

*Knowledge Document | Created: 2026-06-11 | Updated: 2026-09-08 (added the fifth operating mode, Set Governance — how AI-GCE observes a multi-team program from its control plane) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
