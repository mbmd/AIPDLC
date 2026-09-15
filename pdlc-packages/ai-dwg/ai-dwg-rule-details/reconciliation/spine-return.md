<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Reconciliation: Spine Return — bring the dev-workspace governance spine back to the planning copy

## Purpose

Close the loop AI-DWG opened when it carried the governance spine forward. A project has **two** copies of its spine — the planning-side one and the dev-workspace one — and until now entries written on the dev side stayed there. This file returns them, **append-only**, so the planning copy becomes the continuous record of the whole project rather than a record that stops the day the dev workspace was generated.

**Output:** new entries appended to the planning-side `management_framework/` registers. Nothing else is written, and nothing existing is edited.

**Condition:** runs whenever a dev workspace exists for the project and carries a spine. Runs in **every** topology — `single`, `per-team` and `hybrid` alike.

**Cluster:** Reconciliation (planning ↔ dev hinge). Mode-2 pass.

> **This closes a note that had been deferred rather than solved.** `contracts/OUTPUT_AND_STATE_CONTRACT.md` §11 recorded it as a *"known edge (deferred)"* — a planning-side change after dev started makes the two copies diverge, needing cross-hinge reconciliation. Built at (design mechanism R10, closing gap V6).

---

## MANDATORY: Stage Sub-Role — Workspace Architect + Audit Specialist

Workspace Architect (the hinge and what sits on each side of it) layered with Audit Specialist (an append-only record is evidence, and evidence is never rewritten). ADDS a dimension — does NOT replace the primary DevOps/Platform Engineer role.

### Anti-Patterns
- Do NOT merge the two spines into one authority. Both copies keep existing; the return **adds** to the planning copy.
- Do NOT renumber, re-prefix, or "tidy" a returned ID. An ID that moves breaks every reference already recorded against it.
- Do NOT return anything that is not a spine entry — drift belongs in the drift register, learnings in the learnings roll-up, compliance in the compliance log.
- Do NOT re-append on a second run. Idempotence is a hard requirement here, not a nicety: a duplicated decision row is indistinguishable from someone having made the decision twice.

---

## Why AI-DWG owns this, and not AI-GCE

The obvious candidate is AI-GCE — it is the continuous compliance companion and it already reads workspaces. It is the wrong owner for three reasons, and each on its own is sufficient:

1. **A dev-workspace GCE cannot see the planning spine.** The dev workspace is opened as its **own IDE root** (state contract §12), specifically so planning-side steering does not collide with dev-side steering. A session inside it cannot reach one level up.
2. **A Layer-2 GCE is forbidden from writing there.** In a set, Mode 5 runs from `{slug}-management/` and its write scope is fixed at `rollup/` by `INV-L4-016`. The planning spine is outside it.
3. **AI-DWG already owns this hinge in the other direction.** It performed the carry-forward (§12). Giving one package both directions of one hinge is exactly what `INV-L4-006` (single writer per artifact) asks for; splitting them would put two packages on the same pair of files.

AI-DWG is also simply in the right place: it runs at the **planning root**, reads that project's planning outputs, and generates the dev workspace as a sibling — so both copies are visible to it in one session, which is a precondition nothing else satisfies.

**What AI-GCE contributes instead is visibility.** In a set, Mode 5 reports per member whether a return is pending (`flows/set-governance.md` Step 6c) — it surfaces the need in the pane the set owner reads, and this file satisfies it.

---

## The two copies, and which is which

| Copy | Path | Is the record of |
|---|---|---|
| **Planning-side** | `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/management_framework/` | The project — planning phase, and (after a return) the build phase too |
| **Dev-workspace** | `{slug}-workspace/management_framework/` — or, per team in a set, `{slug}-workspaces/{team}/management_framework/` | The live build phase, written by the dev-side packages (AI-DWG, AI-GCE, AI-TGE) |

**Both copies stay.** The return does not retire the dev copy, and does not make the planning copy authoritative over it. The dev-side packages keep appending where they are; the planning copy accumulates the whole story. Collapsing them would take the dev-side packages' spine away from them mid-project.

---

## Rules

### Rule 1: Append-Only, Never Edit
Entries are **added** to the planning-side registers. Nothing already there is edited, reordered, reformatted or removed — including entries this mechanism returned on an earlier pass. This is the Management Framework contract's own §4 discipline (*"append is additive and non-destructive; a package NEVER edits or deletes another package's rows"*), applied across the hinge.

### Rule 2: Collision-Free by Construction, Never by Renumbering
Spine IDs are project-qualified and phase-prefixed — `{PHASE}-{ABBREV}-{TYPE}-{N}` (state contract §11). A dev-side `CONST-XYZ-D-4` cannot collide with any planning-side ID, because the phase prefix differs. **So no returned entry is ever renumbered.** If a genuine collision is ever observed, that is a defect in ID assignment to be reported — not something to paper over by reassigning an ID that other files already reference.

### Rule 3: Idempotent Across Runs
An entry already present in the planning spine — matched on its **full qualified ID** — is skipped. Two passes with no new dev-side entries leave the planning spine byte-identical. Matching on the ID rather than on content is deliberate: an entry whose text was later corrected on the dev side is still the same entry, and re-appending it as a second row would turn one decision into two.

### Rule 4: Spine Entries Only
Return the six registers' entries (`Decision_Log`, `Change_Log`, `Issue_Log`, `Lessons_Learned`, `Action_Items`, `Assumptions_Dependencies`) and nothing else. Drift findings, compliance events, coverage reports and method learnings each have their own channel and their own consumer; routing them here would duplicate them into a register that is not the place anyone looks for them.

### Rule 5: Provenance Is Recorded, Not Inferred
Each returned entry carries the dev-side origin it came from (`returnedFrom: {slug}-workspace` or the team's workspace path, plus the return date). A reader of the planning spine can then tell a planning-phase decision from a build-phase one **without** having to know that the phase prefix implies it — the prefix carries that meaning to someone who knows the scheme, and provenance carries it to everyone else.

### Rule 6: Every Member, in a Set
In a `per-team` or `hybrid` set, each member's dev workspace carries its own spine and each is returned. Member spines never merge with one another — team-qualified IDs keep them distinct in the planning copy, the same way `DRF-{TEAM}-NNN` keeps drift IDs distinct in the roll-up.

---

## The pass

1. **Locate both spines** by marker (`MANAGEMENT_FRAMEWORK.md`), per the Management Framework contract §3. Either missing → report and stop; do not create a spine here (creation belongs to the packages that write entries).
2. **Enumerate dev-side entries** across the six registers, with their full qualified IDs.
3. **Diff against the planning copy** by qualified ID. The difference is the return set.
4. **Append** each new entry to its corresponding planning-side register, with provenance (Rule 5). Register the dev-side packages in the index's *Contributing Packages* table if they are not already listed.
5. **Report:** `returned: {n}` · `already-present: {n}` · `collision: {n}` (should always be zero — a non-zero count is a finding, not a resolved condition).

---

## Edge Cases

| Situation | Response |
|-----------|----------|
| No dev workspace yet | Nothing to return — no-op, not a finding |
| Dev workspace exists but has no spine | Report `no-dev-spine`; the dev-side packages have written nothing yet |
| Planning spine missing (project folder was moved or pruned) | Report and stop. Do **not** create one — that would silently make the dev copy the origin of a record it is not the origin of |
| An entry exists on both sides with the same ID but different text | Skip it (Rule 3) and report `divergent-text` for that ID. The dev side may have corrected it; deciding which text stands is a human call, and overwriting the planning row would violate Rule 1 either way |
| A qualified ID genuinely collides | Report as a finding. **Never renumber** (Rule 2) |
| Set with an unreachable member | Return the members that are reachable; report the unreachable one with its last-refreshed timestamp (loud degradation, `INV-L2-021`), never silently skip it |
| Run twice in a row | Second run returns `returned: 0`; the planning spine is byte-identical (Rule 3) |

---

## Output Validation

- [ ] Runs in every topology (`single`, `per-team`, `hybrid`) — the return was never a set-only concern
- [ ] Planning-side registers gain only **new** entries; no existing row edited, reordered or removed
- [ ] No returned ID is renumbered or re-prefixed
- [ ] A second consecutive pass appends nothing and leaves the planning spine byte-identical
- [ ] Only the six spine registers are returned — no drift, compliance, coverage or learnings content
- [ ] Every returned entry carries its `returnedFrom` origin and return date
- [ ] Both spine copies still exist and both remain writable by their own packages
- [ ] A missing planning spine stops the pass with a report — never a create

---

*Generated by AI-DWG · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
