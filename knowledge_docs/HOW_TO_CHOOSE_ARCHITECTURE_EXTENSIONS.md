# How to Choose Architecture Extensions

**Purpose:** Practical guide for deciding which AI-ADLC (Architecture Design Life Cycle) extensions to activate — the decision criteria, common mistakes, composition rules, and downstream impact of each extension choice.

---

## Who This Is For

Architects and tech leads running AI-ADLC who reach the extension opt-in points and need to decide: "Does my architecture actually need this pattern? What are the consequences of activating it? Can I combine multiple extensions?"

---

## The Ten Architecture-Pattern Extensions

AI-ADLC ships **ten opt-in architecture-pattern extensions** (v1.1). A separate extension,
**Team Topologies**, addresses team organization rather than an architecture pattern and is
covered in *How Team-Aligned Workspaces Work* — it is not counted among the ten below.

**The Program Profile decides two of these for you.** If the project's Program Profile is
recorded as `multi-team` (a shared parameter set once, at intake), **Team Topologies** and
**Event Storming** activate automatically — no opt-in question, no chooser needed for those two.
Everything on this page still applies as written for a `single-team` project, and for every
other extension regardless of profile. See *How Team-Aligned Workspaces Work* for what
`multi-team` changes elsewhere.

| Extension | Pattern | One-Line Decision Criteria |
|-----------|---------|---------------------------|
| **Event Storming** | Collaborative domain discovery — events → commands → aggregates → bounded contexts | Process/behaviour-heavy domain where boundaries aren't obvious; run *before* DDD / Event Sourcing to discover the model |
| **Domain Storytelling** | Narrative domain discovery — actors tell work stories that surface the model | Domain experts describe *how work happens* better than they draw structure; a shared selector presents it alongside Event Storming |
| **DDD Tactical** | Domain-Driven Design *tactics* — aggregates, entities, value objects, domain events, repositories | Complex domain logic *inside* one bounded context. Context relationships, Anti-Corruption Layers, and per-context glossaries are **not** part of this opt-in — they're core whenever 2+ bounded contexts exist, produced automatically regardless of this choice |
| **Microservices** | Independently deployable services | ≥3 services with separate deployment lifecycles |
| **BFF Pattern** | Backend-for-Frontend | Multiple frontend channels needing different API shapes |
| **Event Sourcing / CQRS** | Event store + command/query separation | Audit-critical data or temporal query requirements |
| **Resilience Patterns** | Circuit breakers, bulkheads, retries, fallbacks | ≥3 external integrations or high-availability requirement |
| **Feature Flags** | Controlled rollout, trunk-based delivery | Gradual rollout, A/B testing, or decoupled deployment/release |
| **Wardley Mapping** | Value-chain positioning for build-vs-buy | You need to decide what to build, buy, or adopt as commodity — a technology-stack positioning call |
| **Threat Modeling (deep)** | Deep STRIDE-based threat analysis, layered on the always-run baseline | Security-sensitive system needing structured threat enumeration beyond the baseline STRIDE pass |

---

## Decision Framework

For each extension, ask three questions:

### Question 1: "Does the architecture REQUIRE this pattern?"

| Extension | Required When | NOT Required When |
|-----------|--------------|-------------------|
| Event Storming | Domain is process-driven and bounded contexts/aggregates are unclear or contested; experts disagree on the model | Simple CRUD; domain already well understood; boundaries obvious |
| Domain Storytelling | Experts explain the domain as work narratives; you want the model to emerge from told stories | Structure is already clear; no access to domain experts who can narrate the work |
| DDD Tactical | Domain has complex business rules spanning multiple entities *within* one context (aggregate design, invariants, domain events) | Simple CRUD; single domain; thin business logic layer; or you only need the *relationships between* contexts — that's core (see above), not this opt-in |
| Microservices | Services need independent scaling, deployment, or technology choices | All components deploy together; single team owns everything |
| BFF Pattern | Mobile app needs different data than web; partner API needs different auth | Single frontend; all consumers need same API shape |
| Event Sourcing | Legal requirement to reconstruct past states; "what happened when" queries | Current-state-only queries; simple update-in-place sufficient |
| Resilience | SLA requires >99.9% uptime; cascade failure is a realistic risk | Internal tool; occasional downtime acceptable; few integrations |
| Feature Flags | Trunk-based development; need to deploy without releasing; A/B experiments | Feature branches with traditional release; no gradual rollout need |
| Wardley Mapping | You must justify build-vs-buy-vs-commodity positioning across the value chain | Stack choices are already settled or dictated by constraints |
| Threat Modeling (deep) | Security-sensitive system that needs threat enumeration beyond the always-run STRIDE baseline | The baseline STRIDE pass is sufficient for the risk level |

**Key rule:** Activate because architecture DEMANDS it, not because it would be "nice to have." Each extension adds constraints, complexity, and cognitive overhead.

### Question 2: "Can the team deliver this pattern?"

| Extension | Team Capability Needed |
|-----------|----------------------|
| Event Storming | A facilitator; access to domain experts in the room; willingness to model behaviour before structure |
| Domain Storytelling | A facilitator who can capture work narratives; domain experts able to walk through real scenarios |
| DDD Tactical | Strong domain modeling experience; ability to identify aggregates and boundaries |
| Microservices | DevOps maturity; CI/CD per service; distributed tracing understanding |
| BFF Pattern | API design experience; understanding of client-specific optimization |
| Event Sourcing | Event modeling skill; eventual consistency tolerance; projection management |
| Resilience | Chaos engineering awareness; monitoring infrastructure; fallback design |
| Feature Flags | Flag lifecycle management; test complexity management; release coordination |
| Wardley Mapping | Comfort with value-chain / evolution mapping; a strategic view of the landscape. **The one extension needing no new specialist** — it adds no sub-role, so the primary CTO/Chief-Architect leads it directly |
| Threat Modeling (deep) | Security-architecture experience; familiarity with STRIDE and structured threat enumeration |

**If the team doesn't have the capability:** Consider whether the project timeline allows for learning, or whether a simpler pattern achieves 80% of the benefit with 20% of the complexity.

### Question 3: "What's the downstream impact?"

Each extension affects AI-DWG (Workspace Generator) generation and AI-GCE (Governance & Compliance Engine) governance:

| Extension | AI-DWG Impact | AI-GCE Impact |
|-----------|--------------|---------------|
| Event Storming | Indirect — no steering of its own; findings flow into DDD Tactical / Event Sourcing, which drive DWG output | Indirect — via the DDD / ES rules its findings produce |
| Domain Storytelling | Indirect — narrative findings feed DDD Tactical / Event Sourcing, which drive DWG output | Indirect — via the DDD / ES rules its findings produce |
| DDD Tactical | Domain-based folder structure; bounded context separation | Domain boundary enforcement; aggregate integrity rules |
| Microservices | Per-service folders; service mesh config; distributed tracing setup | Inter-service contract rules; deployment independence checks |
| BFF Pattern | BFF layer in container structure; per-client API routing | API versioning enforcement; BFF-specific security rules |
| Event Sourcing | Event store infrastructure; projection services; command/query separation | Event immutability rules; projection consistency checks |
| Resilience | Circuit breaker configs; health check endpoints; fallback implementations | Resilience pattern verification; SLA compliance rules |
| Feature Flags | Flag management service; evaluation endpoints; cleanup lifecycle | Flag hygiene rules (no stale flags); testing-with-flags requirements |
| Wardley Mapping | Indirect — informs technology-stack choices recorded as ADRs; no folder of its own | Indirect — governs via the stack decisions it justifies |
| Threat Modeling (deep) | Security controls and threat mitigations flow into the security steering | Deep threat-mitigation verification on top of the baseline STRIDE checks |

**Two extensions can force the same file.** Activating Microservices forces `resilience-standards.md` (plus `observability-tracing.md`) into existence regardless of your integration count; activating Resilience Patterns forces that same `resilience-standards.md` with full detail. Activate either one — or both — and the file gets generated; there's no conflict or double-generation to plan around.

**Threat Modeling (deep) has a downstream target this table's two columns can't show: AI-TGE.** Every mitigation is explicitly mapped to whichever package will actually enforce or verify it — mitigations flagged for AI-GCE become compliance controls/hooks (shown above), but mitigations flagged for AI-TGE (AI-Driven Test Governance Engine) become security tests instead. A mitigation with no downstream home at all is treated as a red flag, not a stopping point.

**If your build method is AI-DLC v2**, an activated extension's reach goes one hop further than AI-DWG and AI-GCE: its enriched rule file gets split and routed into the engine's own `memory/`/`knowledge/` trees, and any extension-driven ADR you locked gets checked against the engine's own regenerated design at its inception gate. See *How AI-DLC v2 Support Works* § "How AI-ADLC Extensions Flow Into the `aidlc/` Tree" for the full two-path breakdown.

**The three questions, as a decision funnel:**

```mermaid
flowchart TD
    Ext["Considering an extension"] --> Q1{"Q1: Does the architecture<br/>REQUIRE this pattern?"}
    Q1 -->|"no"| Decline["Decline — don't activate<br/>just in case"]
    Q1 -->|"yes"| Q2{"Q2: Can the team<br/>deliver this pattern?"}
    Q2 -->|"no"| Learn["Consider timeline for learning,<br/>or a simpler pattern (80/20)"]
    Q2 -->|"yes"| Q3{"Q3: What's the<br/>downstream impact?"}
    Q3 --> Activate["Activate — record in adlc-state.md<br/>+ an ADR for the decision"]
```

---

## When Extensions Are Presented

AI-ADLC presents each extension at the stage where the decision is architecturally relevant:

| Extension | Presented At | Why |
|-----------|-------------|-----|
| Event Storming | Stage 5 (Container Design / Decomposition) | Boundaries and behaviour are discovered from the event flow before structure |
| Domain Storytelling | Stage 4/5 (System Context / Decomposition) | Narrative domain discovery; presented via a shared selector with Event Storming |
| DDD Tactical | Stage 12 (Component Design) | DDD patterns apply to internal module structure |
| Microservices | Stage 5 (Container Design) | Service decomposition is a container decision |
| BFF Pattern | Stage 5 (Container Design) | BFF is an additional container |
| Event Sourcing / CQRS | Stage 9 (Data Architecture) | Fundamentally changes data model |
| Resilience Patterns | Stage 5 or 11 (Integration / Infrastructure) | Applies to distributed communication |
| Feature Flags | Stage 6 (Technology Stack) or Stage 12 | Architectural decision about the delivery mechanism |
| Wardley Mapping | Stage 6 (Technology Stack) | Build-vs-buy positioning is a technology-stack decision |
| Threat Modeling (deep) | Stage 8 (Security & Identity) | Layers deep threat analysis on the always-run STRIDE baseline |

**You can decline now and activate later** — say "Enable {extension}" at any point and its rules become binding from that point forward. Nothing is re-run retroactively: declining doesn't undo anything, and activating later doesn't reach back to re-check stages you already completed. The reverse works too — say "Disable {extension}" to turn one off mid-workflow — and either change is recorded in `adlc-state.md`.

---

## Extension Composition (Combining Multiple)

Extensions are designed to compose without conflict:

### Common Combinations

| Combination | Use Case | Composition Notes |
|-------------|----------|-------------------|
| Event Storming + DDD | Discover the model, then formalize the tactics | Storming surfaces events/aggregates/contexts; DDD turns them into boundaries and invariants |
| Event Storming + Event Sourcing | Event-first discovery into an event-sourced design | The discovered domain events become the event store's backbone |
| DDD + Microservices | Bounded contexts mapped to services | DDD defines boundaries; Microservices defines deployment |
| Microservices + Resilience | Distributed services needing fault tolerance | Natural pair — distributed = needs resilience |
| Microservices + BFF | Multi-service backend with multiple frontends | BFF sits in front of the service mesh |
| Event Sourcing + DDD | Domain events as the core data model | Events ARE the domain model — deep synergy |
| Feature Flags + any | Gradual rollout for any architecture style | Purely additive — no conflicts with other patterns |

### Composition Rules

1. **Maximum active:** No formal limit, but >3 active extensions means very high complexity. Question whether the project truly needs all of them.
2. **No conflicts by design:** Each extension adds rules in its own namespace (EVS-*, DST-*, DDD-*, MS-*, BFF-*, ES-*, RES-*, FF-*, WDL-*, THM-* — Team Topologies is TT-*). No rule from one extension contradicts another.
3. **Additive only:** Extensions add constraints on top of core workflow. They never relax or remove core rules.
4. **Override triggers:** Some extensions force conditional generation in AI-DWG regardless of normal triggers. Example: Microservices forces `resilience-standards.md` generation even if <3 integrations (see Question 3 above for the full overlap with Resilience Patterns).
5. **Team Topologies is the one extension with a formally declared composition list** — its own rule file names its dependencies explicitly, unlike the "Common Combinations" above, which are architect judgment rather than a stated requirement. It builds on DDD Tactical's context map (each stream-aligned team owns one or more bounded contexts) and gives Microservices' "one team per service" rule its authoritative, designed home. See *How Team-Aligned Workspaces Work*.
6. **Activating an extension can change gate strictness, not just add rules.** Team Topologies is the current example: seeding a governed `TEAM-*` assignment can flip a stage that would otherwise be `advisory` (lighter-touch review) into `locked` (the stricter tier) for that run. An extension's effect on the workflow isn't always "more rules to satisfy" — it can also be "a stricter gate to clear."

---

## The Activation Decision Record

When you activate (or decline) an extension, AI-ADLC records it:

**In `adlc-state.md`:**
```yaml
Enabled Extensions:
  - DDD Tactical (activated Stage 4)
  - Resilience Patterns (activated Stage 11)
Declined Extensions:
  - Microservices (declined Stage 5 — single deployable unit)
  - Event Sourcing (declined Stage 9 — current-state queries sufficient)
  - BFF Pattern (declined Stage 5 — single frontend)
  - Feature Flags (declined Stage 12 — branch-based release)
```

**In ADR (for activated extensions):**
```markdown
# ADR-{N}: Activate {Extension Name}

## Decision
Activate {extension} because {rationale}.

## Consequences
- Adds {N} blocking rules to architecture stages
- AI-DWG will generate {additional rule files}
- AI-GCE will derive {additional rules}
- Team must be familiar with {pattern concepts}
```

---

## Common Mistakes

| Mistake | Why It Fails | Better Approach |
|---------|-------------|-----------------|
| "We might need microservices later" | Extensions add constraints NOW — activating "just in case" adds complexity without benefit | Decline. Activate when architecture demands it. |
| Activating DDD without domain expertise | DDD rules require aggregate identification, bounded context mapping | Build team capability first, or use simpler module patterns |
| All ten extensions active on a small project | Overwhelming constraint set; most rules won't apply | Match extensions to actual complexity — most projects need 0-2 |
| Declining resilience with 5+ integrations | External dependencies WILL fail; no resilience = cascading outages | If you integrate heavily, resilience is not optional |
| Activating Event Sourcing for "audit logging" | ES is a fundamental data model change, not just an audit trail | Use append-only audit log instead — much simpler |
| Assuming Saga / cross-service consistency needs Microservices or Event Sourcing active | The Stage 5 checkpoint and Stage 11 Cross-Service Consistency loop are **core** — any flow tagged as spanning services needs a documented consistency strategy regardless of which extensions are on | Declining both extensions still means producing a Cross-Service Consistency ADR for any service-spanning flow; activating Microservices or Event Sourcing just upgrades that ADR into a full Saga Design Card or an event-sourced process manager |

---

## Quick Decision Matrix

Answer Yes/No for your project:

| Question | Yes → Consider |
|----------|---------------|
| Domain is process/behaviour-heavy and boundaries are unclear? | Event Storming (then DDD / Event Sourcing) |
| Domain experts explain the work better as told stories than as diagrams? | Domain Storytelling |
| Complex business rules *inside* one bounded context (aggregates, invariants, domain events)? | DDD Tactical |
| Services that must deploy independently? | Microservices |
| Mobile + Web + Partner needing different API shapes? | BFF Pattern |
| Must reconstruct historical state at any point in time? | Event Sourcing |
| ≥3 external services or 99.9%+ SLA requirement? | Resilience Patterns |
| Trunk-based delivery with gradual rollout needed? | Feature Flags |
| Need to justify build-vs-buy-vs-commodity across the value chain? | Wardley Mapping |
| Security-sensitive system needing threat enumeration beyond the STRIDE baseline? | Threat Modeling (deep) |
| Splitting delivery per team, one workspace per team? | Team Topologies (see *How Team-Aligned Workspaces Work*) |
| All No? | No extensions — core workflow is sufficient |

---

## Related Documents

| Document | Location |
|----------|----------|
| How ADLC Extensions Work | [`knowledge_docs/HOW_ADLC_EXTENSIONS_WORK.md`](HOW_ADLC_EXTENSIONS_WORK.md) |
| How ADLC Progressive Decomposition Works | [`knowledge_docs/HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md`](HOW_ADLC_PROGRESSIVE_DECOMPOSITION_WORKS.md) |
| How Team-Aligned Workspaces Work | [`knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) |
| How to Design Architecture | [`knowledge_docs/HOW_TO_DESIGN_ARCHITECTURE.md`](HOW_TO_DESIGN_ARCHITECTURE.md) |
| How DWG Generation Engine Works | [`knowledge_docs/HOW_DWG_GENERATION_ENGINE_WORKS.md`](HOW_DWG_GENERATION_ENGINE_WORKS.md) |
| How AI-DLC v2 Support Works | [`knowledge_docs/HOW_AIDLC_V2_SUPPORT_WORKS.md`](HOW_AIDLC_V2_SUPPORT_WORKS.md) |
| Why Architecture Before Code Matters | [`knowledge_docs/WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md`](WHY_ARCHITECTURE_BEFORE_CODE_MATTERS.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-13 (corrected DDD Tactical's decision criteria throughout, including the Quick Decision Matrix — its strategic half moved to core in 2026-09-07 and no longer belongs to this opt-in; fixed the rule-namespace list, `MICRO-*` → `MS-*`; corrected the "activating later re-runs retroactively" claim to the actual forward-only `Enable`/`Disable` mechanism; added Team Topologies' one formally-declared composition (DDD Tactical's context map + Microservices' MS-01) and the gate-strictness-flip consequence to Composition Rules; added the Saga/cross-service-consistency-is-core misconception to Common Mistakes; added the Microservices/Resilience shared forced-file overlap and Threat Modeling's AI-TGE downstream target to Question 3; linked How Team-Aligned Workspaces Work, referenced three times in prose but never linked; added the AI-DLC v2 one-hop-further note to Question 3 and linked How AI-DLC v2 Support Works, which now documents the two extension-to-engine propagation paths) · earlier 2026-09-07 (noted that a `multi-team` Program Profile decides Team Topologies and Event Storming automatically, ahead of this chooser) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
