# AI-PPM Extensions

**Purpose:** Capabilities that extend AI-PPM's core 10-stage engine with advanced portfolio management patterns.

**Activation (design item X8) is now one of three states, not a flat opt-in.** This is the same three-state model AI-ADLC's extension set already uses — reused deliberately rather than re-invented, so a reader who has learned one knows the other:

- **Core** — not an extension any more. Runs for every portfolio, no question asked.
- **Profile-gated** — loads automatically, with zero question, once `programProfile: multi-team` is recorded. Falls back to the ordinary opt-in question for `single-team` portfolios, **byte-identical to pre-X8 behaviour** (INV-L2-024).
- **Opt-in** — unchanged: a question, answered independently of profile.

---

## Extension Inventory

| ID | Extension | Activation | Stage(s) | Trigger | What It Adds |
|:--:|-----------|:----------:|:--------:|---------|--------------|
| E1 | Portfolio Balancing & Visualization | Opt-in | 4, 8 | "balance" / "portfolio mix" / >10 projects / Comprehensive | Bubble charts, horizon distribution, risk-spread, balance guardrails |
| E2 | What-If Scenario Modeling | Opt-in | 9 | "what-if" / "scenario" / capacity constraints | Scenario comparison, trade-off analysis, impact prediction |
| E3 | Cross-Project Dependency Mapping | **Profile-gated** (`multi-team`) / opt-in (`single-team`) | 4, 7 | Profile-gated: automatic. Opt-in: >5 projects / shared resources / "dependencies" | Dependency graph, critical path across projects, blocked-by chains |
| E4 | Portfolio-Level Capacity & Demand | **Profile-gated** (`multi-team`) / opt-in (`single-team`) | 3, 8 | Profile-gated: automatic. Opt-in: "capacity" / "resource contention" / >3 shared teams | Supply vs. demand visualization, over-allocation alerts |
| E5 | Investment Themes / Strategic Buckets | Opt-in | 3 | "investment themes" / "strategic buckets" / formal budget categories | Budget allocation by category, distribution enforcement |
| E6 | Financial Governance | Opt-in | 5, 8 | "budget" / "funding" / "financial governance" / enterprise | Lean budget guardrails, funding approval thresholds, portfolio ROI |
| E7 | Benefits Realization Aggregation | **Core** | 8, 10 | Always — no trigger, no question | Cross-project benefits tracking, value-delivered vs. promised, read from recorded epic outcomes |

### Why E3 and E4 stop being optional for a multi-team programme (X8)

A `multi-team` programme is, by definition, several teams whose work depends on other teams' work and competes for the same people. E3 and E4 are the two extensions that model exactly those two facts. Leaving them behind a question means the portfolio view of a multi-team programme is missing its dependency graph and its capacity picture **by default**, and the default is what most portfolios run — a question nobody was prompted to ask is a question nobody answers.

They stay opt-in for `single-team`, where the trigger conditions (">5 projects", ">3 shared teams") remain the right signal: a single-team portfolio can still be large, and largeness is a different reason from topology.

### Why E7 becomes core (X8, on 's foundation)

E7 was optional because there was nothing dependable to aggregate: benefits were whatever each project happened to write down. That changed when every epic gained a **required** hypothesis / validation-method / success-criterion / kill-criterion set and a recorded `measuredOutcome` (AI-POLC `po.outcomes[]`, design item X1). Portfolio-level value realisation is now a **read** of data the projects already produce, not a separate reporting exercise a portfolio manager has to commission — so charging a question for it makes no sense.

**E7 reads outcomes through the FLO roll-up, never from project state directly** — the Routing Rule in AI-PPM's Chain Contract is not relaxed for this. The carrier is the roll-up's Outcome Realisation section (`ai-flo/…/monitor/roll-up-relay.md` Step 5b).

> **A portfolio with no recorded outcomes reports `not yet measured`, never "zero benefits".** The two look identical in a total and mean opposite things: one says the projects were measured and delivered nothing, the other says nobody has looked. E7 states which, per project, and rolls up only the measured ones — the same loud-degradation discipline the rest of the family uses (INV-L2-021).

---

## How Extensions Work

1. **Core (E7)** — loads with the engine. No opt-in file is scanned for it and no prompt is shown.
2. **Profile-gated (E3, E4)** — on a recorded `programProfile: multi-team`, load the full detail file directly and record it as active. **No prompt.** On `single-team`, fall through to the opt-in path below unchanged.
3. **Opt-in files** (`{name}.opt-in.md`) are scanned at engine start — one paragraph each
4. If trigger condition is met → present activation prompt to user
5. On "yes" → load full detail file (`{name}.md`)
6. Extension adds sub-steps to affected stage(s) — **additive, never replacing** core steps
7. Active extensions recorded in `ppm-state.md` → Active Extensions field. A profile-gated or core capability is recorded there too, annotated with **why** it is on (`core` / `profile:multi-team`), so a reader can tell an automatic activation from one a person chose.

---

## Activation Rules

- Extensions can be activated at any time (not just engine start)
- User can say "activate {extension}" mid-session
- Extensions can be deactivated: "deactivate {extension}" — stops adding sub-steps
- **A profile-gated capability can be deactivated like any other**, and the deactivation is recorded with its reason in `ppm-state.md`. Automatic activation is a better default, not a lock — but turning off the dependency graph for a multi-team programme is a decision worth being able to see later
- **E7 is core and cannot be deactivated.** A request to switch it off is answered by narrowing what it reports, not by removing portfolio value tracking
- Multiple extensions can be active simultaneously (no conflicts by design)
- At Comprehensive depth, all contextually-relevant extensions auto-suggest

---

## File Structure

```
extensions/
├── README.md                          ← This file
├── portfolio-balancing/
│   ├── portfolio-balancing.opt-in.md  ← Lightweight trigger check
│   └── portfolio-balancing.md         ← Full extension rules
├── what-if-scenarios/
│   ├── what-if-scenarios.opt-in.md
│   └── what-if-scenarios.md
├── dependency-mapping/
│   ├── dependency-mapping.opt-in.md
│   └── dependency-mapping.md
├── capacity-demand/
│   ├── capacity-demand.opt-in.md
│   └── capacity-demand.md
├── investment-themes/
│   ├── investment-themes.opt-in.md
│   └── investment-themes.md
├── financial-governance/
│   ├── financial-governance.opt-in.md
│   └── financial-governance.md
└── benefits-aggregation/
    ├── benefits-aggregation.opt-in.md
    └── benefits-aggregation.md
```
