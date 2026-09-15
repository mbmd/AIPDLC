<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension: Benefits Realization Aggregation (Opt-In)

**ID:** E7
**Status: RETIRED as an opt-in — E7 is CORE (X8).**
**Stages:** 8 (Dashboards), 10 (Retirement)

> **Do not present the prompt below.** E7 loads with the engine for every portfolio; there is no trigger to detect and no question to ask. This file is kept, rather than deleted, because the engine-start scan walks `*.opt-in.md` and a missing file reads as an error while a retired one reads as a decision — and because the detection signals it lists are still the right things to *mention* in the dashboard narrative ("three projects are retiring; their benefits picture is below"), just not to gate on.
>
> Everything below is the historical opt-in text, preserved for that narrative use.

---

**Original trigger (no longer gating):** User mentions "benefits", "value realized", "did we get what we paid for" OR projects are completing/retiring OR mature portfolio with post-delivery tracking

---

## Detection

If any of the following are true, present this prompt:
- User says "benefits", "value delivered", "benefits realization", "ROI tracking"
- One or more projects are in Retired state with benefits data available
- FLO roll-up includes benefits_realized_pct from POLC Stage 16
- User asks "are our projects delivering value?"

---

## Activation Prompt

```
📈 Extension available: Benefits Realization Aggregation

This adds to Stages 8 and 10:
• Cross-project benefits tracking (delivered vs. promised across portfolio)
• Benefits realization curve (how value accumulates over time)
• Value-gap analysis (projects consuming budget without delivering benefits)
• Lessons on estimation accuracy (were our value predictions right?)

Useful for: mature portfolios tracking actual outcomes, board reporting on investment return, improving future business case accuracy.

Activate Benefits Aggregation? [Yes / No]
```
