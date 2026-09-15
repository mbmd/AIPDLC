<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under the Apache License, Version 2.0. See LICENSE. Attribution required - see NOTICE. -->
# PDLC (Product Development Life Cycle) — Migration Catalogue (Artifact Feature Migrations)

> **What this is.** The list of *output-feature improvements* the family upgrade agent (`UPG__` (Family Upgrade)) can retrofit into an existing `pdlc-ws/` workspace. When a PDLC package gains a new output feature, the feature is added here so workspaces created by an earlier version can be brought up to the current feature set without re-running the workflows.
>
> **Who reads it.** The `UPG__` family upgrade agent (`family-upgrade-agent.md`). Installed once per workspace (create-if-absent) by whichever PDLC package the user installs.
>
> **Design principle — detect by inspecting the artifact, not by trusting a version number.** Every migration carries a **Detection** check that inspects the actual `pdlc-ws/` files. A migration is "pending" only if detection finds artifacts lacking the feature. This makes every migration **idempotent** and independent of any manifest or version stamp.
>
> **AI-agnostic.** Every transform is expressed as plain markdown edits any assistant can perform on any platform.

---

## How the upgrade agent uses this file

For each **installed** package (detected by the presence of `.aiflc/pdlc/ai-{code}-rules/`), the agent:
1. Reads migrations whose **Applies to** includes that package.
2. Runs each migration's **Detection** against that package's `pdlc-ws/` artifacts.
3. Collects pending migrations (detection found artifacts lacking the feature) into a per-package list.
4. Presents the list and asks the user to **Apply** or **Skip** — per package.
5. For applied migrations: performs the **Transform**, honoring `ownership` (see table below).
6. Logs a governance entry and moves to the next package.

---

## Migration index

| ID | Feature | Applies to | Status |
|----|---------|-----------|:------:|
| **M1** | Clickable reference links | all 9 packages | Active |
| **M2** | Visual pairing (table + Mermaid diagram) | packages with framework tables (PILC, ADLC, POLC, PPM) | Active |
| **M3** | AI-LENS `aiFeature` tag support | ILC, PILC, POLC, UXD, ADLC, DWG | Active |
| **M4** | AI-LENS `data-schema/` AI fields | all 8 lens-aware packages (ILC, PILC, POLC, UXD, ADLC, DWG, GCE, TGE) | Active |
| **M5** | Companion placement correction (GCE/TGE → Layer 3) | DWG, GCE, TGE | Active |
| **M6** | Automation-LENS `automationFeature` tag support | ILC, PILC, POLC, UXD, ADLC, DWG | Active |
| **M7** | Automation-LENS `data-schema/` automation fields + `Lens_Status.md` | all 8 lens-aware packages (ILC, PILC, POLC, UXD, ADLC, DWG, GCE, TGE) | Active |
| **M8** | Agentic intersection-facet support (derived `agenticProfile`) | co-tagged features in ILC, PILC, POLC, UXD, ADLC, DWG | Active |
| **M9** | Workspace HTML publishing (browsable shadow site) | whole workspace (tool-level) | Active |
| **M10** | Build-method migration (bring a workspace to another build method's output shape) | DWG, GCE, TGE | Active |
| **M11** | Team-topology workspace-set (single → per-team multi-workspace, opt-in) | ADLC, POLC, UXD, DWG, GCE | Active |
| **M12** | Project-parameter back-fill (`programProfile` / `programType` / `gatePolicy` / `handoffMode`) | PILC, POLC, ADLC, DWG (+ ILC, UXD, FLO for `handoffMode`) | Active |
| **M13** | Context registry for every project (`context-registry.md`, `BC-*` always minted) | ADLC, POLC, UXD, DWG | Active |

### Ownership handling (applies to every migration)

All transforms are **additive** — wrap existing code text in a link, add an anchor before a row, or insert a diagram after a table. Never rewrite or remove content.

| Ownership class | Migration behavior |
|-----------------|--------------------|
| tool-managed / `generated` | Apply directly |
| living / team-adopted / `hybrid` | Preview diff and confirm — additive edits preserve all custom content; `<!-- custom -->` regions untouched |
| user-locked / `user` | Skip and report |

---

## M1 — Clickable reference links

**Feature.** Codes defined in another generated file are written as relative markdown links (see `common/reference-linking.md`). In preview they render as clean clickable text; clicking opens the defining file.

**Applies to.** Every `pdlc-ws/` artifact that mentions a code defined elsewhere — project folders, idea register, management framework registers, architecture decisions.

**Detection (is it pending?).** Find **bare** code tokens (not already inside a `[…](…)` link) matching PDLC code patterns AND whose definition file exists:
- `IDEA-\d+` → `pdlc-ws/ideas/{NNN}-{slug}/idea.md`
- `PRJ-[A-Z]+-\d{4}-\d+` → `pdlc-ws/projects/PRJ-{ABBREV}-{slug}/`
- `ADR-\d+` → `pdlc-ws/projects/*/architecture/decisions/ADR-{NNN}.md`
- `CR-[A-Z]+-\d{4}-\d+` → change register
- If bare tokens with existing definition targets are found → **M1 is pending**.

**Transform.**
1. For each register this package owns, ensure every defined row carries a portable anchor (`<a id="code-id"></a>`). Add missing anchors; never duplicate.
2. Replace each detected bare code with a relative link to its definition, computing the relative path from the editing file to the target per `OUTPUT_AND_STATE_CONTRACT.md` layout.
3. Leave codes without a definition file as plain text; note in the run report.

**Idempotency.** Already-linked codes and existing anchors are detected and left untouched.

---

## M2 — Visual pairing (table + Mermaid diagram)

**Feature.** Framework artifacts pair their authoritative table with a Mermaid diagram beneath it. Table stays authoritative (machine-parseable); diagram is the human view. Diagram type: `flowchart` for hierarchy/sequence/process; `quadrantChart` for two-axis scored matrices.

**Applies to.** Framework artifacts with authoritative tables: PIP (PILC), Architecture Package / ADR log (ADLC), Backlog (POLC), Portfolio (PPM).

**Detection (is it pending?).** Find files with an authoritative table that have no accompanying ` ```mermaid ` block following it → **M2 is pending**.

**Transform.** Insert a `mermaid` fenced block immediately after the table, choosing the correct diagram type per the artifact. Populate nodes from table rows using existing labels/`{placeholder}`s. Obey `evidence-or-abstain` — no fabricated data.

**Idempotency.** Artifacts already having a paired Mermaid block are detected and skipped.

---

## M3 — AI-LENS `aiFeature` tag support

**Feature.** Artifacts produced by AI-LENS-aware packages carry `aiFeature` front-matter tags (per `AI_LENS_PROTOCOL.md` §4) so AI features are threaded across the lifecycle and discoverable by `DAT__`.

**Applies to.** Packages that produce artifacts which can be AI-tagged: AI-ILC (Idea Life Cycle) (Idea Brief), AI-PILC (Project Initiation Life Cycle) (PIP + Decision_Log), AI-POLC (Product Ownership Life Cycle) (epics/stories), AI-UXD (UX Design) (UXP interaction designs), AI-ADLC (Architecture Design Life Cycle) (ADRs + component designs), AI-DWG (Workspace Generator) (generated workspace + `.ai-lens/manifest.json`).

**Detection (is it pending?).** Check whether the workspace's `management_framework/Decision_Log.md` contains an AI-LENS mode row (any row with "AI-LENS" or "AI Lens mode" in the Decision column). If no such row exists AND the project has AI features (any `aiFeature: true` front-matter in `backlog/epics/` or a `.ai-lens/manifest.json`), the mode record was never formally captured → **M3 is pending** for PILC. For POLC: check `backlog/epics/*.md` for epics with AI-related content but missing `aiFeature` front-matter → pending. For DWG: check whether `.ai-lens/manifest.json` exists in the generated workspace → if absent and AI features exist upstream → pending.

**Transform.**
1. **PILC:** Append an AI-LENS mode `Decision_Log` row (ask user for the mode choice: No-AI / AI-Powered + sub-modes). ID format: `PILC-{ABBREV}-D-{N}`.
2. **POLC:** For each epic/story identified as AI-relevant, add `aiFeature: true` + `aiSubMode` + `aiCapability` + `aiFeatureId: AIF-{NNN}` to front-matter (confirm each with user). Add `## AI Acceptance Criteria` section.
3. **DWG:** Generate `.ai-lens/manifest.json` with the couriered context from the tagged artifacts.
4. **ILC/UXD/ADLC:** Add front-matter tags to relevant artifacts where missing.

**Idempotency.** Artifacts already carrying `aiFeature: true` with a valid `aiFeatureId` are skipped. Decision_Log rows are append-only (never edit existing).

---

## M4 — AI-LENS `data-schema/` AI fields

**Feature.** Each package's `data-schema/` includes an `aiLens` sub-object so AI-DFE's (Data Fabric Engine) existing `DAT__` (data operations) can gather the AI-feature thread into the traceability JSON (per `AI_LENS_PROTOCOL.md` §6.2).

**Applies to.** All 8 lens-aware packages: AI-ILC, AI-PILC, AI-POLC, AI-UXD, AI-ADLC, AI-DWG, AI-GCE (Governance & Compliance Engine), AI-TGE (Test Governance Engine).

**Detection (is it pending?).** For each installed package, read `{pkg}-data.schema.json` and check for the presence of an `"aiLens"` key in `data.properties`. If absent → **M4 is pending** for that package.

**Transform.** Add the `aiLens` sub-object to `data.properties` in the schema JSON, matching the fields defined in `AI_LENS_PROTOCOL.md` §6.2 for that package. Also append the AI-LENS extraction rules to `SOURCE_MAP.md`.

**Idempotency.** If `"aiLens"` already exists in the schema, skip. Check for key presence, not content equality (allows forward-compatible field additions).

---

## M5 — Companion placement correction (GCE/TGE → Layer 3)

**Feature.** AI-GCE and AI-TGE are Layer-3 (Execute) companions — they belong in the AI-DWG-generated project workspace (`{slug}-workspace/`), not the Layer-2 design workspace. This migration detects workspaces where they were co-installed for use in Layer 2 (the legacy `full` install model) and offers to convert them to the correct two-workspace topology.

**Applies to.** Any `pdlc-ws/` workspace that has AI-GCE or AI-TGE **installed for use** alongside the design chain in a Layer-2 design workspace (i.e., the orchestrator routes `_GCE_`/`_TGE_` and the `packages[]` manifest list contains `ai-gce`/`ai-tge`).

**Detection (is it pending?).**
1. Check `pdlc-ws/.ai-family-manifest.json`: does `packages[]` contain `ai-gce` or `ai-tge`?
2. Check the deployed orchestrator: does it contain `_GCE_` or `_TGE_` activation rows?
3. If BOTH conditions are true AND the workspace also contains design-chain packages (ai-dwg, ai-adlc, ai-polc, ai-uxd, ai-pilc, ai-ilc) → this is a Layer-2 workspace with companions installed for use → **M5 is pending**.
4. If the workspace is standalone (only gce+tge, no design chain) or if GCE/TGE are in `provisioningSource[]` with `role: provisioning-source` → NOT pending (already correct).

**Transform.**
1. **Convert to provisioning source:** move `ai-gce` and `ai-tge` from `packages[]` to `provisioningSource[]` in the manifest (add `role: provisioning-source`).
2. **Strip routing rows from the orchestrator:** remove `_GCE_`/`_TGE_` activation rows + detection/path-map rows matching `ai-(gce|tge)-rules` from the deployed orchestrator. Insert the "Layer-3 companions staged inert" note (marker-guarded `AIFLC-COMPANION-NOTE`).
3. **Inform about provisioning:** display guidance: "AI-GCE and AI-TGE are now staged as provisioning sources. When you next run `_DWG_` (or re-run DWG in reconciliation mode), answer Q3 = Yes to provision them into your project workspace. Or install the `governance` bundle directly into an existing project repo."
4. **Non-destructive on existing outputs:** never delete or move any `.governance/`, `.governance/hooks/`, or `.tge/` content the user already generated. Those are the team's outputs. This migration only adjusts the **package presence + routing**, not any derived governance artifacts.

**Idempotency.** If `packages[]` does not contain `ai-gce`/`ai-tge` (already in `provisioningSource[]` or absent), migration is not pending. If the orchestrator already lacks the companion rows, skip step 2.

**Ownership handling.** The manifest is `[gen]` (apply directly). The orchestrator is `[hyb]` (preview + confirm before stripping rows). User's `.governance/` content is never touched (`[user]` — skip).

---

## M6 — Automation-LENS `automationFeature` tag support

**Feature.** Artifacts produced by Automation-LENS-aware packages carry `automationFeature` front-matter tags (per `AUTOMATION_LENS_PROTOCOL.md` §4) so automated features are threaded across the lifecycle and discoverable by `DAT__`.

**Applies to.** Packages that produce artifacts which can be automation-tagged: AI-ILC (Idea Brief), AI-PILC (PIP + Decision_Log), AI-POLC (epics/stories), AI-UXD (UXP control designs), AI-ADLC (ADRs + component designs), AI-DWG (generated workspace + `.automation-lens/manifest.json`).

**Detection (is it pending?).** Check whether the workspace's `management_framework/Lens_Status.md` contains an Automation row (or, legacy, a `Decision_Log` row with "Automation Lens" / "Automation mode" in the Decision column). If no automation-mode record exists AND the project has automation features (any `automationFeature: true` front-matter in `backlog/epics/` or a `.automation-lens/manifest.json`), the mode was never formally captured → **M6 is pending** for PILC. For POLC: check `backlog/epics/*.md` for epics with automation-related content but missing `automationFeature` front-matter → pending. For DWG: check whether `.automation-lens/manifest.json` exists in the generated workspace → if absent and automation features exist upstream → pending.

**Transform.**
1. **PILC:** Append an Automation-LENS mode `Decision_Log` row (ask user: Manual / Automated + sub-modes) AND upsert the `Lens_Status.md` Automation row (dual-write per `LENS_STATUS_MECHANISM.md`). ID format: `PILC-{ABBREV}-D-{N}`.
2. **POLC:** For each epic/story identified as automation-relevant, add `automationFeature: true` + `automationMode` + `automationPattern` + `automationTrigger` + `automationFeatureId: AUTO-{NNN}` to front-matter (confirm each with user). Add `## Automation Acceptance Criteria` section + intent-level `requires`/`provides`.
3. **DWG:** Generate `.automation-lens/manifest.json` (incl. the guards block) with the couriered context from the tagged artifacts.
4. **ILC/UXD/ADLC:** Add front-matter tags to relevant artifacts where missing.

**Idempotency.** Artifacts already carrying `automationFeature: true` with a valid `automationFeatureId` are skipped. Decision_Log rows are append-only; `Lens_Status.md` rows are upserted (one per lens).

**Ownership handling.** Decision_Log + Lens_Status are `[gen]`/`[hyb]` spine files (append/upsert, preview on hybrid). Epic/story front-matter is `[hyb]` (preview + confirm). User-locked artifacts are skipped.

---

## M7 — Automation-LENS `data-schema/` automation fields + `Lens_Status.md`

**Feature.** Each package's `data-schema/` includes an `automationLens` sub-object so AI-DFE's existing `DAT__` can gather the automation-feature thread into the traceability JSON (per `AUTOMATION_LENS_PROTOCOL.md` §6.2). Additionally, the workspace spine gains `management_framework/Lens_Status.md` — the live current-mode SSOT for all lenses (per `LENS_STATUS_MECHANISM.md`).

**Applies to.** All 8 lens-aware packages: AI-ILC, AI-PILC, AI-POLC, AI-UXD, AI-ADLC, AI-DWG, AI-GCE, AI-TGE. The `Lens_Status.md` part applies once per workspace (spine-level).

**Detection (is it pending?).**
1. For each installed package, read `{pkg}-data.schema.json` and check for an `"automationLens"` key in `data.properties`. If absent → **M7 is pending** for that package.
2. Check `management_framework/` for `Lens_Status.md`. If absent AND any lens mode row exists in `Decision_Log` → the live SSOT was never created → **M7 (Lens_Status part) is pending**.

**Transform.**
1. Add the `automationLens` sub-object to `data.properties` in the schema JSON, matching the fields defined in `AUTOMATION_LENS_PROTOCOL.md` §6.2 for that package. Append the Automation-LENS extraction rules to `SOURCE_MAP.md`.
2. If `Lens_Status.md` is absent: create it (per `LENS_STATUS_MECHANISM.md` §3 template) and seed it from the latest lens-mode rows in `Decision_Log` (one row per lens found — AI-LENS and/or Automation). Also update the AI-PILC `SOURCE_MAP.md` mode-extraction rule to read `Lens_Status.md` rather than scanning `Decision_Log`.

**Idempotency.** If `"automationLens"` already exists in the schema, skip (key-presence check, forward-compatible). If `Lens_Status.md` already exists, do not overwrite — reconcile only if a mode row is missing.

**Ownership handling.** Schema + SOURCE_MAP are `[gen]` (apply directly). `Lens_Status.md` is `[hyb]` (create-if-absent; never overwrite existing state).

---

## M8 — Agentic intersection-facet support (derived `agenticProfile`)

**Feature.** A feature that both *reasons with a model* (AI Lens) **and** *acts across multiple steps on its own* (Automation Lens) is an **autonomous agent** — the intersection of the two lenses (NOT a third lens). Such a feature carries a **derived** `agenticProfile: true` marker and gains agentic guidance across the chain: an opportunity scan (POLC), agent architecture (ADLC), agent-interaction UX (UXD), agent-framework provisioning (DWG), and agentic checks in the existing governance/quality agents. The marker is a shadow of the two lens tags — it carries **no** `agenticFeatureId` and dissolves automatically if either lens tag drops below threshold.

**Applies to.** Co-tagged features in the lens-aware packages: AI-ILC (Idea Brief posture), AI-PILC (agent feasibility), AI-POLC (opportunity scan + agentic acceptance criteria), AI-UXD (agent-interaction design), AI-ADLC (agent architecture), AI-DWG (agent-framework provisioning + manifest block).

**Detection (is it pending?).**
- **POLC:** a feature in `backlog/epics/*.md` carries **both** `aiFeature: true` (`aiSubMode` ∈ {augmented, native}) **and** `automationFeature: true` (`automationMode` ∈ {attended, unattended}) but lacks the derived `agenticProfile: true` marker → **M8 is pending** for POLC.
- **DWG:** a feature entry in `.ai-lens/manifest.json` / `.automation-lens/manifest.json` qualifies as agentic (both tags at threshold) but the entry lacks the `agentic` block → pending.

**Transform.**
1. **POLC:** for each co-tagged feature at threshold, confirm with the user, then stamp `agenticProfile: true` (derived shadow — never an `agenticFeatureId`) and add an `## Agentic Acceptance Criteria` section (autonomy scope · tool inventory at intent level · task-completion definition · escalation path). Combinations below threshold are opt-in only, never auto-stamped.
2. **DWG:** augment **both** manifests with the derived `agentic` block for qualifying features (tool registry + permissions, loop termination + cost ceiling, reasoning-trace requirement, kill-switch reuse, memory) — no new manifest is created.
3. **ADLC / UXD:** where an architecture or interaction design exists for a co-tagged feature, the agentic facet guidance becomes available (additive — the agent-framework architecture + agent-interaction UX). No rewrite of existing lens content.

**Idempotency.** Features already carrying `agenticProfile: true` with both lens ids present are skipped. The marker is **derived**, never authored where both tags are not present; it dissolves automatically if either tag is later removed. Check for both-tags-at-threshold + marker consistency; skip if consistent.

**Ownership handling.** Epic/story front-matter + acceptance criteria are `[hyb]` (preview + confirm). Manifests are `[gen]` (apply directly). User-locked artifacts are skipped. The derived marker is never stamped where the two lens tags are not both present at threshold.

---

## M9 — Workspace HTML publishing (browsable shadow site)

**Feature.** The workspace can be published to a browsable, self-contained HTML **shadow** — one page per `.md` (diagrams, tables, and cross-links intact) plus a grouped landing page in reading order — via the `AIFLC-HtmlExport` tool and the `HTM__` trigger. The HTML is a read-only shadow; the `.md` files stay the single source of truth (SSOT-Shadow, INV-L4-011). This migration makes a workspace built before the feature existed aware of it and bootstraps the shadow + config idempotently.

**Applies to.** The **workspace as a whole** (tool-level, not package-specific) — available once any PDLC package is installed. Presented once per workspace, not per package.

**Detection (is it pending?).** Inspect the workspace root:
- Is `.publish/pdlc-html/index.html` absent AND `.publish/pdlc.config.yaml` absent?
- AND does the workspace contain publishable `pdlc-ws/` artifacts (any in-scope `.md`)?
- If both conditions hold → the publishing shadow was never initialized → **M9 is pending**.
- If either the shadow or the config already exists → NOT pending (already initialized; `HTM__` refreshes it on demand).

**Transform.** Non-destructive and one-directional (`.md → .html` only — never writes `.md`):
1. Confirm the `AIFLC-HtmlExport` tool is present under `tools/extensions/` (shipped via `EXTENSIONS_MANIFEST.md`). If absent, report and skip.
2. Run `HTM__` (equivalently `python tools/extensions/AIFLC-HtmlExport/publish.py pdlc-ws`) to bootstrap `.publish/pdlc.config.yaml` with family-correct defaults and build the shadow + landing page.
3. Report the page count and output location. Do not modify any `.md`.

**Idempotency.** `HTM__` is fully idempotent — every run rebuilds the shadow from the current Markdown. Once the config/shadow exist, detection reports not-pending, so re-running the migration is a safe no-op (beyond an optional refresh).

**Ownership handling.** The shadow (`.publish/pdlc-html/`) is `[gen]` — tool-owned and disposable, apply directly. `.publish/pdlc.config.yaml` is `[hyb]` — create-if-absent, never overwrite user edits. No `pdlc-ws/` `.md` source is ever touched (SSOT-Shadow).

---

## M10 — Build-method migration (bring a workspace to another build method's output shape)

**Feature.** A workspace generated under one build method can be brought to another build method's output shape without re-running the design chain.

**Applies to.** AI-DWG (emits or stamps the surfaces), AI-GCE (re-derives enforcement), AI-TGE (re-targets its coverage check).

**Detection — is it pending?** Compare the build-method value recorded in `.governance/workspace-manifest.yaml` against the surfaces actually present on disk:
- Value is `aidlc` but no `aidlc/spaces/*/memory/` directory exists → **pending**
- Value is `spec-driven-speckit` but no `.specify/memory/constitution.md` exists → **pending**
- Value is `freestyle` or `manual` but a build-method surface is present without an obsolescence stamp → **pending**
- Field is absent entirely → this is a pre-field legacy workspace; ask the team for the value, then re-evaluate

**Transform.** Run AI-DWG in reconciliation mode, confirm the build method at the Config Gate (per §16 Decision 2), emit the target surface, stamp the superseded one, bump the baseline version, and regenerate the manifest. Then run AI-GCE re-derivation to switch enforcement format, preserving custom rules.

**Idempotency.** Detection compares recorded value against files present, so a completed migration reports not-pending. Re-running is a safe no-op.

**Ownership handling.** The manifest and bootstrap record are generated — apply directly. The behavioural-rules files and the constitution are hybrid — preview and confirm, because the team and v2's learning loop both write there. Spec folders and source code are user-owned — never touched.

---

## M11 — Team-topology workspace-set (single → per-team multi-workspace, opt-in)

**Feature.** A project designed with the AI-ADLC `team-topologies` extension (a `TEAM-*`/`SVC-*` identity riding alongside the always-minted `BC-*` in `context-registry.md`, formerly `team-context-registry.md`) can be regenerated as a **per-team workspace set** — a Layer-2 control plane (`{slug}-management/`: set-manifest + authoritative contract registry + roll-up) plus N clean Layer-3 per-team workspaces (`{slug}-workspaces/{team}/`), instead of one monorepo workspace. **Fully opt-in and default-safe:** a workspace stays single unless the team explicitly chooses per-team at AI-DWG Config Gate Q4. The split is **team-granular, never per-service.**

**Applies to.** AI-ADLC (mints the identity), AI-POLC (first-class `Owning Team`/`Bounded Context` epic fields), AI-UXD (BC-*/TEAM-* tags), AI-DWG (emits the set), AI-GCE (cross-workspace GOV-TT roll-up).

**Detection — is it pending?** Only relevant when the upgrade is *wanted* (opt-in, never forced):
- The AP has `team-topologies` active + ≥2 teams in `context-registry.md`, AND the workspace is still a single monorepo (`.governance/workspace-manifest.yaml` has no `setMembership` and no sibling `{slug}-management/`), AND the team requests per-team topology → **pending (offered, not auto-applied)**.
- No `team-topologies` identity, or one team owns everything, or the team keeps the single workspace → **not pending** (single workspace is a valid, supported end state).
- Epic files carry `Owning Team`/`Bounded Context` as old free-text "Context-Aware Notes" rather than first-class fields → sub-migration: promote to first-class fields (POLC template alignment) before slicing.

**Transform.** Run AI-DWG in reconciliation mode, answer Config Gate Q4 = per-team (or hybrid) + physical layout (subfolder/polyrepo); DWG partitions the tri-input by `TEAM-*` (`mapping/team-workspace-partitioning.md`), generates each L3 workspace (existing single-workspace shape, scoped) + `TEAM_CHARTER.md` + team-scoped relevance map + read-only pinned contracts, and builds the L2 control plane (set-manifest + authoritative contract registry + roll-up scaffold + set-context-map). AI-GCE then derives the set-level rules (GOV-TT-008/009/010) and the cross-workspace roll-up.

**Idempotency.** Detection compares the topology recorded in the manifest (`workspaceTopology` + presence of `setMembership`/`{slug}-management/`) against what exists on disk, so a completed migration reports not-pending. Re-running is a safe no-op. Reverting to single is a separate, explicit choice (not auto-applied).

**Ownership handling.** The set-manifest, authoritative contract registry, per-member manifests, and `TEAM_CHARTER.md` are generated — apply directly. Canonical `rules/` are byte-identical across members (guardrail-sync); team-specific `<!-- custom -->` rules are hybrid — preserved. Source code and spec folders are user-owned — never touched. Design-system tokens + accessibility baseline are shared across all members (never carved up per team).

---

## M12 — Project-parameter back-fill (`programProfile` / `programType` / `gatePolicy` / `handoffMode`)

**Feature.** A pre-existing project's state file predates the shared project-parameter intake (`contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md`) and lacks `Program Profile` / `Program Type` / `Gate Policy` / `Handoff Mode` fields. Back-fill them so downstream reads (profile-gated conversions, gate-policy behaviour, program-type-mode defaults, FLO's hand-off execution) find a value instead of an absent field. *(`handoffMode` added 2026-09-08,.)*

**Applies to.** AI-PILC (`pilc-state.md`), AI-POLC (`polc-state.md`, PILC-absent projects), AI-ADLC (`adlc-state.md`), AI-DWG (projects the back-filled `programProfile`/`programType`/`gatePolicy` into both manifests on next reconciliation — `handoffMode` is **not** projected, it is a Layer-2 concern); for `handoffMode` additionally AI-ILC (`ilc-state.md`), AI-UXD (`uxd-state.md`), and AI-FLO (`flo-state.md` project block).

**Detection — is it pending?** The originator state file (`pilc-state.md` or `polc-state.md`) lacks the `Program Profile` key entirely → **pending**. Key present (even if `single-team`, the explicit default) → **not pending** — a completed migration reports not-pending, the same idempotency test as every other migration in this catalogue.

**Transform.** Default `programProfile: single-team` / `programType: build` / `gatePolicy: full`, **unless** `adlc-state.md` shows the `team-topologies` extension enabled with ≥ 2 teams recorded in `context-registry.md` — in that case propose `programProfile: multi-team` (with `Program Profile Source: derived`) for the user to confirm, following the same propose-not-apply rule as the live Stage-5 derivation (Step 8d). Record `Program Profile Source: declared` if the back-fill instead finds an unambiguous prior signal (e.g. `Scale: multi-team` already recorded in `polc-state.md`'s Context Factors); otherwise `derived` or leave unset per the confirmation outcome.

**Transform (`handoffMode`).** Default `handoffMode: manual` — always, with no derivation and no proposal: an election to let FLO run hand-offs is a user direction that must be made, never inferred from a pre-existing project. Write the mirror row as `Handoff Mode: manual` and, if the project spine has no `handoffMode` decision row, leave the spine untouched (absence resolves to `manual`; the first package the user runs next will still not re-ask, because the mirror is now present).

**Idempotency.** Re-run is a no-op once the four fields are present — detection is presence-based, not version-based. A single-team, manual-mode fixture back-fills to the explicit defaults and produces no other output change.

**Ownership handling.** The four fields are generated (state-file marker fields) — apply directly, no `<!-- custom -->` preservation concern. Never overwrites a field the user or an earlier session already set.

---

## M13 — Context registry for every project (`context-registry.md`, `BC-*` always minted)

**Feature.** (2026-09-07) made the context registry a **core, ALWAYS** artifact (design conversion X3) — every project gets a `context-registry.md` with at least one `BC-*` row minted from its container/context boundaries at Stage 5, regardless of `programProfile` or team data. Before this, the registry (then named `team-context-registry.md`) existed only for projects that opted into the `team-topologies` extension. This is what makes AI-ADLC's context map real for **every** project (design C1), not only multi-team ones.

**Applies to.** AI-ADLC (mints `BC-*` at container-design; strategic design — `decomposition/ddd-strategic.md` — populates §3/§4 when 2+ contexts exist), AI-POLC (`Bounded Context` epic field reads it unconditionally), AI-UXD (`BC-*` tag on flows/journeys/wireframes reads it unconditionally X9), AI-DWG (module→workspace and relevance-map joins prefer it over name-matching whenever it exists).

**Detection — is it pending?**
- The project has an Architecture Package (`adlc-state.md` exists) but no `context-registry.md` and no legacy `team-context-registry.md` → **pending**.
- The project has `team-context-registry.md` (the pre name, feature-gated) but not yet `context-registry.md` → **pending** (rename + backfill, not a fresh mint).
- `context-registry.md` already exists → **not pending**.

**Transform.**
1. If a legacy `team-context-registry.md` exists: copy its `TEAM-*`/`BC-*`/`SVC-*` rows forward into `context-registry.md` verbatim (rename, not regenerate) — the identity is already correct, only the filename and the "opt-in" framing change.
2. Otherwise: derive `BC-*` candidates from the AP's container/context diagram (Stage 5 output), one row per confirmed context (same discipline as the live Step 8a — confirm with the architect, do not silently mint), and write `context-registry.md` with those rows. No `TEAM-*`/`SVC-*` rows are invented — those stay absent unless team data or the `microservices` extension already exists.
3. Leave §3 (Context Relationships) and §4 (Per-Context Glossary) as "N/A — single bounded context" unless the migrated/derived registry holds 2+ `BC-*` rows or `programProfile: multi-team` — in that case, offer (propose, never auto-apply) to run `decomposition/ddd-strategic.md` retroactively.
4. Downstream readers (POLC epics, UXD tags, DWG joins) switch to reading `context-registry.md`; the legacy filename, if present, is left in place as a redirect stub for one release (not deleted by this migration).

**Idempotency.** Detection is presence-based (`context-registry.md` exists on disk) — re-running once present is a no-op. A single-team, single-context project back-fills to exactly one `BC-*` row and produces no other output change; a project that already had `team-topologies` active back-fills its rows unchanged (rename only).

**Ownership handling.** `context-registry.md` is a generated artifact (`ownership: generated`) — apply directly, no `<!-- custom -->` preservation concern. The migration never removes the legacy `team-context-registry.md` file itself (that removal is a separate, later cleanup once the corpus-wide reference sweep — confirms zero live readers of the old name).

---

## Adding a future migration

1. Add a row to the **Migration index** and a full section (Feature · Applies to · Detection · Transform · Idempotency · Ownership handling).
2. Detection MUST inspect the artifact — never rely solely on a version number.
3. Transform MUST be idempotent and expressed as platform-neutral markdown edits.
4. No change to `UPG__` itself is needed — the agent reads this catalogue at run time.

---

*PDLC Migration Catalogue · read by the `UPG__` family upgrade agent · Author: Maheri*
