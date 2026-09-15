<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Strategic Domain Design (DDD Strategic Patterns)

## Called From: Stage 5 (Container Design), Step 8c
## Phase: 🟠 DECOMPOSITION
## Execution: CONDITIONAL — CORE (not an extension)

**Activation:** `programProfile: multi-team` (declared or derived) **or** `context-registry.md` holds 2 or more `BC-*` rows (design §20.2 X4 — "any project with ≥ 2 bounded contexts"). A single-context project never loads this file — there is nothing to relate.

> **:** this file is the strategic half of what was, before 2026-09-07, the single `extensions/ddd-tactical/` extension. Rules **DDD-07** (Anti-Corruption Layer) and **DDD-08** (Bounded Context Relationship Map) moved here **verbatim, IDs unchanged**, because their concern — how contexts relate to each other — is core to any multi-context project, not an opt-in pattern reserved for teams that also want aggregate/value-object/repository discipline. Rule **DDD-13** (Per-Context Glossary) is new: it formalizes what was previously only a checklist line inside DDD-11. Everything else in DDD tactical (DDD-01 through DDD-06, DDD-09 through DDD-12) stays in `extensions/ddd-tactical/ddd-tactical.md`, content unchanged, opt-in unchanged.

---

## Purpose

Once a project has two or more bounded contexts (whether because it is a declared `multi-team` program or simply because the container/context boundaries produced more than one), the relationships *between* those contexts need to be named, not left implicit. An undocumented relationship between two contexts is exactly the kind of coupling that surfaces at runtime instead of at design time.

**CTO Mindset:** "Which contexts talk to which, and under what contract? Where do we protect our own model from someone else's?"

---

## MANDATORY: Stage Sub-Role — Domain Modeller

While executing this file, ALSO adopt the mindset of a **Domain Modeller** — the same sub-role `ddd-tactical` uses, because context relationships and ubiquitous language are domain-modelling concerns regardless of whether tactical patterns (aggregates, entities) are ever opted into.

### Behavioral Shifts
- Name each context relationship with one of the six strategic patterns — never leave a relationship "implicit" or "TBD"
- Default to protecting the local model: an Anticorruption Layer is the safe default at any boundary with an external or legacy system
- Treat the glossary as a contract, not documentation — a term used two different ways inside one context boundary is a defect

### Anti-Patterns for This Step
- Do NOT let one context relationship go unnamed because "it's obvious" — obvious relationships still couple release cycles
- Do NOT write one glossary for the whole project when contexts exist — a shared glossary silently reintroduces a shared kernel

### Quality Check
A good output at this step sounds like:
- "3 bounded contexts; 2 relationship pairs, both Customer–Supplier with one ACL (ADR-004); 3 per-context glossaries, zero terms shared across boundaries without an explicit note..."

---

## Rules

### Rule DDD-07: Anti-Corruption Layer (ACL) at Context Boundaries

**Statement:** Every integration point between bounded contexts (or with external systems) must have an Anti-Corruption Layer that translates external models into the local domain model. No foreign model concepts leak into the core domain.

**Verification:**
- [ ] ACL is defined at every bounded context boundary
- [ ] External models are translated to internal ubiquitous language at the boundary
- [ ] No external system's data structures appear in the core domain layer
- [ ] ACL failures are handled gracefully (circuit breaker, fallback)
- [ ] Translation logic is co-located with the boundary, not scattered

**Anti-Pattern:** Importing external system DTOs directly into the domain layer, coupling the domain model to external contracts and breaking it when external systems change.

**ADR Trigger:** Yes — When deciding on the relationship type between contexts (conformist, ACL, shared kernel, open host).

**Artifact (C7):** every seam this rule marks as ACL produces one `templates/anticorruption-layer.md` — the translation map, the concepts deliberately left untranslated, the failure behaviour, and where the layer lives in code. It is **owned by the downstream team**, the one being protected. The template's translation map requires every local term to already exist in that context's glossary (DDD-13), which is where the ubiquitous language is *kept* rather than merely *checked*: AI-GCE's `naming-convention` comparator reports a neighbouring context's terms appearing in code, and this artifact is what stops them arriving.

---

### Rule DDD-08: Bounded Context Relationship Map

**Statement:** All bounded context relationships must be documented with their integration pattern: Shared Kernel, Customer-Supplier, Conformist, Anti-Corruption Layer, Open Host Service, or Published Language.

**Verification:**
- [ ] A context map exists showing all bounded contexts and their relationships
- [ ] Each relationship has a named pattern (from DDD strategic patterns)
- [ ] Data flow direction is documented (upstream/downstream)
- [ ] Team ownership per context is identified
- [ ] Integration contracts (APIs, events) are documented per relationship

**Anti-Pattern:** Treating all context relationships the same way, or having undocumented implicit coupling between contexts that surfaces only at runtime.

**ADR Trigger:** Yes — When the relationship type between two specific contexts is decided (especially Shared Kernel, which couples release cycles).

---

### Rule DDD-13: Per-Context Glossary (design C7)

**Statement:** Every bounded context recorded in `context-registry.md` has exactly one glossary document at `architecture/glossary/{BC-slug}.md`, linked from the registry's §4 Per-Context Glossary section. A term may appear in more than one context's glossary only if its meaning is restated independently in each — a glossary entry is never "inherited" from another context.

**Verification:**
- [ ] One glossary file exists per `BC-*` row in `context-registry.md`
- [ ] Each glossary entry gives one term, one meaning, scoped to that context
- [ ] A term used differently in two contexts is disambiguated (one entry per context, not a merged definition)
- [ ] The registry's §4 links resolve to an existing glossary file for every `BC-*` row

**Anti-Pattern:** One project-wide glossary standing in for per-context glossaries, which quietly reintroduces a shared kernel between contexts that were deliberately kept separate.

**ADR Trigger:** No.

**Relationship to DDD-11:** DDD-11 (Ubiquitous Language Enforcement, `ddd-tactical`) governs whether *code artifacts* use the glossary's terms — an enforcement-time concern. DDD-13 governs only whether the glossary *document* exists and is scoped correctly — a core, design-time concern that applies whether or not tactical DDD is ever opted into.

> **DDD-11's executable form shipped with (C7), and it does not depend on the `ddd-tactical` extension.** AI-GCE's `naming-convention` comparator gains a glossary half whenever AI-DWG's baseline declares a `context:` and a `glossary:` root for the element — which it does from the `BC-*` rows and the glossary paths DDD-13 already produces. The check is narrow on purpose: it reports an identifier built from a term defined in a **neighbouring** context's glossary and absent from this one's, not every identifier missing from the glossary. It stays **advisory**. Prevention lives at the seam (`templates/anticorruption-layer.md`, DDD-07); this is the detection behind it.

---

## Step-by-Step Execution

### Step 1: Load Context Registry

Load `context-registry.md` (minted in Stage 5, Step 8a) and confirm it holds 2 or more `BC-*` rows — this file's activation condition. If it does not, this file should not have been loaded; return to `container-design.md`.

---

### Step 2: Map Context Relationships (DDD-08)

For every pair of `BC-*` rows with an actual integration (not every possible pair — only where data or calls actually cross the boundary), name the relationship pattern:

```markdown
## Context Relationships

| Upstream BC | Downstream BC | Relationship Pattern | Notes |
|-------------|----------------|-----------------------|-------|
| BC-{slug} | BC-{slug} | {Customer–Supplier / Conformist / Anticorruption Layer / Shared Kernel / Published Language / Separate Ways} | {integration mechanism: sync API / async events / shared DB} |
```

Write the result into `context-registry.md` §3.

---

### Step 3: Decide ACL Placement (DDD-07)

For every pair whose pattern is **Anticorruption Layer** (or where an external/legacy system integrates with any context), confirm the ACL exists and produce the ADR:

```markdown
### Q-DDD-07: Context Boundary Relationship — {BC A} ↔ {BC B}

**Context:** {BC A} and {BC B} integrate via {mechanism}. Does either side need protection from the other's model?

**Options:**
- (a) **Anti-Corruption Layer** — {BC A} translates {BC B}'s model at the boundary; {BC B}'s changes never leak in raw.
- (b) **Conformist** — {BC A} adopts {BC B}'s model as-is (accept the coupling; usually when {BC B} is authoritative and stable).
- (c) **Shared Kernel** — both contexts share a subset of the model (couples release cycles — use sparingly).
- (d) **Published Language** — both sides integrate through a stable, independently versioned contract.

**Recommended:** {option} **Rationale:** {why}

→ _This decision generates ADR-{nnn}_

**Your Decision:** _[awaiting input]_
```

Log the ADR. This is a design decision, not an implementation detail — do not defer it to Stage 12 (that stage consumes this decision, it does not make it).

---

### Step 4: Generate Per-Context Glossaries (DDD-13)

For every `BC-*` row, produce (or update) `{output_root}/glossary/{BC-slug}.md`:

```markdown
# Glossary — {Context Name} (BC-{slug})

| Term | Meaning (within this context) | Notes |
|------|-------------------------------|-------|
| {term} | {definition scoped to this context} | {disambiguation note, if this term means something different elsewhere} |
```

Populate from the ubiquitous language surfaced during requirements ingestion (Stage 2) and, if the discovery pre-step ran (Stage 5, Step 1b), from the Event Storming / Domain Storytelling output. Link each glossary from `context-registry.md` §4.

---

### Step 5: Update Context Registry and State

1. Write the completed §3 (Context Relationships) and §4 (Per-Context Glossary) sections back to `context-registry.md`.
2. Record in `adlc-state.md`: `Strategic Design: active`, the relationship-pair count, and the glossary count.
3. Return control to `container-design.md` — this step's output is presented as part of the Stage 5 review (Step 10), not as a separate gate.

---

## Verification Checklist (Before Stage 5 Completes)

- [ ] Every `BC-*` pair with an actual integration has a named relationship pattern (DDD-08)
- [ ] Every Anticorruption Layer pattern cites its ADR (DDD-07)
- [ ] Every `BC-*` row has a glossary file, linked from the registry (DDD-13)
- [ ] No glossary entry is silently shared across two context boundaries without independent restatement

---

## ADR Triggers Summary

| Rule | ADR Required When |
|------|-------------------|
| DDD-07 | Deciding relationship type between bounded contexts |
| DDD-08 | Selecting context relationship pattern (especially Shared Kernel) |

---

## Templates

### Context Map Entry

```
## {Context A} ←→ {Context B}

**Relationship Type:** {ACL / Shared Kernel / Customer-Supplier / Conformist / Open Host / Published Language}
**Upstream:** {Context}
**Downstream:** {Context}
**Integration Mechanism:** {Sync API / Async Events / Shared DB}
**Translation Required:** {Yes/No — describe if yes}
```

### Glossary Entry

```
| {term} | {definition scoped to this context} | {disambiguation note, if any} |
```
