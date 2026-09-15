# How the PDLC ↔ AI-DLC Loop Works

**Purpose:** The complete, end-to-end picture of how the AIFLC AI-* PDLC Family sits **upstream** of **AI-DLC** (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle, `awslabs/aidlc-workflows`) and how the two form one closed loop: what PDLC is for and what it is deliberately not, how the design chain **seeds** AI-DLC (which files, from which package, into which exact locations), how the AI-Driven Governance & Compliance Engine (AI-GCE) and the AI-Driven Test Governance Engine (AI-TGE) **govern the build from alongside**, how PDLC **harvests** what AI-DLC learns (progress, drift, memory entries, lessons) and pushes the corrected guardrails back down, and how the family makes teams actually apply **Team Topologies, Domain-Driven Design (DDD) and bounded contexts** all the way from architecture to enforced code.

> **Read this if** you are adopting AI-DLC as your build engine and want one document that explains the whole relationship — the boundary, the hand-over, the governance, and the feedback — before you go to the per-mechanism documents listed at the end.
>
> **Engine version note.** AI-DLC moves quickly (a new release every few days). Every AI-DLC fact in this document was verified against engine version **2.8.1 (2026-09-08)**. PDLC couples to AI-DLC through a **frozen contract** that records the version it assumed, so where this document and a newer engine disagree, re-verify before relying on the number.

---

## 1. The One-Page Picture

The PDLC family and AI-DLC divide the life of a software product into two halves with one seam between them.

- **Upstream (PDLC)** decides *what* to build and *how it must behave*: the idea is evaluated, the project is initiated, the backlog is owned, the experience is designed, the architecture is decided, and a governed development workspace is generated with every one of those decisions already laid down as rules, knowledge, and documents.
- **Downstream (AI-DLC)** turns that prepared workspace into *working software*, stage by stage, gate by gate, with its own agents, sensors, audit trail and learning loop.
- **Alongside the build**, two PDLC companions keep the build honest to the design: AI-GCE governs compliance and drift, AI-TGE governs test accountability.
- **Back upstream** flows what the build learned: progress and acceptance to product ownership, usability signals to UX, drift to architecture, and confirmed learnings to the guardrails — after which the corrected guardrails are pushed back down.

```mermaid
flowchart LR
    subgraph UP["UPSTREAM — the AI-* PDLC Family (design workspace)"]
        direction LR
        ILC["AI-ILC<br/>evaluate the idea"] --> PILC["AI-PILC<br/>initiate the project"]
        PILC --> POLC["AI-POLC<br/>own the backlog"]
        POLC --> UXD["AI-UXD<br/>design the experience"]
        UXD --> ADLC["AI-ADLC<br/>decide the architecture"]
        ADLC --> DWG["AI-DWG<br/>generate the workspace<br/>+ seed AI-DLC"]
    end

    subgraph DOWN["DOWNSTREAM — AI-DLC (development workspace)"]
        direction TB
        DLC["AI-DLC v2<br/>5 phases · 33 stages<br/>agents · gates · sensors<br/>audit · learning loop"]
    end

    subgraph SIDE["ALONGSIDE — PDLC companions inside the dev workspace"]
        direction TB
        GCE["AI-GCE<br/>compliance · drift · sensors"]
        TGE["AI-TGE<br/>test accountability"]
    end

    DWG ==>|"seeds rules, knowledge,<br/>documents, code KB, sensors"| DLC
    GCE ---|"reads outcomes, verifies wiring,<br/>detects drift"| DLC
    TGE ---|"reads build state,<br/>tracks coverage"| DLC
    DLC -.->|"progress · acceptance · velocity"| POLC
    DLC -.->|"usability · accessibility signals"| UXD
    GCE -.->|"drift → routed by domain"| ADLC
    GCE -.->|"harvested learnings → decision"| ADLC

    classDef up fill:#e3f2fd,stroke:#1565c0
    classDef down fill:#fff3e0,stroke:#e65100
    classDef side fill:#e8f5e9,stroke:#2e7d32
    class ILC,PILC,POLC,UXD,ADLC,DWG up
    class DLC down
    class GCE,TGE side
```

The rest of this document walks that picture left to right and then back again.

---

## 2. What PDLC Is For — and What It Is Not

### 2.1 What it is for

The family is a set of **injectable workflow packages** that guide an AI coding agent through professional product delivery *before* and *around* the build. Each package produces a governed, living artifact in your **design workspace**, and each artifact feeds the next:

| Package | Full name | What it decides or produces | Where it sits |
|---|---|---|---|
| AI-ILC | AI-Driven Idea Life Cycle | Whether an idea is worth building — an Approved Idea Brief | Portfolio (optional pre-stage) |
| AI-PILC | AI-Driven Project Initiation Life Cycle | The Project Initiation Package (PIP): charter, scope, risks, stakeholders | Portfolio |
| AI-PPM | AI-Driven Project Portfolio Management | Cross-project prioritisation and authorisation | Portfolio |
| AI-POLC | AI-Driven Product Ownership Life Cycle | The Product Backlog Package (PBP): vision, epics, stories, definition of done, priorities | Project |
| AI-UXD | AI-Driven UX Design Life Cycle | The UX Design Package (UXP): personas, journeys, flows, wireframes, design system, accessibility baseline | Project |
| AI-ADLC | AI-Driven Architecture Design Life Cycle | The Architecture Package (AP): C4 views, technology stack, security, data, API, integration, decision records, bounded contexts, team topology | Project |
| AI-DWG | AI-Driven Workspace Generator | The ready-to-code development workspace, and — when AI-DLC is the build method — the pre-seeded `aidlc/` surface | Project (the hinge) |
| AI-GCE | AI-Driven Governance & Compliance Engine | A compliance and drift layer derived from the workspace's own rules | Project (companion) |
| AI-TGE | AI-Driven Test Governance Engine | A test-accountability layer derived from the architecture | Project (companion) |

Two fabric engines run underneath every family: the AI-Driven Flow Orchestrator (AI-FLO) routes hand-offs between packages, and the AI-Driven Data Fabric Engine (AI-DFE) aggregates each package's structured data. Neither authors design content.

> The canonical family chain diagram and the Package / Type / Input / Output table live in the family `README.md` and `FAMILY_STRUCTURE.md`; this document draws its own views of the same chain and does not restate that table.

### 2.2 What it is not

| PDLC is **not**… | Because… | Who does it instead |
|---|---|---|
| A build engine | It never writes production code, never runs a build, never executes tests, never deploys | AI-DLC (or another build method you choose) |
| A replacement for AI-DLC's agents, gates, audit or learning loop | Those are AI-DLC's own, and they are good; PDLC feeds them and reads from them | AI-DLC |
| Part of AI-DLC, or maintained by the same project | AI-DLC is an external open-source project (MIT-0); PDLC is a separate product that targets it as one of five build methods | — |
| A single monolithic tool | It is eleven packages that also work standalone; you can start at AI-PILC, at AI-ADLC, or even retrofit governance on an existing repo | — |
| A hard enforcement wall | Its default posture is *register the finding, let the work proceed* — with one narrow opt-in exception for secrets | AI-DLC's own gates hold phase transitions |
| A CI/CD system | It generates pipeline guides and gate rules, but the pipeline is yours | Your CI/CD |
| Locked to AI-DLC | The workspace core is build-method-agnostic; the `aidlc/` surface appears only when you declare AI-DLC as the build method | Spec Kit, Kiro specs, freestyle, manual |

### 2.3 Why the split is drawn exactly here

- **Design coherence is established before code exists.** Product, experience and architecture decisions are reconciled with each other in the design workspace, where a product owner, a designer and an architect can still change their minds cheaply. Once AI-DLC starts, those decisions become inputs, not questions.
- **The build engine is external and moves fast.** AI-DLC's format can change without notice. Coupling through one frozen, version-pinned contract (rather than scattering assumptions through every package) means a change on the AI-DLC side is detected and absorbed in one place.
- **The build workspace is a different place with a different owner.** The design workspace belongs to the people who decide; the development workspace belongs to the people who build. Governance flows down; status and learnings flow up as reads; nothing in the development workspace reaches up and rewrites the design.
- **Two things AI-DLC does not do on its own** justify the companions: it does not *derive* a project-specific governance layer from your architecture, and it does not judge whether the *set of tests* is sufficient for what was designed. AI-GCE and AI-TGE add exactly those two things.

```mermaid
flowchart TB
    subgraph DESIGN["Design workspace — owned by the deciders"]
        D1["PIP · PBP · UXP · AP<br/>governed living artifacts"]
        D2["Coherence established here<br/>(cheap to change)"]
    end
    subgraph DEV["Development workspace — owned by the builders"]
        B1["Generated workspace + aidlc/ seed"]
        B2["AI-DLC builds · AI-GCE guards · AI-TGE tests"]
    end
    DESIGN ==>|"generate + push guardrails DOWN"| DEV
    DEV -.->|"status, drift, learnings read UP<br/>(never a write into the design)"| DESIGN

    classDef d fill:#e3f2fd,stroke:#1565c0
    classDef b fill:#fff3e0,stroke:#e65100
    class D1,D2 d
    class B1,B2 b
```

---

## 3. Upstream: Where Every Piece AI-DLC Receives Comes From

AI-DWG invents nothing. It is a **convergence-point generator**: it reads whichever of the three project-layer artifacts exist — the Architecture Package (AP) from AI-ADLC, the Product Backlog Package (PBP) from AI-POLC, the UX Design Package (UXP) from AI-UXD — and renders each decision into the shape a build engine reads. Every generated file traces to exactly one input cluster; no input dominates.

```mermaid
flowchart LR
    subgraph IN["Peer inputs (any non-empty subset)"]
        AP["AP — Architecture Package<br/>from AI-ADLC<br/>marker: adlc-state.md"]
        PBP["PBP — Product Backlog Package<br/>from AI-POLC<br/>marker: polc-state.md"]
        UXP["UXP — UX Design Package<br/>from AI-UXD<br/>marker: uxd-state.md"]
    end
    DWG["AI-DWG<br/>reads · maps · renders"]
    subgraph OUT["Generated workspace (every build method)"]
        R["rules/ — canonical steering<br/>(the single source of every constraint)"]
        A["architecture/ — technical environment,<br/>constraint register, ADRs"]
        BK["backlog/ — epics, stories, DoD, DoR,<br/>traceability, value metrics"]
        UX["ux/ — UI spec, wireframes, flows,<br/>personas, design system"]
        INF["info/ — vision, instructions,<br/>onboarding, team agreements"]
        SRC["src/ — module scaffold from C4 L3"]
        GOV[".governance/ — manifest, baseline,<br/>drift register, companions"]
    end
    subgraph AIDLC["Conditional surface — only when buildProfile: aidlc"]
        T["aidlc/spaces/space/<br/>memory · knowledge · documents · codekb"]
        S["sensor plugin<br/>manifests · .ts workers · adds.sensors<br/>+ bootstrap record"]
    end
    AP --> DWG
    PBP --> DWG
    UXP --> DWG
    DWG --> R & A & BK & UX & INF & SRC & GOV
    DWG ==> T & S

    classDef in fill:#e3f2fd,stroke:#1565c0
    classDef out fill:#f3e5f5,stroke:#6a1b9a
    classDef ai fill:#fff3e0,stroke:#e65100
    class AP,PBP,UXP in
    class R,A,BK,UX,INF,SRC,GOV out
    class T,S ai
```

### 3.1 Which upstream decision lands where

| Decision area | Decided by | Lands in the generated workspace as | Reaches AI-DLC as |
|---|---|---|---|
| Product vision, scope, risks, epics, elaborated stories, priorities, definition of done / ready | AI-POLC | `info/vision.md`, `backlog/`, `DEFINITION_OF_DONE.md`, prioritisation register | `knowledge/aidlc-product-agent/`, `knowledge/aidlc-delivery-agent/`, the `## Way of Working` rule, the `business-overview` code-KB artifact |
| Personas, journeys, flows, wireframes, design tokens, navigation, content, theming, accessibility baseline | AI-UXD | `ux/`, `rules/design-system.md`, `rules/frontend-standards.md`, accessibility steering | `knowledge/aidlc-design-agent/`, enrichment of the product agent's personas and journeys, the `## Accessibility` rule, the `pdlc-a11y` sensor |
| Technology stack, architecture principles, module structure, C4 views, ADRs, data architecture, API standards, security and identity, integration, infrastructure, observability | AI-ADLC | Thirteen-plus technical rule files under `rules/`, `architecture/technical-environment.md`, the constraint register, the ADR register, `src/` scaffold | `knowledge/aidlc-architect-agent/`, `-developer-agent/`, `-devsecops-agent/`, `-operations-agent/`, `-pipeline-deploy-agent/`, `-compliance-agent/` (only when compliance content exists), `-aws-platform-agent/` (only when cloud specifics exist); the `## Security`, `## Architecture`, `## Domain Language`, `## Code Style`, `## Deployment` rules; six of the seven code-KB artifacts; most sensors |
| Bounded contexts, ubiquitous language, context relationships, team topology | AI-ADLC (context registry, strategic DDD, Team Topologies extension) | `rules/domain-context.md`, `rules/module-structure.md`, `CODEOWNERS`, per-team workspaces when chosen | `## Domain Language`, `aidlc-shared/` domain context, the architect agent's context map, the `pdlc-domain-context`, `pdlc-domain-purity`, `pdlc-module-boundary` sensors |
| Testing posture and coverage expectations | AI-ADLC quality attributes — **or AI-TGE when it is active** | `rules/testing-strategy.md` (owned by AI-TGE when active) | `## Testing Posture` rule, `knowledge/aidlc-quality-agent/`, the `pdlc-test-coverage` sensor |
| Workspace mechanics: CI/CD wiring, contributing and team agreements, the source scaffold, the discovery manifest | AI-DWG itself | `info/CICD_GUIDE.md`, `TEAM_AGREEMENTS.md`, `.governance/workspace-manifest.yaml` | `## Way of Working` and `## Deployment` contributions, the `code-structure` code-KB artifact |

> **The one-line provenance rule.** Product decisions come from AI-POLC, experience decisions from AI-UXD, architecture and technology decisions from AI-ADLC, workspace mechanics from AI-DWG, and testing posture from AI-ADLC unless AI-TGE owns it. AI-DWG's whole contribution is routing and rendering.

---

## 4. The Hinge: AI-DWG and the Build-Method Switch

Every generated workspace carries a machine-readable **discovery manifest** at `.governance/workspace-manifest.yaml`. Downstream consumers read it by semantic role instead of hardcoding paths. Two of its fields decide everything in this document:

```yaml
platformTargets: [kiro, claude-code]   # the HARNESS — decides whether hooks exist, and in what format
buildProfile: aidlc                     # the BUILD METHOD — decides whether the aidlc/ surface and sensors exist
```

| `buildProfile` value | Meaning | Extra surface emitted |
|---|---|---|
| `aidlc` | AI-DLC v2 is the build engine | The full `aidlc/` tree, the sensor **plugin** (manifests + `.ts` workers + `adds.sensors` contributions), bootstrap record |
| `spec-driven-kiro` | Kiro's native spec workflow | None — the workspace steering *is* the surface |
| `spec-driven-speckit` | GitHub Spec Kit | A single constitution file that points back at `rules/` |
| `freestyle` | Free-form AI-assisted build | None — a rules document only |
| `manual` | No AI build harness | None |

The build method is **asked explicitly on first generation and confirmed on every regeneration** — it can add or remove a whole output tree, so it is never inferred silently. The workspace core (`rules/`, `backlog/`, `architecture/`, `ux/`, `info/`) is byte-identical across all five values. Only the conditional surface differs.

```mermaid
flowchart TD
    Q["Config Gate:<br/>platform targets · depth · companions ·<br/>workspace topology · build method"] --> M{"buildProfile?"}
    M -->|"aidlc"| E["aidlc/ emitter — six steps in order"]
    M -->|"spec-driven-speckit"| SK["constitution file<br/>(references rules/, never copies)"]
    M -->|"spec-driven-kiro · freestyle · manual"| N["no extra surface"]
    E --> S0["0 · split each rule file<br/>into RULES vs KNOWLEDGE"]
    S0 --> S1["1 · behavioural rules<br/>memory/team.md · memory/project.md<br/>memory/phases/*.md<br/>+ emission record"]
    S1 --> S2["2 · per-agent knowledge<br/>knowledge/agent/ — only where content exists"]
    S2 --> S3["3 · narrative documents<br/>knowledge/documents/"]
    S3 --> S4["4 · code knowledge base<br/>codekb/repo/ — greenfield + AP present only"]
    S4 --> S5["5 · sensor plugin<br/>manifests + .ts workers + adds.sensors"]
    S5 --> S6["6 · bootstrap record (emits LAST)<br/>.governance/aidlc-bootstrap.yaml<br/>+ the classic-scope start instruction"]

    classDef g fill:#fff3e0,stroke:#e65100
    class E,S0,S1,S2,S3,S4,S5,S6 g
```

**Why step 6 runs last.** The bootstrap record's `seeded:` block records what was *actually* written. If the code knowledge base self-skipped because the project is brownfield, the record must say `codekb: false` — which is only knowable after step 4 ran.

---

## 5. The Seeding Points: Exactly Where PDLC Writes Into AI-DLC

This is the answer to "where is the seeding point, and how does data get there". AI-DLC v2 reads a fixed tree under `aidlc/spaces/<space>/` plus the sensors contributed by installed **plugins** under the harness's platform folder. AI-DWG writes into that tree at fixed paths, in AI-DLC's own format, and records what it did in a hand-over note AI-DLC itself never reads.

```
{dev-workspace}/
├── .governance/
│   ├── workspace-manifest.yaml          ← buildProfile: aidlc   (the switch)
│   ├── aidlc-bootstrap.yaml             ← hand-over note: read by humans, AI-GCE, AI-TGE — NOT by AI-DLC
│   ├── aidlc-seeded-memory.yaml         ← emission record: hash of every seeded section (for safe re-derivation)
│   └── (AIDLC_SENSOR_WIRING.md retired 2026-09-14 — binding is now a plugin contribution)
├── {plugin-root}/                       ← the sensor plugin (the ONLY tool-scoped part)
│   ├── .aidlc-plugin/plugin.json         ← contributes: overlays + sensors + tools
│   ├── sensors/aidlc-pdlc-*.md           ← the sensor manifests
│   ├── tools/aidlc-sensor-pdlc-*.ts      ← the deterministic workers the sensors invoke
│   └── contributions/<phase>/<stage>.md  ← adds.sensors — binds each sensor to its stage
├── rules/                               ← canonical steering — the single source every seed derives from
├── info/vision.md · architecture/technical-environment.md · ux/ui-implementation-spec.md · backlog/
└── aidlc/spaces/<space>/
    ├── memory/
    │   ├── team.md                      ← practices that outlive the project (always all five sections)
    │   ├── project.md                   ← this project's specialisation
    │   └── phases/{ideation,inception,construction,operation}.md   ← exactly four, fixed names
    ├── knowledge/
    │   ├── aidlc-shared/ · aidlc-product-agent/ · aidlc-architect-agent/ · … (a directory only where content exists)
    │   └── documents/                   ← the full AP, PBP, UXP originals (user-owned after placement)
    ├── codekb/<repo>/                   ← 7 of 9 artifacts, greenfield only
    └── intents/<record>/                ← AI-DLC's OWN per-work-item build state (PDLC reads, never writes)
```

### 5.1 Behavioural rules — `memory/`

AI-DLC resolves rules through a **strictly additive** five-layer chain: organisation → team → project → phase → stage. Nothing is overridden; every applicable rule reaches the agent's context. PDLC writes the team, project and phase layers and **never** the organisation layer.

```mermaid
flowchart LR
    ORG["org<br/>memory/org.md<br/>AI-DLC supplies —<br/>PDLC NEVER writes"]:::never
    TEAM["team<br/>memory/team.md<br/>Way of Working · Code Style ·<br/>Testing Posture · Deployment ·<br/>Walking Skeleton"]:::pdlc
    PROJ["project<br/>memory/project.md<br/>Security · Architecture ·<br/>Accessibility · Domain Language"]:::pdlc
    PH["phase<br/>memory/phases/*.md<br/>inception · construction · operation<br/>(ideation emitted with a stated reason)"]:::pdlc
    ST["stage<br/>(AI-DLC's own)"]:::never
    ORG --> TEAM --> PROJ --> PH --> ST
    classDef pdlc fill:#e8f5e9,stroke:#2e7d32
    classDef never fill:#eceff1,stroke:#607d8b
```

Three disciplines make this safe:

- **Additive, not overriding.** Because an inherited rule cannot be suppressed, PDLC writes only what is genuinely this project's and never restates a framework default; AI-DLC flags overlapping headings as possible contradictions.
- **Every rule file carries a pairing.** The front-matter declares `pairing: aidlc-pdlc-<id>` (the sensor that verifies it) or `pairing: feedforward-only` (the honest admission that no automated check exists). AI-DLC's health check reports an unpaired rule as a coverage gap, so PDLC always declares one.
- **`team.md` is emitted as a complete five-section unit** even when a section is thin, with an inert `<!-- affirm: … -->` marker where content is partial. That structural parity is what lets AI-DLC's Practices Discovery stage (2.2) fast-affirm instead of interviewing the team from scratch — and it is safe whether that stage appends, overwrites, or replaces section by section.

### 5.2 The rules-versus-knowledge split

A single rule file such as `rules/security-rules.md` carries both binding constraints and explanatory prose. AI-DLC wants those in different places, so the emitter splits every rule file **once** and routes each half.

```mermaid
flowchart LR
    SRC["rules/security-rules.md<br/>(canonical steering)"] --> SPLIT{"statement by statement:<br/>checkable or informative?"}
    SPLIT -->|"MUST / MUST NOT / NEVER"| MEM["memory/project.md<br/>Security section<br/>'All endpoints MUST validate<br/>the Authorization header'"]
    SPLIT -->|"prose · tables · rationale · 'should'"| KN["knowledge/aidlc-devsecops-agent/<br/>'OAuth 2.0 with PKCE,<br/>tokens rotate every 15 minutes'"]
    SPLIT -->|"unclear"| KN
    classDef m fill:#e8f5e9,stroke:#2e7d32
    classDef k fill:#e3f2fd,stroke:#1565c0
    class MEM m
    class KN k
```

The tie-breaker is deliberate: if an agent or a sensor could pass or fail against it, it is a rule; if it explains how something works, it is knowledge; when unclear it defaults to knowledge, because a rule mis-filed as knowledge under-constrains visibly, while knowledge mis-filed as a rule creates a false binary check. Soft guidance ("should", "consider") never becomes a memory rule.

### 5.3 Per-agent knowledge — the routing is the contract

AI-DLC loads any Markdown file placed in an agent's knowledge directory; the binding decision is *which directory*, not the filename. A directory is created **only when there is content for it**, because an empty directory would be indistinguishable from AI-DLC's own empty-at-bootstrap state.

| Agent directory | Receives | From |
|---|---|---|
| `aidlc-shared/` | Project identity, domain context, naming conventions, git workflow | AI-ADLC + AI-DWG |
| `aidlc-product-agent/` | Vision, roadmap, personas, journeys, epics, stories, scope and risks | AI-POLC + AI-UXD |
| `aidlc-architect-agent/` | Technology stack, principles, module structure, C4 views, ADRs, data and integration — **each element marked locked or delegated** | AI-ADLC |
| `aidlc-developer-agent/` | API standards, database conventions, error handling | AI-ADLC |
| `aidlc-design-agent/` | Design system, tokens, frontend standards, accessibility, navigation, content, theming | AI-UXD |
| `aidlc-quality-agent/` | Testing strategy, coverage expectations, performance standards | AI-ADLC, or AI-TGE when active |
| `aidlc-devsecops-agent/` | Security architecture, authentication and authorisation model | AI-ADLC |
| `aidlc-operations-agent/` | Observability and logging standards | AI-ADLC |
| `aidlc-pipeline-deploy-agent/` | CI/CD standards, deployment gates | AI-ADLC + AI-DWG |
| `aidlc-delivery-agent/` | Definition of done, definition of ready, planning cadence | AI-POLC |
| `aidlc-compliance-agent/` | Data classification, regulatory requirements | AI-ADLC — only when such content exists |
| `aidlc-aws-platform-agent/` | Cloud account structure, service constraints | AI-ADLC — only when such content exists |

### 5.4 Design authority: which decisions AI-DLC may revisit

AI-DLC's Inception phase runs Domain Design (stage 2.6) and Contract Design (stage 2.8) over ground AI-ADLC already decided. Without a signal, the engine cannot tell a settled decision from one it is welcome to refine. PDLC therefore marks every Architecture-Package-derived element in two places:

- **The policy**, once, under `memory/project.md → ## Architecture`: a locked decision is to be affirmed and designed within; a delegated decision may be refined *within a stated boundary*, with the choice recorded; an unworkable locked decision is raised at the stage gate, not designed around.
- **The per-element marks**, beside the decisions they qualify in the architect agent's knowledge: `ARCH-003 REST versioning: URI path — locked`, or `ARCH-007 Persistence technology: PostgreSQL — delegated · boundary: the persistence library and access pattern may change; the persistence boundary (which context owns which entity) may not.`

A delegation is a sentence, never a boolean: an element marked delegated with no boundary statement is a generation error AI-DWG reports rather than emits, because an unbounded delegation tells the engine it may do anything. This marking is **feedforward** — a request the engine's model reads, not an enforcement. Whether the engine actually re-decided a locked element is detected separately, by AI-GCE comparing the engine's own Domain Design and Contract Design outputs against locked elements (section 7.5).

### 5.5 Code knowledge base — greenfield only, and two artifacts never fabricated

On a greenfield project with an Architecture Package present, AI-DWG seeds seven of AI-DLC's nine code-knowledge-base artifacts so the engine starts from a real picture of the intended system: `business-overview`, `architecture` (C4 context and container), `code-structure`, `component-inventory` (C4 component level), `technology-stack`, `dependencies`, `api-documentation`. Every seeded file carries provenance naming the AI-ADLC document it was reshaped from, so a later real scan can be told apart from a designed artifact in the same directory.

Two artifacts are **never** seeded: `code-quality-assessment` and `reverse-engineering-timestamp`. Both record facts about a scan that has not happened; a fabricated timestamp could make AI-DLC skip the Reverse Engineering stage it actually needs. On brownfield nothing is seeded and that stage runs against the real code.

### 5.6 The scope recommendation and the start instruction

AI-DLC decides which of its 33 stages run through a **scope**. PDLC never authors a custom scope (stage membership is declared on AI-DLC's side, so an outside-authored scope contains zero stages). It recommends AI-DLC's stock **`classic`** scope in the bootstrap record and puts one line in the workspace onboarding text:

> Start AI-DLC with `/aidlc --scope classic`. Ideation is skipped because the product design already exists.

`classic` runs 26 of 33 stages and skips exactly the seven Ideation stages — the ones the chain already completed:

| AI-DLC Ideation stage (skipped by `classic`) | Already done upstream by |
|---|---|
| 1.1 Intent Capture and Framing | AI-ILC idea brief, AI-PILC charter |
| 1.2 Market Research | AI-ILC evaluation, AI-PILC business case |
| 1.3 Feasibility and Constraints | AI-PILC feasibility, AI-ADLC constraint register |
| 1.4 Scope Definition | AI-PILC scope, AI-POLC scope and risks |
| 1.5 Team Formation | AI-PILC resourcing, AI-ADLC Team Topologies (when modelled) |
| 1.6 Rough Mockups | AI-UXD wireframes and flows |
| 1.7 Approval and Handoff | AI-PPM authorisation, the chain's own gates |

### 5.7 What is never written

| Never written by PDLC | Reason |
|---|---|
| `memory/org.md` | AI-DLC supplies organisation-level defaults; writing it collides with framework territory |
| `knowledge/documentkb/` | AI-DLC's cataloguing tool writes this transactionally with an index; hand-writing corrupts it. PDLC places source documents in `knowledge/documents/` and the team runs the catalogue command once |
| The two code-KB scan artifacts | See 5.5 |
| AI-DLC's stage files | The sensor binding is *declared* as `adds.sensors` in a plugin contribution; **AI-DLC's own `plugin sync` applies it** — no human edit; AI-GCE verifies the composition landed |
| `aidlc/spaces/<space>/intents/…` | The engine's own per-work-item records — read for progress and learnings, never edited |
| A dated learning entry in any memory file | Those are AI-DLC's learning-loop appends; PDLC recognises and preserves them, never authors them |

### 5.8 The bootstrap record — the hand-over note between PDLC engines

`.governance/aidlc-bootstrap.yaml` is written last and read by three parties: the human, AI-GCE and AI-TGE. It records the recommended scope and depth, `project_type` (greenfield or brownfield), the per-package completeness of the chain (which of AI-ILC, AI-PILC, AI-POLC, AI-UXD, AI-ADLC actually produced input), what was seeded, and two waivers (was every expected upstream present; did any enforcement fall back to advisory). Two of its fields share names and mean different things, so both are recorded:

| Field | Controls | Chosen by |
|---|---|---|
| `recommended_test_strategy` | AI-DLC's **test volume** (tests per requirement or component) | AI-TGE's advice when active, else inherited from the recommended depth |
| `tge_governance_depth` | AI-TGE's **own** engine depth (how much detail it produces, which of its twelve stages run) | Auto-scored from five complexity factors; carries no volume commitment |

A team can legitimately want AI-TGE Comprehensive with AI-DLC Minimal. In any workspace running both, the labels are kept distinct: *test-governance depth* versus *test volume strategy*.

---

## 6. What AI-DLC Then Does With It

AI-DLC v2 runs five phases and 33 stages, orchestrated by a conductor that delegates to fourteen agents (eleven domain experts, two review-only, one composer). Each stage ends at a human approval gate; each phase boundary passes a verification gate; a compiler resolves every rule and sensor once at workflow start. The engine's own doctrine is the right frame for the whole seam: **deterministic bookkeeping is machine-owned, judgement is the model's, decisions are the human's.**

```mermaid
flowchart LR
    P0["0 · Initialization<br/>0.1–0.3<br/>scaffold · detect · state"]:::auto
    P1["1 · Ideation<br/>1.1–1.7<br/>SKIPPED under classic —<br/>done by PDLC"]:::skip
    P2["2 · Inception<br/>2.1–2.9<br/>reverse-eng · practices ·<br/>requirements · stories · mockups ·<br/>domain design · units ·<br/>contract design · delivery plan"]:::run
    P3["3 · Construction<br/>3.1–3.7<br/>bolt by bolt: functional design →<br/>NFR → infra → code generation<br/>then build-and-test · CI pipeline"]:::run
    P4["4 · Operation<br/>4.1–4.7<br/>deploy · observe ·<br/>incident · validate · feedback"]:::run
    P0 --> P1 --> P2 --> P3 --> P4
    P4 -.->|"feedback loop"| P1
    classDef auto fill:#f3e5f5,stroke:#9c27b0
    classDef skip fill:#eceff1,stroke:#607d8b
    classDef run fill:#fff3e0,stroke:#e65100
```

What the seed changes inside those phases:

| AI-DLC moment | Without PDLC | With the PDLC seed |
|---|---|---|
| 2.1 Reverse Engineering | Scans real code (brownfield) or has nothing (greenfield) | Greenfield: the seeded code KB gives the engine the intended system; brownfield: unchanged, the real scan runs |
| 2.2 Practices Discovery | Interviews the team | Finds a complete `team.md` and fast-affirms it |
| 2.3 Requirements Analysis · 2.4 User Stories | Elicits from scratch | Reads the product agent's vision, epics and elaborated stories with Given/When/Then acceptance criteria carried verbatim |
| 2.5 Refined Mockups | Designs | Reads the design agent's system, tokens and flows |
| 2.6 Domain Design · 2.8 Contract Design | Re-derives | Affirms locked elements, refines delegated ones within their boundary |
| 2.7 Units · 2.9 Delivery Planning | Plans | Plans against a backlog that already carries bounded context and owning team per epic |
| Construction stages | Applies org defaults | Applies the seeded project rules and phase rules; the PDLC sensors fire on write or at the gate |
| Every approval gate | Learning loop captures corrections | The same — and those dated entries are what PDLC later harvests (section 8) |

---

## 7. Governing the Development Cycle Inside AI-DLC

AI-DWG provisions AI-GCE and AI-TGE into the generated workspace as inert companions under `.governance/engine/`; the development team activates them on their first session. From then on they run **alongside** AI-DLC, never as stages you pass through.

### 7.1 The posture: register the finding, let the work proceed

AI-GCE's default behaviour for every check — architecture, naming, API contracts, module boundaries, data governance, domain context, logging, session discipline, role isolation, phase gates — is to **record a timestamped compliance event and surface it**, not to halt anything. When everything passes it is silent. The single exception is the pre-write block for **secrets and personal data**, and even that is opt-in: it exists because a secret written to disk can be committed, pushed and mirrored irreversibly before any later check reacts.

### 7.2 Two independent axes decide what enforcement you get

| Axis | Manifest field | Decides |
|---|---|---|
| **Harness** (the shell the agent runs in) | `platformTargets` | Whether **hooks** exist, and in what format — full lifecycle on Kiro and Claude Code, rules-only on Cursor and Codex, none on generic |
| **Build method** | `buildProfile` | Whether **AI-DLC sensors** exist — they exist when and only when the value is `aidlc`, on any harness |

A workspace on a hook-capable harness *and* AI-DLC gets both. A generic harness on AI-DLC still gets sensors, because sensors are portable. The two never collapse into one field.

### 7.3 The user picks the strength; the engine picks the mechanism

At setup, AI-GCE records an **enforcement strength** — `warn` (default) or `block` — for the security-class checks only: secrets and personal data, authentication presence, injection patterns, and migration rollback safety. It is asked only where the answer can be honoured. The strength never turns a check off; it changes only what happens on a violation. A single resolution point then turns strength into a **mechanism**, reaching for a sensor first and a hook only where the exposure between a bad write and the next gate is genuinely unacceptable.

```mermaid
flowchart TD
    IN["strength (warn | block) ·<br/>buildProfile · harness ·<br/>rule class · fire moment"] --> Q1{"buildProfile = aidlc?"}
    Q1 -->|"yes"| Q2{"strength?"}
    Q2 -->|"warn"| S1["advisory SENSOR<br/>(write-fired) — or a prose rule<br/>if not machine-checkable"]
    Q2 -->|"block"| Q3{"is the write-to-gate<br/>exposure unacceptable?"}
    Q3 -->|"no — auth presence,<br/>injection, migration rollback"| S2["GATE-FIRED SENSOR<br/>default_severity: blocking —<br/>the phase gate stays shut"]
    Q3 -->|"yes — secrets / PII only"| S3["BLOCKING PRE-WRITE HOOK<br/>(the one genuine hook)"]
    Q1 -->|"no"| Q4{"strength?"}
    Q4 -->|"warn"| H1["advisory hook — or prose"]
    Q4 -->|"block"| H2["blocking hook where the harness<br/>supports it, else a CI/CD backstop"]
    classDef s fill:#e8f5e9,stroke:#2e7d32
    classDef h fill:#fff3e0,stroke:#e65100
    class S1,S2,S3 s
    class H1,H2 h
```

Judgement-based rules (session discipline, role isolation, sprint governance, phase gates, team topology) cannot be a sensor at all; under AI-DLC they become prose rules in `memory/` and remain enforced by AI-GCE's on-demand process agents at the relevant milestone.

### 7.4 When each mechanism fires

```mermaid
sequenceDiagram
    participant Dev as Developer / AI-DLC agent
    participant Hook as AI-GCE pre-write hook
    participant Eng as AI-DLC engine
    participant Sens as PDLC sensors
    participant Gate as AI-DLC approval gate
    participant GCE as AI-GCE (continuous)
    participant Log as Compliance log + drift register

    Dev->>Hook: about to write a file
    Hook-->>Dev: BLOCK only if secret/PII and strength=block (else advisory)
    Dev->>Eng: write lands
    Eng->>Sens: write-fired sensors run (architecture, API, boundaries, domain, data, a11y, coverage)
    Sens-->>Eng: pass/fail row in AI-DLC's audit shard (advisory)
    Eng->>Gate: stage complete — gate opens?
    Gate->>Sens: gate-fired sensors run (auth presence, migration safety, guardrail freshness)
    Sens-->>Gate: a failing blocking gate-fired sensor keeps the gate shut
    Gate-->>Dev: human approves / requests changes
    GCE->>Eng: read sensor outcomes (never re-run)
    GCE->>Log: persist derived CHECK events, source: aidlc-sensor
    GCE->>GCE: session-end / on-demand / PR-pipeline drift scan vs the design baseline
    GCE->>Log: drift entries + coverage report (what was and was not measured)
```

### 7.5 What AI-GCE keeps, changes and adds under AI-DLC

| Concern | Under AI-DLC |
|---|---|
| Sensor-convertible checks | Rendered as AI-DLC sensors, not platform hooks |
| Secrets / personal data | Stays a pre-write hook (blocking when opted in, advisory otherwise) |
| Non-file-level rules | Prose rules in `memory/` + on-demand process agents |
| Compliance log, score, four-band rating, trend, dashboard, drift register, brownfield baseline, exception workflow, process agents | **Kept in full.** AI-DLC's audit is per work item, has no aggregation layer, and its shards live with the intent; AI-GCE's spine is continuous, aggregated and permanent |
| A check that runs as a sensor | **Read and persist, do not re-run.** AI-GCE reads AI-DLC's outcome and writes one derived `CHECK` event tagged `source: aidlc-sensor`; re-running would double-count |
| Progressive three-tier gating (Day 0 → Sprint 2+ → Pre-Release) | **Gating suspended** — AI-DLC owns lifecycle cadence and two engines holding different bars would fight. **Assessment retained** — the coverage percentage and band are still computed and reported |
| Sensor wiring | **Verified.** A manifest no stage imports never fires, silently. AI-GCE reads the **target stage's own frontmatter** (current state), corroborates against the plugin's ownership sidecar, reads the compose drops log, and reports every emitted-but-unbound manifest as a finding |
| Drift detection scope | The three-writer rules-and-knowledge surface (`memory/*`, engine rule files) is **excluded** — it is meant to evolve. The engine's **single-writer design outputs** (Domain Design's `components` and `decisions`, Contract Design's `contract-summary`) are compared **only against locked elements**; absent reads `not-applicable`, unparseable reads `unmeasurable`, never `pass`; and AI-GCE writes nothing into the tree |
| No enforcement mechanism at all (`docs-only`) | Raised as a **hard finding** with a named owner, rationale and expiry required to acknowledge it — documentation-only governance is legitimate, arriving there without a decision is not |

### 7.6 Drift: measuring the build against the design baseline

AI-GCE is the family's sole drift detector. It reads the baseline AI-DWG generated (every governed element with its `locked` flag), measures reality, classifies each divergence **HARD** (a locked element — blocks the gate) or **ADVISORY** (informs), tags it with a domain (`architecture`, `data`, `infrastructure`, `ux`, `product`) for routing, and logs it. Most measuring is done by small read-only scripts, so two scans of an unchanged workspace produce identical registers. Every scan also writes a **coverage report** naming what it could *not* measure — a scan that found nothing and a scan that could measure nothing are no longer the same silence. What happens to a drift entry next is the intake loop in section 8.3.

### 7.7 AI-TGE: did we test what we designed?

AI-TGE answers one question — *do tests exist for what was designed, and which missing test matters most?* — and never writes or runs a test. Its **strategy** phase derives a register of tests that must exist from two sources: the Architecture Package's specific commitments (an API contract, a security decision, an integration) and a universal baseline that applies to any project (every endpoint needs contract and error tests, every auth flow needs rejection tests, and so on). Baseline never replaces architecture-derived requirements; it only adds. Its **observation** phase then runs continuously against the build.

Under AI-DLC, AI-TGE:

- Resolves the **build state** through the manifest (`files.buildState` → `aidlc/spaces/<space>/intents/<record>/`), user stories from `…/inception/user-stories/`, and non-functional requirements from `…/inception/requirements-analysis/`, using AI-DLC's Construction stage vocabulary (`functional-design`, `nfr-requirements`, `nfr-design`, `infrastructure-design`, `code-generation`, `build-and-test`, `ci-pipeline`) to know how far each unit got.
- **Discloses degradation** in all three places a reader looks (coverage report, state file, session report) whenever a declared input did not resolve — an *unknown* fidelity is always read as *degraded*, and "the location was empty" is never conflated with "the location could not be found".
- Owns the one **`pdlc-test-coverage`** sensor, writes coverage MUST statements into `## Testing Posture`, and writes its strategy as the quality agent's knowledge.
- **Reads and persists** AI-DLC's own traceability sensor outcome into its register rather than re-computing it, while keeping the register under every build method (AI-DLC's traceability covers stage-to-artifact lineage; AI-TGE's covers architectural-commitment-to-test coverage — different questions, separate ID schemes).
- Re-derives when the Architecture Package changes (proposing additions, deprecations and review flags — never auto-applying), and re-scores technical debt as coverage moves.

---

## 8. Feedback: How PDLC Learns From AI-DLC — and Pushes Back Down

The one-way boundary does not mean silence in the upward direction. It means the upward direction is a **read**: PDLC engines read the development workspace and record what they find in their own artifacts; nothing in the development workspace edits a design artifact. Seven channels carry information back, and three mechanisms carry the resulting corrections forward again.

```mermaid
flowchart TB
    subgraph DEV["Development workspace"]
        ST["AI-DLC per-intent build state<br/>completions · blockers · velocity"]
        MEM["memory/project.md · team.md<br/>dated learning-loop entries"]
        AUD["AI-DLC audit shards<br/>sensor outcomes"]
        CODE["the code"]
        SPINE_D["management_framework/<br/>decisions · changes · issues ·<br/>lessons · actions · assumptions"]
        RT["runtime / analytics /<br/>support signals"]
    end

    subgraph READERS["PDLC readers (read-only, by contract)"]
        POLC["AI-POLC Stage 15<br/>accept / reject · blockers ·<br/>velocity · measured outcomes"]
        UXD["AI-UXD feedback intake<br/>accessibility · usability ·<br/>behaviour · requests"]
        TGE["AI-TGE observation<br/>coverage register"]
        GCE["AI-GCE<br/>read-and-persist · drift scan ·<br/>learnings harvest"]
        DWG["AI-DWG spine return<br/>append-only"]
    end

    subgraph DECIDE["Decisions (humans, in the design workspace)"]
        ADLC["AI-ADLC / AI-POLC / AI-UXD<br/>intake digest:<br/>Conform · Amend · Waive · Retire<br/>promote / decline a learning"]
    end

    subgraph DOWN["Corrections pushed back down"]
        BASE["AI-DWG re-baseline<br/>(Mode 2 reconcile)"]
        SYNC["guardrail sync (CI)<br/>+ memory re-derivation"]
        RED["AI-GCE / AI-TGE re-derive"]
    end

    ST --> POLC
    ST --> TGE
    RT --> UXD
    AUD --> GCE
    CODE --> GCE
    MEM --> GCE
    SPINE_D --> DWG
    GCE -->|"drift entries, routed by domain"| ADLC
    GCE -->|"learning candidates"| ADLC
    POLC -->|"reprioritise · revise backlog"| ADLC
    UXD -->|"revise UXP"| ADLC
    ADLC --> BASE --> SYNC --> RED
    RED -.-> DEV

    classDef dev fill:#fff3e0,stroke:#e65100
    classDef rd fill:#e8f5e9,stroke:#2e7d32
    classDef dc fill:#e3f2fd,stroke:#1565c0
    classDef dn fill:#f3e5f5,stroke:#6a1b9a
    class ST,MEM,AUD,CODE,SPINE_D,RT dev
    class POLC,UXD,TGE,GCE,DWG rd
    class ADLC dc
    class BASE,SYNC,RED dn
```

### 8.1 Build progress and acceptance → AI-POLC

The product owner's acceptance stage reads AI-DLC's progress **by contract**: it resolves `buildProfile` from the manifest and reads the per-intent build state AI-DLC keeps, never a hardcoded folder. Each completion, blocker and velocity fact is mapped to an epic by its identifier. The owner then accepts or rejects each increment against the definition of done, processes blockers (remove, escalate, reprioritise around, or accept the delay), updates traceability and release progress, and records measured outcomes for epics that reached their evaluation date. If the declared build-state location does not resolve, the stage says so — with the substitute used and what is therefore unmeasured — rather than presenting a partial read as current.

What flows in the other direction is equally explicit: prioritised epics and their order reach AI-DLC through the backlog files and the prioritisation register; definition of ready and done, acceptance-criteria format and refinement cadence reach it through the steering AI-DWG encoded. AI-POLC defines *when* to split an epic (it crosses a bounded context, it has too many criteria); AI-DLC defines *how*.

### 8.2 Runtime and usability signals → AI-UXD

AI-UXD's validation stage defines an intake channel for post-implementation signals — accessibility violations (from automated testing or AI-TGE), usability metrics, behavioural patterns, user feedback. Each is categorised, severity-assessed, and either absorbed into a UXP revision (logged as a change) or deferred to the next cycle; AI-POLC is signalled when a change affects stories or priorities.

### 8.3 Drift → the intake loop

When the code diverges from an approved element without acknowledgement, the loop is a **pull, brokered by address, reconciled through the baseline**:

```mermaid
sequenceDiagram
    participant GCE as AI-GCE (detector)
    participant REG as Drift register
    participant FLO as AI-FLO (router)
    participant PKG as Owning package (AI-ADLC / AI-POLC / AI-UXD)
    participant DWG as AI-DWG (re-baseliner)

    GCE->>REG: log DRF-nnn (HARD/ADVISORY, domain tag, pinned to baseline vN)
    PKG->>FLO: any drift for me?
    FLO-->>PKG: address only — the register entry DRF-nnn
    PKG->>REG: read the drift body (read-only)
    PKG->>PKG: digest → Conform / Amend (+ADR) / Waive (owner + expiry) / Retire
    PKG-->>FLO: digest ready (own state file)
    DWG->>FLO: any digested drift ready?
    FLO-->>DWG: ready addresses
    DWG->>DWG: bake decisions into baseline vN+1
    GCE->>DWG: read vN+1, re-measure
    GCE->>REG: CLOSED / WAIVED / SELF-RESOLVED
```

One writer per artifact keeps the loop honest: AI-GCE writes the register, AI-FLO the routing log, each design package its own artifact, AI-DWG the baseline. A team that needs a locked element changed uses the **same** channel with `origin: request` instead of `origin: detection` — same dispositions, same digest, same escalation to the architecture board when a change would bind other teams.

### 8.4 AI-DLC's learning loop → harvested, decided, made durable

At every approval gate AI-DLC's learning loop lets the human tick corrections into `memory/project.md` or `memory/team.md` as **dated entries** (a leading `YYYY-MM-DD` on a list item, level-three heading or blockquote). Those files therefore have three writers — AI-DWG seeded them, AI-DLC appends, the team edits — which is exactly why PDLC excludes them from drift detection and treats them as a **harvest source, not a controlled surface**.

```mermaid
flowchart TD
    F["memory/project.md / team.md"] --> R{"partition each region"}
    R -->|"frozen heading + hash matches<br/>the emission record"| SEED["SEEDED — ours<br/>re-derivable from current rules/"]
    R -->|"frozen heading + hash differs"| DIV["DIVERGED — a named finding:<br/>member · heading · line delta<br/>preserved, NOT refreshed"]
    R -->|"leading ISO date"| DATED["DATED APPEND — AI-DLC's<br/>never edited, reordered or re-derived"]
    R -->|"custom marker block"| CUST["TEAM-OWNED<br/>never touched"]
    R -->|"none of the above"| UNK["UNRECOGNISED<br/>preserved verbatim + reported"]
    DATED --> H["harvest as a METHOD LEARNING<br/>(never a drift, never a violation)"]
    H --> RU["learnings roll-up<br/>keyed by member + heading + date + hash"]
    RU --> C{"recorded by 2+ members?"}
    C -->|"yes"| CAND["candidate — presented in the<br/>AI-ADLC / AI-POLC intake digest"]
    C -->|"no"| OBS["observed"]
    CAND --> HUMAN["human decides: promote / decline<br/>+ confirmed scope + durable home"]
    HUMAN --> HOME["durable home:<br/>canonical rule · contract policy · decision record<br/>(never left only in memory)"]
    classDef ours fill:#e8f5e9,stroke:#2e7d32
    classDef theirs fill:#fff3e0,stroke:#e65100
    classDef warn fill:#ffebee,stroke:#c62828
    class SEED,H,RU,CAND,HUMAN,HOME ours
    class DATED,CUST theirs
    class DIV,UNK warn
```

Four rules make the harvest trustworthy:

- **Nothing is written into the memory files** — not a marker, not a timestamp. "Which entries are new" is answered from the roll-up's own previous contents.
- **Zero recognised entries in a long-running workspace is reported as `format-unrecognised`, never `no-learnings`.** The two look identical in a count and mean opposite things; the first means AI-DLC's format moved and PDLC is reading past it.
- **Every pass records the AI-DLC contract version it assumed**, so when the format moves, earlier harvests can be re-read under the right assumption.
- **A count makes a candidate, never a rule.** Two teams agreeing is evidence for a human decision taken inside the normal architecture or product intake ceremony — not a majority vote by the teams the guardrails exist to constrain.

A promoted learning travels only as far as its confirmed scope: team-local stays in that team's memory; context-level reaches the owning team's rules and that context's glossary; seam-level becomes a contract policy reaching the producer and listed consumers only; program-level becomes a canonical guardrail pushed to every team; organisation-level is recorded as a hand-off, because `memory/org.md` is never written. **Durability equals enforcement:** a learning that matters becomes a canonical rule (with a paired sensor where mechanisable, verified as wired), a contract policy, or a recorded decision. Left only in a memory file, it depends on the file surviving and someone reading it.

### 8.5 Sensor and test outcomes → the permanent records

AI-GCE reads each AI-DLC sensor outcome and persists one derived compliance event (rule id, result, severity, timestamp, a pointer into the audit shard, `source: aidlc-sensor`) — never a copy of the payload and never a re-run. AI-TGE reads unit completions and AI-DLC's traceability outcome into its test register. Both engines keep their permanent, aggregated, git-committed records, which is what an auditor queries months after an intent was archived.

### 8.6 The governance spine → returned to the planning copy

A project has two copies of its management-framework spine: the planning-side one and the dev-workspace one. The dev-side packages append decisions, changes, issues, lessons, actions and assumptions where they are; AI-DWG **returns** those entries to the planning copy append-only, matched on their fully qualified, phase-prefixed identifiers (so nothing is renumbered), stamped with where they came from, and idempotently (a second run appends nothing). The planning copy thereby becomes the continuous record of the whole project rather than one that stops the day the workspace was generated.

### 8.7 Pushing corrections back down

| Mechanism | Trigger | What it does | What it never touches |
|---|---|---|---|
| **AI-DWG Mode 2 reconciliation** | An upstream artifact was revised (often because feedback reached AI-POLC, AI-UXD or AI-ADLC) | Proposes workspace changes with a diff, applies on approval, re-baselines to vN+1, emits a downstream signal listing the changed rule files | Team content outside the provenance markers; custom blocks; AI-DLC's dated entries |
| **Memory re-derivation** | Regeneration, or the guardrail-sync job | Re-derives only the seeded sections whose hash still matches the emission record; reports a hand-edited seeded section as a named finding — because that team is now building against a guardrail nobody upstream knows they are not following | Dated appends, custom blocks, unrecognised regions (byte-identical) |
| **Guardrail sync (multi-team sets)** | Every commit to the canonical rules in the control plane | Re-pushes the canonical portion to every team, stamps each with a content-hash version; a stale team is stopped at session start by a gate-fired sensor, while a never-synced team reads `unmeasurable: no-stamp` and is reported upward instead of blocked | Team-scoped custom rules |
| **AI-GCE / AI-TGE re-derivation** | The downstream signal (same session), a timestamp comparison (later session), or the user | Re-derives only the rules, hooks, sensors and register entries affected by the changed steering; logs a re-derivation event | The compliance score and tier (only an audit changes those) |

---

## 9. AI-GCE Versus AI-DLC's Own Sensors — The Detailed Comparison

The user-level question is "AI-DLC already has sensors, so what does AI-GCE add?" The honest answer needs both halves: what AI-DLC's sensor system is, and what the PDLC companions layer on top.

### 9.1 What AI-DLC ships (engine 2.8.1)

| Property | Value |
|---|---|
| Shipped sensors | **Six**, all `kind: deterministic` (the only accepted kind; model-evaluated sensors are rejected at parse time) |
| Gate-fired | `required-sections`, `claim-sources`, `upstream-coverage` |
| Write-fired | `traceability`, `linter`, `type-check` |
| Default severity | **`advisory` on all six** — none ships `blocking` |
| Blocking semantics | A **gate-fired** sensor declared `blocking` genuinely holds the gate (verified pass required; receipted override that autonomous mode cannot use). A **write-fired** sensor declared `blocking` **remains advisory** in this release, even though the manifest accepts the declaration |
| Binding | A manifest carries no stage-targeting field; each **stage** declares which sensors it imports; the compiler throws on an unknown id and **silently skips** a manifest whose filename lacks the `aidlc-` prefix or whose `id` does not match |
| Authoring | Hand-written or scaffolded by the learning loop; no derivation from a design |
| Output per fire | One audit row plus one detail record in the intent's shard |
| Review and change control caps | The implicit default scope (`classic`) caps reviewer enforcement to advisory and relaxes post-approval change control; strict review and attestation hold only on the scopes that leave those caps unset (`enterprise`, `feature`, `infra`, `mvp`, `refactor`, `security-patch` for review; `enterprise`, `infra`, `security-patch` for change control) |

That last row matters for anything you *claim* about enforcement: on the default path, AI-DLC's own review is advisory and an approved input that changes later is announced, not re-approved. PDLC does not claim guaranteed review enforcement on the default path either; it reports what is wired and what is not.

### 9.2 What PDLC adds — the sensors it emits

All PDLC sensors are deterministic and render from the same neutral intermediate that AI-GCE's hooks render from — the check logic is identical in either surface, only the delivery moment differs.

| Sensor id (`aidlc-pdlc-…`) | Checks | Owner | Fire moment |
|---|---|---|---|
| `architecture` | Import direction, forbidden dependencies (architecture conformance, `ARCH-*` rules) | AI-GCE | write |
| `api-contract` | Contract exists before the controller, endpoint and envelope conventions | AI-GCE | write |
| `module-boundary` | Only allowed cross-module references, layer direction inward (`MOD-*` rules) | AI-GCE | write |
| `data-classification` | Field-level sensitivity annotations and at-rest protection (fail-closed: an unclassified field is a violation) | AI-GCE | write |
| `domain-context` | Section headings and ubiquitous-language term usage (`DOM-*` rules) | AI-GCE | write |
| `domain-purity` | No infrastructure imports in the domain layer — a different check from `domain-context`; both are required | AI-GCE | write |
| `sensitive-data` | Secrets and personal data in code and logs — **paired with the pre-write hook** | AI-GCE | write |
| `auth-presence` | Every public endpoint carries an authentication guard (presence only; appropriateness stays a judgement) | AI-GCE | **gate** — blocking when strength is `block` |
| `injection-patterns` | Concatenated queries and commands, unvalidated request bodies, wildcard CORS origins | AI-GCE | **gate** — blocking when strength is `block` |
| `migration-safety` | Every migration declares a rollback; no destructive DDL without an expand predecessor | AI-GCE | **gate** — blocking when strength is `block` |
| `a11y` | The accessibility baseline from AI-UXD | AI-GCE | write |
| `test-coverage` | Coverage threshold | **AI-TGE** | write |
| `guardrail-freshness` | The team's local guardrail version equals the control plane's canonical version — **emitted only for a member of a multi-team set** | AI-GCE | **gate** — blocking |

Every sensor's `.ts` worker derives its file globs and per-language patterns from the workspace's own `tech-stack.md`; nothing is hardcoded to a project. The injection check is the one worker AI-GCE authored fresh — the other checks already existed in their owning generators and are re-expressed here rather than re-derived.

### 9.3 Side by side

| Dimension | AI-DLC native sensors | AI-GCE (with its sensors) | AI-TGE |
|---|---|---|---|
| **Nature** | One manifest = one deterministic check | A governance engine: two dozen rule-category generators derive several hundred project-specific rules from *your* steering, then render them as sensors, hooks or prose | A test-accountability engine: derives which tests must exist from the architecture and a universal baseline |
| **Derivation from your design** | None — authored individually | Automatic — reads technology stack, module structure, security, data, API, domain, phase | Automatic — reads the Architecture Package's commitments |
| **Breadth** | Document shape, provenance, lineage, lint, types | Fifteen-plus categories: security, architecture, API, naming, testing, CI/CD, session discipline, role isolation, data governance, domain context, team topology, module boundaries, scoring, phase gates, audit, observability | Contract, security, data-integrity, integration, business-logic, workflow, error-handling and configuration test obligations |
| **Fires on** | A file write inside a stage, or a gate | Pre-write (hook), write (sensor), gate (sensor), session end, on demand, and as a CI stage | Continuously during Observation; on Architecture Package change |
| **Stops a single write** | No | Only the opt-in secrets/PII hook | Never |
| **Holds a phase gate** | Yes, when gate-fired and blocking (none shipped that way) | Yes — auth presence, injection, migration safety, guardrail freshness, when strength is `block` | No |
| **Aggregation over time** | None — pass/fail per fire | Rolling score, four-band rating, trend, dashboard, dual overall-versus-new-code score | Coverage percentage, risk-scored gaps, debt scorecard, defect trend |
| **Baseline-versus-reality drift** | Its health check compares policy text between rule layers | The drift register measures the implementation against the design baseline | Architecture reconciliation proposes register changes |
| **Brownfield** | Treats every file equally | Baselines existing violations, enforces only new code | Maps existing tests, scores the gaps |
| **Progressive enforcement** | Binary on/off per stage import | Three tiers (assessment kept under AI-DLC, gating suspended) | Depth auto-scored from complexity |
| **Learning loop** | Native — a correction at a gate can become a sensor | Harvests AI-DLC's dated entries, presents candidates, promotes only on a human decision into a durable, enforced home | Re-derives on architecture change |
| **Audit record** | Per-intent shards, scoped to the intent's lifetime | Continuous JSONL compliance log, git-committed, queryable for years | Test register, observation log, coverage reports |
| **Human process agents** | None | Sixteen on-demand agents at governance moments (pre-PR checklist, segregation of duties, sprint governance, phase gates, drift scan, session end) | Two report-only agents (test governance, coverage review) plus lens agents |
| **Start-up validation** | Unknown sensor id fails workflow start | An unwired manifest is reported by verification, not assumed live | Degraded observation is disclosed, not hidden |
| **Framework-upgrade safety** | ⚠️ **Plugin-delivered sensors do NOT survive automatically** — engine replacement restores the stock stage graph, so `aidlc plugin sync` MUST be re-run after **every** AI-DLC upgrade or the PDLC sensors silently revert to unbound | Re-derivation preserves custom blocks; seeded memory is re-derived by hash | Register kept under every build method |

### 9.4 What each does that the other cannot

**Only AI-GCE:** automatic derivation from your architecture; breadth beyond file-content checks; a rolling compliance score and dashboard; periodic whole-workspace audits; brownfield baselining; the one pre-write block for the irreversible case; the drift register against the design baseline; the coverage report of what was *not* measured; human-triggered process agents; a permanent audit trail; the harvest-and-promote channel that turns a confirmed learning into an enforced rule.

**Only AI-DLC sensors:** native inline feedback inside the engine's own flow and audit; per-stage binding; compile-time failure on an unknown id; the learning loop that scaffolds a new sensor from a correction; upstream-coverage and claim-source provenance checks on the engine's own artifacts.

**Only AI-TGE:** a must-exist register derived from architectural commitments; risk-scored gaps that say which missing test matters most; a technical-debt scorecard; the disclosure discipline that separates "nothing to report" from "nothing measured". AI-DLC's Build-and-Test stage generates test *instructions* and can write test code; AI-TGE governs whether the *set* is sufficient.

```mermaid
flowchart TB
    subgraph L1["AI-DLC — inside the engine's flow"]
        A1["6 native sensors · gates · audit shards · learning loop"]
    end
    subgraph L2["PDLC sensors — native to the engine, derived from your design"]
        A2["13 deterministic manifests + .ts workers<br/>(12 always + 1 conditional),<br/>paired to memory rules, bound via adds.sensors"]
    end
    subgraph L3["AI-GCE — around the engine"]
        A3["derivation · score · tiers (assessment) · drift register ·<br/>coverage report · brownfield baseline · process agents ·<br/>permanent log · learnings harvest · the one pre-write hook"]
    end
    subgraph L4["AI-TGE — against the design"]
        A4["must-exist register · observation · risk-scored gaps ·<br/>debt scorecard · disclosed fidelity"]
    end
    L1 --- L2 --- L3 --- L4
    classDef e fill:#fff3e0,stroke:#e65100
    classDef p fill:#e8f5e9,stroke:#2e7d32
    class A1 e
    class A2,A3,A4 p
```

**Verdict:** complementary layers that coexist. They read the same canonical `rules/` AI-DWG wrote once (the same constraint is never duplicated across surfaces), own separate outputs, and cover different ground. A team building with AI-DLC gets the best result from all three at once.

---

## 10. How PDLC Makes Teams Apply Team Topologies, DDD and Bounded Contexts

Organisational and domain design are not left as advice in a slide deck. The family threads them through a **DEFINE → GENERATE → ENFORCE** relay so that a decision made by the architect becomes a partition of the backlog, a partition of the workspace, a rule the build agent reads, and a check the build is measured against.

```mermaid
flowchart LR
    subgraph DEF["DEFINE — AI-ADLC"]
        BC["Bounded contexts BC-*<br/>minted for EVERY project<br/>(context registry)"]
        SD["Strategic DDD (core when 2+ contexts):<br/>relationship map · anticorruption layers ·<br/>per-context glossaries"]
        TD["Tactical DDD extension (opt-in):<br/>aggregates · value objects ·<br/>domain events · repositories"]
        TT["Team Topologies extension:<br/>TEAM-* · SVC-* · team types ·<br/>interaction modes with owner + expiry ·<br/>cognitive-load budget"]
        DISC["Discovery techniques (opt-in):<br/>Event Storming · Domain Storytelling"]
    end
    subgraph GEN["GENERATE — AI-POLC · AI-UXD · AI-DWG"]
        EP["Epics carry Bounded Context<br/>+ Owning Team fields"]
        UXF["Flows / journeys / wireframes<br/>tagged BC-* and TEAM-*"]
        DC["rules/domain-context.md<br/>ubiquitous language · NEVER call it ·<br/>entity ownership · context map"]
        MS["rules/module-structure.md · src/<br/>CODEOWNERS"]
        WS["per-team workspaces + control plane<br/>TEAM_CHARTER · pinned contracts"]
        AI["aidlc/ seed: Domain Language rule ·<br/>aidlc-shared domain context ·<br/>architect-agent context map"]
    end
    subgraph ENF["ENFORCE — AI-GCE"]
        DOM["DOM-* glossary conformance ·<br/>DOM-05 domain-layer purity"]
        MOD["MOD-* module boundaries ·<br/>layer direction"]
        GTT["GOV-TT-001…011: one team per context ·<br/>contract-only coupling · cognitive load ·<br/>interaction-mode conformance and lapse ·<br/>guardrail freshness"]
        SEN["sensors: domain-context ·<br/>domain-purity · module-boundary"]
        RU["cross-workspace roll-up"]
    end
    DISC --> BC --> SD --> TT
    BC --> TD
    BC --> EP & UXF & DC & MS
    TT --> WS
    DC --> AI
    DC --> DOM
    MS --> MOD
    WS --> GTT --> RU
    DOM & MOD --> SEN
    classDef d fill:#e3f2fd,stroke:#1565c0
    classDef g fill:#f3e5f5,stroke:#6a1b9a
    classDef e fill:#e8f5e9,stroke:#2e7d32
    class BC,SD,TD,TT,DISC d
    class EP,UXF,DC,MS,WS,AI g
    class DOM,MOD,GTT,SEN,RU e
```

### 10.1 DEFINE — AI-ADLC mints the identities

- **Bounded contexts exist for every project.** At Container Design, AI-ADLC mints one `BC-{slug}` row per context into `context-registry.md`, named by domain responsibility, whether the project has one team or ten. Each row records whether it was *discovered* (from an Event Storming or Domain Storytelling pre-step) or *designed*. A single-container project still gets exactly one context. This identity is what everything downstream joins on.
- **Strategic DDD is core, not an extension, once two contexts exist.** The relationship between every integrating pair is named with one of the strategic patterns — Customer–Supplier, Conformist, Anticorruption Layer, Shared Kernel, Published Language, Separate Ways — as rule DDD-08 (the bounded-context relationship map). Every seam marked Anticorruption Layer produces its own artifact under rule DDD-07 (translation map, untranslated concepts, failure behaviour, owned by the protected downstream team), and a decision record. Rule DDD-13 requires exactly one glossary per context under `architecture/glossary/{BC-slug}.md`; a term used differently in two contexts is restated in each, never merged — one project-wide glossary would quietly reintroduce a shared kernel.
- **Tactical DDD is opt-in** for projects whose domains carry real invariants: rule DDD-01 (explicit aggregate consistency boundaries), DDD-04 (past-tense domain events with self-contained payloads), DDD-06 (value objects), DDD-10 (one repository per aggregate), DDD-11 (code uses the glossary's terms), DDD-12 (domain events separated from integration events with a public contract).
- **Discovery precedes structure.** The Event Storming extension models the domain as a timeline of events first — rule EVS-01 puts events before entities, EVS-02 puts a command behind every event, EVS-04 lets aggregates *emerge* from command–event clusters rather than being decided up front — and its candidate contexts reconcile with the containers. Domain Storytelling does the same from the narrative side.
- **Team Topologies is an extension with ten rules (`TT-01` to `TT-10`)** that loads automatically for a `multi-team` program profile and by opt-in otherwise: every team is exactly one of stream-aligned, platform, enabling or complicated-subsystem (TT-01); every context or service has exactly one owning stream-aligned team (TT-02); every team-to-team dependency names its interaction mode — collaboration, X-as-a-Service or facilitating (TT-03); every team has a cognitive-load budget its owned contexts must fit (TT-04); platform teams expose self-serve capabilities (TT-05); team boundaries mirror the fracture planes, mismatches are flagged as inverse-Conway moves (TT-06, TT-08); enabling teams are temporary with an observable exit condition recorded in an Enabling Engagement Register (TT-07); stream-aligned teams deploy independently (TT-09); and every team publishes the contracts at its seams as its "team API" (TT-10). A `collaboration` or `facilitating` mode is recorded like a waiver — a named **mode owner**, a comparable **expiry date**, and an **intended end state** (X-as-a-Service, facilitating, or merge); a mode missing any of the three is invalid, not merely undocumented.

### 10.2 GENERATE — the identity partitions everything downstream

- **AI-POLC** promotes `Bounded Context` and `Owning Team` to first-class fields on every epic, derives a team-epic distribution, a domain topology map (core / supporting / generic classification, event fan-out, cross-team seams), and a capacity matrix. It reads team *types* from the topology map: a platform team's epics name a consuming team as their customer and measure adoption; an enabling team has no backlog and is deliberately excluded from utilisation figures (a `0%` for a team that is doing exactly its job would be a confident, wrong statement). Epics that cross a bounded context are a split trigger.
- **AI-UXD** tags flows, journeys and wireframes with `BC-*` and, where team data exists, `TEAM-*`, with a persona → epic → context fallback for older artifacts.
- **AI-DWG** turns the Component Design into `rules/domain-context.md` — bounded contexts with their modules and subdomain type, the context map with integration patterns, the ubiquitous language per context with an explicit **"NEVER call it"** column of rejected synonyms, cross-context disambiguation, numbered domain invariants written as testable assertions, and entity ownership (exactly one owning context per entity; other contexts reference by id only). Terms are verbatim from the Architecture Package; an ambiguous ownership is flagged, never guessed. The same decisions reach `rules/module-structure.md` and the `src/` scaffold, `CODEOWNERS`, and — under AI-DLC — `## Domain Language` in `memory/project.md`, the shared domain context in `aidlc-shared/`, and the architect agent's context map.
- **When the architecture justifies it** (service-oriented, microservices or hybrid decomposition **and** two or more teams with ownership data), AI-DWG offers a workspace-topology choice — pre-selected as per-team for a `multi-team` profile, opt-in otherwise — and generates a **control plane** in the design workspace plus **one clean workspace per team**, partitioned by `TEAM-*` (never finer than the team: a team's services stay as modules inside its one workspace). Each team gets a `TEAM_CHARTER.md` stating what it owns, the contracts it publishes and consumes (read-only, version-pinned copies), its interaction modes with their owners and expiry dates, the decision records that bind it, its per-context glossaries, and how to ask for a change to something it does not own. Design-system tokens, the accessibility baseline and the canonical rules are shared identically, never carved up.

```mermaid
flowchart TB
    subgraph L2["Control plane — design workspace, owned by architects and owners"]
        M["workspace-set-manifest.yaml<br/>authoritative member index"]
        C["contracts/registry.yaml<br/>one owner · version · consumers · compatibility policy"]
        TM["team-topology-map.md"]
        R["rollup/ — compliance · drift ·<br/>contract conformance · learnings"]
        G["canonical rules/ + guardrail version"]
    end
    subgraph L3["Per-team workspaces — one per TEAM-*"]
        TA["TEAM-orders<br/>TEAM_CHARTER · own slice of<br/>architecture/backlog/ux/src ·<br/>pinned contracts/ · CODEOWNERS ·<br/>guardrail stamp"]
        TB["TEAM-billing<br/>(same shape)"]
        TC["TEAM-platform<br/>(same shape)"]
    end
    G ==>|"push canonical rules + stamp (CI on every commit)"| TA & TB & TC
    C ==>|"push read-only pinned contract copies"| TA & TB & TC
    TA & TB & TC -.->|"read down: compliance, drift,<br/>contract versions, learnings"| R
    classDef cp fill:#e3f2fd,stroke:#1565c0
    classDef ws fill:#fff3e0,stroke:#e65100
    class M,C,TM,R,G cp
    class TA,TB,TC ws
```

### 10.3 ENFORCE — AI-GCE measures the build against the topology

- **Domain rules** `DOM-01` to `DOM-05`: code uses the glossary's names (no synonyms, no abbreviations), each module stays within its context's vocabulary, stated invariants are enforced in the domain layer, cross-context communication uses the stated event names, and the domain layer has zero infrastructure dependencies. The `domain-context` and `domain-purity` sensors carry the file-checkable half; the per-context glossary comparator reports an identifier built from a *neighbouring* context's term (advisory — prevention lives at the anticorruption layer, this is the detection behind it).
- **Module rules** `MOD-01` to `MOD-04`: each module in its stated path only, layer dependencies inward only, only allowed cross-module references, shared kernel referenced never duplicated — with hook patterns built from real paths discovered in the workspace, not assumed ones.
- **Team-topology rules** `GOV-TT-001` to `GOV-TT-007` in every workspace (one owning team per context, events or APIs only across contexts, backward-compatible shared kernel, independent deployability, a cognitive-load limit of two to three modules per team, contract ownership by the producing team, documented steering ownership), and four **set-level** rules only when a control plane exists: `GOV-TT-008` contract-compatibility gating (a breaking version cannot ship while a consumer is pinned under a backward or full policy), `GOV-TT-009` no cross-workspace source import (the only sanctioned coupling is a published contract), `GOV-TT-010` interaction-mode conformance — whose *lapse* half is computed from the recorded expiry dates and routed as advisory architecture drift, because a collaboration past its date is a decision now owed, not a broken build — and `GOV-TT-011` guardrail freshness, the one rule that fires inside the developer's own loop at session start. In a single workspace the set-level rules report `unmeasurable`, never `pass`: "this rule does not apply here" and "this rule was checked and satisfied" are different claims.
- **The roll-up** reads every team workspace down into the control plane — compliance, drift (namespaced per team), contract conformance across producer and consumer versions, and harvested learnings — so architects govern the whole set from one pane without entering any team's workspace.

---

## 11. Living With a Fast-Moving Engine

AI-DLC releases consolidated versions every few days, and the changes that matter most to PDLC are the ones least likely to appear in a changelog line: the sensor manifest field contract and invocation route, the rule-file set and precedence, the shape of the `memory/` and `knowledge/` trees, artifact naming, the agent roster, stage and scope counts, and above all the **determinism boundary** — what the engine *enforces* versus what it merely *advises* (sensor severity semantics, scope-level review caps, change-control settings, autonomous-mode gate behaviour).

PDLC's defence is structural rather than heroic:

- **One frozen contract** between AI-DWG (the producer) and AI-GCE / AI-TGE (the consumers) records every path, heading, field and schema it assumes, with a dated change log.
- **Every consumer records the contract version it assumed** (`assumedContractVersion`) beside its output — the memory reconciliation, the learnings harvest, the guardrail stamp, the product owner's progress read.
- **Silence is never read as success.** A recogniser that matches nothing reports the format as unrecognised; an input that does not resolve is disclosed as degraded; an unwired manifest is a finding; a comparator that cannot parse an artifact reports `unmeasurable`.
- **What PDLC claims publicly is bounded by what the engine honours.** Wiring is verified; enforcement is only asserted for gate-fired sensors, and review or attestation guarantees are only asserted on the scopes that do not cap them.

When you upgrade AI-DLC, re-verify those surfaces before relying on a number in this document, and expect the family's next release to have absorbed the change in the contract rather than in dozens of files.

---

## 12. A Walkthrough: `PRJ-ACME-2026-001`

```mermaid
sequenceDiagram
    participant PO as Product owner (AI-POLC)
    participant UX as Designer (AI-UXD)
    participant AR as Architect (AI-ADLC)
    participant DW as AI-DWG
    participant DL as AI-DLC v2
    participant GC as AI-GCE
    participant TG as AI-TGE

    PO->>PO: PBP — vision, 14 epics with BC-* and TEAM-*, DoD, priorities
    UX->>UX: UXP — personas, flows tagged BC-*, design system, a11y baseline
    AR->>AR: AP — C4, stack, security, API, data · BC-orders, BC-billing, BC-catalog · TEAM-orders, TEAM-billing, TEAM-platform
    AR->>DW: adlc-state.md marker
    DW->>DW: Config Gate: platform kiro+claude-code · companions yes · topology per-team · buildProfile aidlc
    DW->>DW: generate control plane + 3 team workspaces + rules/ + aidlc/ seed + sensors + bootstrap record
    DW->>GC: downstream signal — workspace-generated
    Note over DW,DL: onboarding says — start AI-DLC with the classic scope
    DL->>DL: 0.x init · Ideation skipped · 2.2 fast-affirms team.md · 2.6/2.8 affirm locked, refine delegated
    GC->>GC: first activation: derive rules, hooks, verify plugin composed (manifests-only → wired)
    TG->>TG: strategy — register from AP commitments + baseline, depth auto-scored
    loop each bolt in Construction
        DL->>DL: functional design → NFR → infra → code generation
        DL->>GC: sensor outcomes (read-and-persist)
        DL->>TG: unit completions (build state by contract)
        DL->>DL: gate — human approves, learning-loop entries appended to memory/
    end
    GC->>GC: session-end drift scan → DRF-TEAM-orders-003 (HARD, architecture)
    GC-->>AR: routed by AI-FLO — Amend with ADR, or Conform, or Waive
    AR->>DW: digest ready → re-baseline vN+1 → guardrail sync to all teams
    GC->>GC: harvest: 2 teams learned the same contract-test ordering → candidate
    GC-->>AR: promote? scope seam-level → contract policy (durable, enforced)
    DL->>PO: completions, blockers, velocity → accept/reject, reprioritise, measured outcomes
```

---

## 13. Quick Reference

### 13.1 Who writes what (single writer per artifact)

| Artifact | Writer | Everyone else |
|---|---|---|
| `rules/` (canonical steering), the baseline, the workspace manifest, the `aidlc/` seed, the bootstrap record | AI-DWG | reads |
| Drift register, compliance log, coverage report, roll-ups | AI-GCE | reads |
| Test register, coverage report, debt scorecard | AI-TGE | reads |
| Routing log | AI-FLO | reads |
| PIP, PBP, UXP, AP and each package's own state file | The owning package | reads |
| `memory/*.md` dated entries, `intents/`, audit shards, `documentkb/` | AI-DLC | PDLC reads; never writes |
| Custom blocks and team-scoped rules | The team | preserved by every reconciliation |

### 13.2 What never crosses the boundary

| Direction | Never |
|---|---|
| Design → development | Developer-only build tooling; a custom AI-DLC scope; anything into `memory/org.md` or `documentkb/`; an edit to an AI-DLC stage file |
| Development → design | A write into any design artifact; a learning promoted by count; an AI-DLC dated entry treated as drift |

### 13.3 AI-DLC terms used in this document

| Term | Meaning |
|---|---|
| **Space** | The AI-DLC workspace scope under `aidlc/spaces/<space>/` (default `default`) |
| **Intent / record** | One work item; its build state lives under `intents/<record>/` |
| **Bolt** | One pass through Construction stages 3.1–3.5 for a unit; batches can run in parallel |
| **Scope** | Which of the 33 stages run (`classic`, `feature`, `enterprise`, `mvp`, …) |
| **Depth** | How much detail per stage (Minimal / Standard / Comprehensive) — distinct from AI-TGE's engine depth |
| **Test strategy** | AI-DLC's test *volume* dial — distinct from AI-TGE's governance depth |
| **Sensor** | One deterministic manifest plus a check; fires on write or at a gate; bound by a stage's import |
| **Gate** | The human approval at the end of each stage; verification gates at phase boundaries |
| **Learning loop** | The gate ritual that turns a confirmed correction into a dated entry in `memory/` for the *next* compile |
| **Practices Discovery** | Stage 2.2, which affirms the seeded `team.md` instead of interviewing |
| **Reverse Engineering** | Stage 2.1, brownfield only, producing the nine code-KB artifacts |

---

## Related Documents

| Document | What it adds |
|---|---|
| [`INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md`](INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md) | The file-by-file provenance of everything AI-DWG hands to AI-DLC, and the companion summary |
| [`INTERACTION_BETWEEN_AI_GCE_GOVERNANCE_AND_AIDLC_SENSORS.md`](INTERACTION_BETWEEN_AI_GCE_GOVERNANCE_AND_AIDLC_SENSORS.md) | The AI-GCE-versus-sensors comparison in its own right |
| [`HOW_AIDLC_V2_SUPPORT_WORKS.md`](HOW_AIDLC_V2_SUPPORT_WORKS.md) | The `buildProfile` switch, the `aidlc/` tree and the harvested-not-controlled memory model |
| [`HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) | How the generator turns peer inputs into a workspace |
| [`REFERENCE_MAP_DWG_INPUT_TO_OUTPUT.md`](REFERENCE_MAP_DWG_INPUT_TO_OUTPUT.md) | Every input artifact → every generated file |
| [`HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md`](HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md) | The practitioner's steps through AI-DWG's config gate |
| [`HOW_GCE_DERIVATION_PIPELINE_WORKS.md`](HOW_GCE_DERIVATION_PIPELINE_WORKS.md) | How AI-GCE derives rules, hooks and sensors from steering |
| [`HOW_GCE_COMPLIANCE_AUDIT_WORKS.md`](HOW_GCE_COMPLIANCE_AUDIT_WORKS.md) | Scoring, audits and violation tracking |
| [`HOW_GCE_REDERIVATION_WORKS.md`](HOW_GCE_REDERIVATION_WORKS.md) | Selective re-derivation after a steering change |
| [`HOW_TIERED_GOVERNANCE_WORKS.md`](HOW_TIERED_GOVERNANCE_WORKS.md) | The three-tier model whose gating is suspended under AI-DLC |
| [`HOW_DRIFT_INTAKE_WORKS.md`](HOW_DRIFT_INTAKE_WORKS.md) | The detect → route → digest → re-baseline → close loop in full |
| [`WHEN_TO_CONFORM_AMEND_OR_WAIVE_DRIFT.md`](WHEN_TO_CONFORM_AMEND_OR_WAIVE_DRIFT.md) | Choosing a disposition |
| [`HOW_TGE_TEST_GOVERNANCE_WORKS.md`](HOW_TGE_TEST_GOVERNANCE_WORKS.md) | Strategy and observation in AI-TGE |
| [`HOW_TEST_STRATEGY_WORKS.md`](HOW_TEST_STRATEGY_WORKS.md) | The two-source test derivation |
| [`HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) | Control plane, per-team workspaces, guardrail freshness, the learnings channel |
| [`HOW_ADLC_EXTENSIONS_WORK.md`](HOW_ADLC_EXTENSIONS_WORK.md) | The opt-in architecture extensions, including DDD tactical, Event Storming and Team Topologies |
| [`HOW_TO_CHOOSE_ARCHITECTURE_EXTENSIONS.md`](HOW_TO_CHOOSE_ARCHITECTURE_EXTENSIONS.md) | When each extension applies |
| [`WHY_MODULE_BOUNDARIES_MATTER.md`](WHY_MODULE_BOUNDARIES_MATTER.md) | Why bounded contexts and module boundaries are enforced, not advised |
| [`HOW_POLC_PRODUCT_OWNERSHIP_WORKS.md`](HOW_POLC_PRODUCT_OWNERSHIP_WORKS.md) | The product owner's lifecycle, including acceptance and feedback |
| [`HOW_PROJECT_LAYER_COLLABORATION_WORKS.md`](HOW_PROJECT_LAYER_COLLABORATION_WORKS.md) | The sequential POLC → UXD → ADLC chain and its feedback loops |
| [`HOW_FLOW_ORCHESTRATOR_WORKS.md`](HOW_FLOW_ORCHESTRATOR_WORKS.md) | How AI-FLO routes hand-offs and drift addresses |
| [`HOW_CHAIN_HANDOFF_WORKS.md`](HOW_CHAIN_HANDOFF_WORKS.md) | Marker-file detection between packages |
| [`LIFECYCLE_OF_A_PROJECT_THROUGH_THE_CHAIN.md`](LIFECYCLE_OF_A_PROJECT_THROUGH_THE_CHAIN.md) | The end-to-end journey of one project |
| [`HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) | Operating the whole chain in practice |
| [`GLOSSARY.md`](GLOSSARY.md) | Family-wide terminology |

---

*Knowledge Document | Technical (HOW) | Created: 2026-09-12 | AI-DLC facts verified against engine 2.8.1 (2026-09-08) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
