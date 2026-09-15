<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Extension: Portfolio-Level Capacity & Demand (Opt-In)

**ID:** E4
**Activation:** **Profile-gated** on `programProfile: multi-team` — loads automatically, **no prompt**. The trigger and prompt below apply to `single-team` portfolios only, unchanged (X8).
**Trigger:** User mentions "capacity", "resource contention", "over-allocated", "supply vs demand" OR >3 projects sharing teams
**Stages:** 3 (Strategic Alignment), 8 (Dashboards)

---

## Detection

If any of the following are true, present this prompt:
- User says "capacity", "resource", "over-allocated", "contention"
- 3+ projects share the same team or key resource
- Governance gate reveals capacity conflicts (Step 5.3)

---

## Activation Prompt

```
👥 Extension available: Portfolio-Level Capacity & Demand

This adds to Stages 3 and 8:
• Resource supply vs. demand visualization across the portfolio
• Over-allocation detection (which teams/roles are spread too thin)
• Capacity-constrained scheduling recommendations
• Resource contention alerts in dashboards

Useful for: portfolios where teams serve multiple projects, limited specialists, shared platforms.

Activate Capacity & Demand? [Yes / No]
```

---

## Profile-gated path (`multi-team`) — no prompt

When `programProfile: multi-team` is recorded, skip detection entirely, load `capacity-demand.md` directly, and record it in `ppm-state.md` → Active Extensions annotated `profile:multi-team` so a later reader can tell an automatic activation from a chosen one.

**Why no prompt:** a multi-team programme is by definition one whose work crosses team boundaries and competes for the same people. Asking whether it would like to model that is asking whether it would like the portfolio view to be complete. The size triggers above stay right for `single-team`, where largeness — not topology — is the signal.
