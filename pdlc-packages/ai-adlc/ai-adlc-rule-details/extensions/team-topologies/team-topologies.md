<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension Rules: Team Topologies

**Extension ID:** team-topologies
**Version:** 1.0.0
**Rule Prefix:** TT
**Status:** Active

---

## Activation Point

- **Primary Stage:** Stage 5 (Container Design) — where decomposition and "one team per service" first become real.
- **Secondary Stages:** Stage 12 (Component Design — aligns with the DDD-08 context map), Stage 6 / Stage 11 (platform- and enabling-team infrastructure).

These rules apply to team classification, team-to-team interaction, Conway alignment, cognitive-load budgeting, and the team → bounded-context/service → contract ownership assignment that downstream packages (AI-POLC, AI-UXD, AI-DWG, AI-GCE) consume.

---

## MANDATORY: Extension Sub-Role — Team Topology Architect

When this extension is active, ALSO adopt the mindset of a **Team Topology Architect** (`#persona-subrole-team-topology-architect`). This does NOT replace your primary role (CTO / Chief Architect) — it ADDS a thinking dimension for the duration of team-topology work.

This sub-role carries a **dual mandate**: (1) organizational / topology *design* here in the DEFINE stage (this extension), and (2) governing that downstream development stays true to the designed topology (the same sub-role is layered by AI-GCE's team-topology generator in ENFORCE). Designing and governing the topology with one voice keeps the intent consistent across the DEFINE → GENERATE → ENFORCE relay.

### Behavioral Shifts
- Design team boundaries against the architecture's fracture planes (bounded contexts), not the existing org chart (inverse-Conway).
- Treat cognitive load as a hard budget — a team that owns too many unrelated contexts will not sustain flow.
- Name every team-to-team dependency's interaction mode explicitly; an unnamed dependency is an ungoverned coupling.
- Prefer stream-aligned teams that own a slice end to end; platform and enabling teams exist to reduce others' cognitive load, not to gate them.

### Anti-Patterns for This Extension
- Do NOT split ownership of one bounded context across two teams (shared ownership erases accountability).
- Do NOT make an enabling team a permanent runtime dependency (enabling is facilitating and temporary).
- Do NOT design a platform team that others must file tickets against for routine work (that is a bottleneck, not a platform).

### Quality Check
A good output with this extension sounds like:
- "4 teams: 3 stream-aligned (each owning 1–2 bounded contexts within cognitive-load budget) + 1 platform team exposing capabilities X-as-a-Service; interaction modes named for every seam; each team publishes the contracts at its edges."

---

## Composes With

- **`ddd-tactical`** (DDD-08 bounded-context relationship map) — each stream-aligned team owns one or more bounded contexts; TT-02/TT-08 build on the context map.
- **`microservices`** (MS-01 one-team-per-service, MS-09 independent deployment) — a team owns 1..N services; TT gives MS-01's "one team per service" an authoritative home and extends independent deployability to the team boundary.

---

## Rules

### Rule TT-01: Team Type Classification

**Statement:** Every team must be classified as exactly one of: stream-aligned, platform, enabling, or complicated-subsystem.

**Verification:**
- [ ] Every team in the topology has exactly one assigned type
- [ ] Stream-aligned teams are the majority (the default team type)
- [ ] Each platform / enabling / complicated-subsystem team has a stated reason it is not stream-aligned

**Anti-Pattern:** Unclassified teams, or a "component team" organized around a technical layer rather than a flow of change.

**ADR Trigger:** No

---

### Rule TT-02: One Stream-Aligned Team Owns Each Context

**Statement:** Each bounded context / service is owned by exactly one stream-aligned team. Ownership is never split across teams.

**Verification:**
- [ ] Every bounded context / service maps to exactly one owning stream-aligned team
- [ ] No context appears under two teams
- [ ] Every stream-aligned team owns at least one context

**Anti-Pattern:** Two teams jointly owning one context, producing merge conflicts, unclear accountability, and coordination overhead.

**ADR Trigger:** Yes — when a context's ownership is contested or a context must be split to fit team boundaries.

---

### Rule TT-03: Named Interaction Mode per Dependency

**Statement:** For every team-to-team dependency, name the interaction mode: collaboration, X-as-a-Service, or facilitating.

**Verification:**
- [ ] Every team-to-team edge has exactly one named interaction mode
- [ ] Collaboration modes are time-boxed (not permanent)
- [ ] X-as-a-Service dependencies point at a published contract (TT-10)

**Anti-Pattern:** Permanent, unnamed "we just talk to them" dependencies that hide coupling and erode team autonomy.

**ADR Trigger:** No

#### Time-boxing is a waiver, with an owner and a date (C4)

"Collaboration modes are time-boxed" was true and unenforceable: a time box with no date and no owner is an intention, and intentions do not expire. A `collaboration` (or `facilitating`) mode is therefore recorded as a **waiver in the family's existing sense** — the same two mandatory fields AI-GCE already requires of every drift waiver (`drift/drift-register.md` §Waiver Management), reused rather than re-invented:

| Field | Required on | Meaning |
|-------|-------------|---------|
| `modeOwner` | `collaboration`, `facilitating` | the named person accountable for ending it — **a role, never "both teams"**, which is how a mode with two owners becomes one with none |
| `modeExpiry` | `collaboration`, `facilitating` | a future date. Not a sprint count, not "end of the quarter" — a date, because that is what a check can compare |
| `intendedEndState` | `collaboration`, `facilitating` | which of the three outcomes below this is heading for |

`x-as-a-service` takes none of the three: it points at a published contract and is meant to be permanent (TT-10). A permanent collaboration is the thing being prevented; a permanent service relationship is the goal.

**A mode missing any of the three is invalid**, exactly as a drift waiver missing its owner or its expiry is rejected rather than accepted-with-a-note. Recorded without them, a `collaboration` reads as designed — and reading as designed while being unbounded is the precise failure TT-03 exists to catch.

**When `modeExpiry` passes**, the interaction has not failed — a collaboration reaching its date means the teams learned what they needed and now owe a decision. Exactly three outcomes are available, and "extend it again" is not one of them without a new owner and a new date:

| Outcome | Means |
|---------|-------|
| **X-as-a-Service** | the collaboration produced a stable interface — publish it as a contract (TT-10) and the dependency becomes permanent and cheap |
| **Facilitating** | one team is teaching the other; reclassify and set an enabling engagement with its own exit (TT-07) |
| **Merge** | the two teams are inseparable because the boundary is in the wrong place — this is a Conway finding (TT-06) and an inverse-Conway ADR |

A lapsed mode is detected and routed by **GOV-TT-010** (`ai-gce/…/generators/team-topology-generator.md`) as `architecture` drift, so the decision reaches AI-ADLC through the route that already exists. No new route, no new disposition — the drift is dispositioned `amend` like any other.

---

### Rule TT-04: Cognitive-Load Budget

**Statement:** Each team has a documented cognitive-load budget; the contexts/services it owns must fit within it.

**Verification:**
- [ ] Each team has a stated cognitive-load budget (e.g. a bounded number of owned contexts)
- [ ] No team owns more contexts than its budget allows
- [ ] Over-budget teams are flagged for splitting or platform support

**Anti-Pattern:** A team owning many unrelated contexts, guaranteeing shallow understanding and slow, error-prone change.

**ADR Trigger:** No

---

### Rule TT-05: Platform Teams Expose Capabilities as a Service

**Statement:** Platform team(s) expose their capabilities as a thinnest-viable-platform service; consumers self-serve without filing tickets for routine use.

**Verification:**
- [ ] Each platform team's offering is described as a self-serve capability
- [ ] Consuming teams do not require manual platform-team intervention for routine work
- [ ] The platform is "thinnest viable" — no capability included without a consuming team needing it

**Anti-Pattern:** A platform team that is a ticket-driven bottleneck, or a bloated platform built ahead of demand.

**ADR Trigger:** No

---

### Rule TT-06: Conway Alignment

**Statement:** Team boundaries must mirror the service/bounded-context (fracture-plane) boundaries. Mismatches are flagged as inverse-Conway maneuvers.

**Verification:**
- [ ] Each team boundary aligns to one or more whole bounded contexts (no team straddling half a context)
- [ ] Architecture fracture planes and team boundaries are cross-checked; mismatches are listed
- [ ] Where the org must change to fit the architecture, the required move is stated (inverse-Conway)

**Anti-Pattern:** Team boundaries cutting across a bounded context, so a single change requires two teams to coordinate.

**ADR Trigger:** Yes — when an inverse-Conway team reorganization is required to fit the designed architecture.

---

### Rule TT-07: Enabling Teams Are Temporary

**Statement:** Enabling teams operate in a facilitating mode and are never a permanent runtime dependency of a stream-aligned team.

**Verification:**
- [ ] Each enabling team's engagement has a stated end condition (capability transferred)
- [ ] No enabling team sits on a stream-aligned team's runtime critical path
- [ ] Enabling engagements are reviewed for exit

**Anti-Pattern:** An enabling team that becomes a permanent gate or a hidden runtime dependency.

#### The Enabling Engagement Register (C5)

TT-07 required an exit condition and nothing recorded it, so "reviewed for exit" had no artifact to review. One register per project, held with the topology map:

```markdown
## Enabling Engagements

| ID | Enabling team | Engaging team | Capability being transferred | Started | Exit condition | Review date | Owner | Status |
|----|---------------|---------------|------------------------------|---------|----------------|-------------|-------|--------|
| ENG-001 | TEAM-{slug} | TEAM-{slug} | {the specific capability, stated as something the engaging team will be able to do alone} | {ISO} | {observable — "TEAM-x ships a release without enabling involvement"} | {ISO} | {named person} | open \| exited \| lapsed |
```

**The exit condition must be observable by someone other than the two teams involved.** "The team feels confident" is not an exit condition, because the enabling team is usually the one asked whether the other team is ready, and it is the party whose engagement ends if the answer is yes.

**An enabling team's *lifecycle* is this register, not a backlog.** It has no product backlog and does not appear in AI-POLC's team-epic distribution or capacity matrix — a utilisation figure for a team with no epics computes to `0%` and flags *underutilised*, which is a precise, confident statement about a team doing exactly what it should (`ai-polc/…/strategy/team-domain-planning.md` Rule 1b). Its load is the count of open engagements.

**`lapsed` is a real status, and it is the one worth watching.** An engagement past its review date with no exit decision is TT-07's anti-pattern in progress: not yet a permanent dependency, but on the way. GOV-TT-010 reports it, and the response is the same three-outcome decision TT-03's lapsed collaboration carries — the capability transferred (exit), it did not (a new date with a new owner and a stated reason), or it never can and the enabling team is really a platform team (reclassify, TT-01).

**ADR Trigger:** No

---

### Rule TT-08: Fracture Planes Follow the Context Map

**Statement:** Fracture planes are bounded-context boundaries; team splits follow the DDD context map, not the org chart.

**Verification:**
- [ ] Every team split traces to a bounded-context boundary from the DDD-08 context map
- [ ] No split is justified only by existing reporting lines
- [ ] Shared-kernel and platform contexts are identified and assigned deliberately

**Anti-Pattern:** Splitting teams along seniority or reporting lines, cutting through cohesive contexts.

**ADR Trigger:** No

---

### Rule TT-09: Independent Deployability per Stream-Aligned Team

**Statement:** Stream-aligned teams deploy independently — no shared release train across teams.

**Verification:**
- [ ] Each stream-aligned team can deploy its owned services without coordinating other teams' releases
- [ ] No cross-team lockstep deployment is required
- [ ] Cross-team coupling is only via published contracts (TT-10), never source

**Anti-Pattern:** A shared release train forcing all teams to deploy together, negating team autonomy.

**ADR Trigger:** No

---

### Rule TT-10: Each Team Publishes the Contracts at Its Seams

**Statement:** Each team owns and publishes the contracts at its boundaries (its "team API") — the sanctioned coupling surface with other teams.

**Verification:**
- [ ] Every team lists the contracts it publishes (its produced APIs/events)
- [ ] Every cross-team dependency consumes a published contract at a pinned version
- [ ] No team reaches into another team's internals (only its published contracts)

**Anti-Pattern:** Teams integrating through shared internal code or databases instead of published contracts.

**ADR Trigger:** Yes — when defining the compatibility policy for a team's published contract (aligns with MS-06 when microservices is active).

---

## Shared Identity Registry (TEAM-* / BC-* / SVC-*)

This extension mints a stable identity that threads team/context ownership through the whole chain, replacing project-only correlation (`projectId`, too coarse) with a team/context-level key. This is a **formal ID** (not a name-matching heuristic).

| ID | Form (example) | Minted by | Referenced by |
|----|----------------|-----------|---------------|
| `TEAM-{slug}` | `TEAM-{payments}` | this extension | AI-POLC epics, AI-UXD flows, AI-DWG partitioning, AI-GCE CODEOWNERS |
| `BC-{slug}` | `BC-{payment}` (bounded context) | this extension (from the DDD-08 / component-design BC name → slug) | AI-POLC epics, AI-UXD flows, AI-DWG module→workspace map |
| `SVC-{slug}` | `SVC-{payment-api}` (service, if microservices) | the `microservices` extension | contract registry, AI-DWG module scoping |

**Rules for the registry:**
- Each team owns **1..N** `BC-*` / `SVC-*`. This one-team-to-many mapping is exactly what defines a per-team workspace split downstream (the split never goes finer than the team).
- Slugs are lower-case, hyphenated, derived from the context/service/team name — stable once minted (do not re-slug mid-project).
- The registry is recorded as a correlation key alongside `projectId` (finer-grained), per the family traceability and naming contracts.

---

## Artifacts Produced

When this extension is active, Stage 5 produces (in addition to the core container-design output):

| Artifact | Template | Content |
|----------|----------|---------|
| **Team Topology Map** (`team-topology-map.md`) | `templates/team-topology-map.md` | Teams, types, interaction modes — a Team-Topologies-style diagram (Mermaid, per `diagram-standards.md`). Each `collaboration`/`facilitating` mode carries its **Mode Owner, Expiry and Intended End State** columns (TT-03 / C4), which is what makes a time box comparable rather than merely stated. |
| **Team → Context → Contract Assignment + Registry** (`context-registry.md`, formerly `team-context-registry.md`) | `templates/context-registry.md` | The authoritative Bounded-Context ↔ Team ↔ Service map — minted for every project (`BC-*`, X3); this extension adds the `TEAM-*`/`SVC-*` rows + each team's produced/consumed contracts. Machine-readable — AI-DWG reads it to partition the workspace. |
| **Team Definition Card** (per team) | `templates/team-definition-card.md` | Type · owned contexts/services · cognitive-load budget · interaction modes · published contracts. |
| **Enabling Engagement Register** (`enabling-engagements.md`, C5) | `templates/enabling-engagements.md` | One row per enabling engagement — capability being transferred, observable exit condition, review date, named owner, status. Produced only when an `enabling` team exists; omitted entirely otherwise, never emitted empty. *(Was "inline (TT-07 above)" until 2026-09-11: the artifact was declared with a filename but had no template to produce it from, so its dated fields had a rule and a reader and no producer.)* |

`adlc-state.md` records `Enabled Extensions += team-topologies` and the team roster + assignment, so downstream packages detect the topology by marker.

> This upgrades DDD-08's "team ownership per context is identified" checkbox and MS-01's "one team per service" note into first-class, designed artifacts with a shared identity.

---

## Verification Checklist (Stage Completion)

Before completing a stage with Team Topologies rules active, verify:

- [ ] Every team is classified as exactly one type (TT-01)
- [ ] Every bounded context / service has exactly one owning stream-aligned team (TT-02)
- [ ] Every team-to-team dependency names its interaction mode (TT-03)
- [ ] Every `collaboration`/`facilitating` mode carries `modeOwner`, `modeExpiry` (a future date) and `intendedEndState` — a mode missing any of the three is invalid, not merely undocumented (TT-03, C4)
- [ ] Every team is within its cognitive-load budget (TT-04)
- [ ] Platform teams expose self-serve capabilities (TT-05)
- [ ] Team boundaries align to fracture planes; mismatches flagged (TT-06, TT-08)
- [ ] Enabling teams have an exit condition, and it is recorded in the Enabling Engagement Register with an owner and a review date — the condition observable by someone outside the two teams involved (TT-07, C5)
- [ ] Stream-aligned teams are independently deployable (TT-09)
- [ ] Every team publishes the contracts at its seams (TT-10)
- [ ] `context-registry.md`'s `TEAM-*`/`SVC-*` rows (added by this extension, alongside the always-present `BC-*` rows) are produced and complete

---

## ADR Triggers Summary

| Rule | ADR Required When |
|------|-------------------|
| TT-02 | A context's ownership is contested or a context must be split to fit teams |
| TT-06 | An inverse-Conway team reorganization is required to fit the architecture |
| TT-10 | Defining the compatibility policy for a team's published contract |
| TT-03 / TT-06 | A lapsed `collaboration` resolves to **merge** — the boundary was in the wrong place, which is an inverse-Conway reorganization (C4) |

---

## Templates

### Team Definition Card

```
## Team: {TEAM-slug}

**Team Type:** stream-aligned | platform | enabling | complicated-subsystem
**Owned Bounded Contexts:** {BC-slug, BC-slug}
**Owned Services:** {SVC-slug, ...}  (if microservices)
**Cognitive-Load Budget:** {stated budget — e.g. max N contexts}
**Publishes Contracts:** {contract refs — this team's "team API"}
**Consumes Contracts:** {contract ref @ pinned version — producing team}
**Interaction Modes:**
| With Team | Mode | Notes / end condition |
|-----------|------|-----------------------|
| {TEAM-slug} | collaboration \| x-as-a-service \| facilitating | {contract ref for x-as-a-service; owner + expiry date + intended end state for the other two} |
```

### Interaction Mode Entry

```
## Interaction: {TEAM-a} ↔ {TEAM-b}

**Mode:** collaboration | x-as-a-service | facilitating
**Direction:** {a consumes b | mutual}
**Sanctioned Coupling:** {contract ref — for x-as-a-service}
**End Condition:** {for collaboration/facilitating — when it ends}
**Mode Owner:** {named role — REQUIRED for collaboration/facilitating; never "both teams"}
**Mode Expiry:** {ISO date — REQUIRED for collaboration/facilitating; a date, not a sprint count}
**Intended End State:** {x-as-a-service | facilitating | merge — which of TT-03's three outcomes this is heading for}
```

### Team ↔ Context ↔ Service Registry (machine-readable block)

```
## Team-Context Registry

| TEAM | Owns BC | Owns SVC | Publishes | Consumes |
|------|---------|----------|-----------|----------|
| TEAM-{slug} | BC-{slug} | SVC-{slug} | {contract} | {contract@version} |
```
