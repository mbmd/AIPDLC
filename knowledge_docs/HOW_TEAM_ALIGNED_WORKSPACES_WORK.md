# How Team-Aligned Workspaces Work

**Purpose:** Explains how the AI-* PDLC Family models Team Topologies and generates one clean, contract-first workspace **per team** — a Layer-2 control plane that owns the shared contracts and Layer-3 per-team workspaces that consume them — via the DEFINE → GENERATE → ENFORCE relay across AI-Driven Architecture Design Life Cycle (AI-ADLC), AI-Driven Product Ownership Life Cycle (AI-POLC), AI-Driven UX Design (AI-UXD), AI-Driven Workspace Generator (AI-DWG), and AI-Driven Governance & Compliance Engine (AI-GCE).

---

## Who This Is For

Organizations designing around **Team Topologies** — stream-aligned, platform, enabling, and complicated-subsystem teams — who want each team to own an isolated workspace rather than sharing one large monorepo, while keeping the seams between teams governed and safe.

---

## The Default Depends On the Program Profile

For a `single-team` project (the default when nothing is declared), this stays a fully **opt-in** capability exactly as before: if you do nothing, AI-DWG generates the single monorepo workspace it always has, and team-aligned generation only happens when you choose it, and only when the architecture justifies it.

For a `multi-team` project (a Program Profile recorded once at intake), the picture changes: AI-ADLC's Team Topologies modelling and AI-DWG's per-team workspace split both activate **by default, with zero opt-in question**, once the same architecture-justification test holds (service-oriented/microservices/hybrid decomposition, 2+ teams with ownership data). You can still choose the single workspace instead — it just requires a one-line justification rather than being the unquestioned default. Either way, the justification test itself is unchanged, and a project with no ownership data or one team owning everything generates a single workspace regardless of profile.

---

## The Two-Layer Model

Team-aligned generation splits a project into two layers with a strict one-way boundary:

- **Layer 2 — the control plane** (`{slug}-management/`). The management surface the architects and owners work in. It holds the **authoritative contract registry**, the **workspace-set manifest** listing every team workspace, and a set-level context map. It is not a development workspace — no code, no companion engines live here.
- **Layer 3 — the per-team workspaces** (`{slug}-workspaces/{team}/`). One clean, self-contained workspace per team, each with its own tri-input slice, its own guardrails, and a **read-only, version-pinned copy** of only the contracts that team produces and consumes.

The boundary is one-way: **Layer 2 pushes guardrails and contracts down, and reads team status down; Layer 3 never reaches up.** Maximum management sits in Layer 2; Layer 3 stays a clean place to build.

```mermaid
flowchart TD
    L2["Layer 2: control plane<br/>{slug}-management/<br/>contract registry, workspace-set manifest,<br/>context map"] -->|"pushes guardrails + contracts down<br/>reads team status down"| L3["Layer 3: per-team workspaces<br/>{slug}-workspaces/{team}/<br/>tri-input slice, guardrails,<br/>read-only pinned contracts"]
```

---

## DEFINE → GENERATE → ENFORCE

The capability is delivered across the chain rather than bolted on in one place.

### DEFINE — mint the shared identities

- **AI-ADLC** mints `BC-*` (bounded contexts) for **every** project at Container Design, whether or not team topology comes into it — the shared identity underneath this whole capability starts life as a plain architecture artifact, `context-registry.md`. Its **`team-topologies`** extension (rule prefix `TT-`) then adds the `TEAM-*` (teams) and `SVC-*` (services) rows on top, modelling team types and interaction modes aligned to the architecture (Conway's Law made explicit) — this extension is **opt-in for `single-team` projects, and loads automatically (zero question) for `multi-team` ones.**
- **AI-POLC** promotes **Bounded Context** and **Owning Team** to first-class fields on epics, so the backlog is partitionable by context and, where team data exists, by team.
- **AI-UXD** tags flows, journeys, and wireframes with `BC-*` (always, once the registry exists) and `TEAM-*` (when team data exists), with a persona → epic → bounded-context fallback for artifacts that predate the registry, so UX work routes to the right context and team.

### GENERATE — build the control plane and the team workspaces

AI-DWG's **Config Gate Q4** asks the workspace topology (offered only when the architecture justifies it):

| Choice | `workspaceTopology` | Result |
|--------|---------------------|--------|
| Single workspace / monorepo | `single` | Today's behavior — one workspace (**default for `single-team`**; for `multi-team`, requires a one-line justification to choose instead of per-team) |
| Per-team workspaces | `per-team` | N isolated team workspaces + the L2 control plane (**pre-selected for `multi-team`**) |
| Hybrid | `hybrid` | A monorepo core plus extracted team workspaces |

A sub-question sets the physical layout — `subfolder` (a monorepo of workspaces) or `polyrepo` (separate repositories). On `per-team` or `hybrid`, AI-DWG:

1. Partitions the tri-input (Architecture Package + Product Backlog Package + UX Package) by `TEAM-*`.
2. Builds the **workspace-set manifest** (`{slug}-management/workspace-set-manifest.yaml`) — the authoritative index of every member workspace.
3. Builds the **contract registry** (`{slug}-management/contracts/registry.yaml`) — every shared contract with exactly one owning team, a version, and its consumers — and pushes a **read-only, version-pinned copy** of the relevant contracts into each team's `contracts/` folder.
4. Generates each team workspace with a **`TEAM_CHARTER.md`** — its owned contexts/services, its published/consumed contracts, the **architecture decisions that bind it** (ADRs filtered to its own bounded contexts), and its **per-context glossaries** — plus its tri-input slice, a team-scoped relevance map, and the same four-layer anti-drift guardrails every workspace gets.
5. Routes each **AI-Lens** and **Automation-Lens** feature to its owning team only — the **Per-Team Lens Courier**. Every lens feature carries its epic's `Owning Team` (`TEAM-*`), so a team with AI or automation features gets that lens's manifest and scaffolding in its own workspace, and a team without any gets none — no cross-team lens leakage. In a single workspace the courier behaves exactly as today (one manifest, every feature).

Contract-first is the seam: **the only sanctioned coupling between isolated team workspaces is a published, versioned contract.** A team cannot edit a contract it does not own; a need to change a shared contract surfaces as drift that Layer 2 observes and re-governs, after which AI-DWG re-pushes the updated copy.

### ENFORCE — govern the seams

**AI-GCE** extends its rule set with `GOV-TT-008/009/010`:

- **Contract compatibility** at the gate — a change that breaks a consumed contract is caught.
- **No cross-workspace source import** — a team workspace may depend on another team only through a published contract, never by reaching into its source.
- **Interaction-mode conformance** — the actual dependencies match the declared Team Topologies interaction modes, **and the time boxes on those modes have not quietly expired** (see below).

#### A collaboration that was meant to be temporary cannot become permanent by nobody noticing

A `collaboration` or `facilitating` interaction mode is, by design, a temporary arrangement — and an enabling team that has become a permanent runtime dependency is not enabling anyone, it is a hidden platform team with no contract. That failure never announces itself; it happens by a review date passing with nobody looking.

So the two artifacts that declare these arrangements now carry the facts that make expiry checkable, rather than a vague end condition:

- The **Team Topology Map** gives every interaction mode a **Mode Owner**, an **Expiry** date, and an **Intended End State** — what the relationship is supposed to look like once the mode ends.
- The **Enabling Engagement Register** (produced whenever an `enabling` team exists, and omitted entirely otherwise) gives every engagement the capability being transferred, an **observable exit condition**, a **review date**, a named **owner**, and open/closed status. "Observable" is a real constraint: the exit must be judgeable by someone outside the two teams involved. *"The team feels confident"* is not an exit condition; *"the receiving team has shipped two changes to this service without assistance"* is.

`GOV-TT-010` then compares those dates against the date the scan is run for. Three things about it are deliberate:

- **A lapse is advisory, never blocking.** It surfaces as ordinary architecture drift and is dispositioned like any other. A lapsed review date is a decision that is now owed, not a broken build — blocking a developer over an organisational review date aims the enforcement at the wrong person entirely.
- **A mode missing its owner or its expiry reports as *unmeasurable*, not as passing.** A date that is not comparable — *"end of Q3"* — counts as missing. An unbounded collaboration must never read as a governed one, which is exactly what a green result would make it look like.
- **A mode with no intended end is not a failure.** `x-as-a-service` is a permanent relationship by design, carries no dates, and is never flagged.

Single-workspace projects have none of this: with no workspace set there is nothing to compare, and the check says so rather than passing.

AI-GCE produces a **cross-workspace roll-up** by reading each member workspace *down* from Layer 2 — the governance view lives in the control plane, consistent with the one-way boundary. It does this by running in a dedicated **Set Governance** mode, installed once directly into the control plane rather than into any one team's workspace; that install target is a named option in the family installer. **In `subfolder` layout** each team workspace is already local, so the read-down is direct. **In `polyrepo` layout**, where every team's workspace is its own separate repository, the control plane keeps a locally refreshed copy of each team's repository — refreshed automatically before every read and before every guardrail update pushed down to a team — so AI-GCE always reads a real, current copy rather than reaching across the network on every check. If a team's repository is unreachable, the roll-up says so plainly (with a timestamp of the last successful refresh) rather than silently omitting that team.

```mermaid
flowchart LR
    Define["DEFINE<br/>AI-ADLC mints BC-*, TEAM-*, SVC-*<br/>AI-POLC tags epics<br/>AI-UXD tags flows/journeys"] --> Generate["GENERATE<br/>AI-DWG Config Gate Q4:<br/>single / per-team / hybrid<br/>builds control plane + team workspaces"]
    Generate --> Enforce["ENFORCE<br/>AI-GCE: contract compatibility,<br/>no cross-workspace import,<br/>interaction-mode conformance"]
```

---

## Where Things Live

```
{project_root}/
├── {slug}-management/                 ← Layer 2 control plane (architects/owners)
│   ├── workspace-set-manifest.yaml    ← authoritative list of all team workspaces
│   ├── contracts/registry.yaml        ← authoritative contract registry (owning team + version + consumers)
│   ├── WORKSPACE_SET_CONTEXT_MAP.md   ← single-pane index across the set
│   ├── members/                        ← polyrepo layout only: a locally refreshed copy of each separate-repo team's workspace
│   └── rollup/                         ← AI-GCE's cross-team compliance/drift/contract-conformance summary (Set Governance mode)
└── {slug}-workspaces/                 ← Layer 3 per-team workspaces
    ├── {team-a}/
    │   ├── TEAM_CHARTER.md            ← this team's mandate + boundaries
    │   ├── contracts/                 ← read-only, version-pinned copy (produces + consumes only)
    │   └── … (full clean workspace)
    └── {team-b}/ …
```

*(`{slug}` and `{team}` are placeholders filled at generation time — e.g. `PRJ-ACME-2026-001`.)*

---

## Guardrails Cannot Go Quietly Stale

Every team's workspace is generated from one canonical guardrail set held in the control plane. The obvious failure is that a team ends up on last month's version and nobody notices, and three mechanisms together mean that cannot happen quietly:

1. **The push is automatic.** A commit to the canonical rules triggers a job that re-pushes to every team. Nobody has to remember, so the window in which a team is behind is a build, not however long it takes someone to get round to it.
2. **Each team's copy is stamped.** A team's workspace records which version of the guardrails it carries. The stamp is derived from the content itself rather than a number someone types, because the failure mode of a hand-maintained version number is that someone edits a rule and forgets to bump it — at which point every team reports up to date while carrying different rules, and the check that exists to catch exactly that becomes the thing hiding it.
3. **A stale team is stopped, not warned — `GOV-TT-011`.** If a team's stamp does not match the canonical version, this rule blocks work from starting in that workspace, fired at the developer's own session start, until the guardrails are refreshed. This is deliberately harder than a warning: a warning about stale guardrails arrives at the same moment as the code written against them, and by then re-doing the work is the only remedy.

```mermaid
flowchart TD
    Change["Commit to canonical rules"] --> Push["1. Automatic push:<br/>a job re-pushes to every team"]
    Push --> Stamp["2. Each team's copy is stamped<br/>(content-derived, not hand-typed)"]
    Stamp --> Check{"Team's stamp matches<br/>the canonical version?"}
    Check -->|"yes"| Work["Work proceeds"]
    Check -->|"no"| Stop["3. Stopped, not warned:<br/>work blocked until refreshed"]
```

If the sync has **never** run in a workspace, that is reported differently — as "not set up" rather than "out of date", and it does not stop the developer. Blocking someone for a control-plane step nobody performed would punish the wrong person; the gap shows up in the control plane, where the people who can fix it are looking.

---

## What Teams Learn Travels — By Scope, and By Decision

Teams learn things while building: that a particular test ordering avoids a class of failure, that a service boundary needs a stricter timeout. Those lessons used to stay in the workspace they were learned in, which meant three teams could learn the same thing three times and the guardrails never improved.

Now the control plane collects them. On each pass it reads what each team has recorded, and builds one view: which lesson, which teams, how often, since when.

**Two teams recording the same lesson makes it a candidate — not a rule.** The count changes only how the lesson is *presented*: it comes up for a decision in the normal product-ownership or architecture review, alongside everything else being decided. It is never applied automatically. Two teams agreeing is evidence, and evidence is worth looking at; it is not a vote, and treating it as one would let the teams that guardrails constrain rewrite them by coincidence.

**A promoted lesson travels only as far as it needs to.** That is the difference between a system that improves and one that gets heavier:

| If the lesson is true for… | It goes to… |
|---|---|
| just this team | that team's own workspace — nowhere else |
| one bounded context | the owning team's rules and that context's glossary |
| an interface between contexts | the contract's policy — reaching the producer and its listed consumers only |
| everyone on this program | the canonical guardrails, pushed to every team |
| the whole organisation | handed to whoever owns organisation-level standards; this program does not write there |

```mermaid
flowchart TD
    Lesson["A team records a lesson"] --> Scope{"How far is it true?"}
    Scope -->|"just this team"| S1["That team's own workspace only"]
    Scope -->|"one bounded context"| S2["Owning team's rules +<br/>that context's glossary"]
    Scope -->|"an interface between contexts"| S3["The contract's policy:<br/>producer + listed consumers"]
    Scope -->|"everyone on this program"| S4["Canonical guardrails,<br/>pushed to every team"]
    Scope -->|"the whole organisation"| S5["Handed to the org-level standards owner<br/>(this program does not write there)"]
```

Broadcasting every lesson to every team would grow the guardrail set until nobody reads it — and an unread guardrail enforces nothing, so the improvement would come at the cost of everything already there.

**A promoted lesson gets a real home.** It becomes a canonical rule, a contract policy, or a recorded decision — something the system checks. It does **not** stay as a note in a memory file. That is the whole point: a note relies on the file surviving and on someone reading it, and this capability exists precisely because relying on that had already failed.

---

## What Stays the Same

- Single-workspace generation is untouched and remains the default for `single-team` projects.
- Team-aligned generation reuses the existing chain — the same tri-input, the same guardrails, the same companions — partitioned per team rather than replaced.
- Team Topologies is opt-in for `single-team` projects; declining it costs nothing. For `multi-team` projects it activates by default — declining it instead requires a one-line justification.
- `context-registry.md`'s bounded-context identity (`BC-*`) exists for every project regardless of any of the above — it's what makes the rest of this capability possible to bolt on later even for a project that starts single-team.

---

## Related Documents

| Document | Location |
|----------|----------|
| How ADLC Extensions Work | [`knowledge_docs/HOW_ADLC_EXTENSIONS_WORK.md`](HOW_ADLC_EXTENSIONS_WORK.md) |
| How DWG Generation Engine Works | [`knowledge_docs/HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) |
| How to Prepare a Development Workspace | [`knowledge_docs/HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md`](HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md) |
| How POLC Product Ownership Works | [`knowledge_docs/HOW_POLC_PRODUCT_OWNERSHIP_WORKS.md`](HOW_POLC_PRODUCT_OWNERSHIP_WORKS.md) |
| How to Adopt Governance on a Project | [`knowledge_docs/HOW_TO_ADOPT_GOVERNANCE_ON_A_PROJECT.md`](HOW_TO_ADOPT_GOVERNANCE_ON_A_PROJECT.md) |
| How GCE Derivation Pipeline Works | [`knowledge_docs/HOW_GCE_DERIVATION_PIPELINE_WORKS.md`](HOW_GCE_DERIVATION_PIPELINE_WORKS.md) |

*Knowledge Document | Created: 2026-09-05 | Updated: 2026-09-13 (verified against current AI-DWG/AI-GCE source — Config Gate Q4, `workspaceTopology`, `GOV-TT-008/009/010`, `TEAM_CHARTER.md`, `contracts/registry.yaml`, `members/`, and `rollup/` all confirmed accurate; added the Per-Team Lens Courier — AI-Lens and Automation-Lens features routing to the owning team's workspace only — to the GENERATE list; named `GOV-TT-011` explicitly in the stale-guardrail block, matching how 008/009/010 are already cited by ID) · earlier 2026-09-08 (Guardrail freshness — automatic push, content-derived stamp, and a stale team stopped rather than warned; and the cross-team learnings channel — how a lesson becomes a candidate, how a human decides it, and how far it then travels; and, earlier the same day, Set Governance mode) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
