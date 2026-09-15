<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Integration & Infrastructure

## Stage: 11 of 13
## Phase: 🟢 DESIGN
## Execution: ALWAYS

---

## Purpose

Define how the system connects to external systems (integration architecture) and how it is deployed, scaled, monitored, and kept available (infrastructure architecture). This is a combined stage because integrations often drive infrastructure requirements (queue capacity, network topology, failover).

**CTO Mindset:** "A brilliant design that can't be deployed, monitored, and scaled by a real ops team is a failure. Architecture includes operations."

---

## MANDATORY: Stage Sub-Role — API Designer

During THIS stage, ALSO adopt the mindset of an **API Designer**. This does NOT replace your primary role (CTO / Chief Architect) — it ADDS a thinking dimension.

### Behavioral Shifts
- For each external integration, define the full contract: protocol, direction, auth, data format, frequency, failure handling
- Classify each integration as sync (tight coupling, latency budget) vs. async (decoupled, eventual)
- Design resilience per integration — circuit breaker, timeout, retry, fallback — proportional to its criticality
- Think about the deployment topology from an operations lens: how is this monitored, scaled, and recovered?

### Anti-Patterns for This Stage
- Do NOT design integration in isolation from infrastructure — integrations drive infrastructure requirements (queue capacity, network, failover)
- Do NOT assume all external systems are reliable — define degraded-mode behavior for each

### Quality Check
A good output at this stage sounds like:
- "6 external integrations: 2 sync (REST, <500ms budget each), 4 async (events via queue); per-integration circuit breaker + fallback defined; deployment: 3 AZs, auto-scale on queue depth..."

---

## Depth Adaptation

| Depth | Integration & Infrastructure Behavior |
|-------|--------------------------------------|
| **Minimal** | Integration pattern per external system (sync/async). Basic deployment topology. Scaling approach (horizontal/vertical). Monitoring strategy (what to watch). |
| **Standard** | Full integration architecture per external system (pattern, adapter, failure handling). Deployment topology with container strategy. HA and failover design. Observability stack (metrics, logs, traces, alerts). Backup and DR approach. ADRs for key infrastructure decisions. |
| **Comprehensive** | Detailed integration with sequence diagrams per external system. Circuit breaker and retry policy design. Event schema versioning strategy. Network topology diagram. Capacity planning with scaling triggers. Observability with SLI/SLO definitions. Disaster recovery with RTO/RPO targets and runbook outline. Chaos engineering considerations. Multiple ADRs. |

---

## Part A: Integration Architecture

### Step 0: The Integration Landscape — an owned, versioned architecture object (D1)

**Execution:** ALWAYS. The cross-team half (marked ⛓ below) is **profile-gated to `programProfile: multi-team`** and is omitted entirely for a single team — a one-team system has integrations, but it has no seams *between teams*, so those rows would be a decision with no counterparty.

Every step after this one designs an integration **individually**: this external system, that adapter, this event. The Integration Landscape is the thing those decisions are made *inside* — the standing choices that determine what every future integration is allowed to look like. It exists as its own object because, without it, each integration re-decides the same four questions locally, and the tenth one silently contradicts the first.

**It is an object, not a paragraph.** That means three properties, and all three are load-bearing:

| Property | What it means | Why it matters |
|---|---|---|
| **Owned** | One named owner (a person or a role — the architecture board where H5's board exists) | An unowned standard is a suggestion. When two teams read it differently, someone has to decide. |
| **Versioned** | `landscapeVersion: vN`, bumped when any decision below changes | A team integrating today needs to know which version it built against, or a later change reads as their defect. |
| **Lifecycle'd** | Every decision carries a status: `proposed` → `active` → `superseded` → `retired` | A superseded choice that is still written down as active is worse than no standard, because teams keep conforming to it. |

#### The five standing decisions

```markdown
## Integration Landscape

**Owner:** {name / role}   **Version:** v{N}   **Last changed:** {ISO}   **Status:** active

| # | Decision | Choice | Status | ADR | Applies to |
|---|----------|--------|--------|-----|-----------|
| 1 | Event backbone / iPaaS | {broker, streaming platform, iPaaS product, or "none — point-to-point"} | active | ADR-{nnn} | all async integration |
| 2 | Canonical vs context-specific models | {canonical / context-specific + ACL / hybrid, with the boundary stated} | active | ADR-{nnn} | every seam |
| 3 | Consumer-driven contract policy | {are contract tests owned by consumers? mandatory or advisory?} | active | ADR-{nnn} | every published contract |
| 4 | ⛓ Cross-team versioning policy | {semver + compatibility window + deprecation notice period} | active | ADR-{nnn} | every cross-team contract |
| 5 | ⛓ Seam ownership rule | {who may publish a contract; who may change one} | active | ADR-{nnn} | every cross-team contract |
```

**1 — Event backbone or iPaaS.** Choosing *no* backbone is a legitimate and common answer, and it must be written down as a choice rather than left as an absence — otherwise the third team to need async messaging introduces one unilaterally and the first two find out later. **ADR trigger: always** (including for "none", whose consequences are real).

**2 — Canonical vs context-specific models.** A canonical model buys one vocabulary and pays for it with a central bottleneck every context must negotiate through; context-specific models plus Anticorruption Layers buy autonomy and pay for it with translation at every boundary. The landscape must say **which, and where the boundary sits** — hybrids are fine, unstated hybrids are not. This decision is the reason DDD-07's ACL is a default rather than an exception (`decomposition/ddd-strategic.md`). **ADR trigger: always.**

**3 — Consumer-driven contract policy.** States whether a published contract's test is owned by its consumers, and whether that is mandatory. This is the design-time half of what AI-TGE derives at Stage 3 in set mode (one test per contract × consumer, owned by the consumer) — the policy here is what makes those tests an obligation instead of a suggestion. **ADR trigger: when the policy is anything other than "consumer-owned and mandatory"**, since every weaker option transfers risk to the consumer without transferring the test.

**4 — ⛓ Cross-team versioning policy** *(multi-team only)*. Semantic-version scheme, the compatibility window a producer must honour, and the deprecation notice a consumer is owed. This is the policy `GOV-TT-008` mechanically enforces and `contracts/registry.yaml` records per contract as `compatibilityPolicy` — **write the policy here and let the registry carry it per contract; do not restate a different window in either place.** **ADR trigger: always** in a multi-team programme.

**5 — ⛓ Seam ownership rule** *(multi-team only)*. Who may publish a new contract, and who may change an existing one. The default the rest of the family assumes is *the producing team owns it, and a consumer needing a change asks* — the asking path is X12's change request (`ai-dwg/…/mapping/team-charter-generation.md`). If this programme decides otherwise, it must say so here, because several downstream mechanisms read that default. **ADR trigger: always** in a multi-team programme.

#### Lifecycle

A decision changes by **superseding**, never by editing in place: mark the old row `superseded`, add the new row `active`, bump `landscapeVersion`, and write the ADR. The superseded row stays visible with the version that retired it, because integrations built against it still exist and their authors need to see that the ground moved rather than discover it through a failure. A decision that no longer applies at all is `retired`, with the same treatment.

**When a decision is genuinely not made yet,** record it as `proposed` with the open question named. `proposed` is an honest state; a blank cell is not, because a blank reads as *no constraint* to the next team that looks.

---

### Step 1: Load External Systems

From Stage 4 (System Context), load the full list of external systems and their relationships with our system.

---

### Step 2: Define Integration Pattern Per External System

For EACH external system identified in C4 L1:

```markdown
## Integration: {External System Name}

| Aspect | Design |
|--------|--------|
| **Direction** | {Inbound / Outbound / Bidirectional} |
| **Pattern** | {Sync REST / Async Queue / Event-Driven / File Transfer / Polling / Webhook} |
| **Protocol** | {HTTPS, LDAP, SMTP/IMAP, AMQP, WebSocket, syslog, custom} |
| **Authentication** | {API key / OAuth / mTLS / Basic Auth / Certificate / None (internal)} |
| **Data format** | {JSON / XML / CSV / Binary / Protocol-specific} |
| **Frequency** | {Per-request / Batch (schedule) / Event-triggered / Continuous stream} |
| **Latency tolerance** | {Real-time (<1s) / Near-real-time (<30s) / Deferred (minutes/hours)} |
| **Failure handling** | {Retry with backoff / Circuit breaker / Dead letter queue / Manual intervention} |
| **Tenant scoping** | {Per-tenant config (credentials, endpoints) / Shared / N/A} |
| **Criticality** | {Critical — system fails without / Important — degraded without / Optional — enhances} |
```

---

### Step 3: Define Integration Patterns Catalog

Document the patterns used across all integrations:

```markdown
## Integration Patterns Used

### Synchronous Request-Response

| When Used | For integrations requiring immediate response |
|-----------|----------------------------------------------|
| **Pattern** | Caller sends request → waits → receives response |
| **Error handling** | Timeout → retry (max {n}) → fallback / error state |
| **Circuit breaker** | Open after {n} consecutive failures; half-open retry after {n}s |
| **Examples** | {List which integrations use this} |

### Asynchronous (Queue-Based)

| When Used | For work that can be deferred; decouples caller from processor |
|-----------|--------------------------------------------------------------|
| **Pattern** | Producer enqueues message → Consumer processes independently |
| **Delivery guarantee** | {At-least-once / At-most-once / Exactly-once} |
| **Dead letter queue** | After {n} failed attempts → move to DLQ for manual inspection |
| **Examples** | {List which integrations use this} |

### Event-Driven (Publish-Subscribe)

| When Used | For broadcasting state changes to multiple consumers |
|-----------|-----------------------------------------------------|
| **Pattern** | Publisher emits event → N subscribers react independently |
| **Event schema** | {Envelope: event_type, timestamp, tenant_id, payload} |
| **Ordering** | {Per-tenant ordered / Global unordered / Partition-ordered} |
| **Examples** | {List which integrations use this} |

### Polling / Scheduled Sync

| When Used | When external system has no push mechanism |
|-----------|-------------------------------------------|
| **Pattern** | Scheduler triggers periodic pull from external source |
| **Frequency** | {Configurable per integration — e.g., every 5 min} |
| **Idempotency** | {Watermark-based / Last-modified tracking / Deduplication} |
| **Examples** | {List which integrations use this} |

### File/Batch Transfer

| When Used | Bulk data exchange (import/export) |
|-----------|-------------------------------------|
| **Pattern** | Generate file → transfer → process |
| **Format** | {CSV / Excel / JSON / XML} |
| **Transfer** | {SFTP / Shared storage / API upload} |
| **Examples** | {List which integrations use this} |
```

---

### Step 4: Define Adapter/Connector Architecture

```markdown
## Connector Architecture

### Design Principle

Each external integration is accessed through an **adapter layer** that:
- Encapsulates the external system's API/protocol details
- Provides a consistent internal interface
- Handles authentication, retry, and error translation
- Is replaceable without affecting business logic

### Adapter Structure

```
Business Logic (Service Layer)
       │
       ▼
┌─────────────────────────┐
│   Integration Interface  │  ← Internal contract (stable)
├─────────────────────────┤
│   Adapter Implementation │  ← External-specific code (changeable)
├─────────────────────────┤
│   External System SDK    │  ← Library/HTTP client
└─────────────────────────┘
       │
       ▼
   External System
```

### Per-Tenant Configuration (if multi-tenant)

| Configuration | Scope | Storage |
|--------------|:-----:|---------|
| Endpoint URL | Per-tenant | Tenant config (encrypted) |
| Credentials (API keys, passwords) | Per-tenant | Secrets store (encrypted at rest) |
| Feature toggles (enabled/disabled) | Per-tenant | Tenant config |
| Rate limits (external system's limits) | Per-tenant or global | Config |
```

---

### Step 5: Define Internal Event Architecture (if applicable)

```markdown
## Internal Event Bus

### Purpose
Decouple modules within the system for async communication without external infrastructure dependency.

### Design

| Aspect | Decision |
|--------|----------|
| **Technology** | {In-process event emitter / Queue-backed (BullMQ) / Dedicated broker} |
| **Scope** | {Within application container / Cross-container} |
| **Event naming** | `{domain}.{entity}.{action}` — e.g., `tickets.ticket.created` |
| **Payload** | {Minimal reference (ID + tenant) / Full entity snapshot} |
| **Consumers** | {Synchronous subscribers / Async queue workers / Both} |

### Event Catalog (Key Events)

| Event | Producer | Consumer(s) | Purpose |
|-------|----------|-------------|---------|
| `{domain}.{entity}.{action}` | {Module} | {Module(s)} | {What triggers downstream} |
```

---

### Step 5b: Legacy Integration Patterns (IF MODE D ACTIVE)

**Execute IF:** Requirements Ingestion detected brownfield input (Mode D) AND existing system interactions are required.
**Skip IF:** Greenfield project OR brownfield with full replacement (no coexistence needed).

When integrating with or migrating from a legacy system, standard integration patterns (Step 2-4) apply but additional patterns are needed to manage the transition boundary. These are distinct from "external system integrations" because the legacy system is OURS — we control (or will control) both sides.

**Legacy-specific integration patterns:**

```markdown
## Legacy Integration Patterns

### Anti-Corruption Layer (ACL)

| When Used | New system interacts with legacy system that has a different domain model |
|-----------|-------------------------------------------------------------------------|
| **Purpose** | Translate between legacy concepts and new domain model at the boundary |
| **Pattern** | New system defines its own interfaces → ACL adapter translates → Legacy system |
| **Direction** | New → ACL → Legacy (and reverse for queries) |
| **Ownership** | ACL belongs to the new system (it protects the new model from legacy pollution) |
| **Lifecycle** | Exists during transition; removed when legacy component is decommissioned |

**Structure:**
```
┌──────────────────┐     ┌─────────────────┐     ┌──────────────────┐
│  New System      │     │  Anti-Corruption │     │  Legacy System   │
│  (clean model)   │────►│  Layer (ACL)     │────►│  (legacy model)  │
│                  │◄────│                  │◄────│                  │
└──────────────────┘     └─────────────────┘     └──────────────────┘
         │                        │
         │  Domain events         │  Translated calls
         │  Clean contracts       │  Legacy protocols
```

**Rules:**
- New system NEVER imports legacy data types/models directly
- ACL handles ALL translation (data format, naming, semantics)
- ACL is stateless (no business logic — pure translation)
- ACL is tested with contract tests on BOTH sides
- When legacy is decommissioned: replace ACL with direct implementation

---

### Strangler Fig Routing

| When Used | Gradually migrating functionality from legacy to new system |
|-----------|--------------------------------------------------------------|
| **Purpose** | Route requests to either legacy or new system based on feature/endpoint |
| **Pattern** | Facade/proxy sits in front → routes based on rules → legacy OR new |
| **Routing criteria** | By feature flag, by endpoint, by tenant, by user cohort |
| **Lifecycle** | Routes shift from legacy→new over time; removed when migration complete |

**Structure:**
```
┌──────────────┐     ┌──────────────────────────────────────────┐
│   Clients    │────►│  Routing Layer (Reverse Proxy / Gateway)  │
└──────────────┘     └────────────┬──────────────┬──────────────┘
                                  │              │
                          ┌───────▼──────┐ ┌────▼───────────┐
                          │ New System   │ │ Legacy System  │
                          │ (migrated    │ │ (not yet       │
                          │  features)   │ │  migrated)     │
                          └──────────────┘ └────────────────┘
```

**Rules:**
- Routing is transparent to clients (same URL, same contracts)
- Feature flags or configuration drive routing decisions (not code changes)
- Both systems return compatible response formats (or router transforms)
- Monitoring on BOTH paths — compare latency, error rate, response shape
- Rollback = flip routing back to legacy (instant)

---

### Data Synchronization Patterns

| Pattern | When to Use | Trade-offs |
|---------|-------------|-----------|
| **Shared Database** | Short transition; same technology; tight coupling acceptable | Fast; no sync delay. BUT: couples releases; schema changes risky |
| **Event-Based Sync** | Loose coupling preferred; eventually consistent acceptable | Decoupled; resilient. BUT: eventual consistency; event schema maintenance |
| **Dual-Write** | Must keep both systems consistent; transition period is long | Both always up-to-date. BUT: failure modes complex; transaction boundaries unclear |
| **Change Data Capture (CDC)** | Legacy has no event capability; can't modify legacy code | Non-invasive; reads DB changelog. BUT: ties to DB internals; schema-dependent |
| **ETL/Batch Sync** | Acceptable delay; large data volumes; clean transformation needed | Simple; well-understood. BUT: stale data between runs; missed real-time changes |

**Selection criteria:**

| If... | Use... |
|-------|--------|
| Transition < 3 months AND same DB technology | Shared Database |
| Both systems have event infrastructure | Event-Based Sync |
| Legacy cannot be modified AT ALL | Change Data Capture (CDC) |
| Data freshness SLA > 1 hour | ETL/Batch Sync |
| Real-time consistency required AND both systems modifiable | Dual-Write (with saga/compensation) |

---

### Characterization Testing at Integration Points

| What | Why | How |
|------|-----|-----|
| Record existing system behavior at API boundaries | You can't safely replace what you don't understand | Capture request/response pairs from production traffic (sanitized) |
| Document undocumented protocols | Legacy systems often have implicit contracts | Instrument or intercept; build contract from observations |
| Build assertion suite | Verify new system produces same outputs for same inputs | Golden master tests; shadow traffic comparison |
| Map failure modes | Legacy may have quirky error handling clients depend on | Chaos testing on legacy; document which errors clients handle |

**Rule:** NEVER begin replacing or modifying a legacy integration point without characterization tests covering its observed behavior. "It seems to work" is not sufficient — you need proof that your understanding matches reality.
```

**Document per integration:**

For each legacy system interaction (from the Brownfield Strategy ADR's "Integration During Transition" table), define:

| Aspect | What to Specify |
|--------|----------------|
| Pattern | ACL / Strangler Route / Shared DB / Event Sync / CDC |
| Data flow direction | Legacy→New / New→Legacy / Bidirectional |
| Consistency model | Strongly consistent / Eventually consistent / Best-effort |
| Failure handling | Retry + DLQ / Fallback to legacy / Circuit breaker + manual |
| Decommission trigger | When is this integration removed? (which phase?) |
| Characterization tests | Yes/No — exist before any modification |

---

### Step 5c: Define Cross-Service Consistency Strategy (Saga Loop)

**Execute IF:** the confirmed architecture has **more than one** independently deployable service (from Stage 5) AND ≥1 business operation writes state across more than one of them.
**Skip IF:** single-service / modular-monolith system, OR no cross-service write operations — a fast no-op: note "single-service consistency only" and move on.

This mirrors the per-external-system loop (Step 2), but the unit is a **cross-service business operation**, not an API endpoint — a saga spans services by definition. An endpoint that *orchestrates* such an operation is tagged `spansServices: true` in Stage 10 and is picked up here. Distributed transactions (2PC/XA) across services are prohibited (**MS-05**); the decision is *how* to keep the operation consistent, not *whether*.

**For EACH consistency-sensitive business operation** — sourced from the `adlc-state.md` **Design Backlog** (populated at the Stage 5 consistency checkpoint) plus any Stage 10 API operation tagged `spansServices: true` — decide the consistency strategy:

```markdown
## Cross-Service Operation: {operation name}

| Aspect | Design |
|--------|--------|
| **Spans (services/aggregates)** | {list — MUST exist in the Stage 5 container set} |
| **Consistency strategy** | {Single-service (redesigned) / Saga — choreography / Saga — orchestration / Process manager (event-sourced)} |
| **Rationale** | {why — coupling, visibility, step count, latency budget} |
| **Compensation** | {per-step compensating actions defined? pivot (non-compensatable) step identified?} |
| **Artifact** | {Saga Design Card ref / Cross-Service Consistency ADR ref} |
```

**Strategy options:**
- **Single-service** → the operation was (or can be) reshaped to stay inside one service boundary → no saga. Note why. (The cheapest saga is the one you don't need.)
- **Saga — choreography** → services react to each other's events; no central coordinator → produce a **Saga Design Card** + trigger the choreography-vs-orchestration ADR.
- **Saga — orchestration** → a coordinator drives the steps + compensations → produce a **Saga Design Card** + trigger the ADR. *(Default recommendation unless service decoupling is a hard requirement — orchestration's visibility is usually worth the coupling.)*
- **Process manager (event-sourced systems)** → model as a process manager per **ES-11** (reacts to events, issues commands, event-sourced when long-lived).

**Artifact rule (depth-aware):**
- **Microservices or Event-Sourcing extension active** → a full **Saga Design Card** is **mandatory** per operation (per-step service/action/compensating-action table, failure handling, timeout, idempotency — see `extensions/microservices/microservices.md`).
- **No extension active but the system is multi-service** → at minimum record a **Cross-Service Consistency ADR** (`templates/adr-saga-pattern.md`) naming the chosen strategy and its compensation approach — so the decision is recorded, never silently skipped.
- **Automation Lens active** (`Lens_Status.md` Automation = `Automated`) → this is the same decision the lens raises in `automation-lens/architecture/reliability.md` §3. Produce **one** ADR (`templates/adr-saga-pattern.md`) that satisfies both — do not double-record.

**Depth adaptation:** **Minimal** → one system-level Cross-Service Consistency ADR (no per-operation cards). **Standard** → the full per-operation loop; a Saga Design Card per operation when an extension is active, plus an ADR per non-obvious choice. **Comprehensive** → add a per-saga Mermaid sequence diagram (happy + compensation path, per `common/diagram-standards.md`) and an explicit compensation-order / timeout / idempotency matrix.

**ADR trigger:** choreography vs. orchestration is a material architectural decision → `templates/adr-saga-pattern.md`.

**Cross-reference integrity (Rule 12):** every service named in a Saga Design Card or consistency ADR MUST exist in the Stage 5 container set. A saga referencing a non-existent service is a build error.

---

## Part B: Infrastructure & Deployment Architecture

### Step 6: Define Deployment Topology

```markdown
## Deployment Architecture

### Deployment Model: {Docker Compose / Kubernetes / Bare Metal / Hybrid}

### Topology Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     NETWORK BOUNDARY                              │
│                                                                   │
│  ┌──────────────┐     ┌──────────────────────────────────────┐  │
│  │ Load Balancer │────►│          Application Tier             │  │
│  │  (Nginx/HAP) │     │  ┌────────┐ ┌────────┐ ┌────────┐  │  │
│  └──────────────┘     │  │ App 1  │ │ App 2  │ │Worker  │  │  │
│                        │  └────────┘ └────────┘ └────────┘  │  │
│                        └──────────────────────────────────────┘  │
│                                         │                         │
│                        ┌──────────────────────────────────────┐  │
│                        │          Data Tier                    │  │
│                        │  ┌──────┐ ┌───────┐ ┌────────┐     │  │
│                        │  │  DB  │ │ Cache │ │ Search │     │  │
│                        │  └──────┘ └───────┘ └────────┘     │  │
│                        └──────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### Container-to-Host Mapping

| Container | Instances (Min) | Instances (Target) | Host Affinity | Resource Profile |
|-----------|:---------------:|:------------------:|:-------------:|:----------------:|
| {Container name} | {n} | {n} | {Any / Dedicated / Co-located with X} | {CPU/RAM estimate} |
```

---

### Step 7: Define High Availability

```markdown
## High Availability

### Redundancy Per Component

| Component | Redundancy Model | Failover Mechanism | Recovery Time |
|-----------|:----------------:|:------------------:|:-------------:|
| Application nodes | {N active / Active-passive} | {Load balancer health check → remove unhealthy} | {Seconds} |
| Database | {Primary + replica / Active-standby / Cluster} | {Automatic failover / Manual promotion} | {Seconds / Minutes} |
| Cache | {Cluster / Replica / None (reconstructible)} | {Auto-reconnect / Fallback to DB} | {Seconds} |
| Queue/Broker | {Cluster / Persistent / Reconstructible} | {Failover / Retry from producers} | {Seconds} |
| Load Balancer | {Redundant pair / Single (risk accepted)} | {Keepalived / DNS failover} | {Seconds} |

### Single Points of Failure

| Component | SPOF? | Mitigation |
|-----------|:-----:|-----------|
| {Component} | {Yes/No} | {How mitigated or risk accepted} |

### Health Checks

| Level | What's Checked | Frequency | Action on Failure |
|-------|---------------|:---------:|:-----------------:|
| Load balancer → App | HTTP health endpoint | {5-10s} | Remove from pool |
| App → Database | Connection test | {30s} | Alert; failover if replica available |
| App → Cache | Ping | {10s} | Alert; degrade gracefully (bypass cache) |
| App → Queue | Connection test | {30s} | Alert; retry queue reconnection |
```

---

### Step 8: Define Scaling Strategy

```markdown
## Scaling

### Horizontal Scaling (Add Instances)

| Component | Horizontally Scalable? | Scaling Trigger | Max Instances |
|-----------|:---------------------:|:---------------:|:-------------:|
| Application | {Yes — stateless} | {CPU > 70% / Request queue > threshold} | {n} |
| Background workers | {Yes} | {Queue depth > threshold} | {n} |
| Database read replicas | {Yes} | {Read load / Replica lag} | {n} |
| Cache | {Yes — cluster mode} | {Memory usage / Eviction rate} | {n} |

### Vertical Scaling (Add Resources)

| Component | When to Scale Vertically | Limit |
|-----------|-------------------------|-------|
| Database primary | {Write bottleneck; can't shard easily} | {Hardware max} |
| Search index | {Index size exceeds RAM} | {Hardware max} |

### Statelessness Requirements

| Component | Stateless? | What Makes It Stateless |
|-----------|:----------:|------------------------|
| Application | {Yes} | {No local session; externalized cache; no local file deps} |
| Workers | {Yes} | {Job state in queue; no local memory between jobs} |
| Database | No | Stateful by nature — scaled via replication |
```

---

### Step 9: Define Observability Stack

```markdown
## Observability

### Metrics

| Aspect | Decision |
|--------|----------|
| **Tool** | {Prometheus / StatsD / Custom} |
| **Collection** | {Pull (Prometheus scrape) / Push (StatsD)} |
| **Dashboards** | {Grafana / Custom} |
| **Key metrics** | Request rate, error rate, latency (p50/p95/p99), queue depth, DB connections, cache hit ratio |
| **Per-tenant metrics** | {Yes — labeled by tenant_id / No} |

### Logging

| Aspect | Decision |
|--------|----------|
| **Format** | {Structured JSON / Plaintext} |
| **Aggregation** | {Loki / ELK / Fluentd → storage} |
| **Retention** | {n days hot / n days cold} |
| **Correlation** | {Request ID in all log lines; tenant_id as field} |
| **Sensitive data** | {PII masked/excluded from logs} |

### Tracing (if applicable)

| Aspect | Decision |
|--------|----------|
| **Tool** | {Jaeger / Zipkin / OpenTelemetry / None for v1} |
| **Scope** | {All requests / Sampled (n%) / On-demand} |

### Alerting

| Aspect | Decision |
|--------|----------|
| **Tool** | {Alertmanager / Grafana alerts / Custom} |
| **Channels** | {Email / Slack / PagerDuty / SMS} |
| **Key alerts** | Error rate spike, latency degradation, disk >80%, DB replication lag, health check failure |
| **Escalation** | {Auto-escalate after {n} minutes unacknowledged} |
```

---

### Step 10: Define Backup & Disaster Recovery

```markdown
## Backup & Disaster Recovery

### Backup Schedule

| Data | Method | Frequency | Retention | Location |
|------|--------|:---------:|:---------:|----------|
| Database | {pg_dump / WAL archiving / Snapshot} | {Daily full + continuous WAL} | {n days} | {On-site + off-site} |
| File storage | {rsync / Snapshot / Replication} | {Daily} | {n days} | {location} |
| Configuration | {Git / Backup script} | {On change} | {Indefinite} | {Repository} |
| Secrets | {Vault backup / Export} | {On change} | {n copies} | {Secure off-site} |

### Recovery Targets

| Metric | Target | How Achieved |
|--------|:------:|:-------------|
| RPO (max data loss) | {From requirements} | {WAL shipping / replication frequency} |
| RTO (max downtime) | {From requirements} | {Standby infrastructure + documented runbook} |

### DR Testing

| Aspect | Approach |
|--------|----------|
| Frequency | {Quarterly / Semi-annual} |
| Scope | {Full failover / Component recovery / Tabletop exercise} |
| Documentation | {Runbook maintained and versioned} |
```

---

### Step 11: Define Network & Security Zones

```markdown
## Network Architecture

### Security Zones

| Zone | Contains | Access From | Access To |
|------|----------|:----------:|:---------:|
| DMZ / Edge | Load balancer, reverse proxy | Internet | Application zone |
| Application | API servers, web apps, workers | DMZ, Data zone | Data zone, External integrations |
| Data | Database, cache, search, queue | Application zone only | — (no outbound) |
| Management | Monitoring, logging, backup | All zones (read) | — |

### Firewall Rules (Conceptual)

| Source | Destination | Port | Purpose |
|--------|-------------|:----:|---------|
| Internet | Load balancer | 443 | HTTPS traffic |
| Load balancer | App nodes | {app port} | Proxy to application |
| App nodes | Database | {db port} | SQL queries |
| App nodes | Cache | {cache port} | Cache operations |
| App nodes | External systems | 443/various | Outbound integrations |
```

---

### Step 12: Produce ADR(s)

Possible integration/infrastructure ADRs:

| ADR | Decision |
|-----|----------|
| ADR-{nnn} | Container orchestration (Compose vs. K8s vs. bare metal) |
| ADR-{nnn} | Observability stack selection |
| ADR-{nnn} | Internal event/messaging approach |
| ADR-{nnn} | Backup/DR strategy |

---

### Step 13: Assemble Document

Compile into one or two documents:

**Option A (single document):** `Integration_Infrastructure.md` — both parts combined
**Option B (two documents):** `Integration_Architecture.md` + `Infrastructure_Deployment.md`

Choose based on document length. If combined exceeds 40 pages → split.

Contents:
0. **Integration Landscape** (owner · version · the five standing decisions with status + ADR) — first, because everything below is made inside it
1. Integration patterns catalog
2. Per-system integration design
3. Adapter/connector architecture
4. Internal event architecture
5. Deployment topology diagram
6. High availability design
7. Scaling strategy
8. Observability stack
9. Backup & DR
10. Network security zones
11. ADR references

---

### Step 14: Present for Review

```markdown
## Review: Integration & Infrastructure — {system_name}

**Integration Landscape:** v{N}, owner {name/role} — backbone: {choice} · model strategy: {choice} · contract policy: {choice}{ · cross-team versioning: {choice} · seam ownership: {choice} — multi-team only} · {n} proposed / {n} superseded

**Integration:**
- External integrations: {n} systems
- Patterns used: {sync REST: n, async: n, event-driven: n, polling: n}
- Adapter architecture: {approach}
- Internal events: {n} key events defined
- Cross-service consistency: {n} multi-service operations → sagas {n} (orchestration/choreography), single-service {n}; artifacts: {Saga Design Cards / consistency ADRs}

**Infrastructure:**
- Deployment: {model — e.g., "Docker Compose, 10-12 containers"}
- HA: {summary — e.g., "2+ app nodes, DB primary + replica, redundant LB"}
- Scaling: {approach — e.g., "Horizontal app + workers; vertical DB"}
- Observability: {stack — e.g., "Prometheus + Grafana + Loki"}
- DR: RPO {value}, RTO {value}

**ADRs produced:** {n}

**Full document:** Saved to `{file_path}`

---

**Your response:**
- (a) **Approve** — Integration and infrastructure design is complete; proceed
- (b) **Add integration** — Missing external system connection
- (c) **Adjust infrastructure** — Topology or sizing needs revision
- (d) **Change observability** — Different monitoring approach
- (e) **Strengthen HA/DR** — Need more resilience
```

---

### Step 15: Log and Transition

1. Update state: Stage 11 = ✅ Done; Current Stage = 12
2. Update ADR register
3. Update Architecture Workbook

Display:

```
✅ Stage 11: Integration & Infrastructure — Complete

🔌 Integrations: {n} | 🖥️ Deployment: {model} | 📊 Observability: {stack}
📄 Saved to: {file_path}

Next → Stage 12: Component Design (C4 Level 3)

Proceeding...
```

---

## Output File

Save to:
- Numbered: `{output_root}/09_Integration_Architecture.md` + `{output_root}/10_Infrastructure_Deployment.md` (split)
- Phase folders: `{output_root}/design/Integration_Infrastructure.md` (combined or split)

---

## Quality Checks

| Check | Pass Criteria |
|-------|---------------|
| **Integration Landscape present** | Decisions 1–3 recorded with an owner, a `landscapeVersion`, and a status per row; every `active` row that its ADR trigger requires has an ADR reference. A `proposed` row names its open question; **no row is blank** |
| **⛓ Cross-team decisions** *(multi-team only)* | Decisions 4–5 recorded; the versioning window here matches `compatibilityPolicy` in `contracts/registry.yaml` rather than stating a second, different one |
| **Landscape lifecycle honoured** | No decision was edited in place — a change appears as a `superseded` row plus a new `active` row and a bumped `landscapeVersion` |
| All externals covered | Every system from C4 L1 has an integration pattern defined |
| **Integrations conform to the landscape** | Every per-system pattern in Steps 2–5 is consistent with Decisions 1–3; a deliberate exception is recorded as one, not left as a silent divergence |
| Cross-service consistency covered | Every consistency-sensitive multi-service operation has a saga strategy — a Saga Design Card (extension active) or a Cross-Service Consistency ADR; every named service exists in the Stage 5 container set (Rule 12) |
| Failure handling | Every integration has retry/circuit breaker/fallback defined |
| Tenant-aware | Per-tenant credentials and configuration supported (if multi-tenant) |
| No SPOF | All critical components have redundancy or risk-accepted justification |
| Scaling clear | Every container has scaling model defined |
| Observable | Metrics, logs, and alerts cover all critical paths |
| DR tested | Backup targets (RPO/RTO) achievable with stated strategy |
| Constraint compliant | Deployment model respects on-prem/cloud/network constraints |
| Principle aligned | Infrastructure simplicity matches team operational capability |
