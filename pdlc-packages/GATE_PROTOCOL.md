# GATE_PROTOCOL.md — Universal Gate & Seam Protocol

**protocolVersion:** 1.7.0
**Date:** 2026-06-18
**Last Updated:** 2026-09-09
**Author:** Maheri
**Authored under:** `#persona-process-designer` (lead) + `#persona-cto-architect` (contracts)
**Status:** ACTIVE
**Distribution:** copied to each family root (like LICENSE/NOTICE) — serves ALL families identically

---

## 1. Purpose

This document defines the **universal gate and seam protocol** for the AIFLC (AI Full Life Cycle) Communication Fabric. It governs:

- What a gate IS (the contract between producer and consumer)
- How gates BEHAVE (the matching algorithm applied at every boundary)
- How capability types are VERSIONED (the semantic surface)
- How compatibility is ASSESSED at build-time

Every package in every family follows this one protocol. Behavior is central (fix once, not 70 times); declaration is local (each package owns its own contract).

---

## 2. Definitions

| Term | Definition |
|------|-----------|
| **Gate** | A validated boundary between a producer package and a consumer package. The producer guarantees fields; the consumer requires them. |
| **Seam** | A gate that crosses a family boundary. Always one-directional; model `A ⇄ B` as two seams. |
| **Seam package** | A package declared in `FAMILY_INTERFACE.md` Tier 1 — the only packages permitted to participate in cross-family communication (P1). |
| **Marker** | A `*-state.md` file emitted by a producer to signal completion. Self-identifying: carries `family`, `emits-type`, `status`, `entityId`, and `payloadRoot` in its front-matter. |
| **Family anchor** | `FAMILY_INTERFACE.md` at a family root — the discovery entry point for cross-family resolution. Self-declares identity and root. |
| **Capability type** | A named, versioned semantic category describing what a producer emits (e.g., `validated-business-case@1`). The shared vocabulary two packages bind on. |
| **Visibility** | An attribute (`internal` or `external`) on each capability in a gate contract. Scopes whether the capability participates in intra-family auto-binding or cross-family declared flows. |
| **Gate contract** | The `§ Gate Contract` section inside a package's core file — declares gate-in and gate-out by capability type. |
| **Fabric** | The unified communication substrate: all packages exchange outputs and verify readiness through the same mechanism regardless of whether they share a family. |

---

## 3. Founding Principles

| # | Principle | Effect |
|---|-----------|--------|
| **P1** | Cross-family communication flows **only through declared seam packages** — never any-package-to-any-package. | Prevents N² coupling across 10+ families. |
| **P2** | Detection is by **marker / anchor file**, never a hardcoded path or central router. | Decoupled discovery; no single point of failure. |
| **P3** | A family **publishes its outbound contract once** (it owns it); the receiver reads and matches. | Single-owner contracts; no drift from dual-declaration. |
| **P4** | Every cross-family input is **optional at the family level** — families always run standalone. | Graceful degradation; no hard inter-family dependency. |
| **P5** | Each family is **self-contained**; no cross-cutting governance overlay. | Any family can be extracted to its own repo and function. |
| **P6** | Gates are **bilateral** (sender guarantees, receiver requires) with a **mandatory floor** + **configurable tolerance**. | Safety without rigidity. |
| **P7** | **Decision approval is internal to the producer, not the seam.** A `status: complete` output has already passed its internal approval. The seam trusts completion. | No new approval mechanism at boundaries; packages must announce their approval step. |

---

## 4. Gate-Contract Structure

Every package that participates in the fabric declares a `§ Gate Contract` in its core file. The schema:

### 4.1 Gate-Out — What the Producer GUARANTEES

```yaml
## Gate-Out
emits-type: {capability-type}@{version}
visibility: internal | external
marker: {package-abbrev}-state.md
payloadRoot: {relative path to output artifacts}
guarantees:
  - status == complete
  - {field-1}
  - {field-2}
  - …
```

| Field | Required | Description |
|-------|:--------:|-------------|
| `emits-type` | ✅ | Capability type name + version the producer emits on completion |
| `visibility` | ✅ | `internal` (family-private, auto-binds within family) or `external` (seam-exposed, may be bound cross-family) |
| `marker` | ✅ | The state file emitted on completion — self-identifying (see §6) |
| `payloadRoot` | ✅ | Relative path where output artifacts live. Declared in the contract (the promise); concrete path emitted in the marker at runtime. |
| `guarantees` | ✅ | Fields the producer promises are present when `status == complete`. These are what consumers match against. |

> **Publishable-artifact scope (HTML export).** The `payloadRoot` declared in each gate contract defines the boundary of what `HTM__` (AIFLC-HtmlExport) considers "in-scope" for publishing. Files under the `payloadRoot` of a completed gate are eligible for the HTML shadow; files outside it (state markers, DFE data, routing artifacts) are excluded by default. The exporter is a read-only consumer of `payloadRoot` — it never writes into it (SSOT-Shadow, INV-L4-011).

> **Gate-driven HTML refresh (`HTM__` auto-refresh).** When the workspace HTML-publishing switch is ON (`.publish/{family}.config.yaml` → `autoRefresh: true`), immediately after a gate is approved and its `payloadRoot` artifacts are written, invoke an `HTM__` refresh so the HTML shadow page(s) and the landing page reflect the newly-completed stage. This is the primary auto-refresh path and is uniform across every AI platform; on-demand `HTM__` remains available at any time. The refresh is one-directional (`.md → .html`) and never modifies the source (SSOT-Shadow, INV-L4-011). If the switch is OFF, `enabled: false`, or the AIFLC-HtmlExport tool is not installed, skip silently.

### 4.2 Gate-In — What the Consumer REQUIRES

Requirements are **scoped per consumed type** — each capability type the consumer accepts declares its own mandatory/optional fields. This prevents a fan-in consumer from incorrectly requiring (e.g.) architecture fields from a backlog feed.

```yaml
## Gate-In
consumes:
  - type: {capability-type}@{semver-range}
    mandatory: [{field-1}, {field-2}]     # fields THIS type must carry — missing = BLOCK
    optional:  [{field-3}, {field-4}]     # fields THIS type should carry — missing = DEGRADE
  - type: {another-type}@{range}
    optional:  [{field-5}]
on-missing-all: standalone
strictness-default: warn
```

| Field | Required | Description |
|-------|:--------:|-------------|
| `consumes` | ✅ | List of accepted capability types, each with its OWN mandatory/optional fields |
| `consumes[].type` | ✅ | A capability type + semver range this package can consume |
| `consumes[].mandatory` | — | Fields THIS type must carry — missing = BLOCK (non-configurable; see §5.3). Omit if the type has no type-specific mandatory payload. |
| `consumes[].optional` | — | Fields THIS type should carry — missing = DEGRADE at configured strictness |
| `on-missing-all` | ✅ | Behavior when NO matching input exists at all. Always `standalone` (P4). |
| `strictness-default` | ✅ | Default tolerance for optional fields: `block`, `warn`, `advisory`, or `degrade` |

**Universal floor (not re-declared per type):** Every marker MUST carry `status: complete` and a non-empty `entityId` to be eligible for matching at all. These are enforced by the **marker integrity pre-check (§18)** — they are not listed in per-type `mandatory` because they are universal to every feed, not specific to any capability type.

**Wildcard consumers:** A package that consumes ALL types (e.g., AI-FLO (Flow Orchestrator) the router) declares `consumes: [{ type: "*" }]` — it reads every marker as a routing trigger and declares no type-specific field requirements.

### 4.3 Strictness Override

The `strictness-default` in the gate contract is the package author's recommendation. Teams may override it in the package's install footprint (`<!-- custom -->` section or local manifest). There is NO central `gate-config.yaml` — all package-related configuration lives with the package.

---

## 5. The Matching Stack (Gate Behavior)

Every hop — intra-family or cross-family — runs this five-step sequence. This is the universal behavior; packages declare contracts, this algorithm evaluates them.

### 5.1 The Five Steps

```
Producer:  emits-type: validated-business-case@2
Consumer:  consumes: [{ type: validated-business-case@^1 }]

Step 1 — STRUCTURE CHECK
    Can I parse the producer's files? (interfaceVersion compatibility)
    FAIL → HALT + ASK (unreadable structure; cannot proceed)

Step 2 — TYPE NAME MATCH
    Does the producer emit a capability type the consumer declares in its `consumes` list?
    FAIL → NO-MATCH (skip this neighbor; not an error)

Step 3 — TYPE VERSION MATCH
    Is the producer's capability version compatible with the consumer's declared range?
    FAIL → BLOCK / ASK (incompatible semantic version)

Step 4 — MANDATORY FIELD CHECK
    producer.guarantees ⊇ consumer.consumes[matched-type].mandatory?
    (checks ONLY the mandatory fields scoped to the matched capability type)
    FAIL → BLOCK (the non-configurable floor — always fatal)

Step 5 — OPTIONAL FIELD CHECK
    Any consumer.consumes[matched-type].optional fields missing from producer.guarantees?
    FAIL → DEGRADE at consumer's strictness-default (or team override)
    
→ ALL PASS → PROCEED (enriched)
```

> **Per-type scoping (§4.2):** Steps 4 and 5 evaluate only the mandatory/optional fields declared under the *matched* capability type. A fan-in consumer accepting three types checks each producer against only that producer's type — an architecture feed is never asked for backlog fields, and vice versa.

### 5.2 Step Outcomes

| Step | On failure | Configurable? |
|------|-----------|:-------------:|
| 1 — Structure | HALT + ASK | No |
| 2 — Type name | NO-MATCH (skip) | No |
| 3 — Type version | BLOCK / ASK | No |
| 4 — Mandatory | BLOCK | **Never** — this is the non-configurable floor |
| 5 — Optional | DEGRADE per strictness | **Yes** — team-configurable |

### 5.3 The Mandatory Floor (non-configurable)

Mandatory fields represent the minimum viable input without which the consumer **cannot function**. Their absence is always a hard block — no configuration can soften this. This ensures a safety baseline across all deployments regardless of team preferences.

### 5.4 Strictness Levels (optional fields only)

| Level | Behavior |
|-------|----------|
| `block` | Treat missing optional field as fatal — refuse to proceed |
| `warn` | Proceed but emit a visible warning to the user (DEFAULT) |
| `advisory` | Log the gap; no user-facing warning |
| `degrade` | Silently proceed with reduced capability |

### 5.5 On-Missing-All (Standalone)

When NO matching input is found (no neighbor emits a compatible type, or no neighbors exist at all), the consumer enters **standalone mode** (P4). It starts from raw/self-sourced input. This is never an error — it is the designed graceful path.

---

## 6. Marker Specification

The state marker (`*-state.md`) is the runtime signal of completion. It is self-identifying — content is authoritative over filename.

### 6.1 Required Front-Matter

```yaml
---
family: {family-code}
emits-type: {capability-type}@{version}
status: complete | in-progress | blocked
entityId: {entity-identifier}
payloadRoot: {concrete-path-to-artifacts}
---
```

| Field | Description |
|-------|-------------|
| `family` | Which family produced this marker (resolves origin) |
| `emits-type` | Capability type + version (resolves what it IS) |
| `status` | Lifecycle state — gates check for `complete` |
| `entityId` | The specific entity this marker represents (e.g., `projectId: PRJ-ACME-2026-001`). Field name is family-defined; the requirement to have one is universal. Disambiguates when multiple markers of the same type exist. |
| `payloadRoot` | Concrete path to this run's output artifacts (the runtime realization of the contract's declared `payloadRoot`) |

### 6.2 Why Self-Identifying

A consumer never needs to know a foreign marker's filename in advance. It discovers markers through the `FAMILY_INTERFACE.md` anchor → gate-contract pointer → marker name. The marker's front-matter then confirms identity. Filename is convenience; **content is authoritative.**

---

## 7. Discovery Resolution Algorithm

How a consumer finds and validates its inputs at startup:

```
Consumer's gate-in package starts:

  1. ENUMERATE NEIGHBOR FAMILIES
     a. Explicit path(s) the user configured
     b. Scan sibling locations for FAMILY_INTERFACE.md anchors
     c. None found → ASK user → still none → STANDALONE (P4)

  2. READ EACH FAMILY_INTERFACE.md
     Extract: { family, familyRepo, interfaceVersion,
                seam-out[].emits-type, seam-out[].marker,
                seam-out[].gate-contract-ptr }

  3. CAPABILITY MATCH
     Keep neighbors where emits-type ∈ my consumes[].type
     No match → STANDALONE (P4)

  4. LOCATE MARKER
     For each capability match:
       find the emitted marker (relative to neighbor's output)
       read front-matter → confirm { family, emits-type, status, entityId }
       IF status ≠ complete → SKIP (not ready)
       IF multiple markers match same type → ENTITY RESOLUTION (§7.1)

  5. GATE MATCH (run §5 Matching Stack)
     Steps 1–5 against the producer's guarantees vs my requirements

  6. OUTCOME
     All pass → PROCEED (enriched with foreign input)
     Any block → BLOCK / ASK (per step behavior)
     No matches survived → STANDALONE (P4)
```

### 7.1 Entity Resolution (multi-marker disambiguation)

When multiple markers of the same capability type exist from the same or different families:

1. Check `CROSS_FAMILY_FLOWS.md` for an entity-level binding → **resolved** (pre-wired)
2. No binding found → **flag-and-hold**, ask user: "Which entity?"
3. User picks → **record the binding** (learned; reused next time)

---

## 8. Versioning Model — Two Independent Axes

The fabric uses two versioning axes that never collide:

### 8.1 Axis 1 — `interfaceVersion` (structural)

| Aspect | Detail |
|--------|--------|
| **What it tracks** | The file structure of `FAMILY_INTERFACE.md` + the gate-contract format |
| **Bumps when** | A field moves, renames, or disappears such that the file cannot be parsed by older readers |
| **Scope** | Covers both `FAMILY_INTERFACE.md` schema AND the gate-contract structure seam packages use |
| **Content changes** | Content gaps (missing fields) are NEVER version issues — handled by §5 mandatory/optional matching |

### 8.2 Axis 2 — Capability-Type Version (semantic)

| Aspect | Detail |
|--------|--------|
| **What it tracks** | The semantic meaning of one capability type |
| **Bumps when** | The capability's semantic contract changes incompatibly (breaking change to what the type MEANS) |
| **Field additions** | NOT a version bump — handled by gate matching (new field in guarantees; consumer ignores fields it doesn't declare) |
| **Backward compat** | A newer version CAN be backward-compatible with older (matching is field-based, not version-number-based) |

### 8.3 The Relationship

- **Within** a capability-type version: missing content = degrade (optional fields) or block (mandatory fields). Normal operation.
- **Across** capability-type versions: the bump signals a breaking semantic change that degrade was never meant to swallow.
- Structure versioning is orthogonal to capability versioning. A structural change doesn't imply a semantic one, and vice versa.

---

## 9. Capability-Type Vocabulary

The vocabulary is the shared semantic surface two packages bind on. It is governed at **build-time** (never at runtime).

### 9.1 What the Vocabulary Contains

For each capability type:

| Field | Description |
|-------|-------------|
| `name` | The type identifier (e.g., `validated-business-case`) |
| `version` | Current version (e.g., `@1`) |
| `description` | What this type semantically represents — one sentence |

**What it does NOT contain:** field lists. Fields live exclusively in gate contracts (guarantees[] and mandatory[]/optional[]). This eliminates double-definition drift — the gate contract is the single source of truth for fields.

### 9.2 Governance Rules

1. New types are allocated at **build-time** and recorded in the **emitting family's** `FAMILY_INTERFACE.md` "Capability Types" table
2. Each family's vocabulary is canonical in its own `FAMILY_INTERFACE.md` (this protocol is family-agnostic — it governs the vocabulary but does not enumerate it; see Appendix A)
3. A type name, once allocated, is never reused for a different meaning (deprecate instead)
4. Version bumps require a justification note in the owning family's `FAMILY_INTERFACE.md` / change log
5. FLO warns on **mandatory field mismatch** (consumer requires what producer doesn't guarantee) — NOT on version number alone

### 9.3 Compatibility Assessment (build-time)

For each flow in `CROSS_FAMILY_FLOWS.md`, the package builder runs:

```
FOR each declared flow (producer → consumer):
  1. Compare producer.emits-type@version vs consumer.consumes[].type@range
     → incompatible? WARN + register correction action
  2. Compare producer.guarantees vs consumer.mandatory
     → mandatory not covered? WARN + register correction action
  3. Check interfaceVersion structural compatibility
     → mismatch? WARN + register correction action
  4. Check for cycles in the flow graph
     → cycle detected? ERROR + register correction action
```

Results are logged in a **compatibility assessment log** — a correction-action register that tracks what was found, what was fixed, and what remains open.

---

## 10. Seam Rules

| Rule | Source | Effect |
|------|--------|--------|
| Seam-packages-only (P1) | Anti-N² coupling | Only packages declared in `FAMILY_INTERFACE.md` Tier 1 may participate in cross-family gates |
| Always-optional (P4) | Standalone law | A family never requires another to function; cross-family = enrichment, never dependency |
| One-directional | Design decision Q1 | Model bidirectional flows as two seams, each with its own owner. Preserves single-owner contracts (P3) + clean gate split |
| Bilateral validation (P6) | Design decision D2 | Sender guarantees, receiver requires. Both sides have skin in the game |
| No central router (P2) | Design decision D1=C | Discovery by anchor/marker file; no umbrella orchestrator |
| Self-contained families (P5) | Design decision D4 | No cross-cutting governance overlay; governance families connect only through declared seams |

---

## 11. Cross-Family Lineage

The fabric reuses the existing `TRACEABILITY_CONTRACT.md` provenance stamp. Cross-family lineage is the same mechanism — the edge simply crosses a family boundary:

```yaml
# Receiver's state after consuming foreign input
derivedFrom: BVLC-VEN-2026-001   # foreign origin — lineage crosses families
projectId:  PRJ-ACME-2026-001    # receiver mints its own
originType: project
```

Each family mints IDs internally; the provenance edge links them at the seam. `projectId` propagation rules (per `TRACEABILITY_CONTRACT.md`) extend unchanged across the fabric.

---

## 12. Edge Formation — Internal vs External

| Scope | How edges form | Governed by |
|-------|----------------|-------------|
| **Intra-family** (visibility: `internal`) | **Auto-derived** from package gate contracts. All matching types within the family are wired. | Package gate contracts + generated `FAMILY_BINDINGS.md` (internal section) |
| **Inter-family** (visibility: `external`) | **Explicitly declared** in `CROSS_FAMILY_FLOWS.md`. Never auto-binds. | User-defined flows + generated `FAMILY_BINDINGS.md` (external section) |

The matching stack (§5) is identical for both. Only edge *creation* differs — intra is open/auto-wired, inter is curated/declared.

---

## 13. Approval at Boundaries (P7)

A gate does NOT introduce a new approval step. The protocol trusts that:

1. A producer that emits `status: complete` has **already run its internal approval**
2. The producing package MUST announce its approval step to the user (transparency requirement)
3. If the user bypasses the approval informally, resulting system drift is the user's responsibility

The gate's role is **validation** (are the guaranteed fields present and compatible?), not **authorization** (should this output be allowed to proceed?). Authorization is internal to each package's own lifecycle.

---

## 14. Relationship to Existing Contracts

| Contract | Relationship to this protocol |
|----------|-------------------------------|
| `TRACEABILITY_CONTRACT.md` | Lineage mechanism (§11) reuses the provenance stamp unchanged |
| `PACKAGE_UPDATE_CONTRACT.md` | Versioning discipline extends to `interfaceVersion` + capability-type versioning |
| `AGENT_GOVERNANCE_CONTRACT.md` | Same decoupling philosophy (marker-fenced, self-sufficient, no runtime coupling) |
| `HOW_CHAIN_HANDOFF_WORKS.md` | Intra-family marker handoff — this protocol formalizes + extends it with gate validation |
| `PATTERN_MARKER_FILE_DETECTION.md` | Three-step detection reused for cross-family with `FAMILY_INTERFACE.md` as the anchor |

---

## 15. Capability-Type & Seam Lifecycle (G-E)

> **CFA-17.** Types and seams are not permanent — they may be deprecated, sunset, or superseded.

### 15.1 Lifecycle States

| State | Meaning | Consumer impact |
|-------|---------|-----------------|
| `active` | Current, recommended | Normal matching |
| `deprecated` | Still functional; replacement available | FLO warns on match; log advisory; consumers should migrate |
| `sunset` | Removed after migration window | BLOCK — type no longer satisfies gate matching |

### 15.2 Deprecation Process

1. **Declare deprecation** — add `status: deprecated` + `supersededBy: {new-type}@{version}` + `sunsetDate: {ISO date}` to the type's entry in the owning family's `FAMILY_INTERFACE.md`
2. **Migration window** — consumers have until `sunsetDate` to update their `consumes` entries to the replacement type
3. **Build-time warning** — `assess-fabric-compatibility.ps1` flags any flow using a deprecated type
4. **Runtime advisory** — FLO logs a warning when routing through a deprecated edge but does NOT block
5. **Sunset** — after `sunsetDate`, the type moves to `sunset` state; gate matching step 2 (type name) returns NO-MATCH; the edge is dead

### 15.3 Seam Deprecation

Seams (cross-family flows in `CROSS_FAMILY_FLOWS.md`) follow the same lifecycle:

```yaml
- id: FLOW-001
  status: deprecated          # was: active
  supersededBy: FLOW-007      # replacement flow
  sunsetDate: 2027-03-01      # consumers migrate by this date
```

### 15.4 Rules

- A type CANNOT be sunset without a `supersededBy` replacement declared
- The migration window MUST be at least 90 days from deprecation to sunset
- Sunset types are never deleted from the owning family's `FAMILY_INTERFACE.md` — they remain with `status: sunset` for audit

---

## 16. Fabric Audit Log (G-F)

> **CFA-18.** Every cross-family handoff is a significant governance event. The fabric audit log records them.

### 16.1 What Is Logged

Every time an entity crosses a family boundary (advances on an `external` edge):

```yaml
- timestamp: {ISO datetime}
  flow: {FLOW-ID}
  entity: {entityId}
  from: {family.package}
  to: {family.package}
  type: {capability-type@version}
  gateResult: {PASS / DEGRADE(fields) / BLOCK(step)}
  actorScope: {central-flo / manual}
```

### 16.2 Where It Lives

- **Central FLO active:** appended to `_FLO_/fabric-audit-log.md` (workspace root)
- **No central FLO:** each family's resident FLO logs to its own `_FLO_/fabric-audit-log.md` (scoped to what it can see — inbound external edges only)

### 16.3 Intra-Family Hops

Intra-family hops (`internal` edges) are logged in FLO's `routing-log.md` — NOT the fabric audit log. The audit log is reserved for cross-family boundary crossings only.

---

## 17. Migration & Coexistence (G-H)

> **CFA-19.** The 10 PDLC (Product Development Life Cycle) packages chain informally today (marker detection without formal gate contracts). The fabric introduces formal gates. Both must coexist during transition.

### 17.1 Coexistence Model

| Mechanism | Status during transition | Long-term |
|-----------|--------------------------|-----------|
| **Informal chain** (direct marker detection, completeness-only readiness) | Still works — packages continue to detect `*-state.md` and proceed if `status: complete` | Retired once all packages run gate matching |
| **Formal gates** (GATE_PROTOCOL matching stack) | Additive — FLO applies gate matching in addition to completeness check | The only mechanism |

### 17.2 Transition Rules

1. **Gate matching is advisory during transition.** FLO logs gate results but does NOT block on Step 4/5 failures until the operator explicitly enables strict mode.
2. **Strict mode activation** — per family: the operator sets `gateEnforcement: strict` in `flo-state.md`. Until then, `gateEnforcement: advisory` (log + warn, never block).
3. **No big-bang cutover.** Each family transitions independently. PDLC can go strict while BVLC remains advisory.
4. **Informal detection preserved.** Even in strict mode, packages continue to detect markers. The gate adds validation ON TOP of detection — it doesn't replace it.

### 17.3 Completion Criteria

A family's transition is complete when:
- All packages have `§ Gate Contract` sections (done for PDLC)
- `FAMILY_BINDINGS.md` is generated and validated (done for PDLC)
- FLO `gateEnforcement` is set to `strict`
- No gate failures remain unresolved

---

## 18. Malformed-Marker Handling (G-I)

> **CFA-20.** A marker that parses but is internally inconsistent (distinct from missing or unreadable).

### 18.1 Integrity Checks

Before running the 5-step matching stack, FLO performs a **marker integrity pre-check**:

| Check | Failure condition | Action |
|-------|-------------------|--------|
| Required fields present | `family`, `emits-type`, `status`, `entityId` — any missing | Quarantine + alert |
| `status` value valid | Not one of: `complete`, `in-progress`, `blocked` | Quarantine + alert |
| `emits-type` in vocabulary | Type name not declared in any family's `FAMILY_INTERFACE.md` "Capability Types" table | Warn (may be a newer type from an updated family) |
| `entityId` non-empty | Field present but blank | Quarantine + alert |
| `family` matches context | Marker claims family X but found in family Y's folder | Warn (may be a cross-family output placed locally) |

### 18.2 Quarantine Path

When a marker fails integrity:

1. **Do NOT route** — the entity is held at its current position
2. **Log** — `routing-log.md` entry with failure reason
3. **Alert** — surface to operator: "Marker {filename} failed integrity: {reason}. Fix and retry, or dismiss."
4. **Operator actions:** `force` (accept the marker as-is), `dismiss` (ignore it), or fix the marker and re-scan

### 18.3 Distinction from Gate Matching

- **Integrity check** = "is this marker structurally valid?" (pre-step, before matching)
- **Gate matching** = "does this valid marker satisfy the consumer's requirements?" (the 5 steps)

A marker can pass integrity but fail gate matching (valid but incompatible). A marker that fails integrity never reaches gate matching.

---

## 19. Static Bindings vs Runtime State (G-J)

> **CFA-21.** Explicit statement of the relationship between the bindings graph and runtime activation.

### 19.1 The Two Layers

| Layer | Artifact | Meaning | Mutability |
|-------|----------|---------|:----------:|
| **Topology** (static) | `FAMILY_BINDINGS.md` | The *possible* edges — what CAN route | Build-time only (generated; never edited at runtime) |
| **Activation** (dynamic) | FLO state + operator commands | The *active* subset — what IS routing for each entity | Runtime (operator decisions per entity) |

### 19.2 Rules

1. **Bindings = possible.** Every edge in `FAMILY_BINDINGS.md` is a potential route. Not all are active for every entity.
2. **FLO state = actual.** Per-entity positions, holds, overrides, and skip lists determine what's active.
3. **Operator commands never edit bindings.** `hold`, `override`, `force` change runtime state only. To change topology, regenerate `FAMILY_BINDINGS.md`.
4. **Topology changes require rebuild.** Add/remove a gate contract → re-run `generate-family-bindings.ps1` → new topology. Runtime state adapts (new edges become available; removed edges cause stale-edge warnings).
5. **No implicit edges.** An edge not in `FAMILY_BINDINGS.md` cannot be routed, even via `override`. The operator must first add the gate contract + regenerate bindings.

---


## 20. Minor Gap Resolutions (G-K…G-P)

> **CFA-25.** Each minor gap from the design review is given an explicit stance: resolved now, or deferred with a clear trigger.

| Gap | Topic | Resolution |
|-----|-------|-----------|
| **G-K** | Trust/security boundary for cross-repo reads | **Resolved (stance):** Foreign markers and payloads are **untrusted input** — the marker integrity pre-check (§18) applies to every foreign marker, and no family ever executes code from another family (markers + artifacts are read-only data). All families are first-party today. **Deferred trigger:** hardening (signature/provenance verification) is added only if families begin shipping from different/untrusted sources. |
| **G-L** | One-to-many lineage (one entity → N descendants) | **Resolved:** Modeled by N markers, each carrying `derivedFrom: {parent}` (per `TRACEABILITY_CONTRACT.md`). FLO's lineage resolution reports all branches; each branch routes independently (see FLO "Entity Lineage Resolution — Fork handling"). |
| **G-M** | Glossary / shared terms | **Resolved:** §2 Definitions is the canonical glossary (gate, seam, seam package, marker, family anchor, capability type, visibility, gate contract, fabric). The user-facing knowledge doc mirrors these terms. |
| **G-N** | Standalone-package (no family) case | **Resolved:** A package always carries its own `§ Gate Contract`. With no `FAMILY_INTERFACE.md` present, discovery finds no neighbors → `on-missing-all: standalone` (P4). The gate contract is self-sufficient; a family anchor is not required for a package to run. |
| **G-O** | Fabric testing strategy (one family present) | **Deferred (trigger: family #2):** Intra-family is validated by `assess-fabric-compatibility.ps1` + `generate-family-bindings.ps1` (build-time) on PDLC. A full cross-family seam test (mock foreign markers, bilateral validation) is exercised when family #2 (BVLC) exists. |
| **G-P** | `protocolVersion` cross-version interop | **Resolved (stance):** Each `FAMILY_INTERFACE.md` carries its `interfaceVersion`; markers/contracts conform to a `protocolVersion`. A consumer reading a producer on a different protocol version relies on **structural compatibility (§5 Step 1)** — if the interface structure is parseable, proceed; if not, structural block (C8). A detailed cross-version interop matrix is authored only if two live families actually diverge in protocol version. |

---


## Appendix A — Capability-Type Vocabulary (Governance, not enumeration)

> This protocol is **family-agnostic** — it is copied verbatim to every family root and must be identical everywhere. Therefore it defines only **how** the capability-type vocabulary is governed; it does **not** enumerate any family's types. Enumerating them here would couple every family through the shared protocol (each new type would edit and re-sync this doc to all families), violating family self-containment (P5).

### Where the vocabulary lives

- **A package's `§ Gate Contract` is the source of truth for every type it emits** (the `emits-type` + its `guarantees` field set). A type *exists* because some package emits it — that is its definition. Field definitions are never duplicated anywhere else.
- **A family's `FAMILY_INTERFACE.md` additionally lists its cross-family seam types** (Tier 1 seam-in / seam-out) for discovery, plus any *pending* external types it consumes from a producer family that isn't built yet. Internal-only types are not re-listed there — they live solely in their emitting package's gate contract.
- **A consumer resolves a foreign type** by reading the producer family's `FAMILY_INTERFACE.md` at discovery time (§7), not from a central list.
- **The build-time compatibility assessment** derives its known-type set as the **union of every package's emitted types (gate contracts)** plus the **seam / pending types declared in each `FAMILY_INTERFACE.md`**. There is no hand-maintained master list, and this protocol carries no per-family enumeration.

### Allocation & governance rules

1. A type is allocated at build-time and recorded in the **emitting family's** `FAMILY_INTERFACE.md`.
2. A type name, once allocated, is **never reused** for a different meaning (deprecate instead — §15).
3. **Visibility is per gate contract, not per type** — the same type may be emitted `internal` (intra-family auto-bind) and/or `external` (cross-family seam). A type is *seam-capable* when at least one package emits it with `visibility: external`.
4. One package may emit multiple types.
5. Version bumps (semantic axis, §8.2) require a justification note in the owning family's interface/change log.
6. Package & family codes are kept globally unique at build-time; families mint entity IDs internally and the seam links them (§11).

> **Types whose producing family is not yet built** are declared as `external` seam-in references (marked pending) in the **consuming** family's `FAMILY_INTERFACE.md`, so a seam-in contract can name a type before its producer ships. They become ordinary owned entries when that family lands. This keeps forward references in the family that needs them — not in the shared protocol.

---

## Appendix B — Protocol Change Log

| Version | Date | Change |
|---------|------|--------|
| 1.0.0 | 2026-06-18 | Initial protocol — schema, behavior, matching stack, two versioning axes, capability-type vocabulary (PDLC seed), seam rules, lineage, approval model. Filed under CFA-04. |
| 1.1.0 | 2026-06-18 | Operational hardening (Phase 5): added §15 capability-type & seam lifecycle (CFA-17/G-E), §16 fabric audit log (CFA-18/G-F), §17 migration & coexistence (CFA-19/G-H), §18 malformed-marker handling (CFA-20/G-I), §19 static bindings vs runtime state (CFA-21/G-J). |
| 1.2.0 | 2026-06-18 | **Per-type scoped gate-in (§4.2 rework).** Gate-in requirements now scope mandatory/optional fields UNDER each consumed type (`consumes: - type / mandatory / optional`), replacing the flat `consumes-types` + global `mandatory`/`optional` lists. Fixes fan-in consumers incorrectly requiring fields from feeds that don't provide them (e.g. AI-DWG asking POLC/UXD for architecture fields). Universal floor (status==complete + entityId) moved to marker integrity (§18). Unified Appendix A vocabulary into one global table with a Seam-Capable flag (visibility is per-contract, not per-type). All 10 PDLC gate contracts + assessment/generator parsers updated. Assessment: PASS, 0 issues. |
| 1.3.0 | 2026-06-18 | **Minor gap resolutions (Phase 6, CFA-25): added §20** giving an explicit stance for G-K (trust boundary — untrusted foreign input + integrity check), G-L (one-to-many lineage — N markers via derivedFrom), G-M (glossary = §2), G-N (standalone-package — gate contract self-sufficient), G-O (fabric testing — deferred to family #2), G-P (protocolVersion interop — structural compatibility via §5 Step 1). |
| 1.3.1 | 2026-06-27 | **Vocabulary addition (no protocol-mechanic change): +CT-11 `data-surface@1`** (AI-DFE, PDLC, internal visibility — not seam-capable). Registered for the AI-DFE build (Phase E fabric registration). Like CT-10 (`orchestration-state`/AI-FLO), AI-DFE is a wildcard observer that consumes `"*"` and forms no capability edge; `data-surface` is its emitted type, consumed by internal tools/dashboards via `REGISTRY.json`, not by sibling packages. Packages may keep pinning protocolVersion 1.2.0 (additive change, §5 Step 1 / G-P tolerance). |
| 1.4.0 | 2026-07-10 | **Family-agnostic vocabulary (Appendix A de-enumerated).** Removed the hand-maintained global capability-type enumeration from Appendix A — it coupled every family through the shared, verbatim-synced protocol (each new type edited + re-synced this doc to all families), violating family self-containment (P5). Appendix A now defines only vocabulary **governance** (ownership, allocation, visibility, deprecation); **each family owns its types in its own `FAMILY_INTERFACE.md`**. Body refs updated (§9.2, §15.1/15.4, §18.1) to point at family interfaces. The build-time compatibility assessment now aggregates the known-type set from all families' `FAMILY_INTERFACE.md` tables instead of this doc. No matching-mechanic change — families pinning ≤1.3.1 remain valid (structural/doc change only). Prompted by SFLC/SXLC onboarding: their types live in their own interfaces, not here. |
| 1.5.0 | 2026-08-13 | **§21 Draft-First Gate Model (CFA-26).** Every stage writes its artifact to disk BEFORE requesting approval. The user approves based on reviewing the actual document, not a chat summary. Only `approved` artifacts count as stage-complete; downstream MUST NOT consume `draft` artifacts. Adds `status`/`approvedOn` to provenance front-matter and `draftedOn`/`approvedOn` to state file `completedStages[]`. No matching-mechanic change — external consumers still see only `status: complete` markers. PDLC note: PDLC packages already implement this pattern ("Save to → Saved to `{file_path}`"); §21 formalizes it and adds the status lifecycle. |
| 1.5.1 | 2026-08-13 | **§21.10 Interaction Scenarios & Q&A Lifecycle.** Codifies the four interaction patterns (autonomous, Q&A-then-produce, produce-with-gaps, post-review clarification) so Draft-First adapts to stages requiring user input before or after the draft. Adds `_[USER-INPUT-NEEDED: {description}]_` gap-marker convention. No mechanic change to §21.1–21.9 — purely additive scenario guidance. |
| 1.7.0 | 2026-09-09 | **§21.13 Gate Owners (delegated approval) (E6).** Dormant by default; activates only for a project that records a `gateOwners` map. Answers *which* user approves a gate on a programme where “the user” is not one person, keyed on the **same domains the family already routes drift by** so the party who dispositions a drift in a domain is the party who approves a gate in it. Delegation changes **who approves, never whether** — tiers, cards, digests and §13's validate-not-authorize rule are all untouched; a delegated approval is recorded as `approvedBy: user (gateOwner:{domain})`. Deputies are supported so an absent owner is a visible bottleneck rather than an unexplained stall. Deliberately does **not** attempt to detect a perfunctory approval. Same **sync caveat** as §21.11/§21.12: added to this family copy only. |
| 1.6.0 | 2026-09-07 | **§21.11 Gate Policy (per project).** Dormant by default; activates only for a project whose intake contract records `gatePolicy` as other than `full`. Adds `approvedBy: user \| policy` to §21.3's front-matter; defines the digest gate (advisory-tier stages under `gatePolicy: risk-tiered` write their draft as always, then log + continue instead of pausing for individual approval), the challenge window (open until the next locked gate), and phase batching (digests present together at the phase's first locked gate). Locked-tier gates are completely unchanged regardless of policy — §21.1–21.10 apply exactly as written. Does not amend §13 or Workflow-Discipline rule 3; is a formalization of the user-directed exception those already permit, never a new auto-progress mechanism. **⚠️ Sync note recorded at this edit (see):** this family copy's own Appendix B already carried 1.5.0/1.5.1 (Draft-First + §21.10) that the upstream canonical copy never received — that canonical is still at 1.4.0 with no §20/§21 at all. §21.11 is added here, to the family copy, in family-agnostic wording, exactly where §21 already lives; it is NOT added to the canonical in this pass, since doing so first requires backporting §20/§21 wholesale — a separate, larger repair tracked as not scope-crept into this change. |

---

## 21. Draft-First Gate Model

> **CFA-26.** Every package stage writes its artifact to disk BEFORE requesting approval. The user approves based on reviewing the actual document, not a chat summary. This is the DEFAULT gate behavior.

### 21.1 Principle

The gate operates in a **write-then-review** cycle. The AI completes its analytical work, writes the full artifact to disk with `status: draft`, then announces the file path and awaits user review. The user reads the actual document in their editor — not a summary in chat — and approves or requests changes.

### 21.2 Lifecycle

```
AI work → write artifact (status: draft) → user reviews actual file →
[revise loop if needed] → user approves → status: approved → gate passes
```

### 21.3 Artifact Status (front-matter)

Every generated `.md` carries a `status` field in its provenance front-matter:

```yaml
---
generatedBy: {package}
generatedVersion: {version}
source: {upstream}
generatedOn: {ISO-date}
ownership: generated | hybrid | user
status: draft | approved
approvedOn: {ISO-date}    # set when user approves
---
```

- **`draft`** — written to disk, awaiting user review. Downstream stages MUST NOT consume a draft artifact.
- **`approved`** — user has reviewed and confirmed. Workflow may advance; downstream packages may consume.

### 21.4 State File Integration

The package's state file (`*-state.md`) records per-stage artifact status:

```yaml
completedStages:
  - stage: {N}
    artifact: {path-to-artifact}
    status: approved          # draft | approved
    draftedOn: {ISO-8601}
    approvedOn: {ISO-8601}
```

A stage is only "completed" when its artifact reaches `approved`. The workflow MUST NOT advance past a stage whose artifact is still `draft`.

### 21.5 Chat Interaction Pattern

After writing the draft artifact:

```
✅ Stage {N} — {Stage Name} complete (draft written).

📄 Document: `{path-to-artifact}`

Please review the document and confirm:
- **Approve** — to finalize and advance to Stage {N+1}
- **Request changes** — describe what to revise
```

**PDLC note:** PDLC packages may include a brief metric summary (3–5 bullets: key counts, scores, highlights) alongside the file path. This is permitted — the invariant is that the full document lives on disk and the user's approval is against the file, not the summary. A metric summary aids quick orientation before the user opens the file.

### 21.6 Revision Loop

While an artifact is in `draft` status:
1. The user may request unlimited revisions.
2. The AI updates the file in place (same path).
3. After each revision, the AI re-announces: "Updated. Please review again."
4. The artifact remains `draft` until the user explicitly approves.
5. Approval keywords: "approved", "looks good", "proceed", "accept", "LGTM", or equivalent.

### 21.7 Rules

1. The artifact is written IMMEDIATELY on stage completion — no "approve to write" step.
2. A `draft` artifact MUST NOT be consumed by a downstream stage or package.
3. Only an `approved` artifact counts as "stage complete" in the state file.
4. The user may request unlimited revisions while in draft — the AI updates the file in place.
5. On approval, the AI updates the artifact's front-matter (`status: approved`, `approvedOn: {ISO-date}`) and the state file, then proceeds to the next stage.

### 21.8 External Visibility

- `draft` = internal to the producing package. The state marker shows `status: in-progress`.
- `approved` = the stage is done. The state marker may show `status: complete` (if ALL stages are done).
- Cross-family consumers (seam matching, §5) ONLY see `status: complete` markers — `draft` is invisible to them.
- This does NOT introduce a new approval mechanism at seam boundaries (P7 preserved) — `draft/approved` is internal to the producing package's lifecycle.

### 21.9 Relationship to §13 (Approval at Boundaries)

§13 states gates validate, not authorize. §21 refines this: the per-stage gate's approval IS the user confirming the written document. The seam boundary still trusts `status: complete` — it neither sees nor checks individual stage drafts.

### 21.10 Interaction Scenarios & Q&A Lifecycle

Not every stage is a pure "AI produces autonomously, writes, user reviews." Many stages require user input BEFORE or AFTER the draft. The draft-first principle adapts to all scenarios — the invariant is: **the artifact is the deliverable, not the chat; the user's approval is always against the file.**

#### Scenario A — Autonomous production

The AI has all inputs (from prior stages / upstream packages). It produces the artifact, writes to disk, presents the path.

```
AI produces → writes draft → user reviews file → approves
```

#### Scenario B — Q&A then produce (most common)

The AI needs user decisions or data before it can produce the artifact. It asks questions (via Q-blocks per `question-format-guide.md`), gathers answers, THEN writes.

```
AI asks questions → user answers → AI produces → writes draft → user reviews file → approves
```

The Q&A phase is normal stage execution — it is NOT the gate. The gate begins when the draft is written. "Stage completion" means "the AI has gathered sufficient input AND produced the artifact."

#### Scenario C — Produce with gaps, ask post-draft

The AI can produce most of the artifact but has gaps only the user can fill. It writes the draft with gaps marked `_[USER-INPUT-NEEDED: {what}]_`, asks the outstanding questions in chat, then updates the file in place once the user answers.

```
AI produces (partial) → writes draft (with gaps) → asks questions →
user answers → AI updates file → user reviews file → approves
```

The artifact stays `draft` throughout. The gap markers make the incomplete sections visible in the file itself.

#### Scenario D — User surfaces new information during review

The user reviews the draft and provides new data or corrections the AI didn't have. The AI asks a clarifying question if needed, updates the file, re-announces.

```
AI writes draft → user reviews → user provides new info →
AI asks clarification (if needed) → AI updates file → user re-reviews → approves
```

This is an extension of the §21.6 revision loop — revisions can be AI-initiated (asking a question) or user-initiated (providing corrections).

#### Rules for all scenarios

1. **The Q&A phase precedes OR follows the draft write — never replaces it.** Regardless of how many questions are asked, an artifact is always written to disk before the gate can pass.
2. **A draft with gaps is still a draft.** Mark gaps with `_[USER-INPUT-NEEDED: {description}]_`. The file exists on disk; the user can see what's complete and what's pending.
3. **The gate approval is always against the file.** Whether Q&A happened before, after, or both — the user's final "approve" confirms the artifact as written, not a chat message.
4. **AI-initiated questions during draft are part of the revision loop.** The AI may ask questions after writing the draft. The artifact remains `draft` until all gaps are resolved AND the user approves.
5. **No approval without a complete artifact.** The AI MUST NOT request gate approval while `_[USER-INPUT-NEEDED]_` markers remain in the file. Resolve all gaps first, then present for approval.

### 21.11 Gate Policy (per project)

> **This section is dormant by default.** It activates only for a project whose intake contract records a `gatePolicy` parameter set to something other than `full` — today that is the PDLC family's `project-intake@1.0` (`contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md`). A family that has not registered a `gatePolicy` field in its own intake contract behaves exactly as §21.1–21.10 already describe; nothing here changes for it.

**What this section is not.** §21.11 does not amend §13 (gates validate, they do not authorize) and does not touch Workflow-Discipline rule 3 ("do not skip, reorder, combine, or auto-progress past a gate on your own initiative — the user may direct any of these; when they do, confirm it and log it"). §21.11 is a **user direction under that existing rule**, formalized into a repeatable pattern — it is not a new kind of gate, and it never applies to a gate the project's own intake contract has not opted into.

**`gatePolicy: full` (the default).** Every gate behaves exactly as §21.1–21.10 describe. No package, at any stage, reads or reacts to a `gatePolicy` field under this value — behavior is byte-identical to a project that never registered the field at all.

**`gatePolicy: risk-tiered`.** Each stage in a package's stage table carries a **`gateTier`** classification (`locked` | `advisory`), declared once by the package's own domain persona at build time — never inferred at runtime, never per-project. A stage is `locked` when its primary artifact seeds a governed element, a contract, or a phase/program boundary; every other stage is `advisory`.

- **`locked` gates are completely unchanged** — §21.1–21.10 apply exactly as written, regardless of `gatePolicy`.
- **`advisory` gates become digest gates:** the artifact is still written to disk as `status: draft` (Draft-First is never skipped — §21.1 always applies), but instead of pausing for approval, the package announces that policy `risk-tiered` applies, writes a short digest (stage, artifact path, a 3–5 bullet summary) alongside the artifact, logs the decision in the project's Decision_Log with the digest reference, and continues to the next stage.
- **Front-matter gains one value.** §21.3's `approvedOn` field is joined by `approvedBy: user | policy` — `user` for every gate approved in the ordinary way, `policy` for a digest gate whose silence was authorized by the recorded `gatePolicy: risk-tiered` direction, never by the AI's own initiative.
- **Challenge window.** A digest gate stays open to challenge until the next `locked` gate. Challenging it reopens that one artifact as a normal gate (§21.1–21.10, full review); nothing else already digested reopens.
- **Phase batching.** When a phase contains one or more digest gates, they are presented together — as a batch, not individually — at that phase's first `locked` gate, immediately before that locked gate's own approval step. A `full`-policy project never batches; every gate is presented on its own, as today.
- **Never silent.** A digest gate is not the same as no gate — the digest is always written to disk and always listed (in the state file and in the project's governance data) even though the user was not asked to approve it individually. "Silent" would mean nothing is recorded; that is never permitted here.

**Rollback.** Switching `gatePolicy` back to `full` is one Decision_Log entry. It never reopens an artifact already at `status: approved` (whether `approvedBy: user` or `approvedBy: policy`) — only gates from that point forward run under the restored policy.

**Extension activation can flip a stage's tier mid-project.** A stage classified `advisory` at build time may, for a specific project, produce a genuinely locked element once an extension is activated (e.g., an opt-in extension that turns a narrative stage into one that seeds a governed contract). When that happens, the stage's `gateTier` is `locked` for that run, regardless of its declared default — the classification is evaluated per stage-instance against what it actually produced, not applied blindly from the package's static table.

### 21.12 Gate Card (one gate experience across packages)

> **Presentation, not authority.** §21.12 changes nothing about what a gate validates (§13), when it fires (§21.1–§21.10), or who approves it (§21.11). It fixes the **shape** in which every package presents a gate, so a person moving between packages — or a family entry point rendering several packages' gates in one view — sees the same card every time. Packages own their cards; an orchestrator only renders them.

Every gate presentation carries, in this order:

| Field | Content |
|---|---|
| **Package · Stage** | `AI-{XXX} · Stage {N}: {name}` |
| **Artifact** | The path written to disk (§21.1 — always before approval) and its `status` |
| **Evidence** | 3–5 bullets: what the artifact establishes, drawn from the artifact itself (a PDLC package may add the §21.5 metric summary) |
| **Gaps** | `_[USER-INPUT-NEEDED]_` markers still open, or "none" — a card with open gaps never asks for approval (§21.7) |
| **Approval** | The verbs: **Approve · Revise · Reject** (§21.5); under `gatePolicy: risk-tiered` an `advisory` gate renders the same card as a digest with `approvedBy: policy` and the challenge affordance (§21.11) |
| **Provenance** | One line naming the producing package, stage, and the source artifacts it read — always visible, never elided |

**At a package's final gate — the hand-off line.** When the gate being presented is the one whose approval sets the package's marker to `status: complete`, the card ends with a hand-off line so the user sees what happens *after* they approve, before they approve it:

- the successor package(s) the family bindings name (or "end of chain", or "fan-in: waiting for {N} feeds");
- the project's recorded **`handoffMode`** — `manual`: *"AI-FLO will present the hand-off for your confirmation"*; `autonomous`: *"AI-FLO will start AI-{XXX} in a fresh session — change with `HND__ mode manual`"*;
- the one thing that never changes either way: the successor's own gates run under the project's `gatePolicy`, exactly as here.

An elected hand-off (`autonomous`) is a **user direction** recorded once in the governance spine (the family's `PROJECT_PARAMETER_INTAKE_CONTRACT.md`), not a gate behaviour — this section only makes it visible on the card at the moment it becomes relevant.

### 21.13 Gate Owners (delegated approval)

> **Who approves, not whether.** §21.13 changes nothing about what a gate validates (§13), when it fires (§21.1–§21.10), how it is presented (§21.12), or which gates can be batched into a digest (§21.11). It answers one question those sections leave open: **when a gate says "the user approves", which user?** On a single-team project the answer is obvious and this section is dormant. On a programme with several teams and several domains, "the user" is not a person — and a gate whose approver is unnamed is a gate that waits for whoever happens to be looking.

**Dormant by default.** Absent a gate-owner map, every gate behaves exactly as it does today: the person running the session approves. Adding the map does not add a gate, remove a gate, or change any gate's tier.

#### The map

Recorded once per project, alongside the other intake parameters:

```yaml
gateOwners:                      # optional; absence == today's behaviour
  architecture: "{role or named person — the architecture board where one exists}"
  product:      "{product owner}"
  ux:           "{design lead}"
  data:         "{data owner — defaults to architecture when unset}"
  infrastructure: "{platform lead — defaults to architecture when unset}"
  default:      "{who approves anything not matched above}"
```

**Keyed on domain, not on package.** The domains are the ones the family already routes drift by (`driftRouting` in the family's AI-FLO overlay) — reused so that the person who dispositions a drift in a domain is the same person who approves a gate in it. A second, package-keyed scheme would let those two diverge, and the first time they did, nobody would know which one was authoritative.

#### What delegation does and does not change

| | |
|---|---|
| **Changes** | Which named party's approval satisfies a gate, and whose absence blocks it |
| **Does not change** | That the gate must be satisfied. Delegation moves the decision to someone closer to it — it never converts a gate into a notification |
| **Does not change** | The tier. A `locked` gate stays locked when it is delegated; §21.11's digest treatment applies to `advisory` gates regardless of who owns them |
| **Does not change** | The card. §21.12's card is rendered identically, with the owner named in the Approval row |

**A delegated approval is recorded with the approver's identity**, in the artifact front-matter alongside §21.11's `approvedBy` — `approvedBy: user` becomes `approvedBy: user (gateOwner:architecture)`. An approval whose approver is not recorded is indistinguishable from one taken by whoever ran the session, which is the accountability the map exists to establish.

#### Two failure modes this exists to close, and one it deliberately does not

- **The unnamed approver.** Without a map, a multi-domain programme's gates are approved by whoever is at the keyboard. That is fine when it is one person's project and corrosive when it is not, because the approval carries authority the approver may not have.
- **The absent approver.** With a map, an approver who is unavailable is a *named* bottleneck with a named substitute, rather than a stalled gate nobody can explain. **Every entry may carry a deputy**; an owner with no deputy is a single point of failure the map now makes visible instead of creating.
- **Not closed on purpose: the approver who rubber-stamps.** Naming an owner does not make the review real. No mechanism here attempts to detect a perfunctory approval, and one that claimed to would be worse than none.

#### Where each package states it

Every package's gate step reads the map when one exists and names the owner in its card's Approval row. Packages do not each carry their own copy of the map or their own defaults — one map, read where the gate is presented. A domain with no entry falls to `default`; `default` with no entry falls to today's behaviour, which is the correct floor rather than an error.

> **⚠️ Sync note (see), same as §21.11 and §21.12.** §21.13 is added to this **family copy**, in family-agnostic wording, where §21 already lives. It is not added to the upstream canonical, which is still at 1.4.0 with no §20/§21 at all — backporting §20/§21 wholesale is the separate repair tracks, and doing it here would scope-creep this change.

---

*Copied to each family root per the LICENSE/NOTICE bootstrap pattern | Authored under #persona-process-designer + #persona-cto-architect | CFA-04*
