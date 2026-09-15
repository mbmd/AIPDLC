<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Flow: Workspace Topology Selection (Config Gate Q4 — Opt-In / Profile-Gated Default)

## Purpose

Decide whether DWG generates ONE workspace (today's default) or **N per-team workspaces** (multi-workspace), and — when multi — whether the physical layout is a monorepo-of-workspaces (subfolder) or separate repos (polyrepo). This flow owns the **Config Gate Q4** logic and its **justification gate**.

**When:** During the Config Gate (after Q1–Q3, before mode execution). Q4 is **offered only when the architecture justifies it** — otherwise it is a silent no-op and the default single workspace is used.

**Design principle (default-safe — DWG Law 4):** for `programProfile: single-team`, the default is unchanged (single monorepo workspace) — nothing changes for existing users, and multi-workspace generation activates only when the user explicitly chooses it at Q4. For `programProfile: multi-team` (X6, 2026-09-07), once the justification gate below holds, Q4's default flips to **(b) per-team, pre-selected** — the profile has already answered "would a per-team split help," so Q4 becomes a confirm/opt-out rather than an open choice. Either way, Q4 only ever appears when the justification gate holds; the profile changes the *default inside* an already-justified Q4, never whether Q4 is offered.

> **Granularity is ALWAYS team-level — never per service.** A team owns 1..N services / bounded contexts; they all stay together as modules inside that team's ONE workspace (the existing services-as-modules enrichment applies *within* each team workspace, unchanged). DWG splits **up to team level, never at service granularity.**

---

## Justification Gate — When Is Q4 Offered?

Offer Q4 **only when ALL** of the following hold:

1. **ADLC is a present peer input** (an Architecture Package exists — `adlc-state.md` detected), AND
2. **Stage-5 decomposition** (`Q-DEC-02` in the AP) ∈ {service-oriented, microservices, hybrid} — NOT a modular monolith, AND
3. **≥ 2 TEAMS with ownership data** — NOT ≥ 2 services. Team count comes from the ownership source (below).

If any condition fails → **do NOT ask Q4**; silently use the single workspace (default). This mirrors the Stage-5 "skip" no-op pattern — no prompt, no noise.

### Where team-ownership data comes from (in priority order)

| # | Source | Signal read | Split basis |
|:-:|--------|-------------|-------------|
| 1 | **`team-topologies` extension active** (AI-ADLC) | `context-registry.md` (formerly `team-context-registry.md`) + `team-topology-map.md` — the `TEAM-*` roster + team→BC/SVC assignment | One workspace per **stream-aligned team** (authoritative) |
| 2 | **Team-ownership data present** (no topology extension) | MS-01 "Owning Team" / `CODEOWNERS` / DDD-08 team-per-context | One workspace per **team** derived from that mapping |
| 3 | **AI-POLC team roster** | `polc-state.md` → Planning Artifacts → Team Roster (`TEAM-*`) + epics' `Owning Team` | Corroborates the team set for slicing |
| — | **None of the above, OR one team owns everything, OR modular monolith** | — | **Single workspace, silent no-op. NEVER a per-service split.** |

---

## The Question (when offered)

```
Q4: Workspace topology?

  (a) Single workspace / monorepo              ← DEFAULT for `single-team` (today's behavior)
  (b) Per-team workspaces (multi-workspace / polyrepo)   ← PRE-SELECTED for `multi-team`
  (c) Hybrid (monorepo core + extracted team workspaces)

  Recommendation:
    • `programProfile: multi-team` → per-team is RECOMMENDED AND PRE-SELECTED. Opting for (a)
      instead requires a one-line justification, recorded alongside `workspaceTopologySource: default`.
    • `single-team` + team-topologies extension ACTIVE → strongly recommend (b), not pre-selected:
      one workspace per stream-aligned team from the Team Topology Map.
    • `single-team` + team-ownership data present (no extension) → offer (b) from that data, not pre-selected.

  Sub-question (only if (b) or (c)):
    Physical layout?
      • subfolder — monorepo-of-workspaces (one repo, N workspace folders)
      • polyrepo  — separate repos (one repo per team workspace)
```

- **On (a) Single** → record `workspaceTopology: single`; proceed exactly as today. Phase-3 multi-workspace generation does not run. For `multi-team`, this also requires the one-line opt-out justification and is logged in the Architecture/Workspace decision trail.
- **On (b) Per-team** → record `workspaceTopology: per-team` + the chosen `physicalLayout`; hand to multi-workspace generation (`mapping/team-workspace-partitioning.md` + the L2 control-plane flow).
- **On (c) Hybrid** → record `workspaceTopology: hybrid` + `physicalLayout`; generate the monorepo core + extract the team workspaces that justify isolation.

---

## Recorded Metadata

Written to `.governance/workspace-manifest.yaml` (per-member manifest) and surfaced in the Layer-2 workspace-set manifest when multi:

```yaml
workspaceTopology: {single | per-team | hybrid}
workspaceTopologySource: {default | chosen}   # default = programProfile: multi-team pre-selected (b); chosen = single-team's open question was answered explicitly
physicalLayout: {subfolder | polyrepo}   # only meaningful when workspaceTopology ≠ single
```

---

## Rules

1. **Default-safe for `single-team`.** No Q4 answer other than (a), or Q4 not offered at all → identical to today's single-workspace output.
2. **Team-granular only.** The split boundary is the **team**. Never split per service. A team's multiple services stay as modules inside its one workspace.
3. **Justified only.** Q4 appears only when ADLC is present, decomposition is service-oriented/microservices/hybrid, AND ≥ 2 teams have ownership data. This gate is unchanged by.
4. **Structural, not build-method.** Q4 chooses workspace isolation, not how code is built. It is independent of `buildProfile` (the governance signal) and of the two-axis `output = f(peer inputs, platform targets)` model.
5. **Graceful fallback.** With the `team-topologies` extension absent, fall back to CODEOWNERS / MS-01 / DDD-08 ownership data; with none, single workspace.
6. **Profile changes the default, never the gate (X6).** `programProfile: multi-team` pre-selects (b) once Rule 3's gate already holds; it never causes Q4 to be offered when the gate would otherwise skip it, and it never applies (b) without the user seeing and confirming (or explicitly opting out of) the question.

---

## Downstream

- **Multi-workspace generation** (Phase 3): `mapping/team-workspace-partitioning.md` partitions the tri-input (AP + PBP + UXP) by `TEAM-*`; `baseline/workspace-set-manifest-generation.md` builds the L2 authoritative index; `mapping/contract-registry-generation.md` + `mapping/team-charter-generation.md` complete the set.
- **Governance** (Phase 4): AI-GCE reads the set-manifest for cross-workspace GOV-TT roll-up.

See `TEAM_TOPOLOGY_WORKSPACES_DESIGN.md` §4.1 for the full design rationale.
