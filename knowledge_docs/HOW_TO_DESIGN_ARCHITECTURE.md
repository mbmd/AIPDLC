# How to Design Architecture

**Purpose:** Practical guide for using AI-ADLC (Architecture Design Life Cycle) to transform project requirements into a complete, development-ready Architecture Package (AP) — the structural blueprint that AI-DWG (Workspace Generator) uses to generate your workspace.

---

## Who This Is For

Technical leads, solution architects, or senior developers who need to design a system's architecture before implementation begins. You want C4-level decomposition, formal ADRs, API contracts, and security architecture — produced through guided conversation rather than blank-page struggle.

---

## Before You Start

**You need:**
- AI-ADLC installed in your AI workspace (see `ai-adlc/setup/INSTALL.md`)
- Input — ANY of the following:
  - A PIP from AI-PILC (Project Initiation Life Cycle) (ideal — richest context)
  - A requirements document + project charter
  - A verbal description of what you're building
  - An existing architecture you're extending (brownfield)

**You do NOT need:**
- Prior architecture documents
- Technology decisions already made
- A complete understanding of all components (that's what ADLC helps you discover)

**If your workspace already has projects in it,** AI-ADLC doesn't assume you mean a new one. It scans for existing projects first and asks: continue the ★ active project (the one marked active in `PROJECTS.md`), pick a different existing project, or start architecture for a project that so far only has a PIP. Only when none of those apply does it begin a fresh Workspace Detection.

---

## The Process (13 Stages, 5 Phases)

### Phase 1: Foundation — "What's the context?"

| Stage | What Happens | Your Role |
|-------|-------------|-----------|
| 1. Workspace Setup | Detect predecessor output, set depth, create workspace | Confirm output location and depth level |
| 2. Requirements Ingestion | Read PIP or raw input, extract architectural drivers | Validate that key requirements are captured |
| 3. Architecture Vision | Define high-level system purpose, key quality attributes, architectural principles | Approve vision statement and guiding principles |

**Gate:** Vision approved → decomposition can begin.

### Phase 2: Decomposition — "What are the pieces?"

| Stage | What Happens | Your Role |
|-------|-------------|-----------|
| 4. System Context (C4 L1) | Define system boundaries, external actors, integrations | Confirm what's inside vs. outside the system |
| 5. Container Design (C4 L2) | Identify major deployable units, their responsibilities, communication; mint the **Context Registry** (`context-registry.md`) — one `BC-*` (bounded context) row per confirmed context, for every project | Approve container boundaries, API surfaces, and the confirmed bounded contexts |

**Gate:** L2 boundaries stable → decisions and detailed design proceed.

**The Context Registry is produced for every project, not only multi-team ones.** Whatever the decomposition, Stage 5 ends with a machine-readable map of the project's bounded contexts (`BC-*`) — the identity that AI-POLC, AI-UXD, and AI-DWG reference downstream (tagging epics, UX flows, and workspace partitions). A project recorded as a `multi-team` program additionally gets, in the same stage: Team Topologies modelling (`TEAM-*` rows), a domain-discovery pass (Event Storming by default, ahead of container design), and — once 2+ bounded contexts exist — Strategic Domain Design: named relationships between contexts, Anti-Corruption Layer decisions, and a per-context glossary. A single-context project skips the strategic step; there's nothing to relate yet.

### Phase 3: Decisions — "What technology and patterns?"

| Stage | What Happens | Your Role |
|-------|-------------|-----------|
| 6. Technology Stack | Evaluate and select technologies (framework, language, DB, messaging) | Choose from options with trade-off analysis |
| 7. Multi-Tenancy Model | Define isolation strategy (if applicable) | Choose tenant isolation pattern |
| 8. Security & Identity | Design auth model, data protection, trust boundaries | Approve security architecture |

**Gate:** Major technology and security decisions locked → design proceeds.

### Phase 4: Design — "How do the internals work?"

| Stage | What Happens | Your Role |
|-------|-------------|-----------|
| 9. Data Architecture | Design data model, storage strategy, consistency patterns | Approve data model and persistence choices |
| 10. API Architecture | Define contracts, versioning, error handling standards | Approve API contracts |
| 11. Integration Design | Map all integration points, data flows, failure modes | Confirm integration landscape |
| 12. Component Design (C4 L3) | Define internal building blocks within each container | Approve component responsibilities and interfaces |

**Gate:** All designs reviewed → ready for assembly.

### Phase 5: Assembly — "Package it all together."

| Stage | What Happens | Your Role |
|-------|-------------|-----------|
| 13. Architecture Package | Consolidate all artifacts into the final AP | Final review and approval |

```mermaid
flowchart TD
    subgraph P1["Phase 1: Foundation"]
        S1["1. Workspace Setup"] --> S2["2. Requirements Ingestion"] --> S3["3. Architecture Vision"]
    end
    G1{{"Gate: vision approved"}}
    subgraph P2["Phase 2: Decomposition"]
        S4["4. System Context (C4 L1) 🧩"] --> S5["5. Container Design (C4 L2) 🧩<br/>+ Context Registry"]
    end
    G2{{"Gate: L2 boundaries stable"}}
    subgraph P3["Phase 3: Decisions"]
        S6["6. Technology Stack 🧩"] --> S7["7. Multi-Tenancy Model"] --> S8["8. Security & Identity 🧩"]
    end
    G3{{"Gate: tech + security locked"}}
    subgraph P4["Phase 4: Design"]
        S9["9. Data Architecture 🧩"] --> S10["10. API Architecture"] --> S11["11. Integration Design 🧩"] --> S12["12. Component Design (C4 L3) 🧩"]
    end
    G4{{"Gate: all designs reviewed"}}
    subgraph P5["Phase 5: Assembly"]
        S13["13. Architecture Package"]
    end
    P1 --> G1 --> P2 --> G2 --> P3 --> G3 --> P4 --> G4 --> P5
```

🧩 = a stage where at least one opt-in (or profile-gated) extension can attach — see the Extensions table below for exactly which pattern attaches where. Stages without the marker (1, 2, 3, 7, 10, 13) never carry an extension.

---

## How Bounded Contexts Shape the Rest of the Architecture

The bounded contexts (`BC-*`) minted at Stage 5 aren't a one-time diagram label — they're a correlation key that threads through every stage after Stage 5, and through every downstream package. Here's the shape of that thread:

1. **Minted once, for every project (Stage 5).** Whatever your decomposition — one container or twenty — Stage 5 ends with exactly one `BC-*` row per confirmed bounded context. A single-container project still gets one row; there's nothing optional about the registry itself. **On brownfield work**, when a code-derived baseline has already been established this session, Stage 5 reconciles its candidate bounded contexts against that baseline instead of deriving from scratch, and each `BC-*` row records whether it traces to a confirmed code candidate (`discovered`) or was authored by the architect with no candidate to start from (`designed`) — so a later reviewer can tell which contexts were read out of the existing codebase and which were drawn fresh.

2. **Related to each other, once there are 2+ (Stage 5, core — not an extension).** As soon as the registry holds two or more `BC-*` rows, a strategic-design step names how each pair relates — Customer–Supplier, Conformist, Anti-Corruption Layer, Shared Kernel, and so on — and mints a per-context glossary: one term, one meaning, inside that context's boundary. Any Anti-Corruption Layer decision cites the ADR that made it. This step is core to any multi-context project — it runs regardless of whether any opt-in extension is active.

3. **Drives data ownership (Stage 9).** Every data entity in the Data Architecture gets exactly one system-of-record, and that owner is named as a `BC-*`, not a database or a team — "both own it" is explicitly not an allowed answer. Any entity that crosses a context boundary (an event, a shared view, a nightly extract) gets its own data contract between the producing and consuming contexts, tracked separately from API contracts.

4. **Drives module ownership (Stage 12).** Every internal module in Component Design is required to map to exactly one `BC-*` from the registry. Where strategic design ran, the module also inherits that context's glossary (its naming has to follow the bounded context's own vocabulary) and whichever Anti-Corruption Layer pattern governs its cross-context calls.

5. **Gains a team dimension when Team Topologies is active.** If the Team Topologies extension has activated (automatically for a `multi-team` program, or by opt-in), each `BC-*` (and `SVC-*`, if Microservices is also active) gets exactly one owning `TEAM-*` — never split ownership. This is what AI-DWG (Workspace Generator) later splits generated workspaces on: team granularity, never per-service.

6. **Leaves the package as the shared identity downstream packages tag with.** The registry doesn't stop being useful once the Architecture Package (AP) is assembled — AI-POLC (AI-Driven Product Ownership Life Cycle) tags epics and stories with `BC-*`/`TEAM-*` so the backlog slices by context; AI-UXD (AI-Driven UX Design) tags flows and journeys the same way; AI-DWG partitions the generated workspace by it; AI-GCE (Governance & Compliance Engine) derives code-ownership and cross-workspace governance rules from it.

Stages 6, 7, 8, 10, 11, and 13 don't key their output off `BC-*` directly — they operate at the container/technology level that Stage 5 already bounded.

---

## Extensions (Opt-In Advanced Patterns)

At the relevant stage — Stage 4, 5, 6, 8, 9, 11, or 12, depending on the pattern — you can activate extensions:

AI-ADLC ships **eleven architecture-pattern extensions**. Two of the eleven — **Team Topologies** and **Event Storming** — are **profile-gated**: they activate automatically, with no opt-in question, once the project is recorded as a `multi-team` program (Event Storming only at Standard/Comprehensive depth); a `single-team` project still sees the ordinary opt-in question for both. Every other extension below stays opt-in regardless of profile:

| Extension | Presented At | Activate When | What It Adds |
|-----------|:-----------:|--------------|-------------|
| **Team Topologies** | Stage 5 | Multi-team program (auto-activates) or you're coordinating 2+ teams across bounded contexts (see *How Team-Aligned Workspaces Work*) | Team classification, interaction modes, Conway/inverse-Conway alignment; mints the shared `TEAM-*` identity alongside `BC-*`/`SVC-*` |
| **Event Storming** | Stage 5 | Process-heavy domain; boundaries unclear (or — automatically — a `multi-team` program at Standard/Comprehensive depth) | Event → command → aggregate → bounded-context discovery (feeds DDD) |
| **Domain Storytelling** | Stage 4/5 | Experts narrate the work better than they diagram it (the named alternative when Event Storming activates automatically) | Actor → activity → work-object stories that surface the model (feeds DDD) |
| **Microservices** | Stage 5 | ≥3 independently deployable services | Service mesh, discovery, distributed tracing |
| **BFF Pattern** | Stage 5 | Multiple frontend channels (web, mobile, partner) | Backend-for-frontend design, API gateway routing |
| **Resilience Patterns** | Stage 5 or 11 | ≥3 external integrations or high-availability needs | Circuit breakers, bulkheads, retry policies, fallbacks |
| **Wardley Mapping** | Stage 6 | Build-vs-buy positioning across the value chain | Value-chain × evolution positioning, build/buy/adopt dispositions |
| **Feature Flags** | Stage 6 or 12 | Gradual rollout, A/B testing, trunk-based delivery | Flag taxonomy, evaluation strategy, lifecycle rules |
| **Threat Modeling (deep)** | Stage 8 | Security-sensitive system beyond the STRIDE baseline | STRIDE-per-element, attack trees, risk-rated mitigations |
| **Event Sourcing / CQRS** | Stage 9 | Audit-critical or temporal data requirements | Event stores, projections, command/query separation |
| **DDD Tactical** | Stage 12 | Complex domain logic, multiple bounded contexts | Aggregate design, domain events, repository patterns. Context relationships, Anti-Corruption Layers, and per-context glossaries are **not** part of this opt-in — they're core (Stage 5), produced for every project with 2+ bounded contexts. |

Extensions are additive — once activated, their rules become blocking constraints at relevant stages. Multiple extensions compose without conflict.

**Cross-service consistency (Saga)** is handled by the **core** workflow, not an opt-in extension: a Saga-pattern ADR template plus a Stage-11 Cross-Service Consistency loop and a Stage-5 checkpoint apply to any flow tagged as spanning services. See *How ADLC Extensions Work*.

### How Each Extension Shapes the Architecture

The table above says *when* and *why* — this is *how*, for each of the eleven, told the same way as the bounded-context walkthrough above: the mechanism inside AI-ADLC, then what it hands downstream.

**Team Topologies.** Classifies every team as stream-aligned, platform, enabling, or complicated-subsystem, then assigns exactly one stream-aligned team to each `BC-*`/`SVC-*` from the Context Registry — ownership is never split, and a team split must follow the bounded-context map, never the org chart (the Conway-alignment rule). Every team-to-team dependency is named as collaboration, X-as-a-Service, or facilitating, and a collaboration or facilitating mode is invalid — not just undocumented — unless it carries a named owner, a real expiry date, and a stated intended end state; a lapsed one is caught later by AI-GCE (Governance & Compliance Engine) and routed back as architecture drift. This extension mints the `TEAM-*` identity that rides alongside `BC-*`/`SVC-*` in the registry. *Downstream:* AI-DWG (Workspace Generator) partitions the generated workspace by `TEAM-*` (never finer than one team), and AI-GCE derives CODEOWNERS and cross-workspace governance rules from the same registry.

**Event Storming.** A discovery technique, not a design-pattern rule set — it produces no steering of its own; its only job is to feed the others. It models the domain as an ordered timeline of past-tense domain events, traces each one back to the command, policy, external system, or time-trigger that caused it, and clusters commands and events into candidate aggregates and candidate bounded contexts. Every item on the board has a mandatory hand-off — events to the Domain Event Catalog (or the event store, if Event Sourcing is active), candidate aggregates to DDD Tactical for boundary design, candidate contexts reconciled with the Stage 5 containers — and any unresolved disagreement becomes a logged hotspot with an explicit disposition (an ADR, an issue, or a documented assumption), never left merely discussed. *Downstream:* nothing directly — its value shows up wherever DDD Tactical, Event Sourcing, or the Context Registry themselves propagate.

**Domain Storytelling.** The narrative alternative to Event Storming, offered in the same discovery-method question. Domain experts narrate scenarios as numbered actor → activity → work-object sentences, each explicitly labeled as-is or to-be, with business rules and pain points captured as typed annotations rather than resolved mid-workshop. Actors consolidate into a candidate role model that reconciles with the Stage 8 security role model and any AI-UXD personas; work objects consolidate into candidate entities handed to DDD Tactical; story-cluster boundaries become candidate bounded contexts reconciled with Stage 5. *Downstream:* same as Event Storming — no output of its own, all value passed through the extensions and registry it feeds.

**Microservices.** Locks each service to exactly one business capability with exclusive data ownership — no shared databases, ever — and requires a service mesh for mutual-TLS, traffic policy, and tracing across every inter-service call. Any business operation spanning services must use a saga (choreography or orchestration), never a two-phase commit, captured on a Saga Design Card with a compensating action for every step; independent, backward-compatible deployability and consumer-driven contract tests are hard requirements, not aspirations. *Downstream:* AI-DWG force-generates `resilience-standards.md` and `observability-tracing.md` regardless of whether Resilience Patterns is separately active, and AI-GCE derives enforcement hooks from them.

**BFF Pattern (Backend-for-Frontend).** Requires exactly one BFF per distinct client type — never a "universal BFF" branching on client with conditional logic — and draws a hard line between the API gateway's cross-cutting concerns (routing, auth, rate limiting) and the BFF's own job (aggregation, response shaping, client-specific logic). Business/domain logic is explicitly forbidden from creeping into a BFF; if it starts to, that's the signal to move it back to a backend service. Each BFF versions, caches, and handles partial backend failure independently of the others. *Downstream:* AI-DWG force-generates `frontend-standards.md` and enriches `api-standards.md`; AI-GCE derives enforcement from those.

**Resilience Patterns.** Every external or cross-service call must carry a circuit breaker with defined open/half-open/close thresholds and an explicit timeout that's budgeted across the whole call chain, not set per-call in isolation. Every system capability is classified critical or non-critical, and every non-critical one gets an automatic, user-visible degraded behavior defined up front — an all-or-nothing failure from one non-critical dependency is the exact anti-pattern this extension exists to prevent. Retries are bounded, exponential-backoff-with-jitter, and idempotency-gated. *Downstream:* AI-DWG force-generates `resilience-standards.md` with full detail; AI-GCE derives enforcement hooks.

**Wardley Mapping.** The one extension with no added sub-role — build-vs-buy positioning is core CTO/Chief-Architect judgment. Anchors the map on a real user need, lays out the value chain by visibility (user-facing at top, infrastructure at bottom), and positions every component on the Genesis → Custom-Built → Product → Commodity evolution axis by *market* maturity — never by how the team happens to have built it today. Every component then gets a build/buy/adopt-commodity disposition; custom-building something that's already a market commodity is flagged as a hotspot that must be justified or corrected. Every disposition must reconcile with the actual Stage 6 Technology Stack choice — a map that says "buy" while the stack quietly builds it anyway is treated as two plans of record disagreeing with each other. *Downstream:* no dedicated AI-DWG output — its dispositions land directly in the Technology Stack document and its Architecture Decision Records (ADRs).

**Feature Flags.** Every flag is typed — release, experiment, operational, or permission — because each type carries different lifecycle and cleanup urgency, and every release flag gets a planned removal date at creation with automated stale-flag detection; removing a fully-rolled-out flag's dead code path is a mandatory follow-up, not optional cleanup. Critical features get a kill switch with a sub-60-second disable path that needs no deployment. Both the flag-on and flag-off code paths must be tested. *Downstream:* AI-DWG generates a dedicated `feature-flags.md` rule file; AI-GCE derives enforcement (stale-flag checks, kill-switch tests) from it.

**Threat Modeling (deep).** Layers on top of the STRIDE baseline that runs for every project at Stage 8 regardless of this extension. Builds a trust-boundary data-flow diagram, applies the STRIDE categories per individual element rather than once for the whole system, builds attack trees for the highest-value assets, and rates every threat (DREAD or OWASP risk rating) so mitigation effort follows residual risk rather than gut feel. Every threat gets an explicit disposition — mitigate, transfer, or a formally accepted risk with a named owner — and a high or critical threat can never be silently accepted. Each mitigation is explicitly mapped to whichever downstream package will actually enforce or verify it. *Downstream:* mitigations flagged for AI-GCE become compliance controls/hooks; mitigations flagged for AI-TGE (AI-Driven Test Governance Engine) become security tests; the Security & Identity Architecture document itself is enriched with the modeled threats and their mitigations.

**Event Sourcing / CQRS.** Makes the event store the sole source of truth — there is no parallel mutable "real" database sitting alongside it — with every event immutable once written (a correction is a new compensating event, never an edit) and explicitly versioned with an upcasting strategy for schema evolution. Commands and queries split into genuinely separate write and read models; every distinct query need gets its own disposable, fully-rebuildable projection with a documented, monitored consistency-lag service-level agreement. Cross-aggregate workflows become event-sourced process managers, feeding the same core Saga mechanism that Microservices routes into. *Downstream:* AI-DWG generates a dedicated `event-sourcing.md` rule file; AI-GCE derives enforcement from it.

**DDD Tactical.** What remains opt-in after DDD's strategic half — context relationships, Anti-Corruption Layers, per-context glossaries — moved to core (see the bounded-context section above). Defines small, invariant-protecting aggregate boundaries reachable only through their aggregate root, preferring eventual consistency between aggregates over one "God aggregate" that does everything. Every significant state change must emit a named, immutable, past-tense domain event cataloged with its payload; internal domain events are kept explicitly separate from the stable-contract integration events published across a context boundary; each aggregate gets exactly one repository, which returns only complete aggregates, never partial ones. *Downstream:* AI-DWG enriches `domain-context.md`, `module-structure.md`, and `naming-conventions.md`; AI-GCE derives enforcement from those.

### How the Extensions Affect Each Other

Most of the eleven never reference one another at all — each hooks into its own core stage and its own downstream file, full stop. Only two clusters actually cite each other by rule ID, plus one place where two *different* extensions wire into the same core mechanism as alternative strategies for the same decision. This diagram shows only relationships stated explicitly in the extensions' own rule files — nothing inferred just because two extensions feel thematically related:

```mermaid
flowchart LR
    subgraph DISCOVERY["Discovery techniques (Stage 4/5)"]
        EVS["Event Storming"]
        DST["Domain Storytelling"]
    end

    DDD["DDD Tactical<br/>(Stage 12)"]
    TT["Team Topologies<br/>(Stage 5)"]
    MS["Microservices<br/>(Stage 5)"]
    ES["Event Sourcing / CQRS<br/>(Stage 9)"]
    SAGA{{"Core mechanism:<br/>Stage 5 checkpoint +<br/>Stage 11 Cross-Service<br/>Consistency (Saga) loop"}}

    EVS <-.->|"alternative discovery<br/>lenses — can run together"| DST

    EVS -->|"events → Domain Event Catalog (DDD-04)<br/>aggregates → DDD-01<br/>context clusters → DDD-08"| DDD
    DST -->|"work objects → DDD-01<br/>story clusters → DDD-08<br/>glossary → DDD-11"| DDD
    EVS -->|"events → event store (ES-01)<br/>read models → projections (ES-07)<br/>policies → process managers (ES-11)"| ES

    TT -->|"owns 1..N bounded contexts<br/>via the context map (DDD-08)"| DDD
    TT -->|"gives 'one team per service'<br/>(MS-01) its authoritative home"| MS

    MS -->|"MS-05: multi-service ops<br/>use this loop, never 2PC"| SAGA
    ES -->|"ES-11: cross-aggregate workflows<br/>use this loop's 'process manager' option"| SAGA
```

**Not shown, because the source doesn't say it:** BFF Pattern, Resilience Patterns, Wardley Mapping, Feature Flags, and Threat Modeling (deep) never cite another extension by rule ID in their own rule files. Each hooks into its own core stage and its own AI-DWG output only — the walkthroughs above cover exactly what each one does, and none of it depends on another extension being active. Resilience Patterns and Microservices sit in the same conceptual territory (both care about distributed-call failure), but the Resilience Patterns rule file never references Microservices, so no edge is drawn — the two work correctly whether the other is active or not.

---

## Cross-Cutting Lenses (AI-Powered / Automated / Agentic)

Separately from the opt-in extensions above, AI-ADLC checks — at every stage boundary — whether the project has an **AI-Powered lens** or an **Automated lens** switched on (recorded in the project's `Lens_Status.md`). AI-ADLC owns the **deepest** lens integration in the family: when a lens is on, it applies that lens's architecture facet to the tagged features alongside the stage's normal work, and when **both** lenses are on together, it also designs the **agentic** facet — the agent's tool-use, reasoning-loop, memory, evaluation, and cost architecture — and runs an action-surface coherence check (every tool the agent can call must map to a declared write/auth boundary). AI-ADLC is also the point in the chain that runs the **Design Coherence Gate**, the check that catches lens-tagged features whose effects would conflict before they reach AI-DWG. Projects with no lens switched on pay no cost for this — it's a one-line status read, not a stage. Full mechanism: *How Lenses Work*.

---

## Choosing Your Depth Level

**Depth changes HOW a stage runs, never WHETHER it runs.** All 13 stages execute at every depth level (Stage 7 — Multi-Tenancy — is the one exception, and that's conditional on your system actually being multi-tenant, not on depth). What depth controls is document brevity, ADR count, and how many iteration cycles a stage goes through:

| Depth | Best For | System Size | What Changes | ADR Detail |
|-------|----------|:-----------:|--------------|-----------|
| **Minimal** | Small services, proof-of-concepts, proven patterns | <5 components | Brief documents; fewer ADRs; 1 iteration per stage | Lightweight: decision + rationale only |
| **Standard** | Most projects — recommended | 5-15 components | Full document set; ADRs for key decisions; 1-2 iterations per stage | Full: context, options, consequences |
| **Comprehensive** | Enterprise systems, regulated environments, novel patterns | >15 components | Detailed design with sequence diagrams; extensive ADRs; deep options analysis; multiple iterations | Extended: risk analysis, migration paths, sunset criteria |

**"Express" is not a fourth depth level.** It's the name for a common combination — `Minimal` depth plus a separate per-project setting, `gatePolicy: risk-tiered`, which batches lower-stakes gate approvals into a single digest instead of pausing at each one. The two settings are independent: you can run `Minimal` depth with every gate still pausing individually, or `Comprehensive` depth with gates batched. See *How Depth Levels Work* § Express.

---

## What You Get (The Architecture Package)

```
{project_root}/
├── architecture/                      ← Everything AI-ADLC writes lives here
│   ├── adlc-state.md                  ← Marker file (chain handoff + session resume)
│   ├── Architecture_Workbook.md       ← Open questions, decision backlog, discussion notes
│   ├── 01_Architecture_Vision.md      ← Principles, quality attributes, constraints
│   ├── 02_System_Context_C4L1.md      ← C4 L1 + external actors + integrations
│   ├── 03_Container_Diagram_C4L2.md   ← C4 L2 + responsibilities + communication
│   ├── context-registry.md            ← BC-* rows — one per confirmed bounded context, every project
│   ├── 04_Technology_Stack.md         ← Selected technologies with rationale
│   ├── 05_MultiTenancy_Architecture.md   ← Isolation strategy (conditional — multi-tenant systems only)
│   ├── 06_Security_Identity_Architecture.md  ← Auth model, trust boundaries, data protection
│   ├── 07_Data_Architecture.md        ← Data model, storage, consistency
│   ├── 08_API_Architecture.md         ← Contracts, versioning, error standards
│   ├── 09_Integration_Architecture.md ← Integration points, data flows, failures
│   ├── 10_Infrastructure_Deployment.md   ← Deployment topology, environments, infra decisions
│   ├── 11_Component_Diagram_C4L3.md   ← C4 L3 per container
│   ├── glossary/                      ← One file per bounded context (conditional — 2+ BC-* or multi-team)
│   │   └── {BC-slug}.md
│   ├── ADR/                           ← Architecture Decision Records
│   │   ├── ADR-000_Template.md
│   │   ├── ADR-001_{Decision-Title}.md
│   │   └── ...
│   └── ARCHITECTURE_PACKAGE_README.md ← Final AP summary + quality score
└── management_framework/              ← Shared project spine (not ADLC-only — every package appends here)
    ├── Decision_Log.md
    ├── Change_Log.md
    ├── Issue_Log.md
    └── Lessons_Learned.md
```

---

## Tips for Better Architecture Sessions

1. **State constraints early.** "We must use AWS." "Budget is $X/month." "Team knows Java, not Go." Constraints narrow the solution space productively — they're not limitations, they're design inputs.

2. **Challenge the first option.** AI-ADLC presents technology options with trade-offs. Don't accept the first suggestion — ask "what's the alternative?" The ADR process is designed for comparing options.

3. **Don't skip L1 for L3.** Progressive decomposition exists because component decisions depend on container boundaries, which depend on system context. Jumping to implementation details before boundaries are stable creates rework.

4. **Use extensions wisely.** "We might need microservices" isn't a reason to activate the extension. Activate when architecture REQUIRES the pattern — not when it might be nice. Each extension adds constraints.

5. **Brownfield is different.** If you're extending an existing system, say so at Stage 2. AI-ADLC will focus on the delta — new components, changed integrations, extension points — not redesigning what already works.

---

## What Happens Next

Your AP feeds downstream packages:

| Next Package | What It Reads from AP |
|-------------|---------------------|
| **AI-DWG** | All architecture artifacts → generates workspace structure, rule files, governance templates |
| **AI-GCE (Governance & Compliance Engine)** | (via AI-DWG's rule files) architectural constraints → derives enforcement rules |
| **AI-POLC (Product Ownership Life Cycle)** | Architecture boundaries → informs story decomposition and technical dependencies |

```mermaid
flowchart LR
    AP["Architecture Package<br/>adlc-state.md"] --> DWG["AI-DWG: generates workspace,<br/>steering, governance templates"]
    DWG --> GCE["AI-GCE: derives enforcement rules<br/>via rule files"]
    AP --> POLC["AI-POLC: informs story decomposition<br/>+ technical dependencies"]
    POLC -.->|"effort/risk bands<br/>(S/M/L/XL) per epic"| PRIORITY["AI-POLC's WSJF<br/>re-prioritization"]
```

The handoff is automatic — AI-DWG detects `adlc-state.md` and reads the AP.

**The AI-POLC relationship also runs in reverse, as an advisory cost signal.** Alongside the one-way handoff above, AI-ADLC records a relative effort/complexity band (Small/Medium/Large/Extra-Large) and any technical-risk flags per epic or architectural area in `adlc-state.md` — never a dollar estimate — for AI-POLC to weigh in its own WSJF (Weighted Shortest Job First) re-prioritization. On this one signal, AI-POLC isn't purely a downstream consumer of the finished AP; it's a same-layer peer AI-ADLC actively feeds. This works standalone too, with or without a chain to AI-PILC.

---

## Your Ongoing Governance Agent

Completing the AP isn't the end of AI-ADLC's involvement. Automatically, with no setup step for you to run, AI-ADLC installs a governance agent — `architecture-decision-agent` — into your workspace and activates the `ADA__` shortcut. From then on, typing `ADA__` runs a post-AP architecture-quality check: it validates your architecture artifacts against the same rigor the workflow itself applied (traceability, ADR completeness, C4 consistency, extension-compliance where applicable), independent of any other package. You don't need AI-GCE or AI-PILC installed for this to work — it's self-sufficient.

---

## Related Documents

| Document | Location |
|----------|----------|
| How ADLC Progressive Decomposition Works | [`knowledge_docs/HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md`](HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md) |
| How ADLC Extensions Work | [`knowledge_docs/HOW_ADLC_EXTENSIONS_WORK.md`](HOW_ADLC_EXTENSIONS_WORK.md) |
| How Lenses Work | [`knowledge_docs/HOW_LENSES_WORK.md`](HOW_LENSES_WORK.md) |
| How Team-Aligned Workspaces Work | [`knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) |
| How to Run the Full Chain | [`knowledge_docs/HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) |
| Why Architecture Before Code Matters | [`knowledge_docs/WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md`](WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md) |
| How Gates and Approvals Work | [`knowledge_docs/HOW_GATES_AND_APPROVALS_WORK.md`](HOW_GATES_AND_APPROVALS_WORK.md) |
| How Draft-First Gates Work | [`knowledge_docs/HOW_DRAFT_FIRST_GATES_WORK.md`](HOW_DRAFT_FIRST_GATES_WORK.md) |
| How Drift Intake Works | [`knowledge_docs/HOW_DRIFT_INTAKE_WORKS.md`](HOW_DRIFT_INTAKE_WORKS.md) |
| When to Conform, Amend, or Waive Drift | [`knowledge_docs/WHEN_TO_CONFORM_AMEND_OR_WAIVE_DRIFT.md`](WHEN_TO_CONFORM_AMEND_OR_WAIVE_DRIFT.md) |
| Why Brownfield Awareness Matters | [`knowledge_docs/WHY_BROWNFIELD_AWARENESS_MATTERS.md`](WHY_BROWNFIELD_AWARENESS_MATTERS.md) |
| When to Use Brownfield vs. Greenfield | [`knowledge_docs/WHEN_TO_USE_BROWNFIELD_VS_GREENFIELD.md`](WHEN_TO_USE_BROWNFIELD_VS_GREENFIELD.md) |
| Pattern: Non-Destructive Reconciliation | [`knowledge_docs/PATTERN_NON_DESTRUCTIVE_RECONCILIATION.md`](PATTERN_NON_DESTRUCTIVE_RECONCILIATION.md) |
| Lifecycle of an Architecture Decision | [`knowledge_docs/LIFECYCLE_OF_AN_ARCHITECTURE_DECISION.md`](LIFECYCLE_OF_AN_ARCHITECTURE_DECISION.md) |
| How Depth Levels Work | [`knowledge_docs/HOW_DEPTH_LEVELS_WORK.md`](HOW_DEPTH_LEVELS_WORK.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-13 (added the post-workflow governance agent section (`ADA__` / `architecture-decision-agent`), the AI-POLC cost-loop signal (effort/risk bands feeding WSJF), the active-project resume flow in "Before You Start", and the `discovered`/`designed` origin tag on brownfield `BC-*` rows; cross-linked eight related family-wide docs covering gates, draft-first gates, drift intake, brownfield, non-destructive reconciliation, and the ADR lifecycle) · earlier 2026-09-12 (realigned to AI-ADLC v1.1.0 — corrected the Architecture Package file tree and the depth-level table's false stage-skipping claim, added Team Topologies to the extension table, added the Cross-Cutting Lenses section, added the bounded-context and per-extension propagation walkthroughs plus a cross-extension Mermaid diagram, and corrected two inaccurate Saga-mechanism claims introduced mid-pass) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
