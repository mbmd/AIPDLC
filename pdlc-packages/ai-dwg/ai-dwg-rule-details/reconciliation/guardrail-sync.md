<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Reconciliation: Guardrail Sync — Spread Canonical Guardrails to Every L3 Workspace

## Purpose

Keep the guardrails / leads / guidelines **identical across every Layer-3 per-team workspace** in a multi-workspace set, and re-propagate them from a single Layer-2 canonical source whenever they change. This is the **downward half** of the governance-circulation loop (design §5.1): the L2 control plane holds the master guardrail set; every L3 workspace's `rules/` is generated FROM it, byte-identical; changes re-push to all members via the set-manifest.

**Output:** each member's `{slug}-workspaces/{team}/rules/` (canonical portion) + a version stamp; drift flagged in the L2 roll-up.

**Condition:** Runs when `workspaceTopology ∈ {per-team, hybrid}` (Config Gate Q4). For `single`, ordinary re-baseline applies (one workspace, nothing to spread).

**Cluster:** Multi-workspace reconciliation (Layer-2 → Layer-3 push). Mode-2 per-member pass.

> **Mode-transparent (Q-D6):** the same logic runs whether the set is `subfolder` (iterate member folders directly) or `polyrepo` (write into the mirror clone, then push per member repo — R1). The set-manifest's `mirrorPath` field is the single discovery contract in both layouts; only the extra push-back step is polyrepo-specific.

---

## MANDATORY: Stage Sub-Role — Workspace Architect + Automation Engineer

Workspace Architect (guardrail structure) layered with Automation Engineer (deterministic, idempotent per-member propagation). ADDS a dimension — does NOT replace the primary role.

### Behavioral Shifts
- One canonical source of guardrails in L2 → every L3 `rules/` is a faithful copy (anti-drift by construction).
- Re-propagation is idempotent and per-member: same input → same output; a member already current is a no-op.
- Never overwrite a team's own scoped rules (marked `<!-- custom -->` or in a team-scoped section) — canonical guardrails layer, they don't replace.

### Anti-Patterns
- Do NOT let two members drift onto different guardrail versions silently — stamp + flag.
- Do NOT branch the logic on physical layout beyond resolving each member's path/URL.
- Do NOT clobber team-specific rules when re-pushing the canonical set.

---

## The Downward Loop (design §5.1 ⬇)

1. **Single canonical source in L2.** The control plane holds the master guardrail set — the canonical `rules/`, standing directives / "leads", and guidelines.
2. **Generate every member FROM it.** During per-team generation, each L3 `rules/` canonical portion is produced from this one source → **byte-identical guardrails everywhere** (anti-drift layer 1).
3. **Re-propagate on change.** When a guardrail/lead/guideline changes in L2, a guardrail-sync pass re-pushes to every member — one pass across folders in subfolder mode; in polyrepo mode, **through the mirror** (R1): refresh `mirrorPath` first, apply the guardrail update in the local clone, then push the clone back to the member's origin repo — one push per member. The set-manifest's `mirrorPath` field drives the iteration in both layouts, so the logic reads identically; only the extra refresh-then-push-back round-trip is polyrepo-specific.
4. **Version stamp.** Each member's guardrails carry a `guardrailVersion`; the L2 roll-up flags any member left on a stale version (no silent divergence).

```
   L2 canonical guardrails ──generate/push──▶ every L3 rules/ (byte-identical)
        │                                            │
        └──── on change: re-push (per-member) ───────┘   version-stamp + stale-flag
```

> The **upward half** (GCE detect+report, AI-DFE digest, L2 packages refine) is design §5.1 ⬆ — implemented in Phase 4/5 (AI-GCE `l3-change-detection`, cross-workspace roll-up). This file owns only the downward spread.

---

## Transformation Rules

### Rule 1: Single Canonical Source
The master guardrail set lives once in the L2 control plane. Members never author canonical guardrails locally.

### Rule 2: Byte-Identical Canonical Portion
Every member's canonical `rules/` matches the L2 source exactly. Team-specific rules are a separate, additive layer (never replace canonical).

### Rule 3: Per-Member, Idempotent Re-Push
On change, iterate members via the set-manifest (through `mirrorPath` — R1) and re-push. A member already on the current version is a no-op. Subfolder writes directly to the local path; polyrepo writes into the mirror clone then pushes the clone back to the member's origin repo — same idempotency guarantee either way (a mirror already matching the canonical version pushes nothing).

### Rule 4: Version Stamp + Stale Flag
Stamp `guardrailVersion` per member; the L2 roll-up (`rollup/`) flags any member on a stale version. No silent divergence. **The stamp has a declared home and a declared bump rule** — see §“Where `guardrailVersion` actually lives” below; before this rule named a field with no storage, which made the freshness gate that reads it unimplementable.

### Rule 6: Sync Runs as a CI Job, Not on Someone Remembering (R4)
Guardrail sync is triggered by **every commit to the canonical Layer-2 `rules/`**, as a CI job (`sync-guardrails.yml`, generated into the control plane by `flows/workspace-set-control-plane.md`). It is not a manual step and not a session-start action. This is what makes the Layer-3 freshness gate (`GOV-TT-011`) fair to a developer: the stale window is the length of a CI run, so a member that *is* stale is stale because something failed, not because nobody got round to pushing.

### Rule 7: Re-Derive Seeded Memory Sections — Divergence Is a Finding, Not a Silent Preserve (R5)
Under `buildProfile: aidlc`, the sync also re-derives the **seeded** sections of each member's `aidlc/spaces/<space>/memory/project.md` and `team.md`. A seeded section that was hand-edited is **not** re-derived and **not** silently kept — it is reported as a named finding. v2-appended dated entries are never touched, and the `aidlc/` tree stays excluded from drift detection. Full procedure and the recognition rules: `../buildmethod/aidlc/memory-reconciliation.md`.

### Rule 5: Preserve Team Customizations
`<!-- custom -->` rows and team-scoped rule sections survive re-push (same non-destructive rule as ordinary re-baseline).

---

## Where `guardrailVersion` actually lives (closing an undeclared field)

Rule 4 has required a `guardrailVersion` stamp since this file was written, and the Layer-2 roll-up has flagged members on a stale one. **Neither said where the value is stored, how it is computed, or when it changes** — so the freshness gate that adds (`GOV-TT-011`) had nothing concrete to compare. It does now.

### The two values, and the two places they live

| Value | Home | Written by |
|---|---|---|
| **Canonical version** — the version of the Layer-2 master guardrail set | `{slug}-management/guardrail-manifest.yaml` → `guardrailVersion` | The CI job, on every commit to the canonical `rules/` |
| **Member version** — what this member last received | `{member}/.governance/guardrail-stamp.yaml` → `guardrailVersion` + `syncedOn` + `canonicalSource` | The sync, at the moment it finishes writing that member's `rules/` |

```yaml
# {member}/.governance/guardrail-stamp.yaml   — written by guardrail-sync, read by GOV-TT-011
guardrailVersion: "2026-09-08T11:04:22Z-a1b2c3d"   # canonical version this member currently carries
syncedOn: "2026-09-08T11:06:10Z"                    # when the push completed
canonicalSource: "{slug}-management/rules/"          # what it was synced from
assumedContractVersion: "aidlc-v2-output-contract@2026-09-08"   # only under buildProfile: aidlc
```

### How the version is computed — content hash, not a counter

`guardrailVersion` is `{ISO-8601 commit timestamp}-{short content hash of the canonical rules/ tree}`. A **content hash, not an incrementing counter**, for one reason that matters operationally: a counter has to be *maintained*, and the failure mode of a maintained counter is that someone edits a guardrail and forgets to bump it — at which point every member reports fresh while carrying different bytes, and the stale flag that exists to prevent exactly that becomes the thing hiding it. A content hash cannot be forgotten. It also makes the comparison honest in the other direction: a canonical commit that touches no rule content produces the same hash, so it does not mark every member stale for nothing.

**Only the canonical portion is hashed.** Team `<!-- custom -->` rules and team-scoped sections (Rule 5) are excluded from the hash, or every team customisation would show as a version difference — the stamp answers *“does this member carry the current canonical set?”*, not *“is this member's `rules/` byte-identical to Layer 2?”*, and those are different questions with different right answers.

### Bump rule

The version changes when, and only when, the **canonical** content changes. A member's own customisation never bumps it. A re-push that produces identical bytes is a no-op that does not rewrite `syncedOn` either — idempotence covers the stamp too, so a reader can tell a genuine re-sync from a CI job that ran and found nothing to do.

---

## The CI job — `sync-guardrails.yml` (R4)

Generated into the control plane beside `refresh-members.yml` by `flows/workspace-set-control-plane.md`. In outline:

1. **Trigger:** every commit to the canonical `{slug}-management/rules/` (and to the guardrail manifest itself).
2. **Compute** the new canonical `guardrailVersion` (content hash of the canonical portion) and write it to `guardrail-manifest.yaml`.
3. **Refresh the mirror first** — depends on `refresh-members.yml`; never push into a mirror the refresh job has not touched, or the push-back races the member's own commits.
4. **For each member:** re-push the canonical portion (Rule 2, Rule 3), preserving customisations (Rule 5), then write `.governance/guardrail-stamp.yaml`. Subfolder writes directly; polyrepo writes into the mirror clone and pushes the clone back.
5. **Under `buildProfile: aidlc`, additionally** re-derive the seeded memory sections (Rule 7 → `../buildmethod/aidlc/memory-reconciliation.md`) and collect its findings.
6. **Report** — per member: `synced` / `already-current` / `unreachable` / `seeded-section-diverged: {n}`. An unreachable member does not fail the job (other members must still get their guardrails); it is recorded against that member's already-stale mirror.

> **The job pushes; it never pulls a member's state upward.** Members never push up (`flows/workspace-set-control-plane.md` Rule 6) — this job runs *from* Layer 2 and writes *down*, which is the one sanctioned downward direction. The findings it collects in step 5 are reported into the Layer-2 run log, not written into any member.

---

## Edge Cases

| Situation | Response |
|-----------|----------|
| `workspaceTopology: single` | N/A — ordinary re-baseline; nothing to spread |
| A member is on a stale guardrail version | Re-push + clear the stale flag in the L2 roll-up |
| polyrepo member repo unreachable | The CI refresh job (`flows/workspace-set-control-plane.md` §Member Mirror) already reports "mirror stale for {team}"; guardrail-sync records the push itself as "unreachable — sync pending" against that same stale mirror; do not block other members |
| Team added a `<!-- custom -->` rule | Preserve it; re-push only the canonical portion |
| Canonical guardrail removed in L2 | Remove it from every member on the next sync (idempotent) |
| Member has no `.governance/guardrail-stamp.yaml` at all | The sync has never run there. Write the stamp; report `first-sync` for that member. `GOV-TT-011` reads a missing stamp as `unmeasurable: no-stamp`, never as fresh and never as a developer-blocking failure |
| A seeded `memory/` section was hand-edited (under `aidlc`) | Do NOT re-derive it and do NOT silently keep it — report `seeded section diverged, not refreshed` with the member, the heading, and the diverging line count (Rule 7) |
| Canonical `rules/` commit changes no rule content (whitespace, a comment) | Content hash is unchanged → no version bump → no member marked stale. A commit is not by itself a guardrail change |

---

## Output Validation

- [ ] Runs only when `workspaceTopology ∈ {per-team, hybrid}`
- [ ] Canonical `rules/` byte-identical across all members after a sync
- [ ] Each member stamped with `guardrailVersion`; stale members flagged in the L2 roll-up
- [ ] Re-push is per-member + idempotent; identical logic in subfolder + polyrepo, resolved through `mirrorPath` (only the mirror-then-push-back round-trip is polyrepo-specific)
- [ ] Team `<!-- custom -->` rules preserved
- [ ] Downward loop only — upward digest is AI-GCE/AI-DFE (Phase 4/5)
- [ ] `guardrailVersion` resolves to a real file on both sides (`{slug}-management/guardrail-manifest.yaml` and each member's `.governance/guardrail-stamp.yaml`) — never an undeclared field
- [ ] The version is a content hash of the **canonical portion only**; a team customisation never bumps it, and a no-content commit never marks members stale
- [ ] Sync is triggered by CI on every canonical `rules/` commit (`sync-guardrails.yml`), not by a manual step
- [ ] Under `aidlc`: seeded memory sections re-derived; a hand-edited seeded section is a **named finding**, never a silent preserve; dated appends untouched

---

*Generated by AI-DWG · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
