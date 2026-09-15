<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# L3 Change Detection & Report-Up — Derivation Logic (Multi-Workspace Only)

## Purpose

Detect **any change** in a Layer-3 team workspace — guardrail drift, contract edits, structural changes, new violations — and **report it up** into the Layer-2 control-plane roll-up, where the architects/owners see it. This is the **upward half** of the governance-circulation loop (design §5.1 ⬆): GCE detects + reports, AI-DFE digests, and the Layer-2 design packages refine and re-propagate. (Q-D3, owner directive.)

**Output:** entries in each member's local drift register + compliance log, aggregated into the L2 `rollup/` (via `generators/cross-workspace-rollup.md`).

**Condition:** Runs ONLY when a Layer-2 `workspace-set-manifest.yaml` is present. In a single workspace, ordinary GCE drift detection applies (no report-up — there is no set).

**Tier:** 2.

> **Upward half of the loop only.** This file detects + reports up. The downward half (re-propagate corrected guardrails to every member) is AI-DWG `reconciliation/guardrail-sync.md`. Together they close the circulation loop (design §5.1). One-way boundary preserved: L2 *reads* L3 down to detect; the correction flows back down through DWG, never L3→L2 writes.

---

## MANDATORY: Stage Sub-Role — Team Topology Architect + Audit Specialist

Team Topology Architect (`#persona-subrole-team-topology-architect`) layered with Audit Specialist (change evidence). ADDS a dimension — does NOT replace the primary Compliance/Governance role.

---

## What Counts as a "Change" (report-up triggers)

| Change class | Detected from | Reported as |
|--------------|---------------|-------------|
| **Guardrail drift** | member `rules/` `guardrailVersion` < L2 canonical version, or a canonical rule edited locally | Stale/diverged guardrail — flag for re-sync (DWG guardrail-sync) |
| **Contract edit** | member edited a contract it does NOT own (read-only copy touched), or an owner published a new version | GOV-TT-006 / GOV-TT-008 event → contract-conformance roll-up |
| **Structural change** | member added/removed a module, or a `src/` module now crosses a bounded-context boundary | Structural drift → drift-rollup |
| **New violation** | member's local compliance log shows a new GOV-TT-001..010 failure | Compliance event → compliance-rollup |
| **Interaction-mode violation** | observed dependency contradicts the designed interaction mode | GOV-TT-010 event |
| **Cross-workspace source import** | member imports another member's source (not via a contract) | GOV-TT-009 event |
| **Method learning** (7th class, R6) | a **new** dated entry in a member's `aidlc/spaces/<space>/memory/project.md` or `team.md` since the last pass (recognised per the frozen contract §2a) | Learning candidate → `rollup/learnings-rollup.md`. **Read-only, and never drift** — see below |


### The seventh class is not like the other six

The first six classes detect a **divergence from something governed** — a rule broken, a contract edited, a boundary crossed. The seventh detects a **team learning something**, which is not a violation of anything and must never be reported as one.

Three constraints follow, and all three are load-bearing:

1. **It never raises drift.** The `aidlc/` tree is explicitly excluded from drift detection (`INV-L3-041`, frozen contract §7a Clause 1) precisely because it has three writers and a team's recorded correction is not a deviation from a design baseline. Harvesting reads that excluded tree; it does not put it back on the governed-element list. **A method learning has no `driftId` and never appears in `drift-rollup.md`.**
2. **It is read-only, in both directions.** AI-GCE never writes into a member (`INV-L4-016`), and it specifically never writes into the `aidlc/` tree — not a marker, not a “harvested” flag, not a timestamp. *“Which entries are new”* is answered from the **roll-up's own** previous contents (each entry is keyed by member + heading + date + a content hash), not by annotating the member's file.
3. **It reports what it could not read.** A member whose memory files yield **zero** recognised dated entries reports `format-unrecognised`, not `no-learnings` — the frozen contract §2a is explicit that these look identical in a count and mean opposite things. A member with no `aidlc/` tree at all (any non-`aidlc` build profile) reports `not-applicable`, which is a third distinct value.

> **Why harvest at all, if a learning is not a violation?** Because a lesson a team confirmed in their own workspace is the one kind of governance evidence Layer 2 currently never sees — design gap V8, *“no cross-team learnings channel”*. Two teams independently learning the same thing is a signal about the **guardrails**, and it is invisible from Layer 2 until someone aggregates it. What happens next is a **human** decision (`templates/learnings-rollup.md` §Promotion) — detection's whole job here is to make the pattern visible.

---

## Detection Flow

1. **Read the set-manifest** to enumerate members + resolve each member's governance home via `mirrorPath` (R1) — never the raw `workspace` path/URL directly.
2. **For each member, read down through its `mirrorPath`** its `.governance/` (compliance log, drift register — already namespaced `DRF-{TEAM}-NNN`) + its `rules/` version stamp + its contract copies.
3. **Compare against the L2 baseline** — canonical guardrail version, contract registry (owners + versions + compatibility policy), interaction-mode design.
4. **Classify** each detected change per the table above.
5. **Report up** — write the change into the member's local drift register (evidence stays local) AND aggregate into the L2 roll-up (`cross-workspace-rollup.md`).
6. **Signal the downward loop** — a guardrail-drift or design-affecting change is flagged for the L2 packages to digest (AI-DFE digest → ADLC/POLC/UXD refine → DWG re-propagate via guardrail-sync).

---

## Rules

### Rule 1: Detect Any Change, Report Every Change
No change class is silent — guardrail drift, contract edits, structural changes, and new violations all report up (Q-D3). The seventh class (method learning) reports up too, but into `learnings-rollup.md`, never into the drift register.

### Rule 2: Evidence Stays Local, Summary Goes Up
The detailed evidence stays in the member's local `.governance/`; the roll-up carries the summary + a drill-down pointer. (Do not duplicate logs upward.)

### Rule 3: Read Down, Never Write Down (here)
This generator only *reads* L3 down to detect. Corrections flow back down through DWG `guardrail-sync.md`, not from this file.

### Rule 4: Mode-Transparent (Q-D6)
Identical detection in subfolder + polyrepo; `physicalLayout` resolves the member locator only.

### Rule 5: Feeds the Circulation Loop
Design-affecting changes are flagged for the upward digest (AI-DFE + L2 packages), closing the loop with DWG's downward re-propagation (design §5.1).

---

## Edge Cases

| Situation | Response |
|-----------|----------|
| No set-manifest (single workspace) | Do not run — ordinary local drift detection applies |
| Member unreachable | Record "unreachable — detection stale for {TEAM}"; continue with the rest |
| Change is an approved team customization (`<!-- custom -->`) | Not a violation — record as an intentional local rule, not drift |
| Guardrail version matches canonical | No-op (no drift) |
| Member's memory files yield zero recognised dated entries | Report `format-unrecognised` for that member — never `no-learnings` (contract §2a) |
| Member is not on `buildProfile: aidlc` | Report `not-applicable` for the method-learning class — there is no `aidlc/` tree to read |
| A dated entry already present in the previous roll-up | Not new — increment its occurrence count; do not re-report it as a fresh learning |

---

## Output Validation

- [ ] Runs only when a Layer-2 `workspace-set-manifest.yaml` is present
- [ ] Every member scanned; all seven change classes detected + reported up
- [ ] Method learnings go to `learnings-rollup.md` only — never a `driftId`, never `drift-rollup.md`, never a governed element (`INV-L3-041` re-verified)
- [ ] Nothing written into any member's `aidlc/` tree — newness is derived from the roll-up's own prior contents
- [ ] `format-unrecognised`, `no-learnings` and `not-applicable` are three distinct reported values
- [ ] Evidence stays local; summary + drill-down pointer in the L2 roll-up
- [ ] Design-affecting changes flagged for the upward digest (AI-DFE + L2 packages)
- [ ] No downward writes from this file (corrections flow via DWG guardrail-sync)
- [ ] Identical detection in subfolder + polyrepo

---

*Generated by AI-GCE · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
