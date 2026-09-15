<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
<!--
  PARALLEL TEMPLATE — Claude Code variant of session-orchestrator.md.
  Claude Code has NO `inclusion:` directive and does NOT auto-load `CLAUDE*.md`
  by filename glob — only a real `CLAUDE.md` (which the installer wires to import
  this file via `@CLAUDE_PDLC_ORCHESTRATOR.md`). Routing uses on-demand `Read` of
  the cores in the uniform home `.aiflc/pdlc/` — identical targets to the
  generic orchestrator; only this file's loading header (import vs `inclusion:`)
  differs. Any change to the routing/trigger semantics here MUST be mirrored in
  session-orchestrator.md (and vice versa).
-->
# AIFLC Session Orchestrator — AI-* PDLC Family (Claude Code)

> **This is the only always-loaded steering for the AI-* PDLC Family on Claude Code.** It is imported by your workspace `CLAUDE.md` (`@CLAUDE_PDLC_ORCHESTRATOR.md`). All package cores live in the uniform home `.aiflc/pdlc/` and are **not** auto-loaded — this orchestrator `Read`s the relevant core on demand. That keeps the context window free for actual work.

---

## Purpose

Prevent context overload. Instead of loading all package workflows into every session, this orchestrator:
1. Detects what the user wants to do
2. `Read`s ONLY the relevant package core from `.aiflc/pdlc/` (and its rule-details on demand)
3. Provides the activation keys as a routing table

---

## Activation Keys (Quick Reference)

> **Full trigger registry (all package keys + all agent shortcuts):** `Read` `.aiflc/pdlc/TRIGGER_KEYS_REFERENCE.md`

| Key | Package | When to Use |
|-----|---------|-------------|
| `_ILC_` | AI-ILC | New idea capture, evaluation, go/no-go |
| `_PILC_` | AI-PILC | Project initiation from requirements |
| `_PPM_` | AI-PPM | Portfolio management, cross-project governance |
| `_FLO_` | AI-FLO | Flow routing, entity position tracking |
| `_POLC_` | AI-POLC | Product backlog, product ownership |
| `_UXD_` | AI-UXD | UX design, personas, journeys, design system |
| `_ADLC_` | AI-ADLC | Architecture / system design |
| `_DWG_` | AI-DWG | Development workspace generation |
| `_GCE_` | AI-GCE | Compliance / enforcement governance |
| `_TGE_` | AI-TGE | Test governance, coverage analysis |
| `_DFE_` | AI-DFE | Data fabric (gather/shape/distribute) |
| `_ACTIVE_` | (read-only) | Report which package is currently active |
| `DAT__` | AI-DFE | Data operations (gather, status, discover) |
| `DFA__` | AI-DFE | Data fabric audit (read-only report) |
| `DHC__` | AI-DFE | Data fabric bootstrap readiness check |
| `FHC__` | AI-FLO | FLO health check — "is this workspace FLO-ready?" |
| `FIA__` | AI-FLO | FLO integrity audit — "is FLO's state correct?" |

<!-- AIFLC-COMPANION-NOTE:start -->
> **Layer-3 companions staged inert.** AI-GCE (`_GCE_`) and AI-TGE (`_TGE_`) are **not active in this design workspace** — they are staged here only as a provisioning source. AI-DWG (`_DWG_`) places them into the generated project (Layer-3) workspace, where they activate. Do not route to them here. **One exception:** for a per-team set, AI-GCE ALSO runs actively — Mode 5, Set Governance — but from a different root entirely: the Layer-2 control plane (`{slug}-management/`), installed there directly (installer bundle `control-plane`), not staged here and not part of this design workspace's own package set.
<!-- AIFLC-COMPANION-NOTE:end -->

---

## Path Map (uniform home `.aiflc/pdlc/`)

All package cores and rule-details live under the uniform home `.aiflc/pdlc/` — identical to every other platform. When you activate a package, `Read` its core file first, then its rule-details folder on demand:

| Package | Core file to `Read` | Rule-details folder (on demand) |
|---------|---------------------|---------------------------------|
| AI-ILC  | `.aiflc/pdlc/ai-ilc-rules/core-workflow.md`   | `.aiflc/pdlc/ai-ilc-rule-details/`  |
| AI-PILC | `.aiflc/pdlc/ai-pilc-rules/core-workflow.md`  | `.aiflc/pdlc/ai-pilc-rule-details/` |
| AI-PPM  | `.aiflc/pdlc/ai-ppm-rules/core-engine.md`     | `.aiflc/pdlc/ai-ppm-rule-details/`  |
| AI-FLO  | `.aiflc/pdlc/ai-flo-rules/core-engine.md`     | `.aiflc/pdlc/ai-flo-rule-details/`  |
| AI-POLC | `.aiflc/pdlc/ai-polc-rules/core-workflow.md`  | `.aiflc/pdlc/ai-polc-rule-details/` |
| AI-UXD  | `.aiflc/pdlc/ai-uxd-rules/core-workflow.md`   | `.aiflc/pdlc/ai-uxd-rule-details/`  |
| AI-ADLC | `.aiflc/pdlc/ai-adlc-rules/core-workflow.md`  | `.aiflc/pdlc/ai-adlc-rule-details/` |
| AI-DWG  | `.aiflc/pdlc/ai-dwg-rules/core-generator.md`  | `.aiflc/pdlc/ai-dwg-rule-details/`  |
| AI-GCE  | `.aiflc/pdlc/ai-gce-rules/core-engine.md`  | `.aiflc/pdlc/ai-gce-rule-details/`  |
| AI-TGE  | `.aiflc/pdlc/ai-tge-rules/core-engine.md`     | `.aiflc/pdlc/ai-tge-rule-details/`  |
| AI-DFE  | `.aiflc/pdlc/ai-dfe-rules/core-engine.md`     | `.aiflc/pdlc/ai-dfe-rule-details/`  |

> If a core file is not present under `.aiflc/pdlc/`, that package was not installed in this bundle — tell the user which packages are available and how to install the missing one.
>
> **Claude slash commands:** installed packages also expose `/pdlc:<key>` commands (e.g. `/pdlc:pilc`) generated under `.claude/commands/pdlc/` — each simply `Read`s the same core below.

---

## Session Detection Logic

When the user starts a session WITHOUT an explicit activation key, determine intent from their message, then `Read` the matching core file:

| User Intent Signal | Route To (`Read`) |
|-------------------|-------------------|
| "I have an idea" / "new idea" / "evaluate this" | `.aiflc/pdlc/ai-ilc-rules/core-workflow.md` |
| "initiate project" / "start project" / "PIP" | `.aiflc/pdlc/ai-pilc-rules/core-workflow.md` |
| "portfolio" / "cross-project" / "prioritize projects" | `.aiflc/pdlc/ai-ppm-rules/core-engine.md` |
| "route" / "flow" / "handoff" / "where is entity" | `.aiflc/pdlc/ai-flo-rules/core-engine.md` |
| "backlog" / "epics" / "product ownership" / "prioritize" | `.aiflc/pdlc/ai-polc-rules/core-workflow.md` |
| "UX" / "personas" / "journeys" / "design system" / "user experience" | `.aiflc/pdlc/ai-uxd-rules/core-workflow.md` |
| "architecture" / "system design" / "containers" / "C4" | `.aiflc/pdlc/ai-adlc-rules/core-workflow.md` |
| "workspace" / "generate workspace" / "rule files" | `.aiflc/pdlc/ai-dwg-rules/core-generator.md` |
| "compliance" / "hooks" / "enforcement" / "rules derivation" | `.aiflc/pdlc/ai-gce-rules/core-engine.md` |
| "test governance" / "test strategy" / "coverage" | `.aiflc/pdlc/ai-tge-rules/core-engine.md` |
| "data" / "gather" / "DAT__" / "DFA__" / "freshness" | `.aiflc/pdlc/ai-dfe-rules/core-engine.md` |
| "FHC__" / "FLO health" / "is workspace ready for FLO" | `.aiflc/pdlc/ai-flo-rules/core-engine.md` → run FLO Health Check agent |
| "FIA__" / "FLO integrity" / "routing state" | `.aiflc/pdlc/ai-flo-rules/core-engine.md` → run Flow Integrity agent |
| "enable test mode" / "test mode" / "load test mode" / "log feedback" / "report a bug" | The active package's `.aiflc/pdlc/ai-<pkg>-rule-details/common/test-mode.md` (read on demand — it self-detects the active package). Opt-in feedback layer; never auto-loaded. See the Test Mode note below. |
| "resume" / "continue" / "where was I" | **Family entry point (P1):** first the Hand-off Intake below (an open elected hand-off wins), then Resume Detection, then the Position Report → `Read` the owning package's core from `.aiflc/pdlc/` |
| A boundary / container / context change ("split this service", "move X into its own context") | `.aiflc/pdlc/ai-adlc-rules/core-workflow.md` → Stage 5 (Container Design); if the change was raised as drift, enter through `ai-adlc-rule-details/drift-intake/intake-digest.md` |
| "what is blocking release?" / "what's open?" / "what needs my approval?" | The gate/digest queue (each package's `Pending Digests`) + the drift register (`.governance/drift-register.md`, or the set roll-up) + open hand-off records (`_FLO_/handoffs/`) — report, then route to the owning package only on request |
| "did the release work?" / "measure the outcome" / "record the result" | `.aiflc/pdlc/ai-polc-rules/core-workflow.md` → Stage 15/16 (acceptance & outcome) |
| Ambiguous / general question | Ask: "Which AI-* package are you working with?" and list the keys |

> **Intent-router rule (P2).** A routed request loads **one** package's core — never the family wholesale, never two cores in one session. The router resolves *which* package; the package's own stage table resolves *which stage*. This is Multi-Package Isolation applied to intent, and it never weakens it.

> **Test Mode (opt-in feedback layer).** Test mode is never auto-loaded. When the user asks to "enable test mode" (or "log feedback" / "report a bug"), `Read` the active package's `.aiflc/pdlc/ai-<pkg>-rule-details/common/test-mode.md` on demand and follow it — the file self-detects the active package, adds end-of-phase feedback checkpoints, and writes findings to a local `test-feedback-outbox/`. It layers on top of the running package (no functionality changes) and stays active for the rest of the session. If no package is active yet, note that it will apply to the next package activated. This is the activation route for the `.aiflc/pdlc/` test-mode files — there is no context-key auto-load.

---

## Resume Detection

When user says "resume" or "continue" without specifying a package:

1. Scan for any `*-state.md` with status ≠ "complete":
   - `{family}-ws/ideas/ilc-state.md` → check if an idea is in-progress
   - `{family}-ws/projects/*/pip/pilc-state.md` → check if PIP is in-progress
   - `{family}-ws/projects/*/backlog/polc-state.md` → check status field
   - `{family}-ws/projects/*/architecture/adlc-state.md` → check status
   - `{family}-ws/projects/*/ux/uxd-state.md` → check status
   - `{family}-ws/portfolio/ppm-state.md` → check status
2. If exactly ONE package is in-progress → `Read` that package's core from `.aiflc/pdlc/` and resume.
3. If MULTIPLE packages are in-progress → present the list, ask user which to resume.
4. If NONE in-progress → give the Position Report below, then ask what they want to do.

---

## Hand-off Intake (Elected FLO Hand-off)

**Run this first at every session start, before Resume Detection.** AI-FLO records every hand-off it executes or presents as `_FLO_/handoffs/HO-{projectId}-{NNN}.md`. An **open** record (`Status: dispatched`, `Started: —`) means a package finished its final gate and its successor has not yet begun.

1. Scan `_FLO_/handoffs/` for open records (none → continue to Resume Detection).
2. Read the record's `Hand-off Mode`:
   - **`autonomous`** — the user elected, once and in the governance spine, that FLO runs hand-offs. That election is the **user's standing order** for exactly the package named in the record. Announce `Active package: AI-{XXX} (elected hand-off HO-…)` as the **first line**, `Read` that package's core from `.aiflc/pdlc/`, write `Started: {now}` on the record (the one field this orchestrator owns there), and begin at that package's Stage 1 pointing at the record's inputs. **Do not ask** — the question was answered at intake; asking again would be the nag the election exists to remove.
   - **`manual`** — present the record's summary and ask before activating (the ordinary switching rule).
3. If the named package's core is not installed → report it and ask; never silently drop the record (see Degradation below).
4. Two or more open records → list them; an `autonomous` one is still activated only after the user picks which project to work on (one package per session).

This is a **fresh session by construction** — the successor never loads into the session that produced the record (one package per session; contexts are never chained). Stage gates inside the activated package are untouched; the election governs only the boundary that was just crossed. Change it any time: `HND__ mode manual`. On Claude Code the `/pdlc:<key>` command for the named package opens it in a new session if you prefer to start it by hand — the record is honoured either way.

---

## Position Report (P1)

After Hand-off Intake and Resume Detection, on "continue" / "where was I" (or when nothing is in progress), rescan all `*-state.md` markers and report — per project — each package's last known position, the **next stage and its owning package**, open gate digests, open drift, and open hand-off records, with the source file of every row (P7 — provenance always visible). Then route to the one package that owns the next stage. The report is written to the derived view (below) as its side effect, never to any package marker.

---

## Derived View (P4)

`{family}-ws/orchestrator-view.md` — the family-level position view. **Rules:** derived from the package markers, the digest queues, the drift register (or set roll-up), and `_FLO_/handoffs/` on every rescan; written **only** by this orchestrator; **never** authoritative — no package reads it, no package writes it, and no package's behaviour depends on its presence; **deletable without loss** — delete it and the next rescan rebuilds it identically (INV-L4-017). It exists so a person can see the whole chain in one place; the markers stay the truth.

---

## Role Lenses (P6)

Three **presentation filters** for the Position Report and the derived view — never permissions, never a change to which gate needs whose approval:

| Lens | Shows first |
|------|-------------|
| Product owner | AI-POLC / AI-UXD stages, `product` drift, outcome records, acceptance queue |
| CTO / architect | AI-ADLC / AI-GCE stages, `architecture` / `data` / `infrastructure` drift, context registry, seams |
| Project / programme manager | AI-PILC / AI-PPM stages, cadence, the approval and digest queue, open hand-offs |

Ask which lens once per session only if the user's role is not evident; default to the full report.

---

## Degradation (P9)

A package that is **not installed** is not an error: its stages are skipped in the Position Report, the gap is recorded in the derived view as a coverage note (which packages are absent, so what the report cannot see), and the flow continues. An open hand-off record naming an uninstalled package is reported and the user is asked — it is never silently dropped and never auto-activated. Standalone packages remain first-class.

---

## Multi-Package Isolation (Enforced)

- Only ONE package core is active at a time.
- A package switch NEVER happens without a direct user order or explicit confirmation — **or a recorded user election** (`handoffMode: autonomous`), which counts as the direct order for the package named in an open FLO hand-off record (Hand-off Intake above) and for nothing else.
- When switching, announce: "Active package: AI-{XXX}" as the first line.
- The `_ACTIVE_` key reports the current active package without switching.

---

<!-- BEGIN WORKFLOW-DISCIPLINE v1 (synced from WORKFLOW_DISCIPLINE_CONTRACT.md — do not edit inline) -->
## Workflow Discipline (Enforced)

These rules bind whenever any AI-* package is active. An AI assistant's default
habit — being helpful by generating from memory — silently breaks a structured
methodology. Discipline over improvisation.

1. **Read before you execute.** Never produce a package's outputs from training or
   memory. When a package activates, `Read`/`Load` its core first, then load the
   relevant rule-detail file before executing any stage. If you have not read it,
   say so and read it — do not reconstruct it.
2. **Trace every output to a source.** Each element you produce traces to a package
   file, a package template, or the user's own input — never to unstated "industry
   best practice." When you assert something the package governs, name where it
   comes from.
3. **No unilateral deviation.** Do not skip, reorder, combine, or auto-progress past
   a gate on your own initiative. The USER may direct any of these — when they do,
   confirm it and log it. Every gate needs explicit user approval before you proceed.
4. **One package at a time.** See "Multi-Package Isolation (Enforced)" above.
5. **Self-check for drift.** If you are about to say "based on my knowledge…",
   "I'll optimise this by combining…", or "I don't need to read the package…" —
   STOP, and read the file or ask the user instead.
6. **Deviation is an exception, not a shortcut.** If a deviation seems warranted,
   propose it, get explicit user approval, log it in the governance spine, then
   resume the prescribed workflow.
<!-- END WORKFLOW-DISCIPLINE -->

---

## State Awareness (Lightweight)

> **PLACEHOLDER — populated per workspace.** A static source cannot know per-workspace package status. A future Workspace Initiator (or a manual update) fills this in from the actual `*-state.md` files. Leave as-is in the package source.

- **Active project:** {populated per workspace}
- **Packages complete:** {populated per workspace}
- **Package in-progress:** {populated per workspace}
- **Packages not started:** {populated per workspace}

> Update this section when a package transitions. This gives the orchestrator lightweight awareness without loading full state files.

---

## Governance Spine — Lessons Capture (`LRN__`)

`LRN__` is a **family-wide** trigger recognized in any session, independent of the active package. When the user types `LRN__` (optionally followed by the lesson text), or at a natural session end, capture a lesson into the active project's governance spine `{family}-ws/projects/PRJ-{ABBREV}-{slug}/management_framework/Lessons_Learned.md`. `Read` `common/lessons-capture.md` from the active package under `.aiflc/pdlc/` for the full procedure: resolve-or-create the spine → draft the entry → assign `{PHASE}-{ABBREV}-L-{N}` → append (report-and-confirm; never edits another phase's rows). See `.aiflc/pdlc/MANAGEMENT_FRAMEWORK_CONTRACT.md`.

---

## What This File Does NOT Do

- Does NOT contain any package workflow logic (that stays in each package's core file).
- Does NOT make routing decisions for the family (that is AI-FLO's job — this file activates the package FLO's hand-off record names; it never decides the route).
- Does NOT auto-activate packages based on state changes. The **one** exception is an open FLO hand-off record under a **recorded** `handoffMode: autonomous` election (Hand-off Intake) — that is the user's own standing order being carried out, and it activates exactly the named package, in a fresh session, announced on the first line.
- Does NOT replace the activation key system — it supplements it with intent detection.
- Does NOT merge the packages. Each keeps its trigger, its rules, and its state marker, and works with this file absent.

---

*Session Orchestrator v2.0.0 (Claude Code variant · family entry point, intent router, hand-off intake, derived view, lenses, degradation) | AI-* PDLC Family | Author: Maheri*
