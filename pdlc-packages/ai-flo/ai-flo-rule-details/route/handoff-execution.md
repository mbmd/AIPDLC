<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Stage 6: Handoff Execution

## Purpose

Execute an individual routing handoff — move a project from one package to the next. This is the atomic routing operation: produce the handoff instruction, log it, update state, and notify the operator.

---

## Trigger

This stage executes when:
- A routing decision is confirmed (from Stage 4 dispatch, Stage 5 fan-out/fan-in, or Stage 7 override)
- A package completion is detected and the route is unambiguous (single successor, no fan-in wait)

---

## Steps

### Step 1: Validate the Route

Before executing the handoff, verify:

| Check | Pass? | Action if Fail |
|-------|:-----:|----------------|
| Source package marker shows Complete | ✅/❌ | If ❌: cannot route — package isn't done |
| Target package exists in workspace | ✅/❌ | If ❌: alert — target not installed |
| Target package is not toggled OFF for this project | ✅/❌ | If ❌: skip → advance to next successor |
| No active conflict for this project/field | ✅/❌ | If ❌: hold — conflict must resolve first |
| No active hold on this project | ✅/❌ | If ❌: cannot route while held |
| Drift pre-check (Step 0 of gate matching): zero HARD drift `OPEN` | ✅/❌ | If ❌: C10 flag-and-hold — never routed around |
| **Hand-off mode resolved** — read `handoffMode` from the project's recorded election (the originator marker's `Handoff Mode` mirror; the family overlay names the marker); absent → `manual` | `manual` / `autonomous` | Decides which path follows: `manual` → Step 2 (present and wait); `autonomous` → Step 2a (execute) — **only if every row above passed** |

If all checks pass → proceed to handoff: **Step 2** under `manual`, **Step 2a** under `autonomous`. Any ❌ above sends an `autonomous` project to the manual card exactly as if no election existed — the election never forces a hop through a hold, a conflict, a missing target, or HARD drift.

### Step 2: Produce Handoff Instruction

Surface to operator:

```
📨 Handoff: {Project ID} → {Target Package}

  From:        {Source Package} (completed {date})
  To:          {Target Package}
  Project ID:  {PRJ-ABBREV-YYYY-NNN}
  Priority:    #{N}
  
  Input for {Target Package}:
  • {Predecessor output path(s)}
  • Project ID: {ID}
  • Constraints: {from dispatch — budget, timeline, etc.}
  
  Profile notes:
  • {Any relevant skip/toggle info for context}
  
  Action required: Start {Target Package} session pointing at the above inputs.
  
  ⚠️ **IMPORTANT: Start {Target Package} in a NEW session.**
     Each AI-* package loads a full workflow into context;
     a fresh session keeps it fast and focused.
  
  Confirm handoff? [Y] Proceed | [O] Override target | [H] Hold | [S] Skip
```

### Step 2a: Execute the Elected Hand-off (`handoffMode: autonomous` only)

The project's owner has already answered the question Step 2 asks — once, at intake, recorded in the governance spine as a user direction. FLO carries that order out; it does not re-ask. Preconditions: **every** Step 1 row passed, gate matching (the 5-step stack) passed, and for a fan-in target the readiness check (Stage 5) is satisfied. If any of these is not true, fall back to Step 2 — present the card and wait.

Do these **in this order**, and commit each before the next (an interrupted run must leave a visible, resumable trace — never a silent half-hop):

1. **Update state** (Step 3) — `Current Status → Dispatched`; Position History row with `Operator: policy` (never `Auto`, never a person's name — the record must show this hop was authorized by a recorded election, not by a human at the keyboard and not by FLO's own initiative).
2. **Log** (Step 4) — routing-log entry Type `Hop`, Operator `policy`, notes `elected hand-off HO-{entity-id}-{NNN}`.
3. **Write the hand-off record** — `_FLO_/handoffs/HO-{entity-id}-{NNN}.md` from `templates/handoff-record.md`: the same content as the Step 2 card (from, to, project ID, inputs, constraints, profile notes) plus `handoffMode: autonomous`, the spine row that recorded the election, `status: dispatched`, and `started: —`. This record **is** the hand-off — it is what the successor's session reads.
4. **Emit the data-refresh signal** (Step 5b) for the source package.
5. **Announce** — in delivery language, no question asked:

```
🤝 Elected hand-off executed: {Project ID} → {Target Package}

  Recorded election: handoffMode: autonomous ({spine row id}, {date})
  Hand-off record:   _FLO_/handoffs/HO-{entity-id}-{NNN}.md
  State:             Dispatched · routing log #{seq}

  {Target Package} starts in a FRESH session. The family session orchestrator
  activates it at the next session start from the record above — no keystroke,
  no question. Change your mind at any boundary: HND__ mode manual
```

6. **Start the successor — fresh session, never this one.** The guaranteed floor on every platform is the record + the orchestrator's session-start intake (the family overlay names the orchestrator hook). Where the platform offers a way to *open a new session* for the target package (a slash command, a hook), FLO may invoke it as an accelerator — but an accelerator may only open a new session; it must never load the successor's core into the current session (one package per session, contexts are never chained). If no accelerator exists or it fails, nothing is lost: the record stays `dispatched`, and the next session start picks it up.

**What Step 2a never does:** it never overrides a hold or a conflict, never routes around HARD drift, never starts a package that is not installed or is toggled off, never batches — each elected entity is executed individually so its record and log line stand on their own — and never touches a stage gate. Under `manual` this step does not exist.

### Step 3: Update State

On confirmation (Step 2, `manual`) or as the first committed act of Step 2a (`autonomous`):
- Update `flo-state.md` for this project:
  - `Current Package` → {Target Package}
  - `Current Status` → Dispatched (will become In Progress when target starts)
  - `Next Hop` → recalculated from routing table
  - `Last Activity` → now
  - Append to Position History: `{date} | {From} | {To} | {Trigger}`

### Step 4: Log the Handoff

Append to `routing-log.md`:

```
| {seq} | {timestamp} | {project-id} | {from} | {to} | Hop | {trigger} | {operator / Auto / policy} | {notes} |
```

`Operator` values: a person's handle (they confirmed the Step 2 card), `Auto` (a dispatch-driven initial position), or **`policy`** (an elected hand-off, Step 2a — authorized by the recorded `handoffMode: autonomous` direction; the notes name the hand-off record). This is a routine hop — **NOT** logged to the governance spine (only decisions/issues go there). The *election itself* is a spine decision — it was logged when the user made it, and again whenever `HND__ mode` changes it (Type `Election` in the routing log, `FLO-D-` in the spine).

### Step 5: Check for Follow-On Actions

After the handoff, check if any immediate follow-on is needed:

| Situation | Follow-On |
|-----------|-----------|
| Target is a fan-in target (DWG) | Trigger Stage 5 readiness check |
| Source had multiple targets (fan-out) | Handoff each target independently |
| Target is AI-POLC and UXD personas are ready | Include persona handoff reference |
| Project now at AI-DLC v1 | Companion packages (GCE/TGE) also activate |

### Step 5b: Emit Data-Refresh Signal (source package)

The source package just completed — its final output is ready to be gathered. Emit a signal so AI-DFE refreshes the **source** package's data *before* the target starts producing its own, per `SIGNAL_CONTRACT.md` (`data-refresh-signal@1.0`).

1. Check `dfeRefreshGranularity` in this family's FLO overlay — if `off`, skip.
2. Write `{family}-ws/data/signals/flo-refresh-{epoch-ms}.signal.md` for the **SOURCE** package (`event: gate-complete`), not the target being handed off to.
3. **Dedup:** if Position Tracking Step 7 already emitted a signal for this same `package` + `timestamp`, skip the duplicate.

> Fire-and-forget, same as Position Tracking Step 7 — FLO writes the file and continues; DFE consumes it on its next pass (or same-session if the destination hook is installed).

### Step 6: Completion Confirmation

```
✅ Handoff logged: {Project ID} → {Target Package}

  Routing log: #{sequence}
  State: flo-state.md updated
  Next hop after {Target}: {next successor or "end of chain"}
```

---

## Batch Handoffs

When multiple projects route simultaneously (e.g., after a readiness check clears):

```
📨 Batch Handoff: {N} projects ready to advance

  | # | Project | From | To | Priority |
  |---|---------|------|----|:--------:|
  | 1 | PRJ-ERP-2026-001 | AI-POLC | AI-DWG | #1 |
  | 2 | PRJ-MOB-2026-003 | AI-ADLC | AI-DWG | #3 |
  
  Confirm all? [Y] All | [S] Select individually | [H] Hold all
```

A batch card lists **`manual`-mode entities only**. An entity whose project elected `autonomous` is never batched — it is executed individually (Step 2a) so its own record and log line stand alone; the batch card notes it: `(+ {N} elected hand-offs executed individually — see routing log #{seq}…)`.

---

## Elected Hand-off — `handoff mode` / `handoff status` (`HND__`)

The election is a **project parameter**, not a FLO setting: it is recorded once, by whichever lifecycle package the user ran first, as a governance-spine `Decision_Log` row and mirrored into each package's state file (`Handoff Mode`) — see the family's `PROJECT_PARAMETER_INTAKE_CONTRACT.md` and the overlay for where FLO reads it. FLO **reads** it; it never elicits it.

| Command | Effect |
|---|---|
| `handoff mode manual` / `HND__ mode manual` | Write one spine row (`FLO-D-NNN` when run in a FLO session; the active package's own `{PHASE}-{ABBREV}-D-{N}` otherwise) recording the change + rationale; mirror `Handoff Mode: manual` into the lifecycle state files and this project's `flo-state.md` block; routing-log Type `Election`. Takes effect at the **next** boundary — a hop already executed is not reopened; an open record already `dispatched` still starts (the orchestrator honours the record's own recorded mode). |
| `handoff mode autonomous` / `HND__ mode autonomous` | Same write path. Applies to the next hop FLO validates. Confirm-and-log, per Workflow-Discipline rule 3 — this is the user directing a deviation from "present every hand-off", and the row is the confirmation. |
| `handoff status` / `HND__ status` | Report-only: current mode, the spine row that set it and when, and every open `HO-*` record (`dispatched`, not yet `started`). |

**Resume rule.** At every resume, FLO lists open hand-off records whose target marker has not appeared (`dispatched`, `started: —`, no `*-state.md` for the target). It re-announces them — never re-executes, never silently retries — because the start belongs to the next session, not to FLO.

---

## Gate

**`manual` (the default):** the operator confirms every handoff before FLO commits it — every handoff surfaces for acknowledgment, exactly as in v1.0.

**`autonomous` (recorded user election — the v1.0 "auto-route for routine hops" exception, now built):** the confirmation was given in advance and logged; FLO executes a hop that passed every validation (Step 2a) and announces it. Anything that fails validation returns to the manual card. Stage gates inside a package are untouched either way — the election governs only the boundary between packages, after the source package's own final gate was approved.

---

*Part of AI-FLO v1.0.0 · Step 2a + Elected Hand-off added 2026-09-08 (owner ruling D-V2(c))*
