<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Dashboard Tests

Dependency-free checks that run on plain Node — no test framework, no install step.

```bash
node test/governance-panes.test.js ui/dashboard.js
```

## `governance-panes.test.js`

Covers the governance tab's four panes (drift by disposition, amend rate, gate latency, set health).

It stubs the few DOM calls `renderGovernance()` makes and runs the real renderer against five fixtures, so the assertions test shipped behaviour rather than a copy of it.

**What it is really guarding.** Every pane must distinguish *not measured yet* from *zero*. Those two states look identical in most dashboards, and conflating them lets a workspace where nothing has been governed render exactly like one governed perfectly. The fixtures deliberately include both a project with no data at all and a project that was measured and genuinely scored zero, because only testing them together catches a renderer that has quietly collapsed the distinction.

| Fixture | Asserts |
|---|---|
| 1 — full data | all four panes render; percentages are computed from the counts, not read pre-divided; every pane names its source file |
| 2 — no `governance` key | one "not measured yet" block; no fabricated `0%` anywhere |
| 3 — present but nothing measured | one unmeasured block per pane; a single-workspace project explains that it is *not a set* rather than reporting 0% fresh |
| 4 — measured, answer genuinely zero | real zeros still render as `0`; a zero-element baseline does not divide by zero |
| 5 — `full` gate policy with completed gates | the digest ratio is hidden *and* its absence is explained, because under this policy it is always 0 by definition |

Exit code is non-zero on any failure, so it can be wired into CI as-is.
