# How AI-DLC v2 Support Works

**Purpose:** Explains how the AI-* PDLC Family targets **AI-DLC** (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) **v2** as a build method — what the AI-Driven Workspace Generator (AI-DWG) emits, how the AI-Driven Governance & Compliance Engine (AI-GCE) enforces via v2 sensors, and how the AI-Driven Test Governance Engine (AI-TGE) re-targets — while every other build method stays unchanged.

---

## Who This Is For

Teams whose downstream build engine is AI-DLC v2, and anyone who needs to understand what a PDLC-generated workspace looks like when it is consumed by AI-DLC rather than by a spec-driven or freestyle flow.

---

## The One Idea

A PDLC workspace is **build-method-agnostic** at its core. The shared workspace — `rules/`, `backlog/`, `architecture/`, `ux/`, `info/` — is identical no matter how you build. AI-DLC v2 support adds a **conditional surface** that appears **only** when the build method is AI-DLC: a pre-seeded `aidlc/` tree in the exact shape v2 reads, governance checks expressed as v2 **sensors**, and test governance re-targeted to v2's coverage outcome. Nothing about the other build methods changes.

---

## The `buildProfile` field — how a workspace declares its build method

Every generated workspace carries a manifest at `.governance/workspace-manifest.yaml` with one field that decides all of this:

```yaml
buildProfile: aidlc
```

The five recognised values are:

| Value | Meaning |
|-------|---------|
| `aidlc` | AI-DLC v2 is the build engine — the `aidlc/` tree + sensors are emitted |
| `spec-driven-kiro` | Spec-driven build using Kiro specs |
| `spec-driven-speckit` | Spec-driven build using GitHub Spec Kit (generates `.specify/memory/constitution.md`) |
| `freestyle` | Free-form AI-assisted build, no specific harness |
| `manual` | No AI build harness — names what an unset field used to imply |

The `aidlc/` surface described below is present **if and only if** `buildProfile: aidlc`. Consumers dispatch on two fields that already exist — `platformTargets` for platform capability, `buildProfile` for build method — so no new manifest field is introduced.

```mermaid
flowchart TD
    Manifest["workspace-manifest.yaml: buildProfile"] --> V1{"Value?"}
    V1 -->|"aidlc"| A["aidlc/ tree + sensors emitted"]
    V1 -->|"spec-driven-kiro"| B["Spec-driven build using Kiro specs"]
    V1 -->|"spec-driven-speckit"| C["Spec-driven build using GitHub Spec Kit<br/>(.specify/memory/constitution.md)"]
    V1 -->|"freestyle"| D["Free-form AI-assisted build,<br/>no specific harness"]
    V1 -->|"manual"| E["No AI build harness"]
```

---

## What AI-DWG emits under `buildProfile: aidlc`

When the build method is AI-DLC, AI-DWG generates the `aidlc/` tree that v2 reads. Four parts:

### 1. Behavioural rules (`aidlc/spaces/<space>/memory/`)

Plain-prose rule files that tell AI-DLC how this team and project work:

| File | Contains |
|------|----------|
| `memory/team.md` | Practices that outlive the project — branching model, review cadence, code style, testing posture, deployment |
| `memory/project.md` | This project's specialization — security, architecture, domain language, accessibility target |
| `memory/phases/{ideation,inception,construction,operation}.md` | Rules for each phase's stages |

AI-DWG never writes `memory/org.md` — v2 supplies org-level defaults. The rules chain is strictly **additive** (organization → team → project → phase → stage); a project rule sits alongside an org default, never replacing it. Seeded content is kept specific to the project so it does not restate framework defaults (v2 flags overlapping headings as possible contradictions).

### 2. Per-agent knowledge (`aidlc/spaces/<space>/knowledge/`)

Your design documents, routed to the AI-DLC agent that needs them — product knowledge to the product agent, architecture to the architect agent, design-system content to the design agent, and so on. The **routing is the contract** (which directory a document lands in); the filenames are not. A directory is created only when there is real content for it — an empty agent directory would be indistinguishable from v2's own empty-at-bootstrap state.

### 3. Sensor manifests

Deterministic checks that AI-GCE would otherwise run as platform hooks, emitted as an AI-DLC **plugin**: one manifest plus one `.ts` worker per check, and one contribution file per targeted stage. Two naming contracts are hard, and both fail silently. The manifest must carry the `aidlc-` prefix with `id:` equal to the filename minus that prefix — a misnamed manifest is **silently skipped** by v2's compiler. The worker's **basename** must be `aidlc-sensor-<id>.ts` — the dispatcher discards the path in `command:` and keeps only the basename, so a plausible-looking path with the wrong basename resolves to nothing.

Binding is automatic: each contribution declares `adds.sensors`, and `aidlc plugin sync` writes those ids into the target stage's own frontmatter (AI-DWG never edits v2's stage files itself). You activate it with `aidlc plugin validate` → `aidlc plugin build --harness <h>` → install → `aidlc plugin sync`. AI-GCE then verifies the composition landed by reading the ownership sidecar and the stage frontmatter — so a plugin you never built shows up as **unwired**, loudly, rather than passing green.

> **⚠️ Known AI-DLC issue (observed 2026-09-15, engine version 2.8.2) — gate-fired sensors don't run yet on the normal installed engine.** A sensor set to fire at a stage's approval gate (rather than on every file write) currently fails to run on the compiled `aidlc` program most people install — it fails with `unknown command 'sensor'`, a routing mistake inside AI-DLC itself, not a problem with the sensor. It affects the four security checks this build method delivers as gate sensors (the ones meant to hold a gate shut on a real finding), not the checks that run on write. The gate still fails safely closed rather than letting anything through, so nothing is silently skipped — the sensor just can't run to produce a result yet. We've reported this to the AI-DLC team and are waiting on a fix; this note will be removed once it lands.

### 4. Code knowledge base (`aidlc/spaces/<space>/codekb/`)

On **greenfield** projects (and only when architecture content is present), AI-DWG pre-seeds v2's code knowledge base — business overview, architecture, code structure, component inventory, technology stack, dependencies, API documentation. Two artifacts are **never** seeded: a code-quality assessment and a reverse-engineering timestamp, because each records a real scan and a fabricated value could make v2 skip a scan it actually needs. On **brownfield**, nothing is seeded and v2's Reverse Engineering stage runs against the real code.

A bootstrap record at `.governance/aidlc-bootstrap.yaml` summarises what was seeded and which stock v2 scope is recommended. AI-DLC's own stages then **affirm** this context instead of interviewing you for it from scratch.

```mermaid
flowchart TD
    Trigger["buildProfile: aidlc"] --> Emit["AI-DWG emits the aidlc/ tree"]
    Emit --> P1["1. Behavioural rules<br/>aidlc/spaces/{space}/memory/"]
    Emit --> P2["2. Per-agent knowledge<br/>aidlc/spaces/{space}/knowledge/"]
    Emit --> P3["3. Sensor manifests<br/>(aidlc- prefixed, id matches filename)"]
    Emit --> P4["4. Code knowledge base<br/>greenfield only<br/>aidlc/spaces/{space}/codekb/"]
```

---

## How AI-ADLC Extensions Flow Into the `aidlc/` Tree

Everything above describes what AI-DWG emits; this section is about where an **activated AI-ADLC extension's** output actually lands inside that emission — because an extension's effect doesn't stop at the workspace's `rules/` folder. Under `buildProfile: aidlc`, it keeps travelling, along one of two separate paths.

**Path 1 — rule content, into memory and knowledge.** An activated extension enriches or force-generates a specific workspace rule file: DDD Tactical enriches `domain-context.md`; Microservices and Resilience Patterns both force `resilience-standards.md`; Event Sourcing/CQRS generates `event-sourcing.md`; Feature Flags generates `feature-flags.md`; BFF Pattern forces `frontend-standards.md` and enriches `api-standards.md`. Every one of those is canonical `rules/` content, so it goes through Step 0's split like any other rule file, and its rules portion and knowledge portion route exactly as described above — into `memory/project.md` (or a phase file) and into the owning agent's `knowledge/<agent>/` directory. An extension that was never activated contributes nothing here — no placeholder, no empty section; the file simply was never generated, so there's nothing to split or route.

**Path 2 — locked decisions, into the design-decision comparator.** Separately, an extension-driven decision that AI-ADLC recorded as an Architecture Decision Record — an aggregate boundary from DDD Tactical, a service boundary from Microservices, an isolation pattern from a multi-tenancy decision — is one of the "AP-derived elements" AI-DWG marks `locked: true/false` and, where locked, a `delegationBoundary`. That mark travels alongside the architecture knowledge into the architect agent's `knowledge/` directory, but it's also the input to **AI-GCE's engine-design-decision comparator**, which reads the engine's own regenerated inception-stage design output at the inception gate and reports a contradiction of any `locked: true` element as drift. This is the one place an extension's decision is actually re-checked against what the engine itself produces, rather than only handed over as context.

```mermaid
flowchart TD
    EXT["AI-ADLC extension activates"] --> RULES["Enriches/force-generates a rule file<br/>(domain-context.md · resilience-standards.md ·<br/>event-sourcing.md · feature-flags.md ·<br/>frontend-standards.md · api-standards.md)"]
    EXT --> ADR["Records a locked architectural decision<br/>(ADR — aggregate/service boundary,<br/>isolation pattern, …)"]

    RULES --> SPLIT{{"Emitter Step 0: split into<br/>rules portion / knowledge portion"}}
    SPLIT --> MEM["memory/project.md or a phase file"]
    SPLIT --> KNOW["knowledge/&lt;agent&gt;/…"]

    ADR --> MARK["AI-DWG marks the element<br/>locked: true/false + delegationBoundary"]
    MARK --> AKNOW["Architect agent's knowledge/"]
    MARK --> COMPARE{{"AI-GCE's engine-design-decision<br/>comparator (inception gate)"}}
    ENGDESIGN["Engine's regenerated<br/>Domain Design / Contract Design output"] --> COMPARE
    COMPARE -->|"contradicts a locked: true element"| DRIFT["Reported as architecture drift"]
```

An extension that was never activated leaves both paths untouched — nothing to split, nothing to mark, nothing for the comparator to check.

---

## What AI-GCE does under `buildProfile: aidlc`

AI-GCE reads the same profile and adapts its enforcement:

- **Sensor-convertible checks become sensors**, not platform hooks — a deterministic check that v2 can run as a sensor is emitted as one.
- **The secrets/PII check stays a pre-write blocking hook** — only a hook can stop a bad write *before* it lands, so this one genuine pairing is kept.
- **Non-file-level concerns** (session discipline, role isolation, sprint governance, phase gates) are expressed as **prose rules** in the behavioural files.
- AI-GCE **keeps its own governance layer in full** — the compliance log, the score and rating, the trend and dashboard, the drift register, brownfield baselining and the process agents. v2's audit is per work item, has no aggregation layer and runs no milestone process checks, so it substitutes for none of them. The one thing that narrows: where a check runs as a v2 sensor, AI-GCE **reads v2's outcome and persists the derived compliance event** rather than re-running the check and double-counting it.
- The hand-over contract now reports an **enforcement surface** — `hooks | sensors | both | docs-only` — so downstream tooling reads what it can rely on instead of assuming.

The `aidlc/` rules-and-knowledge tree is deliberately **excluded from drift detection**: it is a generated-then-team-owned surface that v2's learning loop co-authors, so drift only covers divergence from the design baseline (architecture, data, infrastructure, UX, product), never the rules surface.

---

## What AI-TGE does under `buildProfile: aidlc`

AI-TGE writes its testing strategy as reference knowledge for the quality agent and its coverage MUST-statements as rules, and it owns the **test-coverage sensor manifest** (AI-GCE owns the rest). It keeps **two independent settings** that share names but mean different things:

- **Test-governance depth** — how much detail AI-TGE itself produces and which of its stages run.
- **Test volume strategy** — how many tests AI-DLC generates.

A team can legitimately want Comprehensive test-governance depth with Minimal test volume; the two are never derived from each other, and both are labelled distinctly in any workspace that also runs AI-DLC. AI-TGE's artifacts live under `.governance/test/` (the former `.tge/` folder is retired).

---

## What AI-POLC Does Under `buildProfile: aidlc`

When the product owner reads delivery progress back into the backlog — which stories completed, what's blocked, current velocity — AI-POLC resolves *where that information lives* from the declared build method rather than assuming a fixed folder name. Under `aidlc`, it reads AI-DLC v2's own per-work-item build-progress records; under a different build method, it reads that method's own progress location. If the declared location genuinely can't be found, AI-POLC says so rather than presenting a stale or partial read as if it were current — the same loud-failure discipline AI-GCE and AI-TGE already apply to their own reads under this profile.

---

## The Memory Files Are Harvested, Not Controlled

The behavioural-rule files this chain seeds into an AI-DLC workspace have **three** writers: the generator seeds them, AI-DLC's own learning loop appends dated entries as work is approved, and the team edits them directly. That is by design — those files are meant to be the team's, not ours.

It has a consequence worth being plain about. **We cannot guarantee a rule stays there.** The format is AI-DLC's, the file is the team's, and an upgrade or an edit can remove a rule without anything failing. So the position is:

- **Seeded content is refreshed; everything else is left alone.** When the guardrails change, the sections that were seeded and are still exactly as seeded get re-derived. A dated entry AI-DLC appended is never touched. A section marked as the team's own is never touched.
- **A hand-edited seeded section is reported, not silently kept and not overwritten.** If a team has edited a seeded section, the refresh stops at that section and says so — naming the team, the section, and how far it has diverged. That report matters more than it first appears: it means the corrected rule *did not reach that team*, and they are now building against a guardrail nobody upstream knows they are not following. Whether to re-seed and lose the edit, or adopt the edit into the canonical rules, is a decision for a person.
- **Content we cannot classify is preserved and named.** If something in the file matches none of the known shapes, it is kept exactly as found and reported. The alternative — assuming unrecognised content is ours and re-deriving over it — destroys the confirmed learnings this whole surface exists to protect, and does it without a trace.
- **"Read nothing" and "there was nothing to read" are reported differently.** If the recogniser finds zero entries in a workspace that has been running for months, that is reported as *format not recognised*, not as *no learnings*. They produce the same number and mean opposite things: one says the teams have learned nothing, the other says AI-DLC's format has moved and we are now reading past it.
- **Every pass records which version of AI-DLC's output shape it assumed.** When that shape changes, the record is what tells you which earlier passes were evaluated against the old one.

```mermaid
flowchart TD
    Gen["Generator seeds<br/>behavioural rule files"] --> File["Memory file<br/>(team's, AI-DLC's, and ours)"]
    Loop["AI-DLC's learning loop<br/>appends dated entries"] --> File
    Team["Team edits directly"] --> File

    File --> Refresh{"Section state at refresh time?"}
    Refresh -->|"still exactly as seeded"| ReSeed["Re-derived / refreshed"]
    Refresh -->|"dated entry, AI-DLC appended"| Untouched1["Never touched"]
    Refresh -->|"team's own section"| Untouched2["Never touched"]
    Refresh -->|"seeded section, hand-edited"| Report["Reported, not silently kept<br/>or overwritten — a human decides"]
    Refresh -->|"content matching no known shape"| Preserve["Preserved and named"]
```

**So a rule that genuinely matters does not live only in a memory file.** It becomes a canonical guardrail, a contract policy, or a recorded decision on this side of the boundary — something enforced, that we can check is still in force. The memory files are a place to *seed* and a place to *harvest from*; they are not where durability comes from.

---

## What Stays the Same

- Every **other** build method (`spec-driven-kiro`, `spec-driven-speckit`, `freestyle`, `manual`) is unchanged — no `aidlc/` tree, no sensors.
- The **shared workspace core** is byte-for-byte identical across build methods; only the conditional `aidlc/` surface and the enforcement mechanism differ.
- **Attribution:** only `aidlc` workspaces carry the awslabs "Inspired By" line, because only they are shaped for AI-DLC.
- Bringing an existing workspace to a different build method's output shape is handled by the build-method migration (catalogue entry **M10**), without re-running the design chain.
- **The memory files remain the team's and AI-DLC's.** Nothing in the harvesting above writes into them, adds a marker to them, or makes them a governed surface — which is also why a change there is never reported as drift.

---

## Related Documents

| Document | Location |
|----------|----------|
| Interaction Between the PDLC Chain and AI-DLC | [`knowledge_docs/INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md`](INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md) |
| How to Design Architecture | [`knowledge_docs/HOW_TO_DESIGN_ARCHITECTURE.md`](HOW_TO_DESIGN_ARCHITECTURE.md) |
| How to Choose Architecture Extensions | [`knowledge_docs/HOW_TO_CHOOSE_ARCHITECTURE_EXTENSIONS.md`](HOW_TO_CHOOSE_ARCHITECTURE_EXTENSIONS.md) |
| How DWG Generation Engine Works | [`knowledge_docs/HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) |
| How to Prepare a Development Workspace | [`knowledge_docs/HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md`](HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md) |
| Reference Map — DWG Input to Output | [`knowledge_docs/REFERENCE_MAP_DWG_INPUT_TO_OUTPUT.md`](REFERENCE_MAP_DWG_INPUT_TO_OUTPUT.md) |
| How GCE Compliance Audit Works | [`knowledge_docs/HOW_GCE_COMPLIANCE_AUDIT_WORKS.md`](HOW_GCE_COMPLIANCE_AUDIT_WORKS.md) |
| How TGE Test Governance Works | [`knowledge_docs/HOW_TGE_TEST_GOVERNANCE_WORKS.md`](HOW_TGE_TEST_GOVERNANCE_WORKS.md) |
| How to Run the Full Chain | [`knowledge_docs/HOW_TO_RUN_THE_FULL_CHAIN.md`](HOW_TO_RUN_THE_FULL_CHAIN.md) |

*Knowledge Document | Created: 2026-09-05 | Updated: 2026-09-13 (added "How AI-ADLC Extensions Flow Into the aidlc/ Tree" — the two propagation paths, rule content through the emitter's split into memory/knowledge, and locked architecture decisions through AI-DWG's design-authority marking into AI-GCE's engine-design-decision comparator; cross-linked How to Design Architecture and How to Choose Architecture Extensions) · earlier 2026-09-08 (the memory files are harvested, not controlled — what is refreshed, what is never touched, what a hand-edited seeded section means, and why a durable rule does not live there; and, earlier the same day, what AI-POLC does under this profile) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
