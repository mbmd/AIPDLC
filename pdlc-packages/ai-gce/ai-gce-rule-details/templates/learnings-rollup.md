<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Cross-Team Learnings Roll-Up — Template

> **Emitted to** `{slug}-management/rollup/learnings-rollup.md` on every Mode 5 (Set Governance) pass.
> **What it answers:** *"what have the teams in this set learned about how to build, and is any of it worth making everyone's rule?"*
> Source: the **method learning** change class (`../generators/l3-change-detection.md`). Assembly: `../generators/cross-workspace-rollup.md`. Presented for decision by AI-ADLC / AI-POLC intake digests.
> Built at (design mechanisms R6 + R7, closing gap V8).

---

## What this file is, and what it is emphatically not

It is a **register of observations with proposed scopes**. Each row says: a team recorded a learning, here is where it appears to belong, and here is whether anyone has decided anything about it.

It is **not** a promotion queue that drains itself. Nothing in this file promotes anything. A learning becomes a rule only when a person decides it should, in Layer 2, through the normal intake ceremony of the package that owns the target — and that decision is recorded as a decision (a router advises; conditional re-entry belongs to a watchdog layer, not to an engine acting on a count).

**It is also not a drift register.** A learning is not a violation. These rows carry no `driftId`, never appear in `drift-rollup.md`, and never make the `aidlc/` tree a governed surface (`INV-L3-041`).

---

```markdown
# Learnings Roll-Up — {projectId}

**Generated:** {ISO-date} · **Engine:** AI-GCE v{version} · **Mode:** 5 (Set Governance)
**Members read:** {n} of {N}   ← a stale or unreadable member is listed below, never silently dropped
**Assumed v2 contract version:** {aidlc-v2-output-contract@YYYY-MM-DD}

## Observed Learnings

| # | Learning (heading + first line) | Teams | Occurrences | First seen | Scope (proposed) | Promotion state | Promoted to |
|---|--------------------------------|-------|:-----------:|-----------|------------------|-----------------|-------------|
| L-001 | `## Testing Posture` — "contract tests run before integration tests" | TEAM-billing, TEAM-orders | 2 | 2026-08-14 | seam-level | **candidate** | — |
| L-002 | `## Code Style` — "prefer explicit nulls in DTOs" | TEAM-billing | 1 | 2026-09-02 | team-local | observed | — |
| L-003 | `## Security` — "rotate service tokens at 15 min" | TEAM-billing, TEAM-orders, TEAM-search | 3 | 2026-07-30 | program-level | **promoted** | canonical `rules/security-rules.md` (2026-09-01, decided by {name}) |

## Coverage — what this pass could and could not read

| Member | Method-learning read | Note |
|--------|----------------------|------|
| TEAM-billing | ✅ read | 4 dated entries, 1 new |
| TEAM-orders | ✅ read | 2 dated entries, 0 new |
| TEAM-search | ⚠️ `format-unrecognised` | 0 entries recognised in a member active since 2026-06; v2 append format may have moved — verify against the assumed contract version |
| TEAM-platform | ⚠️ stale mirror | last refreshed 2026-09-01; counts below are last-known |
| TEAM-data | ➖ `not-applicable` | `buildProfile` is not `aidlc` — no memory tree to read |
```

---

## Field contract

| Field | Values | Rule |
|---|---|---|
| `#` | `L-NNN` | Assigned per set, stable across passes. A learning keeps its ID once issued — never renumbered, so a decision recorded against `L-001` stays findable. |
| `Learning` | heading + first line of the dated entry | Quoted, never paraphrased. The team's own words are the evidence; a summary is an interpretation and interpretations drift. |
| `Teams` | one or more `TEAM-*` slugs | The occurrence evidence. |
| `Occurrences` | integer | Distinct **members**, not distinct entries. One team writing the same thing three times is one occurrence — otherwise a single chatty team manufactures a promotion candidate. |
| `First seen` | ISO date | The earliest dated entry across members. |
| `scope` | `team-local` \| `context-level` \| `seam-level` \| `program-level` \| `org-level` | **Proposed**, never final. See the ladder below. |
| `promotionState` | `observed` \| `candidate` \| `promoted` \| `declined` | `candidate` is a *presentation* state, not an approval. `declined` is kept, with its reason — a learning rejected once should not be re-proposed every pass as though new. |
| `promotedTo` | target + date + who decided | Empty unless `promotionState: promoted`. A promotion with no recorded decider is a defect in this file, not a valid row. |

---

## The scope ladder (R7)

Scope answers *"who does this learning bind?"* — and therefore *"who has to read it?"* Routing by scope rather than broadcasting every learning to every team is a **cognitive-load** decision (the Team Topologies constraint TT-04): a guardrail set that grows with every team's every lesson stops being read, and an unread guardrail enforces nothing.

| Scope | Means | Routes to | Reaches |
|---|---|---|---|
| **team-local** | True for how this team works; no one else is affected | Stays in that team's own `memory/` | That team only |
| **context-level** | True for a bounded context — its domain, its language, its rules | The owning team's scoped rules + that context's glossary (the per-context glossary from the context registry) | The team(s) owning that context |
| **seam-level** | True about an interface between contexts | Contract-registry policy for that contract | The producer and **only the consumers the registry lists** |
| **program-level** | True for everyone building this program | Canonical Layer-2 guardrail → every member via `sync-guardrails.yml` | All members |
| **org-level** | True beyond this program | v2's `org.md` — **outside PDLC** | Recorded as a hand-off, not applied |

**`org-level` is a hand-off, not a write.** `memory/org.md` is on the frozen contract's never-write list (§2, §5) — v2 supplies org-level defaults and writing there would collide with framework territory. An org-level learning is recorded here with `promotedTo: hand-off to org owner ({name}, {date})` and PDLC does nothing further. Recording it as promoted while never writing it would be a lie the file tells its next reader.

**Scope is proposed by the roll-up and confirmed by the human.** The proposal is mechanical — which headings, which contexts, how many teams — and it is frequently wrong in an interesting way: a learning that looks `team-local` because one team wrote it may be `program-level` because the other teams have the same problem and have not noticed. That is the judgement the digest step exists to apply, and it is why the proposal is never binding.

---

## Promotion (R7 +)

### The ≥ 2-member rule makes a candidate, never a promotion

A learning recorded by **two or more members** is flagged `candidate`. That is the entire mechanical effect. It changes how the row is *presented* — it appears in the ADLC or POLC intake digest for a decision — and nothing else.

**Two members agreeing is evidence, not a verdict.** They may have hit the same problem, or copied each other, or both be wrong in the same way. Promoting on a count would make the guardrail set a majority vote among the teams the guardrails exist to constrain.

### What a promotion requires

1. **A recorded human decision** — who, when, and on what evidence. A `promoted` row with no decider is invalid.
2. **A named durable home** (R8) — see below. "Everyone agrees this is good practice" is not a destination.
3. **The owning package's normal ceremony** — the decision is taken inside AI-ADLC's or AI-POLC's existing intake digest, with its normal Conform / Amend / Waive vocabulary. **No separate approval queue.** A second queue is a second thing to forget to look at, and the first symptom of that is a learning register that grows and is never read.

### Durability = enforcement (R8)

A promoted learning must land in one of exactly three places, all in Layer 2:

| Durable home | Use when | Enforced by |
|---|---|---|
| **Canonical rule** (`rules/`) | The learning binds how everyone builds | `sync-guardrails.yml` push + `GOV-TT-011` freshness |
| **Contract policy** (registry) | The learning binds an interface | `GOV-TT-008` contract-compatibility |
| **Spine entry** (`Decision_Log`) | The learning is a decision rather than a rule | The spine's own append-only record |

**Leaving it in v2's memory is not a durable home**, and this is the point of the whole mechanism. A team's `memory/` file is a harvest source: PDLC does not own it, does not control its format, cannot guarantee an entry survives a v2 upgrade, and is explicitly excluded from detecting its loss. A learning that matters becomes something the system **enforces** — and where the enforcement is automated, the promoted rule gets a paired sensor, verified as actually wired (frozen contract §7a Clause 3, `../common/sensor-wiring-verification.md`). A rule with a sensor nobody imported is inert, and inert is the failure mode this whole file is trying to escape.

---

## Output validation

- [ ] One row per distinct learning, ID stable across passes, team's own wording quoted
- [ ] `Occurrences` counts distinct **members**, not entries
- [ ] Every member appears in the coverage table — read, stale, `format-unrecognised`, or `not-applicable`; never silently absent
- [ ] `candidate` reflects ≥ 2 members and nothing more; no row is promoted by count
- [ ] Every `promoted` row names a durable home, a decider, and a date
- [ ] `org-level` rows are recorded as hand-offs — `memory/org.md` is never written
- [ ] No row carries a `driftId`; nothing here appears in `drift-rollup.md`
- [ ] `declined` rows retain their reason and are not re-proposed as new

---

*Generated by AI-GCE · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
