<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Flow: Build the Layer-2 Workspace-Set Control Plane

## Purpose

Orchestrate the construction of the **Layer-2 control plane** for a multi-workspace generation and the generation of the **N Layer-3 per-team workspaces** below it. This flow is the L2→L3 hinge: it produces the two clearly separated things the owner asked for — a control plane the architects/owners keep in the design workspace, and a set of clean, consistent per-team dev workspaces pushed down.

**When:** During Mode-1 Full Generation (and Mode-2 delta) when `workspaceTopology ∈ {per-team, hybrid}` (Config Gate Q4). SKIP for `single` — the existing single-workspace flow runs unchanged.

**Design principle (owner's two requirements):** (1) **maximum management from Layer 2** — the set-manifest, authoritative contract registry, and roll-up all live in the L2 control plane; (2) **very clear, consistent Layer-3 workspaces** — each L3 workspace is today's proven single-workspace shape, scoped to one team, self-contained, no orchestration clutter.

> **Layer discipline (LAYERED_TOPOLOGY §1.1):** L2 generates the L3 workspaces + pushes guardrails/contracts down + reads L3 status down for control; L3 never reaches up. No orchestration/registry/roll-up artifact ever lives inside an L3 workspace.

---

## MANDATORY: Stage Sub-Role — Team Topology Architect + Workspace Architect

Team Topology Architect (`#persona-subrole-team-topology-architect`) layered with Workspace Architect. ADDS a dimension — does NOT replace the primary DevOps/Platform Engineer role.

---

## The Two Layers This Flow Produces

### (1) Layer-2 control plane — `{project_root}/{slug}-management/` (stays with architects/owners)

```
{project_root}/{slug}-management/                 ← LAYER 2 — control plane
├── workspace-set-manifest.yaml                   ← baseline/workspace-set-manifest-generation.md
├── contracts/                                    ← mapping/contract-registry-generation.md (AUTHORITATIVE)
│   ├── registry.yaml
│   └── {svc}/ openapi.yaml · asyncapi.yaml · events/*.schema.json
├── team-topology-map.md                          ← from AI-ADLC (copied in)
├── WORKSPACE_SET_CONTEXT_MAP.md                  ← human single-pane index across all L3 workspaces
├── members/                                       ← POLYREPO ONLY — local mirror of
│   │                                                 every separate-repo member; empty/absent for subfolder sets
│   ├── .gitkeep                                   ← tracked; the clone contents themselves are git-ignored
│   └── {team}/                                    ← one clone per polyrepo member; refreshed by CI (see below)
└── rollup/                                        ← scaffold; AI-GCE Mode 5 populates (read L3 down)
    ├── compliance-rollup.md · drift-rollup.md · contract-conformance.md
```

### (2) Layer-3 per-team workspaces — `{project_root}/{slug}-workspaces/{team}/` (pushed down, clean)

```
{project_root}/{slug}-workspaces/{team}/           ← LAYER 3 — one clean workspace per team
├── TEAM_CHARTER.md      ← mapping/team-charter-generation.md
├── rules/               ← canonical guardrails (IDENTICAL across teams) + this team's scoped rules
│   └── relevance-map.md (team-scoped)
├── backlog/             ← this team's epics/stories (sliced by TEAM-*)
├── ux/                  ← this team's flows/screens (sliced by BC-*/TEAM-*; design-system + a11y SHARED)
├── architecture/        ← this team's slice of the AP
├── src/                 ← this team's 1..N services/contexts as modules
├── contracts/           ← READ-ONLY pinned copy (produced + consumed)
├── CODEOWNERS           ← this team only
└── .governance/workspace-manifest.yaml            ← the existing per-member manifest (+ setMembership back-pointer)
```

**Elegant reuse:** each L3 workspace is *exactly today's single-workspace output*, scoped to one team's slice. Multi-workspace = "run the existing generator N times (scoped by the partition) + build the L2 control plane above them." No rewrite of the core generator — a partition step in front + an L2 set-assembly step after.

---

## Execution Sequence

1. **Partition** the tri-input by team — `mapping/team-workspace-partitioning.md` (team-granular; deterministic join on `TEAM-*` when the registry is present).
2. **Generate each L3 workspace** — run the existing `flows/full-generation.md` once per team member, scoped to that team's slice. Produces today's single-workspace shape + `TEAM_CHARTER.md` (`mapping/team-charter-generation.md`) + team-scoped `relevance-map.md` + the per-member manifest with a `setMembership` back-pointer.
3. **Build the L2 authoritative contract registry** — `mapping/contract-registry-generation.md` (registry in L2; read-only pinned copies pushed into each L3 `contracts/`).
4. **Build the L2 set-manifest** — `baseline/workspace-set-manifest-generation.md` (authoritative index of all members).
5. **Copy the Team Topology Map** into the control plane + **generate `WORKSPACE_SET_CONTEXT_MAP.md`** (the human single-pane index across the set).
6. **Scaffold `rollup/`** — empty compliance/drift/contract-conformance files that AI-GCE Mode 5 populates by reading each L3 workspace *down*.
7. **Establish guardrail distribution** — `reconciliation/guardrail-sync.md` seeds the canonical guardrail set as the single L2 source; every L3 `rules/` is generated FROM it (byte-identical), version-stamped.
8. **Set up the member mirror — polyrepo only (R1).** Scaffold `members/` (tracked `.gitkeep`, git-ignored clone contents) and generate the CI job template (`refresh-members.yml`, see §Member Mirror below). Skip entirely when `physicalLayout: subfolder` — a subfolder member is already local; there is nothing to mirror.
9. **Generate `sync-guardrails.yml` — both layouts (R4).** The CI job that makes step 7's distribution actually run on every canonical-rules commit, and that writes the per-member `guardrailVersion` stamp the Layer-3 freshness gate (`GOV-TT-011`) reads. See §Guardrail Sync as CI below.

---

## Member Mirror — Polyrepo Only (R1)

**Closes design gap V1 (polyrepo read/push was declared, never mechanised).** When `physicalLayout: polyrepo`, every consumer that reads a member "down" (AI-GCE's set generators, AI-DFE's gather, AI-TGE's manifest resolution) needs a **local path**, not a git URL — that local path is `mirrorPath` (`baseline/workspace-set-manifest-generation.md` Rule 7), and this section is what keeps it fresh.

**`refresh-members.yml` (CI job template, generated into the control plane's CI config for the platform in use):**
1. For each `polyrepo` member in `workspace-set-manifest.yaml`, clone-or-fetch its `workspace` URL into `{slug}-management/members/{team}/`.
2. **Depth:** shallow clone is sufficient for a guardrail push (`reconciliation/guardrail-sync.md`); a full-history clone is only needed when change detection needs co-change signal (AI-GCE's `l3-change-detection.md`, informed by 's baseline-from-code signals). Depth is configurable per member in the manifest; default shallow.
3. **Runs before every read-down and every guardrail push** — never let a consumer read a mirror the CI job hasn't touched since the member's last real commit.
4. **Credentials:** use the CI platform's standard secret mechanism (repo secrets / OIDC / deploy keys, per platform). **Never store credentials in the manifest** — `workspace-set-manifest.yaml` carries only the URL.
5. **On failure to reach a member:** do not fail the whole job — record "mirror stale for {team} — last refreshed {ISO timestamp}" so every consumer sees the same staleness fact (loud degradation, INV-L2-021) rather than each consumer discovering it independently.

**Subfolder sets need none of this** — `mirrorPath` already equals the local `workspace` path, so a subfolder set's behavior is completely unchanged by this section.

---

## Guardrail Sync as CI — `sync-guardrails.yml` (R4)

**Closes design gap V4 (guardrail sync was detect-and-flag — nothing triggered it and nothing blocked on it).** The second CI job generated into the control plane, beside `refresh-members.yml`. Where the mirror job keeps Layer 2's *view of* the members fresh, this job keeps the members' *guardrails* fresh — the same loop in the opposite direction.

**Generated for both layouts**, unlike the mirror job. A subfolder set has no mirror to refresh but still has canonical guardrails to push, so `sync-guardrails.yml` is emitted whenever `workspaceTopology ∈ {per-team, hybrid}` regardless of `physicalLayout`.

1. **Trigger:** every commit touching the canonical `{slug}-management/rules/`. Not a schedule and not a manual step — the whole point of `GOV-TT-011` blocking a stale member at session start is that the stale window is a CI run, not however long it takes someone to remember.
2. **Depends on `refresh-members.yml`** in polyrepo mode — never push into a mirror the refresh job has not touched, or the push-back races the member's own commits.
3. **Runs `reconciliation/guardrail-sync.md`** — recompute the canonical `guardrailVersion`, re-push the canonical portion per member, preserve customisations, write each member's `.governance/guardrail-stamp.yaml`. Under `buildProfile: aidlc` it also re-derives seeded memory sections (`buildmethod/aidlc/memory-reconciliation.md`).
4. **Never fails the whole job on one unreachable member** — the others must still receive their guardrails. The unreachable member is recorded against its already-stale mirror, with a timestamp (loud degradation, `INV-L2-021`), exactly as the mirror job does.
5. **Reports per member:** `synced` / `already-current` / `unreachable` / `seeded-section-diverged: {n}`. AI-GCE's Mode 5 reads the resulting stamps; it does not read this job's log.

> **The two jobs are deliberately separate, not one job with two halves.** They fail for different reasons and must be retried independently: a mirror refresh fails on network or credentials, a guardrail sync fails on content. Collapsing them would mean a credential problem in one member's repo blocks the guardrail push to every other member — which is the outcome `GOV-TT-011` then reports as *staleness*, blaming the wrong thing at the wrong layer.

---

## Modes

- **Mode 1 — Full Generation:** build the L2 control plane + generate the N L3 workspaces (full sequence above).
- **Mode 2 — Delta Reconciliation:** when a team boundary or contract changes, re-scope + re-baseline only the affected L3 workspaces; regenerate the L2 set-manifest + registry; re-run guardrail-sync for changed guardrails.
- **Mode 3 — Brownfield:** register existing repos as L3 members under a newly-built L2 control plane (no forced relocation; detect-and-adapt per existing DWG brownfield rules).

---

## Rules

1. **Two layers, cleanly separated.** Management artifacts (set-manifest, authoritative registry, roll-up, set-context-map) live in `{slug}-management/` (L2). Dev workspaces live in `{slug}-workspaces/{team}/` (L3). Never mix.
2. **L3 uniformity by construction.** Every L3 workspace has the identical single-workspace shape; canonical `rules/` are byte-identical across teams; team-specific rules layer on top.
3. **Team-granular.** One L3 workspace per team; a team's 1..N services stay as modules within.
4. **One-way boundary.** L2 pushes down + reads down; L3 never reaches up. No management artifact inside an L3 workspace.
5. **Opt-in, default-safe.** Runs only on Q4 `per-team`/`hybrid`. `single` → this flow does not run; today's behavior is unchanged.
6. **Members never push up (design §19.3 decision 4).** The mirror is a read-down mechanism only — a member's own CI never writes into `{slug}-management/`; the refresh job pulls from the member's repo, it never receives a push from one.

---

## Output Validation

- [ ] `{slug}-management/` control plane built (set-manifest + authoritative contracts/registry.yaml + team-topology-map + WORKSPACE_SET_CONTEXT_MAP + rollup/ scaffold)
- [ ] N L3 per-team workspaces generated, each = single-workspace shape + TEAM_CHARTER + team-scoped relevance-map + read-only contracts/ + per-member manifest with setMembership
- [ ] Canonical `rules/` byte-identical across all L3 workspaces (guardrail-sync seeded)
- [ ] No management/roll-up/registry artifact inside any L3 workspace
- [ ] Shared design-system tokens + a11y baseline present in every L3 workspace (not carved up)
- [ ] Single-workspace path unaffected when Q4 = single
- [ ] Polyrepo only: `members/` scaffolded + `refresh-members.yml` generated; every member's `mirrorPath` resolves to a local clone; an unreachable member is reported stale with a timestamp, never silently skipped
- [ ] Subfolder-only sets show zero behavioral change from this section (no `members/` mirror needed)
- [ ] `sync-guardrails.yml` generated for **both** layouts; triggered by canonical `rules/` commits; depends on `refresh-members.yml` in polyrepo mode
- [ ] Every member carries `.governance/guardrail-stamp.yaml` after a sync; `{slug}-management/guardrail-manifest.yaml` carries the canonical version
- [ ] One unreachable member never blocks the guardrail push to the others

---

*Generated by AI-DWG · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
