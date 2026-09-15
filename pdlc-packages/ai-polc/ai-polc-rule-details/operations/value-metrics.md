<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Stage 16: Value & Metrics Engine

**Phase:** Operations (repeating)
**Classification:** **Core (minimal form, · X1)** — every project runs the core steps below; the analytics-dependent steps stay conditional (see §Conditional below).
**Purpose:** Carry a falsifiable hypothesis and a validation method for every epic, then — when analytics infrastructure exists — track product KPIs, measure benefits realization, and run experiment/hypothesis loops.

---

## Why the core half needs no analytics infrastructure (A1)

The design's own gap was that a *wrong-but-conformant* build produces zero drift, because nothing recorded what "right" was supposed to look like. Fixing that does not require a metrics pipeline — it requires that every epic state, in writing, what it was betting on and how that bet would be checked. "Accepted risk" is itself a valid validation method: it is an honest record that no evidence was sought, which is a different and auditable claim from silence.

---

## Core — Activation (ALWAYS, minimal form)

The core steps run on **every** project, regardless of analytics maturity. They are satisfied at Stage 5 (Epic Decomposition) and Stage 8 (Definition of Ready) — see `strategy/epic-decomposition.md` and `governance/definition-of-ready-done.md` — and this stage re-enters to record the **measured** side once the outcome is knowable.

## Conditional — Activation (extension, unchanged)

The steps below marked **Conditional** activate when:
- User says "track value" / "measure outcomes" / "benefits realization", or
- Context factor `Data-Driven Capability = Full analytics` (an analytics/metrics pipeline is confirmed available)

If not activated, the Conditional steps are skipped silently — prioritization in Stage 6 operates on qualitative judgment plus the core hypothesis set instead of quantitative KPI data.

---

## Core Steps

### Step 16.0: The Outcome Hypothesis Set (per epic — core, A1)

Every epic (`epics/EPIC-*.md`) carries four fields, captured at Stage 5 and required by Stage 8's Definition of Ready (`governance/definition-of-ready-done.md`):

| Field | Answers | Example |
|---|---|---|
| **Hypothesis** | What outcome do we expect, and for whom? | "Self-service password reset cuts support tickets for account-lockout by 60%." |
| **Validation method** | How will we know? | interview \| smoke test \| usage signal \| adoption metric \| **accepted risk** (a deliberate choice to proceed without evidence, recorded as such) |
| **Success criterion** | What result confirms the hypothesis? | "Lockout tickets drop below 15/week within 4 weeks of release." |
| **Kill criterion** | What result means the bet was wrong and the approach should change? | "No measurable drop after 8 weeks — revisit the flow, don't just re-market it." |

These four fields, plus `expectedOutcome` (the target value or state itself — the number or condition the success criterion checks against), are what DWG extracts into the `outcome` governed element (`baseline/baseline-generation.md`) and what this stage later fills in with `measuredOutcome` / `measuredAt` once the release ships. Schema home: `data-schema/polc-data.schema.json` → `po.outcomes[]`.

**Rule:** an epic without all four fields fails DoR (Stage 8) — a story can be technically ready and product-unready at the same time; this closes that gap.

### Step 16.0a: Record the Measured Outcome (core, feeds A2's comparator)

At any Operations re-entry after the epic's release has shipped and enough time has passed to observe the success/kill window:

1. Read the epic's `expectedOutcome` + `successCriterion` + `killCriterion`.
2. Determine the actual result using the epic's own `validationMethod` (read the interview notes, the smoke-test result, the usage/adoption signal — or, for `accepted risk`, record that no measurement was taken and why that is still acceptable).
3. Write `measuredOutcome` + `measuredAt` (ISO date) back into `po.outcomes[]` for that epic.
4. This is the value AI-GCE's `outcome` comparator (`element-comparators.md`) reads to detect divergence — see §16.6 below for how this reaches AI-GCE without POLC writing the register itself.

**Verdicts (unchanged vocabulary):** ✅ Met | ⚠️ Partial | ❌ Missed | 📊 Too early to measure.

---

## Conditional Steps (extension — Data-Driven Capability = Full analytics)

### Step 16.1: Define Product KPIs

For each product goal (from Stage 2), define a measurable KPI:

| Goal | KPI | Baseline | Target | Measurement Source |
|------|-----|----------|--------|-------------------|
| Payment <2s | P95 transaction latency | 8s | <2s | APM dashboard |
| 10K MAU | Monthly active users | 0 | 10,000 | Analytics platform |
| Reduce drop-off | Onboarding completion rate | 60% | >80% | Funnel analytics |

**Rules:**
- Every KPI must have: baseline, target, measurement source, and review cadence
- Prefer leading indicators (predict success) over lagging (confirm failure after the fact)
- Max 5-7 KPIs at any time (focus beats coverage)

### Step 16.2: Benefits Realization Tracking

After each release ships, track whether goals were achieved:

| Release | Goal | KPI | Before Release | After Release | Delta | Verdict |
|---------|------|-----|:---:|:---:|:---:|:---:|
| R1 (MVP) | Payment <2s | P95 latency | 8s | 1.8s | -6.2s | ✅ Met |
| R1 (MVP) | Reduce drop-off | Completion rate | 60% | 72% | +12% | ⚠️ Improved but below 80% target |

**Verdicts:** ✅ Met | ⚠️ Partial | ❌ Missed | 📊 Too early to measure

### Step 16.3: Cost of Delay Analysis

For HIGH-priority items, quantify the cost of NOT building them:

```
EPIC-003: Provider Abstraction
• Revenue at risk: $X/month (can't add new providers without it)
• User impact: 0 new payment options until this ships
• Cost of 1-sprint delay: ~$X in lost potential revenue
• WSJF impact: Time Criticality score = 9/10
```

This feeds back into Stage 6 (prioritization) — items with high CoD move up.

### Step 16.4: Experiment/Hypothesis Loops

For features where value is uncertain beyond the core hypothesis set, design a live experiment:

| # | Hypothesis | Experiment | Success Metric | Duration | Result |
|---|-----------|-----------|---------------|----------|:---:|
| H1 | One-click payment increases conversion | A/B test: old vs. new flow | Conversion rate +15% | 2 weeks | Pending |
| H2 | Users want crypto payment | Landing page smoke test | >500 sign-ups in 1 week | 1 week | ❌ Failed (87 sign-ups) |

**Rules:**
- Define success/failure criteria BEFORE running the experiment
- Failed hypotheses → remove/deprioritize the related epic
- Validated hypotheses → increase confidence; proceed with full build

### Step 16.5: Feed Metrics Into Prioritization

Value data changes priorities:
- KPI missed after release → create corrective epic (iterate)
- Experiment validated → confidence up → epic priority unchanged or increased
- Experiment failed → epic deprioritized or removed
- CoD analysis reveals high urgency → reprioritize

Log: `POLC-D-NNN: Priority adjusted based on metrics — {description}.`

---

## Step 16.6: Persist (core: always; conditional fields when the extension is active)

Update or create metrics tracking (appended to existing artifacts):
- **Core, always:** `po.outcomes[]` in `data-schema/polc-data.schema.json` (hypothesis set + measured result per epic — Step 16.0/16.0a)
- **Conditional:** KPI table in `product-vision.md` (or separate `metrics-dashboard.md` if comprehensive); benefits realization in `release-plan.md` (per-release outcomes); experiment results logged in governance spine: `POLC-L-NNN`

**AI-POLC never writes the drift register or the baseline.** The measured outcome recorded here is read by AI-DWG (into the `outcome` governed element) and compared by AI-GCE's `outcome` comparator; a divergence surfaces as `product`-domain drift and is pulled back through the normal `drift-intake@1.0` cycle (`drift-intake/intake-digest.md`) — the same Conform/Amend/Waive mechanism every other governed element uses. See `baseline/baseline-generation.md` (DWG) and `drift/element-comparators.md` (GCE).

---

## Gate

**Gate 16 — Metrics Reviewed:**

Present to user:
```
Value & Metrics update:
• Outcomes recorded: {N} of {N} epics have a measured result
{IF conditional extension active:}
• KPIs tracked: {N}
• Goals on track: {N} ✅ | Partial: {N} ⚠️ | Missed: {N} ❌
• Experiments: {N} running | {N} validated | {N} failed
• Priority adjustments needed: {yes/no}

Continue to next cycle, or end session?
```

---

## Transition

→ **Stage 14: Backlog Operations** (next cycle in standalone mode)
→ **Session end** (chain mode — user returns when needed)

---

*Detail file for AI-POLC Stage 16 | Phase: Operations (core minimal form + opt-in analytics extension X1)*
