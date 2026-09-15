<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Mode 5: Set Governance (Layer 2) — Full Flow

## Purpose

This file holds the complete **Mode 5 (Set Governance)** flow: how AI-GCE runs from the Layer-2 control plane (`{slug}-management/`) to observe an entire team set — reading every member down through a mirrored clone, detecting cross-workspace change, and writing one set-level roll-up — without ever writing into a member or blocking a developer.

The Mode 5 entry (purpose + trigger + the one-line difference from Modes 1–4) lives in `core-engine.md` (the always-loaded dispatcher). Load this file when Mode 5 is detected.

**Condition:** `workspace-set-manifest.yaml` present at the invocation root. **Refuses to run** if `.governance/workspace-manifest.yaml` with `setMembership` is ALSO present at that root (that combination means AI-GCE was pointed at a member's own workspace, not the control plane — report this and ask the user to re-point it at `{slug}-management/`; see `common/workspace-reading-guide.md` §Set-Membership Discovery).

**Design authority:** `PDLC_Improvement_Design_3.md` §19.3 decisions 1–7 (one FLO, GCE-as-a-mode not a second engine, members never push up, INV-L4-006 single writer). This flow implements X7 / R1 / R3; R2 (FLO set-aware discovery) is `../../../ai-flo/ai-flo-rule-details/route/drift-routing.md`; the member mirror itself is AI-DWG's.

---

## MANDATORY: Stage Sub-Role — Team Topology Architect + Audit Specialist

Team Topology Architect (`#persona-subrole-team-topology-architect` — the ENFORCE half: does L3 development stay true to the designed topology, observed from L2?) layered with Audit Specialist (evidence, roll-up scoring, presence checks). ADDS a dimension — does NOT replace the primary Compliance Officer + Platform Engineer + AI-DLC Engineer role.

### Behavioral Shifts
- Think set-wide, not workspace-wide: a single member's compliance score means little; the question is whether the SET holds together (contract conformance, no cross-workspace coupling, interaction modes as designed).
- Treat every read as a snapshot through a mirror, never a live workspace — staleness is a fact to report, not to hide.
- Inform, never enforce: nothing written by Mode 5 can block a developer in any member workspace (decision 3).

### Anti-Patterns for This Mode
- Do NOT write into any member's `.governance/` — Mode 5's only write is `{slug}-management/rollup/` (INV-L4-016).
- Do NOT treat a stale mirror as "no data" — report the staleness with its last-refreshed timestamp (loud degradation, INV-L2-021), never silently skip a member.
- Do NOT re-run a member's own Mode 1–4 derivation from Mode 5 — Mode 5 only reads and aggregates what each member's own GCE instance already produced.

---

## Steps

### Step 1 — Resolve Members

Read `workspace-set-manifest.yaml` at the invocation root. For each member, resolve its governance-home locator: a subfolder path (`physicalLayout: subfolder`) resolves directly; a separate-repository member (`physicalLayout: polyrepo`) resolves via its `mirrorPath` (`{slug}-management/members/{team}/`), never the git URL directly. Every existing read-down file (`l3-change-detection.md`, `cross-workspace-rollup.md`, `team-topology-generator.md`'s set rules) works unchanged once the manifest's member locator resolves to the mirror path (R1) — this step is the only place that resolution happens.

### Step 2 — Mirror Freshness Check

Confirm the mirror was refreshed by the CI job (`ai-dwg/…/flows/workspace-set-control-plane.md`'s `refresh-members.yml`) before this run started. **This step delegates to the CI job — it does not refresh the mirror itself.** If a member's mirror is stale (its `mirrorPath` carries a last-refreshed timestamp older than the manifest's configured freshness window, or the member was unreachable at the last refresh):
- **Report it** — record "mirror stale for {TEAM} — last refreshed {ISO timestamp}" in the roll-up.
- **Continue with the stale flag** — do not block the whole set's roll-up on one member's staleness.
**Guardrail freshness (R4) — a second, separate check in this step.** Mirror freshness and guardrail freshness are different facts about a member and are reported separately: a mirror can be perfectly fresh while the member sits on last month's guardrails, and a stale mirror says nothing about which guardrails the member carries. For each member, compare its `.governance/guardrail-stamp.yaml` → `guardrailVersion` against `{slug}-management/guardrail-manifest.yaml` (AI-DWG `reconciliation/guardrail-sync.md` §Where `guardrailVersion` actually lives):

| Finding | Reported as | Mode 5's behaviour |
|---|---|---|
| Versions equal | fresh — a coverage row, nothing more | continue |
| Versions differ | **stale guardrails for {TEAM}** — with both versions and the member's `syncedOn` | continue the roll-up; the member is already blocked **locally** by `GOV-TT-011` |
| No stamp file | `unmeasurable: no-stamp` — the sync has never run there | continue; this is a control-plane omission for the set owner to fix |

> **The HARD block is Layer-3's, not Mode 5's.** `GOV-TT-011` fires at the member's own session start and stops that developer. Mode 5 **observes and reports** — it cannot block anyone by design (decision 3, “inform, never enforce”), and a Layer-2 roll-up that aborted on one stale member would deny the set owner the very view that tells them which members are stale.

### Step 3 — Per-Member Change Detection

Run `generators/l3-change-detection.md` against each resolved member (via its mirror). This detects guardrail drift, contract edits, structural changes, new violations, and interaction-mode/cross-workspace-import violations (GOV-TT-009/010) — see that file's "What Counts as a Change" table. Evidence stays local to what the member's own compliance log already recorded; this step only classifies and prepares it for roll-up (Rule 2 of that generator).

### Step 4 — Set-Level Team Topology Rules

Run `generators/team-topology-generator.md`'s set-level rules (GOV-TT-008 contract-compatibility, GOV-TT-009 no cross-workspace source import, GOV-TT-010 interaction-mode conformance) across the resolved members. These are the rules no single member workspace can evaluate on its own — they need the whole set's contract registry and interaction-mode design in view.

### Step 5 — Cross-Workspace Roll-Up

Run `generators/cross-workspace-rollup.md` to aggregate Steps 3–4's findings into the three roll-up artifacts (`compliance-rollup.md`, `drift-rollup.md`, `contract-conformance.md`). Drift IDs in `drift-rollup.md` are namespaced `DRF-{TEAM}-NNN` per member (`drift/drift-register.md`) so two teams' `DRF-003` never collide once aggregated.

### Step 6 — Learnings, Presence, Spine Return (filled by)

The three sub-steps reserved here are now built. All three are **reads plus one Layer-2 write each**; none of them touches a member (`INV-L4-016`), and none of them promotes, decides, or enforces anything on its own.

#### 6a — Learnings roll-up (R6, closes gap V8)

Harvest the **method learning** change class from Step 3 into `rollup/learnings-rollup.md`, then tag each learning with a **proposed scope** and flag ≥ 2-member learnings as **candidates**.

- Scope proposal uses the ladder in `../templates/learnings-rollup.md` (`team-local` / `context-level` / `seam-level` / `program-level` / `org-level`), resolved from which heading the entry sits under, which bounded context the recording team owns, and whether the contract registry lists the learning's subject as a seam.
- A learning recorded by **two or more distinct members** is flagged `candidate`. **That is the whole mechanical effect** — it changes how the row is presented to the ADLC/POLC intake digest (Step 6d) and nothing else. Nothing is promoted here.
- A scope proposal is exactly that. The digest step confirms or overrides it, and the frequent interesting error runs one way: a learning that looks `team-local` because one team wrote it is often `program-level` because the others have the same problem and have not written it down.

**Under `aidlc` only.** Members on any other build profile report `not-applicable` for this sub-step — there is no v2 memory tree to harvest. A member whose memory files yield zero recognised dated entries reports `format-unrecognised`, never `no-learnings`.

#### 6b — Seeded-memory presence check (R8, closes gap V9)

For each member, confirm that the **frozen seeded headings still exist** in `memory/project.md` and `team.md` and that the file's front-matter still reads `status: active`. Report per member:

| Finding | Meaning |
|---|---|
| `present-active: {n}/{N}` | The seeded rules are still there and still live |
| **`seeded rule missing`** | A frozen heading AI-DWG emitted is gone from the file |
| **`seeded rule deprecated`** | The heading is present but its file's front-matter is `status: deprecated` — the rule exists and is not in force |

**Why `deprecated` is reported as loudly as `missing`.** A deprecated rule looks present to any check that greps for the heading, and reads as covered on a coverage report — while binding nobody. It is the more dangerous of the two states precisely because it is the one that looks fine.

**This check does not repair anything, and the reason is the point of R8.** The remedy for a lost seeded rule is *not* to re-seed the memory file — that would put the rule straight back into the surface it just demonstrated it can disappear from. The remedy is that a rule that matters has a **durable home in Layer 2** (a canonical rule, a contract policy, or a spine entry), and this check's real output is evidence about which rules have been relying on v2's memory to survive. Re-derivation of seeded sections, where it is appropriate at all, belongs to AI-DWG's guardrail sync (`buildmethod/aidlc/memory-reconciliation.md`) — AI-GCE never writes into a member.

#### 6c — Spine-return **visibility** (R10, closes gap V6) — Mode 5 reports; AI-DWG performs

The spine return closes the deferred edge in `contracts/OUTPUT_AND_STATE_CONTRACT.md` §11: a project has **two** copies of its governance spine — the planning-side one and the dev-workspace one AI-DWG carried forward — and entries written on the dev side have never come back.

**Mode 5 does not perform the return, and the reason is a hard boundary rather than a preference.** `INV-L4-016` fixes Mode 5's write scope at `{slug}-management/rollup/` and nothing else; the planning-side spine is outside it. Two further facts point the same way:

- **The return is not a set concern.** The two spine copies diverge in *every* project, including single-workspace ones where Mode 5 never runs at all. Implementing the return inside Mode 5 would leave the common case unfixed while looking finished.
- **The hinge already has an owner.** AI-DWG carried the spine forward (§12); giving it the return direction keeps **one package owning both directions of one hinge**, which is what `INV-L4-006` (single writer per artifact) asks for. AI-DWG also runs at the planning root and can see both copies — a dev-workspace session, opened as its own IDE root, cannot reach the planning spine one level up.

**So the return itself is AI-DWG's** (`reconciliation/spine-return.md`), and what Mode 5 adds is the **set-wide view of whether it has happened**: for each member, compare the dev-side carried-forward spine (read through `mirrorPath`) against the planning-side spine, and report the count of entries present in the dev copy and absent from the planning copy.

| Reported | Meaning |
|---|---|
| `returned: up-to-date` | Every dev-side entry appears in the planning spine |
| **`return-pending: {n}`** | {n} dev-side entries have not been returned — run AI-DWG's reconciliation |
| `no-dev-spine` | This member's dev workspace carries no spine yet (nothing has been written there) |

This is a **read plus a `rollup/` write** — fully inside Mode 5's scope, and it makes the pending return *visible from the one pane the set owner actually looks at*, which is the part that was missing.

#### 6d — Design findings and method memory (B3 / B4 / K2)

Two channels that are the same machinery pointed at different content:

- **Design finding (B3).** A finding derived from a member's v2 audit shards or state that is genuinely about the *architecture* — not a rule violation — is classified as a `design finding` and routed by AI-FLO through the **existing `architecture` route** to AI-ADLC, where it enters the normal Conform / Amend / Waive ceremony. **No new route, no new drift class, no new intake surface.** A design finding that produced a new parallel channel would be a second inbox for ADLC to forget to check.
- **Method memory as an input (B4 / K2).** The harvested learnings in `learnings-rollup.md` are readable by AI-ADLC's extension-recommendation step as **one advisory input among several** — read-only, never authoritative. The export shape is the roll-up's own table (K2's second half); no separate export artifact is generated, because a second serialisation of the same rows is a second thing to drift.

**Shard and state names come from the frozen contract, never hardcoded here.** Every read of v2's memory or audit surface records the `assumedContractVersion` it ran under. See the Blocked note below for what is deliberately not built.

> **Format-change detection is manual, deliberately and visibly.** Everything above reads the frozen contract directly. What this flow does **not** do is notify you automatically that the external engine's memory or audit format has moved, and therefore that a recorded `assumedContractVersion` has gone stale. That detection is manual: a `format-unrecognised` report in `learnings-rollup.md` is the signal a human reads, and it is deliberately distinct from `no-learnings` — the two look identical in a count and mean opposite things. Stated here rather than left to be discovered; see the coverage note in Step 7's report.

### Step 7 — Write `rollup/` Only

Write the **four** roll-up artifacts to `{slug}-management/rollup/` — `compliance-rollup.md`, `drift-rollup.md`, `contract-conformance.md`, and `learnings-rollup.md`. Step 6b's presence findings and Step 6c's return-pending counts are reported **inside** `compliance-rollup.md` as member rows, not as further files: they are facts *about a member's compliance posture*, and a separate file per finding class would fragment the single pane Mode 5 exists to provide.

**This is Mode 5's only write.** No file is written into any member's own workspace, its mirror, its `.governance/`, or its `aidlc/` tree — a member is read, never written, from Layer 2 (decision 4, `INV-L4-016`). Nothing outside `{slug}-management/rollup/` is written **at all**, which specifically includes the planning-side governance spine (Step 6c performs no return; AI-DWG does).

### Step 8 — Validate Write Scope (self-check, not user-facing)

Before completing the run, confirm nothing was written outside `{slug}-management/rollup/`. If anything else was touched, that is a defect in this flow, not a valid output — do not present it as complete.

---

## Downstream Signal

AI-GCE does not push a signal to FLO directly. FLO's own set-aware discovery (`../../../ai-flo/ai-flo-rule-details/route/drift-routing.md` §Discovery) resolves `files.driftRegister` to `{slug}-management/rollup/drift-rollup.md` whenever the project's `workspaceTopology` is `per-team` or `hybrid` — Mode 5 having written that file IS the signal.

---

## Edge Cases

| Situation | Response |
|-----------|----------|
| Invocation root carries BOTH `workspace-set-manifest.yaml` AND a member's own `setMembership` manifest | Refuse to run Mode 5; report the conflict; ask the user to re-point at `{slug}-management/` |
| A member unreachable at mirror refresh | Report "mirror stale for {TEAM}" with the last-refreshed timestamp; continue with the rest (Step 2) |
| A member not yet governed (its own GCE never ran) | Show "not yet governed" in the roll-up; not treated as a violation (matches `cross-workspace-rollup.md`'s own edge case) |
| Single-workspace fixture (no set manifest anywhere) | Never enters Mode 5 — Modes 1–4 apply as today. **The spine return still happens** there, via AI-DWG's `reconciliation/spine-return.md`; it was never a set-only concern |
| Member is stale on guardrails | Report it; the member is already blocked locally by `GOV-TT-011`. Mode 5 never blocks (decision 3) |
| No member is on `buildProfile: aidlc` | `learnings-rollup.md` is still written, with every member marked `not-applicable` — an absent file and an empty one are different claims |
| A learning was `declined` in an earlier pass | Keep the row and its reason; do not re-propose it as new |

---

## Output Validation

- [ ] Runs only when `workspace-set-manifest.yaml` is present at the invocation root, and the root is not also a member (`setMembership` absent there)
- [ ] Every member resolved through `mirrorPath` (polyrepo) or the subfolder path (subfolder) — no direct git-URL reads
- [ ] `l3-change-detection.md` + set-level `team-topology-generator.md` rules run against every member
- [ ] `cross-workspace-rollup.md` writes exactly `{slug}-management/rollup/{compliance-rollup,drift-rollup,contract-conformance,learnings-rollup}.md` — nothing else
- [ ] Guardrail freshness reported per member, separately from mirror freshness; `no-stamp` reported as `unmeasurable`, never as fresh
- [ ] Learnings: a ≥ 2-member learning is a **candidate** only; no row promoted without a recorded human decision; `org-level` recorded as a hand-off, never written to `memory/org.md`
- [ ] Presence check reports `seeded rule missing` **and** `seeded rule deprecated` as distinct findings; neither is repaired here
- [ ] Spine return is **reported, not performed** — no write outside `{slug}-management/rollup/`, and specifically none to the planning-side spine
- [ ] Nothing written into any member's `aidlc/` tree, including harvest markers (`INV-L3-041`, `INV-L4-016`)
- Every read of v2 memory or audit surfaces records its `assumedContractVersion`
- [ ] Drift IDs in the roll-up are namespaced `DRF-{TEAM}-NNN`
- [ ] A stale or unreachable member is reported with a timestamp, never silently skipped
- [ ] Nothing written into any member workspace or its mirror

---

*Generated by AI-GCE · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
