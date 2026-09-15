# Reference Map: AI-DWG (Workspace Generator) Input → Destination Workspace

**Purpose:** Complete lookup table of what AI-DWG reads from each design-time peer input (AI-ADLC (Architecture Design Life Cycle), AI-POLC (Product Ownership Life Cycle), AI-UXD (UX Design)) and exactly where the result lands in the generated development workspace. Use this to answer "if I run AI-DWG with these inputs, what files will I get and where?"

---

## How to Read This

AI-DWG is a **convergence-point generator**. It accepts any non-empty subset of three peer inputs and generates only the **output clusters** whose input is present:

| Peer Input | Producer | Marker File | Output Cluster |
|-----------|----------|-------------|----------------|
| **AP** — Architecture Package | AI-ADLC | `adlc-state.md` | Technical (steering, configs, source structure) |
| **PBP** — Product Backlog Package | AI-POLC | `polc-state.md` | Product (vision, backlog, traceability, value) |
| **UXP** — UX Design Package | AI-UXD | `uxd-state.md` | UX (design system, navigation, content, theming) |

**Key rules:**
- **One input → one output cluster.** Every generated file traces to exactly one peer input. If that input is absent, its cluster is skipped (with a quality-impact disclosure to you before generation).
- **Conditional within a cluster.** Even when an input is present, some outputs only appear if the input actually contains the relevant artefact (e.g. theming only if the design defined multiple brands or dark mode).
- **Paths shown are relative to the generated dev-workspace root.** Rule files land in `rules/` (your platform adapter — `.kiro/steering/` on Kiro, `CLAUDE.md` on Claude Code, and so on — references them); AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) input documents and operational docs land at the workspace root.

```mermaid
flowchart LR
    AP["AP: Architecture Package<br/>from AI-ADLC, marker: adlc-state.md"] --> Technical["Technical cluster:<br/>steering, configs, source structure"]
    PBP["PBP: Product Backlog Package<br/>from AI-POLC, marker: polc-state.md"] --> Product["Product cluster:<br/>vision, backlog, traceability, value"]
    UXP["UXP: UX Design Package<br/>from AI-UXD, marker: uxd-state.md"] --> UX["UX cluster:<br/>design system, navigation, content, theming"]
```

---

## AI-ADLC (AP) → Technical Cluster

Present when `adlc-state.md` is detected.

| AP Source Artifact | Destination File | Type | Always / Conditional |
|--------------------|------------------|------|----------------------|
| Architecture vision + project identity | `rules/workspace-rules.md` | Steering (identity) | Always (when ADLC present) |
| Architecture principles | `rules/architecture-principles.md` | Steering | Always |
| Technology stack + ADRs | `rules/tech-stack.md` + project configs (`.editorconfig`, `.gitignore`, etc.) | Steering + config | Always |
| Security & identity architecture | `rules/security-rules.md` | Steering | Always |
| API architecture | `rules/api-standards.md` | Steering | Always |
| Data architecture | `rules/database-rules.md` | Steering | Always |
| Component design (C4 L3) | `rules/module-structure.md` + **`src/` folder structure** | Steering + scaffold | Always |
| Component design (domain) | `rules/domain-context.md` | Steering | Always |
| Component design (errors) | `rules/error-handling.md` | Steering | Always |
| Naming conventions | `rules/naming-conventions.md` | Steering | Always |
| Git/branching strategy | `rules/git-workflow.md` | Steering | Always |
| Infrastructure → observability | `rules/observability-logging.md` + `observability-sensitive.md` | Steering | Always |
| Infrastructure → CI/CD | CI/CD config files | Config | Always |
| Infrastructure → environment | Environment config files | Config | Always |
| Quality attributes | `rules/testing-strategy.md` | Steering | Conditional (skipped if AI-TGE (Test Governance Engine) is activated — TGE owns it) |
| Quality attributes (performance) | `rules/performance-standards.md` | Steering | Conditional (performance-critical) |
| Integration patterns | `rules/resilience-standards.md` | Steering | Conditional (≥3 integrations or Resilience extension) |
| Multi-tenancy ADR | `rules/multi-tenancy.md` | Steering | Conditional (multi-tenant) |
| Module ownership | `CODEOWNERS` | Config | Always |
| Tech stack + quality + UXP frontend | `technical-environment.md` | AI-DLC input doc | Always (root) |
| Security rules + a11y baseline + testing | Build-method-dependent — under `aidlc`: `memory/project.md` rules + sensors; under every other method: steering in `rules/` | Governance constraints | Always (destination varies — see note below) |
| Active AI-ADLC v1.1 extension (DDD / Microservices / Event Sourcing / Feature Flags) | Extension-specific steering + structure | Steering + scaffold | Conditional (extension active in AP) |

---

## AI-POLC (PBP) → Product Cluster

Present when `polc-state.md` is detected.

| PBP Source Artifact | Destination File | Type | Always / Conditional |
|---------------------|------------------|------|----------------------|
| Product vision (+ UXP personas/journeys if UXD present) | `vision.md` | AI-DLC input doc | Always (when POLC present) |
| Definition of Ready / Done | `DEFINITION_OF_DONE.md` | Quality doc | Always |
| Roadmap + release plan | Planning templates (`sprint-planning.md`, `session-planning.md`) | Templates | Always |
| Risk register + assumption log | `rules/scope-and-risks.md` | Steering | Always |
| Traceability linkage | `traceability-matrix.md` (intent → epic → story → release) | Operational doc | Conditional (PBP has traceability artefact) |
| Value & KPI model | `value-metrics.md` (+ KPI relay into observability if ADLC present) | Operational doc | Conditional (PBP has value/KPI artefact) |
| Epic decomposition | `epics-and-backlog.md` + `backlog/EPIC-*.md` (one stub per epic) | Backlog scaffold | Conditional (PBP has epics) |
| Tier 2 INVEST stories (Given/When/Then) | `user-stories.md` + `examples/acceptance/*.feature.md` | Stories + test skeletons | Conditional (POLC Tier 2 was activated) |

---

## AI-UXD (UXP) → UX Cluster

Present when `uxd-state.md` is detected.

| UXP Source Artifact | Destination File | Type | Always / Conditional |
|---------------------|------------------|------|----------------------|
| Design system + design tokens | `rules/design-system.md` | Steering | Always (when UXD present) |
| Component / state / pattern inventory | `rules/frontend-standards.md` | Steering | Always (also generated if ADLC has UI containers) |
| Wireframe spec + user flows | `ui-implementation-spec.md` | AI-DLC input doc | Always (root) |
| Accessibility baseline (WCAG target) | Relay → AI-GCE (Governance & Compliance Engine) `accessibility-compliance` rule + a11y section in `frontend-standards.md` | Relay + steering | Always |
| Personas + user journeys | Enrichment to `vision.md` Target Users section | Enrichment | Conditional (POLC also present) |
| Information architecture (site map, navigation, taxonomy, search) | `rules/navigation-structure.md` | Steering | Conditional (UXP has IA) |
| Design QA framework (drift rules, severity) | `rules/design-qa.md` (+ relay → AI-GCE `design-fidelity` rule) | Steering + relay | Conditional (UXP has Design QA framework) |
| Voice & tone guidelines | `rules/content-guidelines.md` (microcopy + terminology) | Steering | Conditional (UXP has voice & tone) |
| Multi-brand + dark-mode tokens | `rules/theming.md` | Steering | Conditional (multiple brands or color modes) |
| i18n / RTL / localization tokens | `rules/i18n-standards.md` | Steering | Conditional (more than one locale) |

---

## Always Generated (Regardless of Inputs)

These are produced no matter which inputs are present (a minimal workspace is always coherent):

| Destination File | Type |
|------------------|------|
| `rules/workspace-rules.md` | Core rules + identity + Project ID correlation key (minimal version with a single input) |
| Operational docs (`PROJECT_INSTRUCTIONS`, `CONTRIBUTING`, `ONBOARDING`, etc.) | Operational |
| `.github/` PR template | Config |

---

## Destination Layout (Where Things Land)

```
{slug}-workspace/
├── rules/          ← all rule files (technical + UX clusters)
│   ├── workspace-rules.md            (always)
│   ├── tech-stack.md … etc.          (IF ADLC)
│   ├── design-system.md              (IF UXD)
│   ├── navigation-structure.md       (IF UXD + IA)
│   ├── content-guidelines.md         (IF UXD + voice & tone)
│   ├── theming.md                    (IF UXD + multi-brand/mode)
│   ├── i18n-standards.md             (IF UXD + multi-locale)
│   ├── design-qa.md                  (IF UXD + Design QA)
│   └── scope-and-risks.md            (IF POLC)
├── vision.md                ← AI-DLC Vision Document (IF POLC)
├── technical-environment.md ← AI-DLC Technical Environment Document (IF ADLC)
├── ui-implementation-spec.md← AI-DLC UI spec (IF UXD)
├── traceability-matrix.md   ← (IF POLC + traceability)
├── value-metrics.md         ← (IF POLC + value/KPIs)
├── epics-and-backlog.md     ← (IF POLC + epics)
├── backlog/EPIC-*.md        ← epic stubs (IF POLC + epics)
├── user-stories.md          ← (IF POLC Tier 2)
├── examples/acceptance/     ← Given/When/Then skeletons (IF POLC Tier 2)
├── DEFINITION_OF_DONE.md    ← (IF POLC or ADLC)
├── CODEOWNERS               ← (IF ADLC)
├── src/                     ← source structure from C4 L3 (IF ADLC)
└── [operational docs, configs, PR template]   (always)
```

> **Not shown in the tree, because it has no fixed location:** the security, accessibility and testing constraints. They are always extracted, but their destination is decided by the build method — `memory/project.md` rules plus sensors under `aidlc`, rules in `rules/` under every other method. See the note at the end of this document.

---

## Notes on Shared Outputs

Some outputs draw from more than one input — they are still anchored to one **primary** cluster:

| Output | Primary Input | Secondary Contributor |
|--------|---------------|-----------------------|
| `vision.md` | POLC (vision, scope, metrics) | UXD (personas, journeys → Target Users) |
| `technical-environment.md` | ADLC (stack, security, quality) | UXD (frontend patterns, design tokens) |
| `frontend-standards.md` | UXD (component/pattern inventory) | ADLC (UI container architecture) |
| `value-metrics.md` | POLC (KPIs) | ADLC (instrumentation relay into observability) |
| Security / accessibility / testing constraints (destination varies by build method) | ADLC (security extension) | UXD (accessibility), AI-TGE/DWG (testing) |

When a contributing input is absent, the output is still generated from its primary input; the secondary section is omitted with a note.

> **Corrected 2026-09-12 — `aidlc-rules/extensions/` is gone, and this map was the last place still routing to it.** Three rows above named that folder as a fixed, always-generated destination at the workspace root. It was **AI-DLC v1's** bundle format and **does not exist in v2**. The constraints themselves are unchanged and still always extracted; what changed is that their destination is now decided by the build method — `memory/project.md` plus sensors under `aidlc`, rules under every other method. A reference map that names a folder no longer produced is worse than one that omits it, because its whole purpose is to tell a reader where to look.

---

## Related Documents

| Document | Location |
|----------|----------|
| Interaction Between the PDLC Chain and AI-DLC | [`knowledge_docs/INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md`](INTERACTION_BETWEEN_THE_PDLC_CHAIN_AND_AIDLC.md) |
| How DWG Generation Engine Works | [`knowledge_docs/HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) |
| How Project-Layer Collaboration Works | [`knowledge_docs/HOW_PROJECT_LAYER_COLLABORATION_WORKS.md`](HOW_PROJECT_LAYER_COLLABORATION_WORKS.md) |
| Reference Map: Conditional Generation Triggers | [`knowledge_docs/REFERENCE_MAP_TRIGGERS.md`](REFERENCE_MAP_TRIGGERS.md) |
| Reference Map: Marker Files | [`knowledge_docs/REFERENCE_MAP_MARKERS.md`](REFERENCE_MAP_MARKERS.md) |
| Reference Map: Downstream Signals | [`knowledge_docs/REFERENCE_MAP_SIGNALS.md`](REFERENCE_MAP_SIGNALS.md) |
| Pattern: Conditional Generation | [`knowledge_docs/PATTERN_CONDITIONAL_GENERATION.md`](PATTERN_CONDITIONAL_GENERATION.md) |
| How To Prepare a Development Workspace | [`knowledge_docs/HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md`](HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md) |

*Knowledge Document | Created: 2026-06-17 | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
