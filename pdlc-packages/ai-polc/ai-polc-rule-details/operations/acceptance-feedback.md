<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Stage 15: Acceptance & Feedback Loop

**Phase:** Operations (repeating)
**Purpose:** Accept or reject completed increments against the DoD, process execution feedback from AI-DLC, and translate learnings into backlog/priority adjustments.

---

## Purpose

This is the PO's acceptance authority in action. AI-DLC builds; AI-POLC judges whether what was built meets the product bar. This stage also processes blockers, velocity data, and runtime feedback to inform the next prioritization cycle.

---

## Behavior by Mode

| Mode | Stage 15 Behavior |
|------|------------------|
| **Standalone** | PO reviews manually delivered work against DoD. |
| **Chain with DLC** | PO reads AI-DLC's build progress **by contract** — resolved from `.governance/workspace-manifest.yaml`, never a hardcoded folder name — and judges against DoD. See Step 15.1. |

---

## Steps

### Step 15.1: Resolve and Read AI-DLC Progress by Contract (Chain Mode R11, closes gap V7)

> **What changed and why.** This stage used to read a fixed folder, `aidlc-docs/`, with no schema — a v1-era name that predates AI-DLC v2's actual record layout and says nothing about which team's records to read in a multi-team set. That is replaced here with a **file contract**: resolve the build method from the workspace manifest, then read the named artifacts that method's frozen (or declared) layout promises, exactly the discipline AI-TGE already applies to its own Observation phase (`ai-tge-rule-details/common/manifest-resolution.md` §Build-Engine Layout Descriptor, `common/observation-fidelity.md`) — POLC follows the same shape, scoped to what a product owner needs (completions, blockers, velocity) rather than test coverage.

#### Step 15.1a — Resolve the build method

1. Read `.governance/workspace-manifest.yaml` (the dev workspace's manifest, written by AI-DWG) → `buildProfile`.
2. If the manifest itself does not resolve (a pre-manifest / legacy workspace) → this is the **legacy fallback of last resort**: scan the old `aidlc-docs/` flat tree and disclose the substitution (Step 15.1c) — never a silent read of that literal.

#### Step 15.1b — Read the named artifacts for that build method

| `buildProfile` | Where progress lives | What is read |
|---|---|---|
| **`aidlc`** (AI-DLC v2) | `manifest.files.buildState` — resolves into `aidlc/spaces/<space>/intents/<record>/` per the **frozen** `ai-dwg-rule-details/common/aidlc-v2-output-contract.md` §1/§2 (detection marker `buildProfile: aidlc`; DWG never writes a `aidlc-docs/` tree under this profile — that literal cannot exist here) | Per-intent build state → unit/story completions, blockers, velocity/throughput signal |
| `spec-driven-kiro` / `spec-driven-speckit` | that spec workflow's own task/plan state, per its convention | Task completions, blockers |
| `freestyle` / `manual` | no build-engine state file — there is nothing to read | Standalone behavior only; not a degradation (the mode declares no build state to find — see Step 15.1c's Rule F2) |

**Pin the contract version read** (two v2 version drifts have already been found by accident): record which version of `aidlc-v2-output-contract.md` this read was verified against, in `polc-state.md` → **Progress Read Fidelity** → `Contract Version Read`. The pin is what stops a silent drift from passing unnoticed: a read performed against a version that has since moved stays identifiable as such, rather than being indistinguishable from a current one.

Map every read completion/blocker/velocity fact to a POLC epic **by `epicId`** — never by filename guess or ordering.

#### Step 15.1c — Fidelity: disclose, never silently substitute (INV-L2-021)

Exactly the two fail-closed rules AI-TGE's `observation-fidelity.md` establishes apply here:

- **Rule F1 — Unknown reads as Degraded.** The initial value is `❌ Unknown`; a run that never assesses fidelity is treated as degraded by every consumer, never as `✅ Full`.
- **Rule F2 — a skip is disclosed by cause, not by outcome.** `freestyle`/`manual` declaring no build state is **silent** (nothing was expected, so nothing is missing). `buildProfile: aidlc` whose `manifest.files.buildState` does not resolve is **⚠️ Degraded, disclosed** — the location was expected and did not resolve.

When degraded, record all four facts — **Input** (build progress) · **Expected at** (the manifest-resolved path, or the legacy literal if the manifest itself was absent) · **Substitute used** (e.g. "the legacy `aidlc-docs/` scan", or "epics carried forward unchanged, no completion data available this cycle") · **Unmeasured consequence** (e.g. "unit completion for this cycle is unknown; the acceptance/reject decisions below reflect only what user-reported completions supplied") — into **all three destinations**: `polc-state.md` → Progress Read Fidelity (the durable record), this stage's own report to the user (the banner, before any completion/blocker figure), and the Gate 15 presentation. Two of three is a fail, per the same rule AI-TGE enforces.

A fully-resolved read emits no banner and no marker — silent when compliant is preserved.

#### Step 15.1d — Set-aware read (per-team, mirrorPath)

When the project's DWG state records `workspaceTopology ∈ {per-team, hybrid}` (a per-team or polyrepo set — R1/R2), POLC does **not** read one workspace's progress and assume it covers the product. It reads the `workspace-set-manifest.yaml` and resolves **one progress read per member**, each through that member's own `mirrorPath` (the local path in both subfolder and polyrepo layouts — never a raw repo URL directly, mirroring how AI-TGE's own set-aware discovery resolves members). Every fact pulled is attributed to its originating team: epics owned by `TEAM-{slug}` (per the epic's `Owning Team` field — `templates/epic-definition.md`) are updated only from that team's own progress read. A member whose mirror is stale is reported as stale for that member specifically — it does not degrade the whole read (Step 15.1c's per-input classification applies per member).

#### Step 15.1e — Record the measured outcome (feeds the `outcome` comparator, A2)

While reading progress for a completed epic, also check whether that epic's `po.outcomes[]` entry (`data-schema/polc-data.schema.json`) has reached its `evaluationDate`. If so, this is the same act as `operations/value-metrics.md` §Step 16.0a — record `measuredOutcome`/`measuredAt` now rather than waiting for a separate Stage 16 pass, since the progress data just read is often the evidence the validation method needs (a usage signal or adoption metric, in particular).

#### Step 15.1f — Emit through the existing seam, not a new one

The measured outcome and the acceptance/reject decisions below flow outward through the **same `delivery-feedback@1` capability** AI-PPM already declares toward SXLC AI-SPR (`pdlc-packages/FAMILY_INTERFACE.md` Tier 1, Seam-Out) — POLC contributes into that seam rather than opening a second channel (A5). See that file's note on this row.

#### Signals read (unchanged vocabulary — now sourced by contract, not by folder scan)

| Signal | What It Means | PO Action |
|--------|--------------|-----------|
| Bolt/unit completed (story done) | Story implemented, tested, deployed | Verify against DoD → Accept/Reject |
| Epic fully done (all stories complete) | Epic delivered | Verify against epic AC → mark epic complete |
| Blocker reported | Story can't proceed | Assess → reprioritize or escalate |
| Velocity data | Team throughput for this period | Update release plan forecasts |

### Step 15.2: Accept/Reject Increments

For each completed epic or story (if Tier 2 active):

**Acceptance checklist (from DoD):**
- [ ] All acceptance criteria verified (pass/fail)
- [ ] No P1/P2 bugs in scope
- [ ] Tests passing
- [ ] PO judgment: "Does this solve the user's problem?"

**Decision:**

| Verdict | Action |
|---------|--------|
| **Accept** | Mark epic/story as DONE in traceability matrix. Update release progress. |
| **Reject** | Document what's missing. Item returns to backlog with specific gap description. |
| **Accept with conditions** | Accept for now; create follow-up epic for gaps. |

Log each acceptance decision: `POLC-D-NNN: Accepted EPIC-XXX — all {N} AC met.` or `POLC-D-NNN: Rejected EPIC-XXX — AC {N} not met: {reason}.`

### Step 15.3: Process Blockers

For each blocker reported by DLC:

1. **Assess impact:** Which epics are affected? Which releases?
2. **Decision options:**
   - Remove the blocker (PO can resolve — e.g., clarify requirement)
   - Escalate (per PO Charter escalation path)
   - Reprioritize around it (move blocked epic down, pull alternative forward)
   - Accept delay (update release plan timeline)
3. **Log:** `POLC-I-NNN: Blocker on EPIC-XXX — {description}. Resolution: {action taken}.`

### Step 15.4: Update Traceability

After acceptance/rejection:
- Update `traceability-matrix.md` status column
- Update epic completion percentage
- Update release progress (e.g., "R1: 4/6 epics done")

### Step 15.5: Reprioritize Based on Learnings

If acceptance/feedback reveals new information:
- Feature shipped but adoption is low → investigate; maybe next epic should address adoption
- Blocker reveals dependency not previously identified → add to risk register
- Velocity data shows team is faster/slower than expected → adjust release plan

Trigger Stage 14 (Backlog Ops) if significant reprioritization needed.

### Step 15.6: Persist State

Update:
- `polc-state.md` (upstream read timestamps, backlog summary, **Progress Read Fidelity block — written before any completion/blocker figure derived from it, per Step 15.1c**)
- `traceability-matrix.md` (completion status)
- `release-plan.md` (progress tracking)
- `po.outcomes[]` (`measuredOutcome`/`measuredAt` for any epic reaching its evaluation date — Step 15.1e)
- `management_framework/` (decisions, issues, changes)

---

## Gate

**Gate 15 — Acceptance Complete:**

Present to user:
```
{IF Progress Read Fidelity is ⚠️ Degraded or ❌ Unknown — this block comes FIRST:}
⚠️ DEGRADED PROGRESS READ — the figures below are incomplete.
{n} of {N} declared inputs for this build method did not resolve:
- {input} — expected at `{path}`; substituted with {substitute}
Therefore unmeasured: {consequence}
Per-input detail: `polc-state.md` → Progress Read Fidelity.

{OTHERWISE — no banner:}
Acceptance & feedback processed:
• Accepted: {N} epics/stories
• Rejected: {N} (returned to backlog with gap description)
• Blockers: {N} (resolution: {summary})
• Release progress: R{N}: {X}/{Y} epics done
{IF set mode:} • Per-team: {TEAM-slug}: {X}/{Y} epics done {⚠️ stale mirror, if applicable}

Reprioritization needed? {yes/no}
Continue to Value & Metrics (Stage 16), or end session?
```

---

## Transition

→ **Stage 16: Value & Metrics** (if extension active and user continues)
→ **Stage 14: Backlog Operations** (if reprioritization needed)
→ **Session end** (state persisted)

---

## The Exchange — What AI-POLC Sends to / Receives from AI-DLC

> **Critical constraint:** AI-DLC is NOT our product. We do not integrate directly. We prepare the workspace so that any AI operating within it encounters our governance decisions as rules.

### Direct (via files AI-DLC's user points to)

| What | How | What DLC Does |
|------|-----|---------------|
| Prioritized Epics | Epic files ranked in `prioritization-register.md` | DLC Inception takes top epic, elaborates into stories |
| Priority Order | Ordering in register | DLC picks the top item when ready for new work |
| Reprioritization Signals | Updated register + `POLC-C-NNN` in spine | DLC stops deferred epic at bolt boundary, picks new top |

### Indirect (via AI-DWG workspace rules)

| Rule POLC Defines | How It Reaches DLC | DLC Behavior |
|---|---|---|
| DoR checklist | AI-DWG encodes into `DEFINITION_OF_DONE.md` | DLC self-checks stories against readiness bar |
| DoD checklist | AI-DWG encodes into `DEFINITION_OF_DONE.md` | DLC verifies bolt against product acceptance bar |
| AC format (Given/When/Then) | AI-DWG encodes into `testing-strategy.md` | DLC uses this format when writing AC |
| Refinement cadence | AI-DWG encodes into `session-governance.md` | DLC knows operational rhythm |

### What DLC Returns to POLC (user brings to POLC session)

| What | What POLC Does |
|------|----------------|
| Bolt completed (story done) | Updates traceability, checks increment completeness |
| Blocker encountered | Reprioritizes around it, escalates if needed |
| Velocity/throughput data | Adjusts release slicing |
| Runtime feedback (if instrumented) | Feeds into Value & Metrics extension |

---

*Detail file for AI-POLC Stage 15 | Phase: Operations*
