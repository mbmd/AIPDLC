# AI-ADLC Extensions — How They Work

## Overview

Extensions are optional rule sets that add specialized architectural pattern guidance on top of the core AI-ADLC workflow. They activate via user opt-in during the workflow — only when your system needs a specific pattern.

---

## The Pattern

Each extension has **two files**:

```
extensions/{name}/
├── {name}.opt-in.md       ← Lightweight prompt (always scanned at workflow start)
└── {name}.md              ← Full rules (loaded ONLY if user opts in)
```

| File | Size | Loaded When | Purpose |
|------|:----:|-------------|---------|
| `*.opt-in.md` | Small | Always (at workflow start) | Presents the opt-in question to the user |
| `*.md` (rules) | Large | Only if user says "Yes" | Provides detailed design rules, verification criteria, and templates |

---

## The Flow

```
Workflow Start
    │
    ▼
[Scan extensions/ folder — load ONLY *.opt-in.md files]
    │
    ▼ (During the relevant stage — Stage 4, 5, 6, 8, 9, 11, or 12)
    │
[Present opt-in questions to user]
    │
    ├── User says "Yes" ──► Load {name}.md (full rules)
    │                         └──► Enforce in subsequent stages
    │                         └──► Verify compliance at stage completion
    │
    └── User says "No"  ──► Never load full rules
                              └──► Zero overhead; workflow proceeds normally
```

---

## Example Walkthrough: DDD Tactical Patterns

**Step 1 — Workflow Start:**
AI scans `extensions/` directory. Finds `ddd-tactical/ddd-tactical.opt-in.md`. Reads it (lightweight — just a question prompt and applicability criteria).

**Step 2 — During Stage 12 (Component Design):**
The workflow presents the opt-in question:

> "Would you like to apply DDD Tactical Patterns?
> This adds: Aggregate design rules, Domain Events catalog, Value Objects, Repository patterns.
> (Context relationships and Anti-Corruption Layers are core whenever 2+ bounded contexts exist — see `decomposition/ddd-strategic.md` — and don't need this opt-in.)
> (a) Yes (b) No"

**Step 3a — User says Yes:**
- AI loads `ddd-tactical/ddd-tactical.md` (the full rules file)
- Those rules become **enforced constraints** for the current and remaining stages
- Example rule: "Every aggregate must define its consistency boundary explicitly"
- At stage completion, the AI verifies compliance and reports findings
- Non-compliance is a blocking finding — stage cannot complete until resolved

**Step 3b — User says No:**
- `ddd-tactical.md` is NEVER loaded into context
- No context/token budget consumed
- Workflow proceeds with standard component design from core rules
- No enforcement, no compliance check for DDD patterns

---

## Why This Design?

| Benefit | Explanation |
|---------|-------------|
| **Context-efficient** | Only load heavy rule files when actually needed — saves AI context budget |
| **Non-intrusive** | Core workflow works perfectly without any extensions activated |
| **User-controlled** | User decides which advanced patterns to apply — never forced |
| **Additive** | Extensions ADD rules on top of core workflow — never replace or conflict with core |
| **Blocking when active** | Once opted in, extension rules are hard constraints — not optional suggestions |
| **Composable** | Multiple extensions can be active simultaneously (DDD + Microservices + Resilience) |

---

## When Are Opt-In Questions Presented?

Extensions are presented at the stage where their pattern becomes relevant. **Activation (2026-09-07)** is now one of three states, not a flat opt-in/no:

- **ALWAYS** — not actually an extension; core, loads for every project (listed here only for contrast — see `decomposition/ddd-strategic.md`, which is not in `extensions/`).
- **Profile-gated** — loads automatically, with zero question, once `programProfile: multi-team` is recorded. Falls back to the ordinary opt-in question for `single-team` projects (byte-identical to pre behavior).
- **Opt-in** — unchanged: a question every project sees, answered independently of profile.

| Extension | Activation | Presented During | Why |
|-----------|:----------:|-----------------|-----|
| Team Topologies | **Profile-gated** (`multi-team`) / opt-in (`single-team`) | Stage 5 (Container Design), Step 8c | Team boundaries are decided against the decomposition — one team per context/service. X2. |
| Event Storming | **Profile-gated** (`multi-team`, Standard/Comprehensive) / opt-in otherwise | Stage 5, Step 1b (profile-gated) or the shared selector (opt-in) | Bounded contexts and behaviour are discovered from the event flow before structure. X5. |
| Domain Storytelling | Opt-in (named alternative inside the Step 1b question for `multi-team`) | Stage 4/5 (System Context / Decomposition) | Narrative domain discovery; presented via a shared selector with Event Storming, or as the Step 1b alternative |
| Microservices | Opt-in | Stage 5 (Container Design) | Service decomposition is decided here |
| BFF Pattern | Opt-in | Stage 5 (Container Design) | BFF is a container-level decision |
| Resilience Patterns | Opt-in | Stage 5 or 11 (Integration/Infrastructure) | Resilience applies to distributed communication |
| DDD Tactical | Opt-in (strategic half — DDD-07/DDD-08 — moved to core; see `ddd-strategic.md`) | Stage 12 (Component Design) | DDD tactical patterns (aggregates, entities, repositories) apply to internal module structure |
| Event Sourcing / CQRS | Opt-in | Stage 9 (Data Architecture) | Fundamentally changes data model approach |
| Feature Flags | Opt-in | Stage 6 (Technology Stack) or Stage 12 | Architectural decision about delivery mechanism |
| Wardley Mapping | Opt-in | Stage 6 (Technology Stack) | Build-vs-buy positioning is a technology-stack decision |
| Threat Modeling (deep) | Opt-in | Stage 8 (Security & Identity) | Layers deep threat analysis on the always-run STRIDE baseline |

### Harvested method memory as an advisory input (design items B4 / K2)

**Set mode only, and advisory only.** When the project is a per-team set, the cross-team learnings roll-up (`{slug}-management/rollup/learnings-rollup.md`, AI-GCE Mode 5) is readable here as **one input among several** when deciding what to *offer*. If several members have independently recorded learnings about, say, retry and timeout behaviour, that is a reason to **surface** the Resilience Patterns opt-in more prominently at Stage 5 — with the evidence attached, so the user can see why they are being asked.

Three limits, and each of them is the difference between an input and an authority:

1. **It changes what is offered, never what is enabled.** No extension activates because a learning suggested it. Opt-in stays opt-in and profile-gated stays keyed to `programProfile`; the activation model above is untouched. An extension that switched itself on from a harvested observation would be exactly the conditional re-entry that belongs to a watchdog layer rather than a package.
2. **It is read-only, and it is a copy of a copy.** These learnings were harvested from a surface PDLC does not own (v2's memory files), through a roll-up that says plainly what it could not read. A `format-unrecognised` member contributes **nothing** — never a zero that reads as “no signal here”.
3. **The evidence is shown with the recommendation.** *“Three teams recorded learnings about retry behaviour”* is a reason a user can weigh and reject. A silently raised prominence is a recommendation with its justification stripped, and the user cannot disagree with something they cannot see.

**No new artifact.** The roll-up's own table is the interface (K2's second half) — generating a separate export of the same rows would create a second serialisation to drift out of step with the first. In a single-workspace project this input simply does not exist, and extension recommendation behaves exactly as it did before.

**Deliberately left opt-in (design §20.2 footer):** the thesis does not need these in core — Microservices, Event Sourcing/CQRS, Resilience Patterns, Feature Flags, BFF Pattern, Wardley Mapping (C8 stays a future item), and deep Threat Modeling (seam-level identity can become a core Stage 8 checklist later). Promoting any of these to profile-gated or core is a separate, explicit design decision — not a side effect of this build.

---

## What a Full Rules File Contains

When activated, the rules file provides:

1. **Activation point** — Which stage(s) the rules apply to
2. **Rules** — Numbered, specific, verifiable constraints (e.g., "DDD-01: Aggregate Boundary Definition")
3. **Verification criteria** — Checklist that must pass before stage can complete
4. **ADR triggers** — Which decisions within the extension produce ADRs
5. **Templates** — Any additional document templates the extension requires
6. **Anti-patterns** — What NOT to do when applying this pattern

### Example Rule Structure:

```markdown
### Rule {PREFIX}-{NN}: {Title}

**Statement:** {What must be true — clear, testable}

**Verification:**
- [ ] {Check 1}
- [ ] {Check 2}

**Anti-Pattern:** {What to avoid}

**ADR Trigger:** {Yes/No — does this rule generate an ADR?}
```

---

## Enforcement Model

Once an extension is activated:

| Behavior | Description |
|----------|-------------|
| **Rules are blocking** | Stage cannot complete if extension rules are violated |
| **Compliance summary** | At each stage completion, extension compliance is reported |
| **N/A is acceptable** | If a rule doesn't apply to the current stage, mark as N/A (not a violation) |
| **Non-compliance = fix first** | If a rule IS applicable and not met → must be resolved before proceeding |
| **Logged in state** | Enabled extensions are tracked in `adlc-state.md` |

---

## Multiple Extensions Active

Extensions compose — they don't conflict:

```
Active Extensions:
  ✅ DDD Tactical (Stage 12 rules)
  ✅ Microservices (Stage 5, 11 rules)
  ✅ Resilience Patterns (Stage 11 rules)

At Stage 11 completion:
  - Core workflow checks: ✅ All pass
  - Microservices extension checks: ✅ Service mesh defined, distributed tracing designed
  - Resilience extension checks: ✅ Circuit breakers on all inter-service calls
  - DDD extension checks: N/A (applies to Stage 12, not 11)
```

---

## Creating Your Own Extension

To create a custom extension:

1. Create folder: `extensions/{your-pattern-name}/`
2. Create opt-in file: `{your-pattern-name}.opt-in.md`
   - Include: when it applies, what it adds, the opt-in question
3. Create rules file: `{your-pattern-name}.md`
   - Include: activation point, numbered rules, verification criteria, anti-patterns
4. Keep it general — no project-specific content
5. Rules should be verifiable (yes/no pass criteria)

### Naming Convention

- Folder name: `kebab-case` (e.g., `event-sourcing-cqrs`)
- Opt-in file: `{folder-name}.opt-in.md`
- Rules file: `{folder-name}.md`
- Rule IDs: `{PREFIX}-{NN}` (e.g., `DDD-01`, `MS-03`, `RES-05`)

---

## Extension Status (v1.1)

All eleven extensions are **complete and enforceable**:

| Extension | Rules File | Status |
|-----------|-----------|:------:|
| `event-storming/` | `event-storming.md` | ✅ Complete |
| `domain-storytelling/` | `domain-storytelling.md` | ✅ Complete |
| `ddd-tactical/` | `ddd-tactical.md` | ✅ Complete (tactical only — strategic half is core: `decomposition/ddd-strategic.md`) |
| `microservices/` | `microservices.md` | ✅ Complete |
| `bff-pattern/` | `bff-pattern.md` | ✅ Complete |
| `event-sourcing-cqrs/` | `event-sourcing-cqrs.md` | ✅ Complete |
| `resilience-patterns/` | `resilience-patterns.md` | ✅ Complete |
| `feature-flags/` | `feature-flags.md` | ✅ Complete |
| `wardley-mapping/` | `wardley-mapping.md` | ✅ Complete |
| `threat-modeling/` | `threat-modeling.md` | ✅ Complete |
| `team-topologies/` | `team-topologies.md` | ✅ Complete |

**Behavior when user opts in:**
- Full rules file is loaded
- Structured enforcement is active (numbered rules, checklists, blocking verification)
- ADR triggers produce formal Architecture Decision Records
- Stage cannot complete if extension rules are violated

---

## FAQ

| Question | Answer |
|----------|--------|
| Are extensions loaded automatically? | No — only opt-in prompts are scanned; full rules require explicit "Yes" |
| What if I say yes but later want to disable? | Tell the AI: "Disable {extension} extension" — it updates state and stops enforcing |
| Can I activate an extension mid-workflow? | Yes — say "Enable {extension}" at any point; rules apply from that point forward |
| Do extensions add stages? | No — they add RULES to existing stages, not new stages |
| Can extensions conflict with each other? | Designed not to. If conflict detected, AI flags it for user resolution |
| Can I use AI-ADLC without any extensions? | Yes — core workflow is 100% functional standalone |
| Who maintains extensions? | Community-contributed or self-authored; follow the structure above |
