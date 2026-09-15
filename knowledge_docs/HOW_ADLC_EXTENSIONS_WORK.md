# How AI-ADLC (Architecture Design Life Cycle) Extensions Work

**Purpose:** Explains the extension system that lets AI-ADLC enforce specialized architectural patterns (Event Storming, Domain Storytelling, DDD, Microservices, BFF, Event Sourcing, Resilience, Feature Flags, Wardley Mapping, Threat Modeling) — how they load, activate, compose, and propagate downstream. Most activate by opt-in; two (Team Topologies and Event Storming) activate automatically for a `multi-team` program. Team Topologies addresses team organization and is covered in *How Team-Aligned Workspaces Work*.

---

## What Extensions Are

Extensions are rule sets that add specialized architectural pattern guidance on top of AI-ADLC's core workflow. Most activate only when the user opts in; a `multi-team` Program Profile activates two of them (Team Topologies, Event Storming) automatically instead — see "Three activation states" below. Once active, an extension's rules become hard, blocking constraints (not suggestions).

```
CORE WORKFLOW (covers 80% of all architectures)
├── 5 phases, 13 stages
├── Always active for every project
└── Produces complete AP without extensions
        │
        ▼  (user opts in during relevant stage)
EXTENSIONS (cover the 20% specialized patterns) — ten architecture-pattern extensions
├── Event Storming (discovery — feeds DDD + Event Sourcing)
├── Domain Storytelling (discovery — feeds DDD + Event Sourcing)
├── DDD Tactical Patterns
├── Microservices
├── BFF Pattern
├── Event Sourcing / CQRS
├── Resilience Patterns
├── Feature Flags
├── Wardley Mapping
└── Threat Modeling (deep)

(+ Team Topologies — a separate opt-in team-organization extension; see its own doc.)

Each extension ADDS rules — never replaces or conflicts with core.
```

```mermaid
flowchart TD
    Core["Core workflow<br/>5 phases, 13 stages<br/>always active, covers 80% of architectures"] -->|"user opts in during relevant stage"| Ext["Extensions: the 20% specialized patterns<br/>(ten architecture-pattern extensions)"]
    Ext --> E1["Event Storming / Domain Storytelling<br/>(discovery, feeds DDD + Event Sourcing)"]
    Ext --> E2["DDD Tactical / Microservices / BFF"]
    Ext --> E3["Event Sourcing-CQRS / Resilience / Feature Flags"]
    Ext --> E4["Wardley Mapping / Threat Modeling (deep)"]
    Ext -.->|"separate opt-in"| TT["Team Topologies<br/>(team-organization extension)"]
```

---

## The Two-File Pattern

Every extension uses exactly two files:

| File | Loaded When | Purpose |
|------|-------------|---------|
| `{name}.opt-in.md` | Always (scanned at workflow start) | Lightweight prompt — presents the opt-in question |
| `{name}.md` | Only if user says "Yes" | Full rules — numbered constraints, verification, ADR triggers |

**Why two files:** Context efficiency. The opt-in file is tiny (saves AI context budget). The full rules file is large (10-12 rules with verification criteria). Loading rules that aren't needed wastes tokens and creates noise.

---

## The Activation Flow

```
Workflow Start
    │
    ▼
Scan extensions/ folder → load ONLY *.opt-in.md files
    │
    ▼ (During the relevant stage)
    │
Present opt-in question:
"Would you like to apply {Pattern Name}?
 This adds: {list of what it enforces}
 (a) Yes  (b) No"
    │
    ├── YES → Load {name}.md (full rules)
    │         Rules become BLOCKING constraints
    │         Verification required at stage completion
    │         Extension tracked in adlc-state.md
    │
    └── NO  → Full rules NEVER loaded
              Zero context overhead
              Workflow proceeds with core rules only
```

```mermaid
flowchart TD
    Start(["Workflow start"]) --> Scan["Scan extensions/ folder<br/>load ONLY *.opt-in.md files"]
    Scan --> Present["At the relevant stage:<br/>present the opt-in question"]
    Present -->|"Yes"| Load["Load {name}.md (full rules)<br/>rules become blocking,<br/>verification required, tracked in adlc-state.md"]
    Present -->|"No"| Skip["Full rules never loaded<br/>zero context overhead,<br/>core rules only"]
```

---

## When Each Extension Is Presented

Extensions are presented at the stage where their pattern becomes architecturally relevant:

| Extension | Presented At | Why This Stage |
|-----------|-------------|----------------|
| Event Storming | Stage 5 (Container Design / Decomposition) | Behaviour, boundaries, and aggregates are discovered from the event flow before structure |
| Domain Storytelling | Stage 4/5 (System Context / Decomposition) | Narrative domain discovery; presented via a shared selector with Event Storming |
| Microservices | Stage 5 (Container Design) | Service decomposition is a container-level decision |
| BFF Pattern | Stage 5 (Container Design) | BFF is a container added to the system |
| Event Sourcing/CQRS | Stage 9 (Data Architecture) | Fundamentally changes data model approach |
| Resilience Patterns | Stage 5 or 11 (Integration/Infra) | Resilience applies to distributed communication |
| DDD Tactical | Stage 12 (Component Design) | DDD patterns apply to internal module structure |
| Feature Flags | Stage 6 or 12 (Tech Stack/Components) | Delivery mechanism decision |
| Wardley Mapping | Stage 6 (Technology Stack) | Build-vs-buy positioning is a technology-stack decision |
| Threat Modeling (deep) | Stage 8 (Security & Identity) | Layers deep threat analysis on the always-run STRIDE baseline |

---

## What a Full Rules File Contains

Once activated, the rules file provides:

1. **Activation point** — Which stages the rules apply to (primary + secondary)
2. **Rules** — 10-12 numbered, verifiable constraints (e.g., `DDD-01: Aggregate Boundary Definition`)
3. **Verification criteria** — Checkboxes that must pass before stage completes
4. **ADR triggers** — Which decisions produce formal ADRs
5. **Templates** — Document templates the extension requires
6. **Anti-patterns** — What NOT to do when applying this pattern

### Rule Format (Consistent Across All Extensions)

```markdown
### Rule {PREFIX}-{NN}: {Title}

**Statement:** {What must be true — binary, testable}

**Verification:**
- [ ] {Check 1}
- [ ] {Check 2}

**Anti-Pattern:** {What violation looks like}

**ADR Trigger:** {Condition that produces an ADR}
```

---

## Enforcement Model

| Behavior | Description |
|----------|-------------|
| Rules are blocking | Stage cannot complete if extension rules are violated |
| Compliance summary at stage end | Extension compliance reported alongside core compliance |
| N/A is acceptable | Rules that don't apply to the current stage are marked N/A |
| Non-compliance = fix first | Must be resolved before proceeding |
| Tracked in state file | `adlc-state.md` records which extensions are active |

---

## Composability (Multiple Extensions Active)

Extensions are designed to compose without conflict. Multiple can be active simultaneously:

```
Active: DDD Tactical + Microservices + Resilience

At Stage 11 (Integration):
  Core checks: ✅ All pass
  Microservices checks: ✅ Service mesh, distributed tracing
  Resilience checks: ✅ Circuit breakers on all inter-service calls
  DDD checks: N/A (applies at Stage 12)

At Stage 12 (Component Design):
  Core checks: ✅ Module decomposition complete
  DDD checks: ✅ Aggregates defined, domain events cataloged
  Microservices checks: N/A (already verified at Stage 11)
  Resilience checks: N/A (already verified at Stage 11)
```

---

## Downstream Propagation

Extensions activated in AI-ADLC affect the entire downstream chain:

### AI-DWG (Workspace Generator) reads `adlc-state.md` → "Enabled Extensions" field

| Active Extension | AI-DWG Generates |
|-----------------|------------------|
| Event Storming | Nothing directly — findings flow through DDD Tactical / Event Sourcing (below) |
| Domain Storytelling | Nothing directly — narrative findings flow through DDD Tactical / Event Sourcing (below) |
| DDD Tactical | Enriches `domain-context.md`, `module-structure.md`, `naming-conventions.md` |
| Microservices | Forces `resilience-standards.md` + `observability-tracing.md` (regardless of normal triggers) |
| BFF Pattern | Forces `frontend-standards.md`; enriches `api-standards.md` |
| Event Sourcing/CQRS | Generates `event-sourcing.md` rule file |
| Resilience Patterns | Forces `resilience-standards.md` with full detail |
| Feature Flags | Generates `feature-flags.md` rule file |
| Wardley Mapping | Nothing directly — build/buy dispositions land in the technology-stack ADRs |
| Threat Modeling (deep) | Enriches the security steering with the modeled threats and their mitigations |

### AI-GCE (Governance & Compliance Engine) reads workspace → conditional rule files

Extensions that caused AI-DWG to generate conditional rule files are then read by AI-GCE, which derives specialized compliance rules and hooks for those patterns.

**The chain:** AI-ADLC extension active → AI-DWG generates conditional steering → AI-GCE derives enforcement rules/hooks.

```mermaid
flowchart LR
    ADLC["AI-ADLC extension active"] --> DWG["AI-DWG generates<br/>conditional steering"]
    DWG --> GCE["AI-GCE derives<br/>enforcement rules/hooks"]
```

---

## The Ten Architecture-Pattern Extensions (v1.1)

| Extension | Prefix | Primary Stage |
|-----------|:------:|:-------------:|
| Event Storming | `EVS-` | Stage 5 |
| Domain Storytelling | `DST-` | Stage 4/5 |
| DDD Tactical | `DDD-` | Stage 12 |
| Microservices | `MS-` | Stage 5 |
| BFF Pattern | `BFF-` | Stage 5 |
| Event Sourcing/CQRS | `ES-` | Stage 9 |
| Resilience Patterns | `RES-` | Stage 5/11 |
| Feature Flags | `FF-` | Stage 6/12 |
| Wardley Mapping | `WDL-` | Stage 6 |
| Threat Modeling (deep) | `THM-` | Stage 8 |

All ten are complete and enforceable as of AI-ADLC v1.1. **Event Storming** and **Domain
Storytelling** are **discovery techniques** — unlike the structural-pattern extensions, their
output feeds DDD Tactical and Event Sourcing/CQRS rather than producing its own downstream steering.
An **eleventh** extension, **Team Topologies** (`TT-`), organizes teams and per-team
workspaces rather than an architecture pattern; it is documented in *How Team-Aligned Workspaces
Work*.

**Three activation states, not just opt-in.** Recording a project's Program Profile as
`multi-team` at intake changes how two of these eleven activate — everything else on this page
still works exactly as an opt-in question:

| State | What it means | Which extensions |
|-------|---------------|-------------------|
| **ALWAYS** | Not actually an extension — loads for every project, no question | Strategic Domain Design (context relationships, Anti-Corruption Layers, per-context glossaries) — core, documented in *How to Design Architecture* |
| **Profile-gated** | Loads automatically, zero question, once the project's Program Profile is `multi-team`; falls back to the ordinary opt-in question for a `single-team` project | Team Topologies; Event Storming (at Standard/Comprehensive depth — Domain Storytelling is offered as the named alternative) |
| **Opt-in** | Unchanged — a question every project sees | Every other extension on this page (DDD Tactical, Microservices, BFF, Event Sourcing/CQRS, Resilience, Feature Flags, Wardley Mapping, Threat Modeling deep) |

DDD Tactical itself split in two: the strategic half (context relationships, Anti-Corruption
Layers, the per-context glossary) moved to the ALWAYS-when-relevant core file above, so it no
longer needs this opt-in; what remains here is internal modelling once inside a context —
aggregates, value objects, domain events, repositories.

```mermaid
flowchart TD
    Ext["Which extension?"] --> Always{"ALWAYS"}
    Ext --> Profile{"Profile-gated"}
    Ext --> OptIn{"Opt-in"}

    Always --> AlwaysEx["Strategic Domain Design:<br/>loads for every project, no question"]
    Profile --> ProfileCheck{"Program Profile?"}
    ProfileCheck -->|"multi-team"| AutoOn["Auto-activates, zero question:<br/>Team Topologies, Event Storming"]
    ProfileCheck -->|"single-team"| FallBack["Falls back to the ordinary<br/>opt-in question"]
    OptIn --> OptInEx["Every other extension:<br/>a question every project sees"]
```

### Saga / cross-service consistency (built into the core, not an extension)

Distributed, multi-service designs need a consistency strategy across service boundaries. This is
handled by the **core workflow**, not by a separate opt-in extension:

- A dedicated **Saga pattern ADR template** (`adr-saga-pattern.md`) captures the chosen
  orchestration-vs-choreography approach, the compensating actions, and the failure semantics.
- **Stage 11 (Integration)** runs a **Cross-Service Consistency (Saga) loop** for flows that span
  services, and **Stage 5** carries a **Multi-Service Consistency Checkpoint**.
- Flows that cross service boundaries are marked with a **`spansServices`** tag so the checkpoint
  and the downstream test governance can find them.

Because saga concerns arise whenever a design is distributed, they are always available rather than
gated behind an opt-in — the Microservices extension makes them especially likely to apply.

---

## Runtime Controls

| Action | How |
|--------|-----|
| Activate mid-workflow | Say "Enable {extension}" — rules apply from that point forward |
| Deactivate | Say "Disable {extension}" — state updated, enforcement stops |
| Check what's active | Read `adlc-state.md` → "Enabled Extensions" section |

---

## Related Documents

| Document | Location |
|----------|----------|
| Extensions README (source) | [`ai-adlc/ai-adlc-rule-details/extensions/README.md`](../pdlc-packages/ai-adlc/ai-adlc-rule-details/extensions/README.md) |
| Extension folders (11 incl. Team Topologies) | [`ai-adlc/ai-adlc-rule-details/extensions/`](../pdlc-packages/ai-adlc/ai-adlc-rule-details/extensions/) |
| How Team-Aligned Workspaces Work | [`knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) |
| AI-DWG extension detection | [`ai-dwg/ai-dwg-rules/core-generator.md`](../pdlc-packages/ai-dwg/ai-dwg-rules/core-generator.md) (§ Extension-Aware Reading) |
| AI-DWG enrichment mappings | [`ai-dwg/ai-dwg-rule-details/mapping/extension-*.md`](../pdlc-packages/ai-dwg/ai-dwg-rule-details/mapping/) |

*Knowledge Document | Created: 2026-06-11 | Updated: 2026-09-07 (three activation states — ALWAYS / profile-gated / opt-in — for a `multi-team` Program Profile; DDD Tactical's strategic half moved to core) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
