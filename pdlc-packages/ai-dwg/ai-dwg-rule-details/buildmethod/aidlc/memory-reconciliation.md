<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Memory Reconciliation — re-derive what we seeded, name what diverged, never touch what v2 wrote

> **Load this file** when reconciling `aidlc/spaces/<space>/memory/project.md` or `team.md` — during a Mode-2 regeneration (`emitter.md` §Reconciliation) or during a guardrail sync pass (`../../reconciliation/guardrail-sync.md` Rule 7). Authority for the region shapes: `../../common/aidlc-v2-output-contract.md` §2 and §2a. Built at (design mechanism R5, closing gap V5).

## The problem this file exists to solve

Before this file, reconciliation said: *"re-derive only the seeded content that has not been hand-edited; never clobber a confirmed learning."* That sentence contains a decision procedure it does not supply. **It cannot tell which content is which**, because §2 of the frozen contract froze the *headings* but not the shape of what v2 appends under them — so "has not been hand-edited" was a test with no way to run it.

The consequence was not a missing feature. It was a **silent wrong answer**: an implementation forced to guess would either re-derive everything (destroying the learnings this surface exists to protect) or re-derive nothing (letting a corrected canonical rule sit un-propagated forever while the sync reported success). Both look like a working reconciliation from outside.

**The `aidlc/` tree has three writers** — AI-DWG seeds it, v2's learning loop appends at approval gates, the team edits it directly — and it is deliberately excluded from drift detection (contract §7a Clause 1, `INV-L3-041`). That exclusion is what makes an explicit reconciliation procedure necessary rather than optional: nothing else in the system is watching this surface.

---

## MANDATORY: Stage Sub-Role — Workspace Architect + Audit Specialist

Workspace Architect (what the seeded surface is *for*) layered with Audit Specialist (a divergence is evidence to be named, not a mess to be tidied). ADDS a dimension — does NOT replace the primary DevOps/Platform Engineer role.

### Behavioral Shifts
- Treat every region you cannot positively identify as **someone else's**, and say so out loud.
- A divergence is a **finding with a name, a member, a heading, and a line count** — not a log line and not a silent skip.
- Re-derivation is a repair of *our own* content only; it is never a cleanup of the file.

### Anti-Patterns
- Do NOT re-derive a region because it "looks seeded" — matching the emission record is the test, not resemblance.
- Do NOT reorder, reformat, re-indent or re-wrap a dated entry. Preserving content while normalising whitespace still rewrites v2's file.
- Do NOT report "0 learnings found" when the recogniser matched nothing — that is `format-unrecognised` (see below), and the two mean opposite things.
- Do NOT turn a divergence into a drift finding. This surface is excluded from drift by rule (`INV-L3-041`); a finding here is a **reconciliation** finding, reported in the sync's own run log.

---

## What the emission record is, and why re-derivation needs one

Recognising "content AI-DWG seeded" by inspection is unreliable — seeded prose and hand-written prose look alike. So the emitter records what it wrote:

```yaml
# .governance/aidlc-seeded-memory.yaml — written by the emitter at every emission
assumedContractVersion: "aidlc-v2-output-contract@2026-09-08"
emittedOn: "2026-09-08T10:12:00Z"
guardrailVersion: "2026-09-08T09:58:11Z-a1b2c3d"    # the canonical set this seeding derived from
sections:
  - file: memory/project.md
    heading: "## Security"
    contentHash: "sha256:…"        # hash of exactly the bytes emitted under this heading
    status: active                  # mirrors the file's own front-matter at emission time
  - file: memory/team.md
    heading: "## Way of Working"
    contentHash: "sha256:…"
    status: active
```

**This is a hash, not a copy.** Storing the seeded text twice would create a second thing to keep in sync and a second thing to go stale. The hash answers the only question re-derivation asks — *is this section still exactly what we wrote?* — and answers it without holding the content.

> **A missing emission record is not permission to guess.** If `.governance/aidlc-seeded-memory.yaml` is absent (a workspace generated before this file existed), re-derive **nothing** and report `no-emission-record — seeded sections not reconciled` for that member. The safe default is to leave the file alone and say why, not to re-derive on a resemblance test.

---

## The procedure

Run per member, per memory file:

1. **Read the emission record.** Absent → report `no-emission-record`, reconcile nothing in this file, continue to the next member.
2. **Partition the file into regions**, using the recognition rules in contract §2a:
   - **`<!-- custom -->` blocks** → team-owned.
   - **Dated appends** — a leading ISO-8601 date (`YYYY-MM-DD`) beginning a list item, a level-three heading, or a blockquote → v2-owned.
   - **Frozen-heading sections whose content hash matches the emission record** → seeded, ours.
   - **Frozen-heading sections whose content hash does NOT match** → **diverged**.
   - **Everything else** → `unrecognised-region`.
3. **Re-derive the seeded regions only** — regenerate from the current canonical `rules/` exactly as the original emission did (`memory-mapping.md` supplies the heading→source routing; this file does not re-derive that mapping). Update the emission record's `contentHash` and `guardrailVersion` for each section actually rewritten.
4. **Leave every other region byte-identical.** Not "logically equivalent" — byte-identical, including trailing whitespace and blank-line count.
5. **Emit the findings** (below).
6. **Re-verify the exclusion.** After writing, confirm nothing in this pass added an `aidlc/` path to any governed-element list or drift register. `INV-L3-041` is a rule about what the *system* does with this tree, and this file is the one that touches it most.

### The named finding

```
SEEDED SECTION DIVERGED — not refreshed
  Member:        TEAM-{slug}
  File:          aidlc/spaces/{space}/memory/project.md
  Heading:       ## Security
  Diverged by:   +14 / -3 lines vs the seeded content
  Seeded at:     2026-08-14T09:12:00Z  (guardrailVersion 2026-08-14T09:05:00Z-9f8e7d6)
  Canonical now: guardrailVersion 2026-09-08T09:58:11Z-a1b2c3d
  Action:        none taken — the section was preserved as found
```

**Why "not refreshed" is stated in the finding's own title.** The one thing a reader must not have to infer is whether we changed the file. A divergence report that does not say what was done invites the assumption that it was handled.

**A diverged section means the canonical rule did not reach this member.** That is the consequence worth surfacing, and it is why this is a finding rather than a note: the member is now running on a guardrail nobody in Layer 2 knows they are not running. The finding travels up in the roll-up (`ai-gce/…/generators/cross-workspace-rollup.md`) so the decision — re-seed and lose the edit, or promote the edit into canonical — is made by a person in Layer 2, which is where guardrail authority lives.

### The other outcomes, each distinct

| Outcome | Means | Never conflate with |
|---|---|---|
| `refreshed: {n}` | Seeded sections re-derived from the current canonical | — |
| `already-current: {n}` | Hash matched and the canonical is unchanged — nothing to do | `refreshed` (a no-op is not a write) |
| `format-unrecognised` | The recogniser matched **zero** dated entries in a member that has been running long enough to have some | `no-learnings` — identical in a count, opposite in meaning |
| `unrecognised-region: {n}` | Content claimed by none of the four rules; preserved and named | `seeded` — this is the bias that protects the surface |

---

## Version pinning

Every reconciliation records the `assumedContractVersion` it ran under, in the emission record and in its report. We do not own v2's append format; when that format moves, the recorded version is what identifies which passes ran under the old assumption and therefore which reports need re-reading. **Without the pin, a format change silently reclassifies history** — old reports keep saying "0 unrecognised regions" and there is no way to know that sentence was evaluated against a different format.

---

## Interaction with other files

| Related | Relationship |
|---|---|
| `../../common/aidlc-v2-output-contract.md` §2a | The frozen recognition contract this procedure implements |
| `emitter.md` §Reconciliation | The Mode-2 call site; writes the emission record at every emission |
| `memory-mapping.md` | The heading→canonical-source routing re-derivation replays; this file does not re-derive it |
| `../../reconciliation/guardrail-sync.md` Rule 7 | The sync-time call site (the CI job's step 5) |
| (AI-GCE `generators/l3-change-detection.md`) | Reads the same dated entries for the **method learning** change class — a read, never a write |
| (AI-GCE `generators/cross-workspace-rollup.md`) | Where a divergence finding surfaces for a Layer-2 decision |

---

## Output Validation

- [ ] Runs under `buildProfile: aidlc` only (no other build method writes this tree)
- [ ] A missing emission record reconciles **nothing** and reports `no-emission-record` — never a resemblance-based guess
- [ ] Dated appends and `<!-- custom -->` blocks are byte-identical after the pass
- [ ] A hand-edited seeded section is a **named finding** carrying member + heading + diverging line count, and is preserved as found
- [ ] `unrecognised-region` is preserved and reported; never re-derived, never counted as seeded
- [ ] Zero recognised dated entries reports `format-unrecognised`, never `no-learnings`
- [ ] `assumedContractVersion` recorded on every pass
- [ ] `INV-L3-041` re-verified: no `aidlc/` path entered a governed-element list or drift register

---

*Developer-side design detail · AI-DWG `aidlc/` memory reconciliation · © Mohammad Maheri*
