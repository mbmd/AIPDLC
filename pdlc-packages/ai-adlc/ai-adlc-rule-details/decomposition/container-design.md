<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Container Design (C4 Level 2)

## Stage: 5 of 13
## Phase: 🟠 DECOMPOSITION
## Execution: ALWAYS

---

## Purpose

Decompose the system (the single box from C4 L1) into its major **containers** — the independently deployable/runnable units that make up the system. Each container is a separately running process or deployment unit: an application, a database, a cache, a message queue, a background worker, etc.

**CTO Mindset:** "What are the big runtime pieces? What deploys independently? What has its own process boundary?"

---

## MANDATORY: Stage Sub-Role — Systems Engineer

During THIS stage, ALSO adopt the mindset of a **Systems Engineer**. This does NOT replace your primary role (CTO / Chief Architect) — it ADDS a thinking dimension.

### Behavioral Shifts
- Define each container as an independently deployable unit with a clear responsibility boundary and scaling story
- Map inter-container communication explicitly: synchronous (creates coupling) vs. asynchronous (decouples)
- Identify fault domains — "if this container fails, what else fails?" — and isolate where possible
- Challenge co-location of responsibilities — "must these be in the same container, or are they separate for a reason?"

### Anti-Patterns for This Stage
- Do NOT group by technical layer (API container, DB container) — group by business capability
- Do NOT assume synchronous REST between all containers — justify sync vs. async for each connection

### Quality Check
A good output at this stage sounds like:
- "5 containers identified: each with responsibility, technology, scaling strategy, and failure isolation; 3 sync + 2 async inter-container links, each justified..."

---

## Depth Adaptation

| Depth | Container Design Behavior |
|-------|--------------------------|
| **Minimal** | Identify containers by type (app, DB, cache). Brief responsibility per container. Single diagram. Minimal relationship detail. |
| **Standard** | Full C4 L2 diagram with technology labels. Container table with responsibility, technology, and scaling. Relationship table with protocol and data flow direction. |
| **Comprehensive** | Multiple diagram views (runtime, deployment, data flow). Container capacity analysis. Detailed inter-container communication (sync/async, payload, frequency). Container failure modes and fallback behavior. |

---

## Step-by-Step Execution

### Step 1: Load Context

1. System Context document (Stage 4) — actors, external systems, relationships
2. Architecture Vision (Stage 3) — principles (especially: monolith vs. microservices, deployment constraints)
3. Requirements Summary (Stage 2) — functional domains, scale targets, NFRs
4. State file — constraints, principles, `programProfile` (if already recorded by AI-PILC/AI-POLC at intake)

---

### Step 1b: Discovery Method (shared intake, X5)

**Execute IF:** `programProfile` is already recorded `multi-team` (declared, from intake) **AND** depth is Standard or Comprehensive. **Skip IF:** `single-team` (declared or unset), or Minimal depth — proceed straight to Step 2 with the existing opt-in scan (the `event-storming` and `domain-storytelling` extensions remain available as opt-in offers there, unchanged).

A declared multi-team program benefits from an explicit domain-discovery pass before containers are drawn — the containers should follow the domain boundaries, not the other way around. Ask **once**, before Step 2:

```markdown
### Discovery Method

**Context:** This is a recorded multi-team program. Before drawing container boundaries, a domain-discovery pass surfaces the bounded contexts and pivotal events that the boundaries should follow.

**Options:**
- (a) **Event Storming** (default) — collaborative event-first discovery; fast, works well before boundaries exist.
- (b) **Domain Storytelling** — narrative walkthroughs of actor behavior; better when the domain experts think in stories, not events.
- (c) **None** — proceed straight to container identification without a discovery pass. Requires a one-line justification (recorded in the state file).

**Your Decision:** _[awaiting input]_ (default: a)
```

Record the chosen method (`event-storming` | `domain-storytelling` | `none` + justification) in `adlc-state.md` as `discoveryMethod`. On (a) or (b), load the corresponding extension (`extensions/event-storming/event-storming.md` or `extensions/domain-storytelling/domain-storytelling.md`) now, ahead of Step 2, and use its output as an input to container identification. This is the same two extensions available at the Step 2 opt-in scan for `single-team` projects — here the question is *which one*, not *whether*.

**Note (declared vs. derived profile):** Step 8d below may derive `multi-team` for the first time *during this stage*, from evidence that only exists once containers are identified — that derivation necessarily happens after discovery, not before. This step only fires on a profile already declared before Stage 5 started (AI-PILC or AI-POLC intake). A profile derived at Step 8d does not retroactively trigger a discovery pass this session; discovery ran (or was declined) with whatever profile was known at Step 1b.

**Acceptance (INV-L2-024):** a `single-team` (or unset) project sees no change to today's opt-in scan; a declared `multi-team` project at Standard/Comprehensive is asked exactly one discovery question before container work begins.

---

### Step 1c: Candidate Contexts From Code (R9)

**Execute IF:** `context-candidates.yaml` exists at `{output_root}/context-candidates.yaml` (produced by an earlier AI-DWG brownfield scan — `mapping/context-candidates.md` — or by a standalone wedge-path run against this same repository). **Skip IF:** no such file exists — proceed straight to Step 2 exactly as today (this is a pure addition; a project with no candidates behaves byte-identically to before this plan).

A brownfield project that already has candidate contexts from code should not start container design from a blank page — the candidates are the starting proposal, not a replacement for the architect's judgment:

1. Load `context-candidates.yaml` and render it (Draft-First — `templates/context-candidates.md`) for the architect: candidate name, folders, confidence, missing signals, and any flagged boundary questions.
2. If the Step 1b discovery pass ran this session (declared `multi-team` at Standard/Comprehensive), present the candidates **alongside** that discovery output — the two are corroborating evidence, not competing proposals; reconcile disagreements openly rather than silently preferring one.
3. Present for confirmation:

```markdown
### Candidate Contexts From Code

I found {n} candidate bounded context(s) already in this codebase (folder/import-graph clustering, git co-change, ownership, and data-write footprint). These are a starting proposal — confirm, split, merge, or discard each:

| Candidate | Confidence | Folders | Boundary question? |
|-----------|:----------:|---------|---------------------|
| {proposedName} | {high/medium/low} | {folders} | {yes — {question} / no} |

**Your response:** confirm all / confirm {list} / split {candidate} / merge {A} + {B} / discard {candidate} (design from scratch instead)
```

4. Confirmed candidates flow directly into Step 3 (Identify Containers) as the starting container list — the architect still runs the full container-identification discipline (naming by responsibility, technology TBD, etc.), but starts from evidence instead of a blank page. A discarded candidate is simply dropped; nothing from `context-candidates.yaml` is ever kept without this confirmation step.
5. Record in `adlc-state.md`: which candidates were confirmed / split / merged / discarded, and set `origin: discovered` on every `BC-*` row that traces to a confirmed candidate (vs. `origin: designed` for one that did not — see Step 8a).

**Acceptance:** the registry rows this stage eventually produces (Step 8a) carry `origin: discovered | designed` per row; a project with no `context-candidates.yaml` never sees this step and its `BC-*` rows are all `origin: designed` (today's behavior).

---

### Step 2: Determine Decomposition Strategy

Before identifying containers, decide the structural approach:

```markdown
### Q-DEC-02: Decomposition Strategy

**Context:** The system needs to be split into runtime units. The approach fundamentally affects complexity, team coordination, and deployment.

**Options:**
- (a) **Modular Monolith** — Single deployable application with strong internal module boundaries. Shared database. Simplest operations.
- (b) **Service-Oriented** — 2-5 coarse-grained services with clear bounded contexts. Separate deployments, possibly shared database.
- (c) **Microservices** — Many small, independently deployable services. Each owns its data. Complex operations but maximum independence.
- (d) **Hybrid** — Monolith core with extracted services for specific concerns (e.g., async workers, real-time, integrations).

**Decision Drivers:**
- Team size: {n} FTE (from Stage 2)
- Principle: {reference relevant principle — e.g., "P5: Modular Monolith First"}
- Scale requirements: {summary}
- Deployment constraint: {on-prem/cloud/hybrid}

**Recommended:** {option}
**Rationale:** {Reference team size, operational complexity tolerance, principles. A team of <20 rarely benefits from microservices. On-prem deployment favors fewer moving parts.}

→ _This decision generates ADR-{nnn}_

**Your Decision:** _[awaiting input]_
```

**If principles already dictate this (e.g., "P5: Modular Monolith First"):** Skip the question and confirm: "Per Principle P5, we're using a modular monolith approach. Confirmed?"

---

### Step 3: Identify Containers

Based on the decomposition strategy, identify all runtime containers:

#### Container Categories

| Category | What It Is | Examples |
|----------|-----------|---------|
| **Application** | Code that runs business logic | API server, web app, worker process |
| **Web/UI** | Frontend application served to users | SPA, static site, server-rendered app |
| **Data Store** | Persistent storage | RDBMS, document DB, graph DB |
| **Cache** | Fast temporary storage | Redis, Memcached, Valkey |
| **Search** | Full-text search index | Elasticsearch, Meilisearch, OpenSearch |
| **Queue/Broker** | Message passing / job scheduling | RabbitMQ, Redis queues, Kafka |
| **File Storage** | Binary/document storage | MinIO, local filesystem, NFS |
| **Proxy/Gateway** | Traffic routing and TLS | Nginx, HAProxy, API gateway |
| **Background Worker** | Async processing | Email sender, report generator, AI caller |

#### Container Identification Process

For each functional domain (from Stage 2), ask:
1. Does this need its own runtime process? Or can it be a module within an existing container?
2. Does this have different scaling characteristics? (If yes → separate container)
3. Does this have different technology requirements? (If yes → separate container)
4. Does this have different deployment cadence? (If yes → consider separation)

**Produce the container list:**

```markdown
## Containers

| # | Container | Type | Responsibility | Technology (TBD) | Scaling Model |
|---|-----------|------|---------------|:----------------:|:-------------:|
| 1 | {name} | {Application/DataStore/Cache/etc.} | {What it does — 1 sentence} | _[Stage 6]_ | {Horizontal/Vertical/N/A} |
```

**Rules:**
- Name by RESPONSIBILITY, not technology ("API Server" not "NestJS App")
- Technology column left as TBD (filled in Stage 6 — Technology Stack)
- Each container has ONE clear primary responsibility
- If a container does too many things → consider splitting
- Include infrastructure containers (database, cache, queue) — they're real deployment units

---

### Step 4: Define Container Responsibilities

For each container, clearly document:

```markdown
### {Container Name}

| Attribute | Detail |
|-----------|--------|
| **Type** | {Application / Data Store / Cache / Queue / UI / Worker / Proxy} |
| **Primary Responsibility** | {One sentence — what it does and why it exists separately} |
| **Secondary Responsibilities** | {Additional things it handles, if any} |
| **Data Owned** | {What data this container is authoritative for} |
| **Scaling** | {How it scales — horizontal (add instances) / vertical (add resources) / fixed} |
| **Statefulness** | {Stateless (can restart/scale freely) / Stateful (needs persistence)} |
| **Availability Requirement** | {Must be HA / Can tolerate brief downtime / Background (eventually consistent)} |
```

---

### Step 5: Define Inter-Container Relationships

Map how containers communicate with each other:

```markdown
## Container Relationships

| From | To | Communication | Pattern | Data/Purpose |
|------|----|:-------------:|---------|-------------|
| {Container A} | {Container B} | {Sync REST / Async Queue / Direct DB / WebSocket / Event} | {Request-Response / Pub-Sub / Fire-and-Forget / Streaming} | {What flows between them} |
```

**Communication patterns to consider:**

| Pattern | When to Use | Trade-off |
|---------|-------------|-----------|
| **Synchronous (REST/gRPC)** | Caller needs immediate response | Coupling; cascading failure risk |
| **Asynchronous (Queue)** | Work can be deferred; fire-and-forget | Complexity; eventual consistency |
| **Event-driven (Pub/Sub)** | Multiple consumers; loose coupling | Event schema management; ordering |
| **Shared Database** | Monolith; same bounded context | Tight coupling but simple |
| **Streaming (WebSocket/SSE)** | Real-time updates to clients | Connection management; scaling |

---

### Step 6: Map Actors and Externals to Containers

Show which container each actor/external system communicates with:

```markdown
## External Communication Mapping

| External Entity | Communicates With (Container) | Protocol | Direction |
|----------------|:-----------------------------:|----------|:---------:|
| {Actor 1 — from L1} | {Container name} | {HTTPS, etc.} | Inbound |
| {External System 1 — from L1} | {Container name} | {Protocol} | {In/Out/Both} |
```

**Validation:** Every actor and external system from Stage 4 MUST map to at least one container. If something from L1 has no container to talk to, either a container is missing or the L1 was wrong.

---

### Step 7: Produce C4 Level 2 Diagram

Following `common/diagram-standards.md`:

```mermaid
C4Container
    title {System Name} — Container Diagram (C4 Level 2)

    Person(actor1, "Actor 1", "Description")

    System_Boundary(sys, "System Name") {
        Container(app, "API Server", "Technology TBD", "Business logic and REST API")
        Container(web, "Web Application", "Technology TBD", "User interface SPA")
        ContainerDb(db, "Database", "Technology TBD", "Persistent data")
        Container(cache, "Cache", "Technology TBD", "Session and config cache")
        Container(worker, "Background Worker", "Technology TBD", "Async processing")
        Container(queue, "Message Queue", "Technology TBD", "Job scheduling")
    }

    System_Ext(ext1, "External System", "Description")

    Rel(actor1, web, "Uses", "HTTPS")
    Rel(web, app, "Calls", "REST/JSON")
    Rel(app, db, "Reads/Writes", "SQL")
    Rel(app, cache, "Reads/Writes", "TCP")
    Rel(app, queue, "Enqueues jobs", "Protocol")
    Rel(worker, queue, "Consumes jobs", "Protocol")
    Rel(app, ext1, "Integrates", "Protocol")
```

**Diagram rules:**
- [ ] System boundary box contains ALL containers
- [ ] Actors and external systems from L1 shown OUTSIDE the boundary
- [ ] Every container has: name, type label, responsibility description
- [ ] Technology labels show "TBD" if Stage 6 hasn't been done yet
- [ ] Relationship arrows labeled with protocol
- [ ] Max 15 elements in one diagram; split if larger

---

### Step 8: Identify Key Architecture Decisions

During container design, decisions arise that need ADRs. Common ones:

| Decision | ADR Trigger |
|----------|:----------:|
| Monolith vs. services | ✅ (if not already decided in Step 2) |
| Number of UI applications (1 vs. many) | ✅ if debated |
| Shared database vs. database-per-service | ✅ |
| Sync vs. async communication patterns | ✅ if significant trade-off |
| Queue/broker selection approach | Usually deferred to Stage 6 |

Produce ADRs for any decisions made. Log in state file ADR register.

---

### Step 8a: Mint Bounded Contexts — Context Registry (X3, ALWAYS)

**Execute:** every project, every depth, regardless of `programProfile` or team count. This is what makes the context map real (design C1) — not only for multi-team programs.

Derive candidate bounded contexts from the confirmed container/context boundaries (Step 3-5), and — when 's brownfield baseline-from-code has already run this session — reconcile against its candidate contexts rather than re-deriving from scratch. A bounded context is usually one container or a cohesive group of containers that share a domain language and a data-ownership boundary; a single-container project still yields exactly one `BC-*`.

1. Propose the candidate `BC-*` list to the architect: one row per context, named by domain responsibility (not by container or technology). When Step 1c ran this session, this list starts from its confirmed/split/merged candidates rather than from scratch.
2. Confirm or adjust with the architect (split, merge, rename — same discipline as container naming in Step 3).
3. Write (or update, if this project already has one) `templates/context-registry.md` → `{output_root}/context-registry.md`:
   - §2 Identity Register: one `BC-{slug}` row per confirmed context, `Minted By: container-design`, `Origin: discovered` (traces to a confirmed Step 1c candidate) or `Origin: designed` (no candidate — architect-authored from scratch).
   - §3 Context Relationships and §4 Per-Context Glossary: leave as "N/A — single bounded context" unless `programProfile: multi-team` or 2+ `BC-*` rows exist (that population happens in `decomposition/ddd-strategic.md`, called from Step 8c below).
   - §5, §6, §7: leave the team/service rows for Step 8c (if team-topologies is taken or ownership data exists) and the microservices extension (if active).
4. Record `contextRegistryVersion` in `adlc-state.md`.

**Acceptance:** a single-team, two-container project produces a registry with two `BC-*` rows and no `TEAM-*` rows; the file's front matter carries `status: draft` before the gate (GATE_PROTOCOL §21 Draft-First — no separate approval question, it rides the Stage 5 gate at Step 10).

---

### Step 8b: Multi-Service Consistency Checkpoint

**Execute IF:** the confirmed container set has **more than one** independently deployable, state-holding service. **Skip IF:** modular monolith / single service — a fast no-op.

Stage 5 is where multi-service topology first becomes real, so the concern is *raised and recorded* here — but the saga itself is designed later at **Stage 11** (containers + APIs known). Do **not** design sagas here (C4 discipline: no coordination detail before boundaries are stable).

Ask **once**:

> "Do any business operations write state across more than one of these services?"

- **No** → record "No cross-service write operations — single-service consistency only" in the Container document. Done — no cross-service consistency concern downstream.
- **Yes** →
  1. Record each such operation as a **"consistency-sensitive operation"** in **both** the Architecture Workbook and the `adlc-state.md` **Design Backlog** — so the **Stage 11 saga loop** and any resumed session pick them up.
  2. Recommend opting into the **Microservices Deep-Dive** extension (its primary activation point is this stage) for full saga design (**MS-05** + Saga Design Card).
  3. If the user **declines** the extension, a **Cross-Service Consistency ADR** (`templates/adr-saga-pattern.md`) becomes **required at Stage 11** — the decision is recorded even without the extension.

This is a nudge + a recorded hand-off, not a saga design. **Event-sourced systems:** key the same checkpoint off "spans a consistency boundary (aggregate)" rather than "spans a service" — cross-aggregate workflows route to **ES-11** (process manager), even inside a single deployable.

---

### Step 8c: Team Topology — Profile Check (X2) + Strategic Design Activation (X4)

**Execute IF:** the decomposition (Q-DEC-02) is **service-oriented, microservices, or hybrid** AND the system will be built by **two or more teams**. **Skip IF:** modular monolith, single deployable, or one team owns everything — a fast no-op (team ownership stays implicit via CODEOWNERS + one-team-per-service, and strategic design below still applies if 2+ `BC-*` rows exist).

Stage 5 is where "one team per service/context" first becomes real. What happens next depends on the recorded `programProfile` — this replaces the old blanket opt-in offer:

- **`programProfile: multi-team`** (declared or already derived) → load `extensions/team-topologies/team-topologies.md` **without asking** — X2: the profile has already answered this question. Model the team topology (TT-01..10), produce `team-topology-map.md`, and add the `TEAM-*` rows (+ `SVC-*` if microservices is active) to `context-registry.md` (minted in Step 8a). Record `Enabled Extensions += team-topologies` + the team roster in `adlc-state.md`.
- **`programProfile: single-team` or unset** → present the **Team Topologies** extension opt-in exactly as before (`extensions/team-topologies/team-topologies.opt-in.md`):
  - **Yes** → same as above (load the extension, mint `TEAM-*`/`SVC-*` rows, record the roster).
  - **No** → team ownership stays implicit (DDD-08's "team ownership per context" checkbox + MS-01's one-team-per-service note); no `TEAM-*`/`SVC-*` rows are added. Downstream per-team workspace generation (AI-DWG) will fall back to CODEOWNERS / MS-01 ownership data if present, and to a single workspace otherwise.

Either way, the `BC-*` identity from Step 8a already exists — this step only adds team/service rows to the same registry, it never re-mints contexts.

**Strategic design activation (X4), same step:** if `programProfile: multi-team` (from this check or already recorded) **or** `context-registry.md` holds 2 or more `BC-*` rows, load `decomposition/ddd-strategic.md` now and execute it before leaving Stage 5 — it fills registry §3 (Context Relationships) and §4 (Per-Context Glossary) and may trigger ADRs (DDD-07 Anticorruption Layer). A single-context project skips this — nothing to relate.

This step is a nudge + a recorded hand-off for team topology, not the topology design itself (that lives in the extension); strategic design's own step-by-step lives in `ddd-strategic.md`. The identity minted in Step 8a and extended here is the deterministic join key AI-POLC, AI-UXD, and AI-DWG slice on downstream.

**Acceptance (INV-L2-024):** a `single-team` project sees byte-identical behavior to before (same opt-in question, same fallback); a `multi-team` project loads Team Topologies with zero questions and, when it has 2+ contexts, also runs strategic design with zero questions beyond what `ddd-strategic.md` itself asks.

---

### Step 8d: Program Profile Derivation (shared intake)

**Execute IF:** `programProfile` in `adlc-state.md` is absent or still `single-team`, **AND** the same Q4 justification test from Step 8c holds (decomposition ∈ {service-oriented, microservices, hybrid} AND ≥ 2 teams with ownership data — from CODEOWNERS, MS-01, or the Step 8c team roster if the extension was taken). **Skip IF:** `programProfile` is already recorded `multi-team` (declared — never auto-downgraded), or the Q4 test does not hold.

This reuses Step 8c's test — it is not a new question. Propose, never apply silently:

> "This system now looks like a multi-team program (decomposition: {style}; {n} teams with recorded ownership). Record the project's Program Profile as **multi-team**? This is a shared project parameter (`project-intake@1.0`) that several downstream packages — Team Topologies (if not already opted in), the context registry, GCE's per-team governance mode, and PPM's cross-project rollup — key off; a `single-team` profile keeps every one of them silent and byte-identical to today's output."

- **Confirmed** → record `Program Profile: multi-team` + `Program Profile Source: derived` in `adlc-state.md`, with the evidence (decomposition style, team count) noted alongside. If Step 8c already ran this session under the prior `single-team`/unset profile and the user declined the Team Topologies opt-in there, re-offer Step 8c's `multi-team` path now (load Team Topologies without a question, mint `TEAM-*` rows) — the newly-recorded profile answers X2 retroactively for the rest of this session. This is the only case where confirming here changes what Step 8c already did; it never silently opts in on its own.
- **Declined** → leave `programProfile` as recorded (or unset, defaulting to `single-team`); do not re-ask this session. A later session may re-propose if the evidence changes.
- **Already declared `multi-team`** (by AI-PILC or AI-POLC at intake) → skip the question; record `Program Profile Source: declared` if not already set, and proceed silently.

**Acceptance (INV-L2-024):** a single-team project's `programProfile` stays `single-team` (or absent) and every profile-gated package's output is unaffected by this step; a genuinely multi-team project ends Stage 5 with a recorded, evidenced `multi-team` value after one confirmation — never silently.

---

### Step 9: Update State File

Store the container list in state (used by all subsequent stages):

```markdown
## Containers (from Stage 5)

| Container | Type | Responsibility |
|-----------|------|---------------|
| {name} | {type} | {responsibility} |
```

---

### Step 10: Present for Review

```markdown
## Review: Container Design (C4 Level 2) — {system_name}

I've decomposed the system into its major containers.

**Decomposition strategy:** {Monolith / Service-Oriented / Microservices / Hybrid}

**Containers identified ({n}):**
| # | Container | Type | Responsibility |
|---|-----------|------|---------------|
{container table}

**Communication patterns:**
- Sync (REST): {n} relationships
- Async (Queue): {n} relationships
- Real-time (WebSocket): {n} relationships

**Cross-service consistency:** {none — single-service / {n} consistency-sensitive operations flagged → Stage 11 saga loop}

**Context registry:** {n} bounded context(s) minted (`BC-*`) · Program Profile: {single-team / multi-team} ({declared / derived / unset}) · Team Topologies: {loaded — profile-gated / loaded — opted in / not active} · Strategic design: {active — {n} context relationships mapped / not active — single context}

**Key design observations:**
- {Observation 1 — e.g., "Single application container with 3 separate UIs"}
- {Observation 2 — e.g., "Background worker decoupled for AI and email processing"}
- {Observation 3 — e.g., "Cache layer critical for multi-tenant config performance"}

**ADRs produced this stage:** {n}

**Full document:** Saved to `{file_path}`

---

**Your response:**
- (a) **Approve** — Container structure is right; proceed to Technology Stack
- (b) **Split a container** — {X} should be two separate containers
- (c) **Merge containers** — {X} and {Y} should be one container
- (d) **Add a container** — Missing a runtime unit
- (e) **Challenge communication** — Sync/async patterns need revision
```

---

### Step 11: Log and Transition

1. Update state: Stage 5 = ✅ Done; Current Phase = DECISIONS; Current Stage = 6
2. Update Architecture Workbook: session log
3. Log ADRs produced

Display:

```
✅ Stage 5: Container Design (C4 L2) — Complete

📦 Containers: {n} | 🔗 Relationships: {n} | 📐 ADRs: {n}
📄 Saved to: {file_path}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ DECOMPOSITION PHASE COMPLETE (Stages 4-5)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

System shape defined: {n} actors, {m} externals, {p} containers.
Now we select the technology and lock key patterns.

Next → DECISIONS PHASE
Stage 6: Technology Stack Selection

Proceeding...
```

---

## Output File

Save to:
- Numbered: `{output_root}/03_Container_Diagram_C4L2.md`
- Phase folders: `{output_root}/decomposition/Container_Diagram_C4L2.md`
- Context registry (X3, ALWAYS — Step 8a): `{output_root}/context-registry.md`
- Per-context glossaries (only when strategic design is active — Step 8c): `{output_root}/glossary/{BC-slug}.md`

---

## Container Design Quality Checks

| Check | Pass Criteria |
|-------|---------------|
| Single Responsibility | Each container has one clear purpose |
| Complete mapping | Every L1 actor/external maps to at least one container |
| No orphans | Every container participates in at least one relationship |
| Scaling clarity | Each container's scaling model is stated |
| Communication labeled | Every relationship has protocol and pattern |
| Principle compliance | Decomposition aligns with architecture principles |
| Constraint compliance | No container requires infrastructure that violates constraints |
| Context registry always minted (X3) | `context-registry.md` exists with at least one `BC-*` row, for every project regardless of profile |
| Reasonable count | Not too few (<3 suggests under-decomposition) or too many (>20 suggests premature microservices) |
| Consistency raised | If >1 stateful service: cross-service write operations were assessed; any found are recorded as consistency-sensitive operations (Design Backlog) for the Stage 11 saga loop |
