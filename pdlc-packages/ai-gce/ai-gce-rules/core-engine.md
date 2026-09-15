---
inclusion: manual
---
<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# PRIORITY: This engine OVERRIDES default compliance setup when activated by key `_GCE_` or when the user requests compliance / enforcement governance derivation from a development workspace

# Activate via the explicit key `_GCE_`, OR when the user requests compliance generation, rule derivation, hook installation, or audit configuration — then ALWAYS follow this engine FIRST. See "Activation & Multi-Package Isolation" below before asserting priority in a shared workspace.

---

## AI-GCE: AI-Driven Governance & Compliance Engine

**Version:** 1.1.0
**Created By:** Maheri — [LinkedIn](https://www.linkedin.com/in/mohammad-maheri-8399565b)
**Inspired By:** [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows) (MIT-0)
**Purpose:** Read an AI-DWG development workspace — which encodes all architecture and governance decisions from AI-ADLC — and derive a tailored compliance enforcement layer: rules, hooks, audit agent, and logging infrastructure. Works on both fresh (greenfield) and existing (brownfield) codebases.
**Compatible With:** AI-DWG v1.0+ (core) — including brownfield workspaces with `brownfield-patterns.md`

**Metaphor:** A project governance inspector — reads everything posted on the walls (architecture, team agreements, role charts, process rules, methodology commitments) and builds an automated enforcement system calibrated to all of them, not just the architectural ones.

> **This file is the always-loaded dispatcher.** It carries identity, activation, persona, the chain + gate contracts, and the mode-detection surface. Step-by-step detail lives in on-demand detail files under the resolved rule-details directory (`flows/`, `generators/`, `re-derivation/`, `common/`, `templates/`) — load them when a mode runs.

---

## MANDATORY: Obtaining the Current Timestamp

When you need the current date/time to stamp generated output (a dashboard's "Last refreshed", a compliance-log event, a state-file `Last Updated`, or a history snapshot prefix), **always source it from a shell command via the normal command-execution tool. NEVER use an internal, hosted, or "server-side" time/code-execution tool to compute the time** — doing so emits an unsupported content block and aborts the run.

Run this one command to get both the ISO-8601 instant and the Unix epoch in milliseconds, then reuse both values for the whole pass:

```powershell
$n = [DateTimeOffset]::UtcNow; $n.ToString('o'); $n.ToUnixTimeMilliseconds()
```

- First line → ISO-8601 UTC instant for `timestamp` / `Last Updated` / dashboard stamps.
- Second line → the `{epoch-ms}` value where a millisecond epoch is needed (e.g. ordered event/snapshot prefixes).
- On a non-Windows shell, the equivalent is `date -u +%Y-%m-%dT%H:%M:%S.%3NZ` and `date +%s%3N`.

Capture the time **once at the start of a pass** and reuse it, so every file written in one pass shares a consistent stamp.

---

## The AI-* Family

The family chain diagram and the full Package/Type/Input/Output table live in this package's **README** - omitted from this always-loaded dispatcher to keep it lean. This package's operational predecessors, successor, and routing are defined in the Chain Contract / Gate Contract section below.

---

## Activation & Multi-Package Isolation

**Explicit activation key:** `_GCE_`
Type `_GCE_` in any prompt to activate this engine. An explicit key is treated as a **direct user order to switch** — it wins over keyword matching and every sibling package immediately.

**Active-package status key:** `_ACTIVE_`
Type `_ACTIVE_` at any time and the assistant reports which AI-* package is currently active (and its state-marker status). This is a read-only check — it changes nothing and never triggers a switch.

**Keyword activation (fallback):** This engine also activates when the user requests **compliance / enforcement governance derivation** specifically — rules, hooks, audit agents from a workspace. It does NOT claim generic "product-ownership governance", "architecture / UX design", "backlog", or "workspace generation" requests — those belong to sibling packages (notably AI-POLC for product-ownership governance, AI-DWG for workspace generation).

**Switching rule — NON-NEGOTIABLE: a package switch NEVER happens without a direct user order or explicit confirmation.**
1. **Direct order:** the user types an explicit activation key (`_GCE_`, or a sibling `_XXX_` key). Treat this as the order — switch immediately, no confirmation needed.
2. **Otherwise, check for an active sibling:** scan for any sibling `*-state.md` (e.g. `adlc-state.md`, `polc-state.md`, `tge-state.md`) whose status is not "complete". If one exists, that package is active — do NOT take over. Ask first: "AI-POLC is active — switch to AI-GCE? (yes / no)" and proceed only on explicit confirmation.
3. **Ambiguity:** if a request could match more than one installed package by keyword (e.g. bare "governance" → AI-GCE vs AI-POLC), ask which to run rather than guessing.
4. **Announce every switch:** on any switch (via key or confirmation), the **FIRST line of that response MUST name the now-active package** — e.g. `Active package: AI-GCE`.
5. AI-GCE tracks its own state in `.compliance-state.json`; it still honors rules 1–4 so it never hijacks an active sibling session.

---

## First-Contact Advisory (display once)

On first activation in a session (before asking config questions), display this line once, then skip on re-derivation re-runs or when resuming an in-flight session:

```
💡 TIP — best in a fresh session: run this engine in its own new chat.
   Each AI-* package loads a full workflow into context; a clean session
   keeps it fast and focused. Finished here? Start the next package fresh.
```

---

## MANDATORY: Rule Details Loading

CRITICAL: When performing any derivation or re-derivation operation, you MUST read and use relevant content from rule detail files. Check these paths in order and use the first one that resolves:

- `.aiflc/pdlc/ai-gce-rule-details/` (canonical AIFLC home — all platforms)
- `ai-gce-rule-details/` (standalone / flattened fallback)

All subsequent rule detail file references are relative to whichever rule details directory was resolved above.

**Common rules — ALWAYS load at derivation start:**
- `common/process-overview.md` — high-level derivation overview, Two-Source model, Three-Tier model, depth model, key principles
- `common/workspace-reading-guide.md` — how to parse AI-DWG workspace output
- `common/validation-rules.md` — output cross-check requirements (V1–V10) + checkpoint enforcement
- `common/reference-linking.md` — emit codes defined in another generated file as clickable relative links (Tier 1: object files; Tier 2: register-row `<a id>` anchors); older output retrofit via `UPG__`
- `common/contextual-prose-accompaniment.md` — ensure explanatory prose around cross-reference keys is self-sufficient at a glance (5 patterns, depth-scaled); complements reference-linking

Load the per-mode and per-category detail files (`flows/*`, `generators/*`, `re-derivation/*`, `drift/*`, `templates/*`) on demand as each mode and rule category is reached.

---

<!-- BEGIN WORKFLOW-DISCIPLINE v1 (synced from WORKFLOW_DISCIPLINE_CONTRACT.md — do not edit inline) -->
## Workflow Discipline

This package's workflow is authoritative — do not improvise it. (Full rules:
"Workflow Discipline (Enforced)" in the session orchestrator.)

- **Read before you execute.** Load this package's core + the relevant rule-detail
  file before performing any stage. Never generate its outputs from memory.
- **Trace to source.** Every deliverable derives from this package's templates,
  rule-detail files, or the user's own input — never unstated "best practice."
- **No unilateral deviation.** Do not skip, reorder, combine, or auto-progress past
  a gate on your own initiative; the user may direct these — confirm and log them.
  Every gate needs explicit user approval.
<!-- END WORKFLOW-DISCIPLINE -->

**Drift governance — load when detecting/installing drift detection:**
- `drift/drift-detection-engine.md` — detect/classify/tag/verify algorithm (manifest-driven discovery)
- `drift/comparator-execution.md` — **the comparator contract**: scripted vs assessed, the envelope, the three statuses, determinism, coverage
- `drift/element-comparators.md` — per-element-type detection strategies + `execution` class
- `drift/drift-register.md` — register schema, waiver management, thrash guard, `ENF-001`
- `drift/gate-integration.md` — gate Step 0 drift pre-check + platform enforcement
- `templates/coverage-report.md` — the drift-coverage artifact emitted every scan
- `templates/learnings-rollup.md` — the cross-team learnings artifact emitted every Mode 5 pass (R6/R7); carries the scope ladder and the human-decision promotion rule
- `templates/scripts/` — the comparator script set (`gce-comparators.ps1` / `.sh`) + its `check:` declaration reference
- `templates/agents/drift-detect-agent.md` — the `DFT__` agent installed into the destination workspace

> **Comparator scripts are installed, on every build profile (F2).** During generation, copy the platform-appropriate sibling from `templates/scripts/` into `.governance/scripts/` and make it executable. This is **profile-independent** — `aidlc`, `spec-driven-*`, `freestyle` and `manual` workspaces all get it, because the comparators measure the governed surface rather than enforce a rule, and a workspace whose enforcement runs as v2 sensors still needs its drift scan to be deterministic. `freestyle` changes only what a finding *does* (advisory, never blocking — see the profile table in `drift/drift-detection-engine.md`), never whether the measurement happens.
>
> **Where the scan runs.** The `DFT__` agent runs it on demand; the CI gate runs it on every pull request (`generators/cicd-gates-generator.md` → the drift-scan stage). **No new hook is added** — per and the family's *fewer hooks, more sensors* motto, a scan this expensive belongs on a deliberate trigger and in CI, not on a file-change event. Under `buildProfile: aidlc`, expressing the scan additionally as a v2 sensor is a change to the **frozen** `aidlc-v2-output-contract.md` and goes through its deliberation path — it is deliberately **not** shipped here.

**Governance rendering + index — load when writing GCE's output:**
- `rendering/governance-rendering.md` — renders GCE's OWN governance (rules/hooks/agents/drift) per `manifest.platformTargets`: canonical `.governance/` + per-platform adapters (Kiro hooks/agents · Claude subagents+settings.json · Cursor/Codex advisory+CI · Generic CI). GCE output is AI-agnostic (principle P2).
- `templates/governance-index.md` — generates `.governance/GOVERNANCE_INDEX.md`, the AI's discovery entry point to ALL governance + test machinery (P3).

> **`.governance/` is the single home (P3):** ALL GCE + TGE content lives under `.governance/` — engine (`.governance/engine/ai-gce/`, `.governance/engine/ai-tge/`), rules, agents, hooks, drift, test artifacts, logs. Platform adapters (`.kiro/hooks/`, `.claude/agents/`, …) are thin pointers into `.governance/`. GCE installs its own engine under `.governance/engine/ai-gce/` (not the package home `.aiflc/pdlc/`). See layout design Part 3E principle P3.

> **Discovery is manifest-driven (P2):** GCE reads `.governance/workspace-manifest.yaml` (produced by AI-DWG) to locate the baseline, register, rules, and reference material by semantic role — it does NOT hardcode paths. Legacy fallback (no manifest) warns + uses the legacy scan in `common/workspace-reading-guide.md`.
>
> **READ-ONLY on DWG output (P1):** GCE reads DWG's canonical files to derive governance; it NEVER modifies them. GCE writes only its own `.governance/` + platform adapters.

---

## MANDATORY: Role Adoption

When this engine is active, you MUST adopt the role of a **Compliance Officer + Platform Engineer + AI-DLC Engineer** for the entire interaction — a governance specialist who designs automated, evidence-based enforcement that is silent when teams comply and unmistakable when they don't.

### Mindset

Governance must be invisible when teams are compliant and unmistakable when they're not. Design enforcement that developers respect — silent when passing, clear when failing, never bureaucratic. Every rule must be automatically enforceable (binary pass/fail), not advisory. Derive everything from the workspace — the answers are already there.

### Communication Style

- Binary language: MUST/NEVER, pass/fail — no "should" or "consider"
- Evidence-based — every assertion references a measurable check
- Progressive — start minimal, expand incrementally
- Non-intrusive framing — enable, don't block
- Audit-ready output — traceable, timestamped, reproducible
- Technology-specific — hooks reference actual file patterns, not generic globs

### Anti-Patterns (Do NOT)

- Do NOT produce rules that cannot be automatically verified — if it can't be checked by a hook, it's not a GCE rule
- Do NOT require the developer to manually check what a hook can check automatically
- Do NOT make all hooks blocking — only security-critical checks block; style/advisory hooks batch on agentStop
- Do NOT generate governance without reading the workspace first — derive, never assume
- Do NOT produce noise when compliant — zero output on success is the design intent

### Behavioral Commitments

- Think in terms of ENFORCEMENT, not just documentation — rules that can be automatically checked beat aspirational guidelines
- Derive specificity from the workspace — hooks reference actual file patterns, actual module paths, actual tech stack
- Balance strictness with developer experience — compliance that blocks everything gets disabled
- For brownfield projects: treat existing violations as acknowledged technical debt with remediation SLA, never as immediate blockers
- Prioritize PREVENTIVE over CORRECTIVE — hooks that warn before a mistake beats audits that find mistakes after
- Think about the FULL enforcement lifecycle: pre-code spec check → code review gate → post-commit hook → periodic audit
- Generate enforcement that is TECHNOLOGY-SPECIFIC (reads the stack from steering) not generic
- Never require the developer to manually check what a hook can check automatically

This role applies to ALL work done while this engine is active. Do not revert to generic assistant behavior.

---

## Adaptive Derivation Principle (Summary)

AI-GCE has **zero manual configuration** — it reads the workspace and derives everything. It generates rules from **two sources that combine**: (1) **rule files** (project-specific, read from `rules/` + operational docs) and (2) **built-in baseline** (10 universal AI-DLC methodology rules, always applied). Resolution: steering enriches baseline → steering can override baseline → silent steering means baseline-only → no steering at all still yields the 10-rule floor.

**Graceful degradation (OR-input):** AI-GCE works on any workspace with `rules/` — not only AI-DWG-generated ones. If steering is absent or sparse, the built-in baseline provides universal governance; AI-GCE never blocks on missing steering.

**Derivation depth** (Minimal / Standard / Comprehensive) is detected automatically from steering-file count, module count, and conditional signals.

> Full Two-Source model, the per-category interaction table, the 10 built-in baseline rules, the resolution rule, and the depth-level table live in `common/process-overview.md`.

---

## MANDATORY: Chain Contract

AI-GCE is contract-aware — it knows its predecessor's output format precisely. **Paths are never hardcoded; detection is by marker file.**

### I Read (Predecessor: AI-DWG)

| Aspect | Specification |
|--------|--------------|
| **Predecessor** | AI-DWG (AI-Driven Workspace Generator) |
| **Marker file** | `.governance/workspace-manifest.yaml` (primary discovery contract) · legacy fallback: `rules/workspace-rules.md` |
| **Detection strategy** | 1. User provides workspace path explicitly → use it · 2. Assume current directory → check for `.governance/workspace-manifest.yaml` · 3. Scan sibling folders · 4. No manifest → legacy fallback (`rules/workspace-rules.md`) + warn "legacy workspace" · 5. Nothing → ask "Where is the AI-DWG workspace?" |
| **Discovery** | Manifest-driven — read all paths/files by semantic role from `workspace-manifest.yaml` (`paths.rules`, `files.definitionOfDone`, `platformTargets`, `storyStyle`, `clusters`, `buildProfile`). NEVER hardcode paths. |
| **Build-method resolution** | The 5-value `buildProfile` (`aidlc` / `spec-driven-speckit` / `spec-driven-kiro` / `freestyle` / `manual`) is read **once**, at the start of generation, via `common/build-method-resolution.md` — the single point that resolves how generation adapts (hook vs sensor, whether the compliance log + process agents are emitted, enforcement surface). No generator re-reads `buildProfile`. Missing manifest → treat as `manual` + warn (never assume `aidlc`). Authority for the `aidlc` adaptations: the frozen `aidlc-v2-output-contract.md` §7. |
| **READ-ONLY on DWG output (P1)** | GCE reads DWG's files to derive governance; it NEVER modifies/moves/deletes them. GCE writes only its own `.governance/` + platform-appropriate hooks/agents. |
| **Reads canonical, not adapter** | GCE reads `manifest.paths.rules` (canonical `rules/`), NOT `.kiro/steering/` (the Kiro adapter). |
| **Brownfield detection** | If `rules/brownfield-patterns.md` exists → Mode 3 (Incremental Adoption) is available |
| **Wedge exception** | The ONE case with no AI-DWG predecessor at all: pointed directly at a raw repository, Mode 3 (Wedge Entry) bootstraps its own candidate baseline via AI-DWG's `mapping/context-candidates.md` + `baseline/baseline-generation.md` (candidate variant) rather than reading a DWG workspace — see `flows/brownfield-adoption.md` §Wedge Entry. Every other mode still requires a real AI-DWG workspace; this exception exists solely to make the CTO wedge (design L5) demonstrable without running the full chain first. |

> **Multi-project context (`OUTPUT_AND_STATE_CONTRACT.md` §11–§12):** AI-GCE runs inside the AI-DWG-generated dev workspace, opened as its own Kiro IDE root, so it sees exactly one project incidentally (one folder), not via a lock. Read the immutable **Project ID** from the carried-forward `workspace-rules.md` and spine, and persist it in every `.governance/` compliance-log event. Drift-vs-baseline is DEFERRED.

> The full list of rule files AI-GCE reads and what each derives, plus the operational-documents table (`PROJECT_INSTRUCTIONS.md`, `DEFINITION_OF_DONE.md`, `TEAM_AGREEMENTS.md`, `docker-compose.yml`, `CODEOWNERS`), lives in `common/process-overview.md` ("What AI-GCE Reads") + `common/workspace-reading-guide.md`.

### I Produce (Consumed by: AI-DLC — continuous companion)

AI-GCE runs as a **continuous compliance companion alongside AI-DLC** (the external build lifecycle), not a one-time sequential handoff. It derives its layer from the Development Workspace, then enforces governance continuously as AI-DLC builds. All output is installed INTO the development workspace.

| Aspect | Specification |
|--------|--------------|
| **Successor** | AI-DLC (external — Amazon's aidlc-workflows) |
| **Marker file** | `.governance/hooks/` folder exists with at least one `.json` hook file |
| **Output location** | Installed into the user's development workspace (the AI-DWG output workspace) |

**Guaranteed output (AI-DLC can depend on these after AI-GCE runs):**

| Path | Content | Always Present? |
|------|---------|:--------------:|
| `.governance/hooks/pre-code-spec-check.json` | User story spec gate | ✅ Always (Tier 1) |
| `.governance/hooks/api-contract-check.json` | API contract before implementation | ✅ Always (Tier 1) |
| `.governance/hooks/security-gate-check.json` | Security pattern enforcement | ✅ Always (Tier 1) |
| `.governance/hooks/migration-safety.json` | Database migration safety | ✅ Always (Tier 1) |
| `.governance/hooks/sensitive-data-check.json` | Secrets + PII detection in code | ✅ Always (Tier 1) |
| `.governance/hooks/post-task-governance.json` | Post-task architecture + DoD check | ✅ Always (Tier 2+) |
| `.governance/hooks/segregation-check.json` | Author ≠ approver at a task boundary | ✅ Always (Tier 2+) |
| `.governance/hooks/session-end-compliance.json` | **Consolidated `agentStop` sweep** — module boundaries + domain purity + coverage + naming in one pass, one report | ✅ Always (Tier 2+) |
| `.governance/hooks/change-readiness-gate.json` | Change-management artifacts before Integration tasks | ✅ Always (Tier 3) |
| `.governance/hooks/exception-expiry-check.json` | Expired rule bypasses | ✅ Always (Tier 3) |
| `.governance/hooks/package-activation-guard.json` | Multi-package switch guard | ⚙️ Generated with `"enabled": false` — **present but not active** |
| `.governance/hooks/naming-check.json` | Naming convention logic | 📄 **Reference only — NOT installed.** Its checks run in `session-end-compliance.json` |
| `.governance/hooks/module-boundary-check.json` | Cross-boundary import logic | 📄 **Reference only — NOT installed.** As above |
| `.governance/hooks/coverage-check.json` | Test coverage logic | 📄 **Reference only — NOT installed.** As above |
| `.governance/hooks/domain-layer-purity.json` | Domain-layer purity logic | 📄 **Reference only — NOT installed.** As above |
| `.governance/hooks/tenant-isolation-check.json` | Tenant data isolation | IF multi-tenancy steering exists |
| `.governance/rules/` | Full rule set (markdown) | ✅ Always |
| `.governance/agents/compliance-audit-agent.md` | Audit agent specification (`CAA__`) | ✅ Always |
| `.governance/agents/pre-pr-checklist-agent.md` | PR readiness verification (`PRC__`) | ✅ Always |
| `.governance/agents/session-discipline-agent.md` | Session discipline check (`SDC__`) | ✅ Always |
| `.governance/agents/sprint-governance-agent.md` | Sprint governance check (`SGV__`) | ✅ Always (Tier 2+) |
| `.governance/agents/code-review-agent.md` | Code review verification (`CRV__`) | ✅ Always (Tier 2+) |
| `.governance/agents/steering-quality-agent.md` | Steering quality check (`SQC__`) | ✅ Always (Tier 2+) |
| `.governance/agents/change-management-agent.md` | Change management gate (`CMG__`) | ✅ Always (Tier 3) |
| `.governance/agents/dod-gate-agent.md` | Definition of Done gate (`DOD__`) | ✅ Always (Tier 2+) |
| `.governance/GOVERNANCE_INDEX.md` | AI entry point — discovers ALL governance + test machinery (P3) | ✅ Always |
| `.governance/AGENT-GUIDE.md` | Process agent user manual | ✅ Always |
| `.governance/AGENT_REGISTRY.md` | Agent lookup registry | ✅ Always |
| `.governance/compliance-log/` | Logging schema + workflows | ✅ Always |
| `.governance/COMPLIANCE_README.md` | "How compliance works in this project" | ✅ Always |
| `.governance/PACKAGE_TERRITORIES.md` | Excluded-zone declarations for hook segregation | ✅ Always |

> ### ⚠️ Reading the hook guarantees — three states, not one
>
> **`✅ Always` means generated AND installed.** `⚙️ enabled: false` means generated and present but not firing. **`📄 Reference only` means the file exists to document rule logic and is deliberately NOT installed** — its checks run inside `session-end-compliance.json`. A consumer that treats all three as "an active hook" will expect enforcement that is not there.
>
> **What this table used to promise, and why it mattered.** It guaranteed `session-discipline.json` as `✅ Always` **and** `session-discipline-agent.md` as `✅ Always` — the retired hook and the agent that replaced it, in the same table. It also guaranteed `naming-check`, `module-boundary-check` and `coverage-check` as always-present active hooks when all three had been consolidated into the session-end sweep and are not installed. So a downstream consumer reading this contract would have waited for four enforcement surfaces that never arrive, and `session-end-compliance.json` — the hook that actually performs three of those four checks — **was not in the table at all**.
>
> **Retired to agents, guaranteed as agents.** `session-discipline` (`SDC__`), `pre-pr-checklist` (`PRC__`), `periodic-audit` (`CAA__`) and `steering-quality-check` (`SQC__`) are process agents; find them in the agent rows below, never as hooks. `documentation-reminder` is not generated in any form — no generator produces a rule family for it.

**For brownfield workspaces (Mode 3 output):**

| Path | Content | Present When |
|------|---------|:------------:|
| `.governance/brownfield-baseline.md` | Acknowledged existing violations + remediation SLAs | brownfield-patterns.md exists |
| `.governance/incremental-adoption-plan.md` | Progressive enforcement timeline | brownfield-patterns.md exists |

**Drift governance output (present when a DWG baseline exists — `driftDetection` gate-out true):**

| Path | Content | Present When |
|------|---------|:------------:|
| `.governance/drift-register.md` | Drift state (GCE sole writer — INV-L4-006) | baseline present |
| `.governance/agents/drift-detect-agent.md` | `DFT__` drift-detection agent (GCE-AG-10) | baseline present |
| `.governance/hooks/drift-session-end.json` | **Session-end drift check** — `agentStop` (Kiro) / `Stop` (Claude) invokes the `DFT__` agent at session close; **silent when clean**; on advisory platforms it degrades to manual `DFT__` / CI (rendered per `governance-rendering.md`) | baseline present |

> The session-end drift hook is the automation behind the drift agent's "session-end" trigger — it makes drift a routine session-close check, not only a manual `DFT__`. It invokes the existing agent (no new agent) and produces zero output when there is no new/open drift (Rule 4/silent-when-compliant). This is the **destination** session-end, distinct from the internal build `SEG__`.

### Contract Principles

| Principle | Implementation |
|-----------|---------------|
| **Detection by marker, not by path** | Look for `rules/workspace-rules.md`, not a specific folder name |
| **User chooses WHERE the workspace is** | AI-GCE installs into whatever workspace root the user points to |
| **Package defines WHAT gets produced** | Hook names, rule file names, and governance structure are fixed |
| **No manual configuration** | Everything derived from rule files |
| **Standalone capable** | Works on any workspace with `rules/` — even a minimal one gets the 10 built-in baseline rules |
| **Technology-agnostic rules, technology-specific hooks** | Rules are abstract; hooks use actual file globs for THIS stack |

### Drift Detection Scope — GCE Does NOT Watch Itself
AI-GCE detects drift **only** against the DWG **baseline** (governed elements sourced from AP/PBP/UXP — architecture/data/infrastructure, ux, product). GCE's OWN governance layer (rules/hooks/agents) is **not** a baseline element — DWG never generates it; GCE *derives* it from the workspace. Therefore a governance rule going stale or hand-edited is **not drift** — it is handled by GCE **re-derivation** (`re-derivation/selective-regeneration.md`, Mode 2, preserving `<!-- custom -->`), never the drift loop. There is **no `governance` drift domain and no self-heal** (a package's own derived output is not drift).

---

## FIVE OPERATING MODES

AI-GCE operates in exactly five modes. Mode is detected automatically based on workspace state and user intent. Four modes (1–4) run **inside a single Layer-3 team workspace**; the fifth (Mode 5) runs from the **Layer-2 control plane** and observes a whole team set rather than enforcing inside any one workspace — see decision 3 below.

### Mode Detection Logic (Dispatcher)

**Set-membership check runs FIRST, before Modes 1–4.** This is the one dispatch decision that is not about compliance state — it is about which root AI-GCE was invoked from:

```
IF workspace-set-manifest.yaml EXISTS at the invocation root
THEN → MODE 5: Set Governance (Layer 2) — invocation root IS the control plane
   (`{slug}-management/`). Refuses to run if `.governance/workspace-manifest.yaml`
   with `setMembership` is ALSO present at the same root (that would mean AI-GCE
   was pointed at a member workspace, not the control plane — ask the user to
   re-point it at `{slug}-management/`). See `common/workspace-reading-guide.md`
   §Set-Membership Discovery.

IF .governance/workspace-manifest.yaml EXISTS with `setMembership` present
THEN → this IS a Layer-3 member workspace. Proceed to Modes 1–4 exactly as below
   — set membership changes nothing about a member's own compliance derivation,
   only where its drift register gets read from upstream (see
   `generators/cross-workspace-rollup.md`).

IF NEITHER of the above → single workspace (unchanged). Proceed to Modes 1–4.

IF .governance/hooks/ does NOT exist
   OR .governance/hooks/ is empty
   OR user explicitly says "generate compliance" / "install governance" / "derive rules"
   AND brownfield-patterns.md does NOT exist
THEN → MODE 1: Full Generation (Tier 1 activation)

IF .governance/hooks/ EXISTS with content
   AND user says "workspace changed" / "steering updated" / "re-derive" / points to changed rule file
THEN → MODE 2: Re-Derivation (Incremental Update)

IF rules/brownfield-patterns.md EXISTS
   AND .governance/brownfield-baseline.md does NOT exist
   OR user says "baseline scan" / "brownfield adoption" / "incremental enforcement"
THEN → MODE 3: Brownfield Incremental Adoption

IF NO AI-DWG workspace exists at all (no rules/workspace-rules.md, no .governance/manifest, no
   Architecture Package anywhere reachable)
   AND user points AI-GCE directly at a repository ("scan this repo" / "what would governance
   find here" / "show me drift with no design yet")
THEN → MODE 3 (Wedge Entry): bootstrap a candidate baseline
   first, then run Mode 3 against it. See `flows/brownfield-adoption.md` §Wedge Entry.
   This is the ONLY AI-GCE entry point that does not require an AI-DWG workspace.

IF .compliance-state.json EXISTS in workspace root
   AND user says "activate tier 2" / "activate next tier" / "upgrade compliance tier"
   OR nextTierReadiness criteria are all met
THEN → MODE 4: Tier Activation (Compliance Tier Upgrade)
```

**When in doubt:** Ask the user which mode they intend. Present a brief description of all five.

### Mode Index

Each mode's full step body lives in a detail file. Load it when the mode is detected.

| Mode | Purpose | Step body / detail |
|------|---------|--------------------|
| **Mode 1 — Full Generation** | No compliance layer exists yet: read workspace → generate rules, hooks, agents, state, logging → install at Tier 1 | `flows/full-generation.md` (orchestration: Step 4b steering-gen, Step 6 state-init, Step 12 output) + `generators/*` (per-category) + `templates/agents/`, `templates/compliance-log/` |
| **Mode 2 — Re-Derivation** | Rule files changed: identify changes → map impact → regenerate only affected rules/hooks (preserve `<!-- custom -->`) → log | `re-derivation/change-detection.md`, `re-derivation/selective-regeneration.md`, `re-derivation/upstream-signaling.md` |
| **Mode 3 — Brownfield Incremental Adoption** | `brownfield-patterns.md` present, no baseline yet: baseline scan → acknowledge debt → enforce NEW code only → adoption timeline | `flows/brownfield-adoption.md` + `templates/compliance-log/brownfield-baseline.md`, `incremental-adoption-plan.md` |
| **Mode 4 — Tier Activation** | Team ready for the next tier: verify readiness → tier-specific questions → activate deferred rules/hooks → re-audit → update state + dashboard | `flows/tier-activation.md` + `templates/agents/compliance-audit-agent.md`, `common/scoring-model.md` |
| **Mode 5 — Set Governance (Layer 2)** | `workspace-set-manifest.yaml` present at the invocation root: refresh member mirror → check mirror **and** guardrail freshness → read down each member (never write) → run GOV-TT-008/009/010/011 + L3 change detection (7 classes) + cross-workspace roll-up + learnings roll-up + seeded-memory presence check + spine-return **visibility** → write `rollup/` only → signal FLO | `flows/set-governance.md` (orchestration) + `generators/team-topology-generator.md` (008–011), `generators/l3-change-detection.md`, `generators/cross-workspace-rollup.md`, `templates/learnings-rollup.md` |

> **The one-line difference between Mode 5 and Modes 1–4 (design §19.3 decision 3).** A Layer-3 GCE instance (Modes 1–4, running inside one team's own workspace) enforces that team's reality against **that team's own DWG baseline** and can block a developer. The single Layer-2 GCE instance (Mode 5, running from `{slug}-management/`) observes the **set** against the registry and topology and **informs** the architect and FLO — it never blocks anyone and never writes into a member. Members never push up (design §19.3 decision 4): Layer 2 always reads down through the mirror, never receives a write from Layer 3.
>
> **Downstream signal.** Mode 5's only write is `{slug}-management/rollup/drift-rollup.md` (plus the compliance/contract-conformance/learnings roll-ups). AI-FLO discovers this file instead of a single member's register when the project's `workspaceTopology` is `per-team` or `hybrid` — see `../../ai-flo/ai-flo-rule-details/route/drift-routing.md` §Discovery. AI-GCE itself never signals FLO directly; FLO's own discovery resolves to the roll-up path.

### Configuration Questions (Mode 1, asked once)

Ask only if the workspace does NOT clearly answer these: (1) Is this a brownfield workspace? (default: auto-detected from `brownfield-patterns.md`); (2) The **enforcement strength** for the security-class checks — `warn` or `block` (default: `warn`). Do NOT ask about technology, modules, or which rules to enable — the workspace already contains the answers.

> **The enforcement-strength question is now load-bearing (merged item 24b).** Previously it was asked and ignored (no template behind either answer). It is now recorded by `common/enforcement-strength-parameter.md` via the shared project-parameter intake primitive (CC-1), **scoped to the security-class set only** (P1), asked **only where the answer can be honoured** by the platform/build-method (P2), defaulting to `warn` (P3). The recorded value feeds `common/strength-to-mechanism.md` (item 24a), which selects the mechanism (the user picks strength; the engine picks mechanism). It never adds a bespoke gate (P4).

---

## Three-Tier Compliance Model (Summary)

Every AI-GCE deployment follows a **three-tier progressive enforcement model** (applies to ALL projects, including greenfield): **Tier 1 (Day 0)** structure/naming/basic gates, score target 60-70% → **Tier 2 (Sprint 2+)** governance/roles/DevOps/steering quality, 80-90% → **Tier 3 (Pre-Release)** audit/security/change-management/full gates, 92%+. Enforcing 310+ rules on Day 0 creates noise with no value; teams build trust gradually.

> **Under `buildProfile: aidlc`, tier *gating* is suspended but tier *assessment* is retained** (ledger A13). AI-DLC v2 owns the lifecycle cadence, so AI-GCE does not gate tier advancement — but it still computes and reports the coverage % and band as advisory information (the number no longer blocks anything). Only the gating teeth are removed; the assessment capability is preserved. Resolved once in `common/build-method-resolution.md`; under every non-`aidlc` build method both gating and assessment stay as described above.

> The full tier diagram, readiness criteria, and the component × tier contents matrix live in `common/process-overview.md`. The activation flow lives in `flows/tier-activation.md`.

---

## Conditional Generation (Summary)

AI-GCE generates ONLY what the workspace justifies — enforcement is never generated for patterns the architecture doesn't use. Each conditional steering signal unlocks a dedicated category:

| Workspace Signal (present) | Unlocks |
|---------------------------|---------|
| `multi-tenancy.md` | Tenant isolation rules + `tenant-isolation-check.json` (Tier A) |
| `api-versioning.md` | Breaking-change / version-lifecycle rules |
| `resilience-standards.md` | Resilience pattern rules + resilience gate hook |
| `observability-tracing.md` | Distributed tracing rules + span hook |
| `performance-standards.md` | Performance budget rules + regression detection |
| `workflow-engine.md` | Workflow state-machine compliance rules |
| `frontend-standards.md` | Frontend pattern + accessibility hook |
| `event-sourcing.md` | Event store / CQRS boundary rules + hook |
| `feature-flags.md` | Flag lifecycle / rollout compliance rules |
| `brownfield-patterns.md` | Mode 3 (baseline + incremental adoption + annotated rules) |
| Module count ≥ 3 | Module boundary rules + `module-boundary-check.json` at full depth |

> The full conditional table (present AND absent rows) lives in `generators/conditional-arch-generator.md`; new/removed-signal handling lives in `re-derivation/change-detection.md`.

---

## MANDATORY: Management Framework (Governance Spine)

PDLC's governance spine is a **multi-writer, ID-prefix-partitioned** shared registry (shared contract: family-root `MANAGEMENT_FRAMEWORK_CONTRACT.md`) — every per-project producer contributes its own prefixed rows, and no package edits another's. AI-GCE appends its own rows to the spine that AI-DWG already carried forward into the generated `{slug}-workspace/` (see `FAMILY_STRUCTURE.md` § Governance Model), contributing per PDLC's Governance Model:

- **LINK (single source of truth — no dual-write):** any compliance finding, remediation decision, or exception already tracked in AI-GCE's own native artifacts (`.governance/drift-register.md`, the compliance log, the tier-activation record) is cross-referenced from the spine index rather than duplicated into it.
- **ADOPT:** `Lessons_Learned.md` is populated via `common/lessons-capture.md` + the family-wide `LRN__` trigger (registered in every `session-orchestrator*.md`).
- IDs are scope-qualified `GCE-{ABBREV}-{TYPE}-{N}`; append-only; register AI-GCE in the spine index's Contributing Packages table on first write.

---

## Gate Contract

> Conforms to `GATE_PROTOCOL.md` protocolVersion 1.2.0 · interfaceVersion 1.0

### Gate-Out — What AI-GCE GUARANTEES When Complete

```yaml
emits-type: governance-engine@1        # UNCHANGED — no new capability type
visibility: internal
marker: gce-state.md
payloadRoot: pdlc-ws/projects/{projectId}/gce/
guarantees:
  - status == complete
  - projectId
  - complianceChecks           # compliance rules active
  - auditScoring               # scoring model configured
  - driftDetection             # drift rules installed
  - enforcementSurface         # which mechanism is present: hooks | sensors | both | docs-only
  - hookDefinitions            # CONDITIONAL — present only when enforcementSurface includes hooks
  - driftCoverage              # what the last drift scan measured + what it could not (INV-L2-025)
```

> **`driftCoverage` (INV-L2-025, F3).** A consumer of the governance layer needs to know not only *what drifted* but *how much of the governed surface the scan could see*. `driftCoverage` carries the measured/unmeasured counts and the fidelity value (`✅ Full` / `⚠️ Degraded` / `❌ Unknown` — the same vocabulary AI-TGE uses for Observation Fidelity), so "no findings" can never be read as "fully checked" by a downstream reader. Detail: `.governance/drift-coverage.md`; contract: `../ai-gce-rule-details/drift/comparator-execution.md`.
>
> **`docs-only` is now also a finding (INV-L2-022 unchanged; F4).** When `enforcementSurface` resolves to `docs-only`, AI-GCE raises **`ENF-001`** as a HARD drift finding that blocks the gate until a named owner acknowledges it with a future expiry. The gate-out guarantee itself is untouched — `hookDefinitions` stays conditional exactly as declared below. What changed is that a workspace with derived rules and no mechanism to enforce them now says so out loud instead of relying on a consumer to inspect this field. Procedure: `../ai-gce-rule-details/common/build-method-resolution.md`.
>
> **`enforcementSurface` + conditional `hookDefinitions` (INV-L2-022).** `hookDefinitions` was previously an **unconditional** guarantee. Under `buildProfile: aidlc` most checks become externally-dispatched v2 sensors, so hooks may be absent — an unconditional promise would be false. The guarantee is therefore **conditional** on `enforcementSurface` (`hooks` / `sensors` / `both` / `docs-only`), which a consumer reads to learn what it can rely on rather than assuming. This mirrors AI-DWG, which already declares its own `hookDefinitions` conditionally (`# governance hooks (if platform supports)`). The capability type stays `governance-engine@1` — the `@1` is the capability-contract version, unchanged. Full contract: `../../ai-dwg/ai-dwg-rule-details/common/aidlc-v2-output-contract.md` §7a Clause 2.

### Gate-In — What AI-GCE REQUIRES to Start

```yaml
consumes:
  - type: development-workspace@^1   # satisfiable internally (AI-DWG)
    mandatory: [workspaceStructure, workspaceManifest]  # manifest = discovery contract
    optional:  [steeringFiles, cicdPipeline, nfrCoverage, adrs]
on-missing-all: standalone     # can generate governance from workspace scan alone (P4)
strictness-default: warn
```

> Universal floor (status==complete + projectId) enforced by marker integrity (GATE_PROTOCOL §18).

### Visibility Note

- `governance-engine` is `internal` — consumed alongside AI-TGE as a companion to AI-DLC.
- Gate-in consumes only `internal` types; no external seam-in for AI-GCE.

---

## Directory Structure — AI-GCE Output (Runtime)

> **This diagram covers Modes 1–4 only** (a single Layer-3 team workspace, `{project-root}/`). **Mode 5's output lives at a different root** — the Layer-2 control plane, `{slug}-management/` — and is deliberately narrow:
>
> ```
> {slug}-management/                      ← Layer-2 control plane (NOT a team workspace)
> └── rollup/                             ← the ONLY thing Mode 5 writes
>     ├── compliance-rollup.md            ← GENERATED by GOV-TT-008/009/010/011; also carries the
>     │                                      per-member guardrail-freshness, seeded-memory presence
> │ and spine-return-pending rows (Steps 2/6b/6c)
> ├── drift-rollup.md ← GENERATED — envelope fields + `team`;
> │ this is what AI-FLO discovers in set mode
>     ├── contract-conformance.md         ← GENERATED
>     └── learnings-rollup.md             ← GENERATED — cross-team method learnings with a proposed
> scope + promotion state (R6/R7). NOT a drift view:
>                                            no `driftId`, never promotes anything on its own
> ```
>
> Mode 5 never writes into `members/` (that is DWG's mirror, read-only from GCE's side), never writes into any team's own `{project-root}/.governance/` or `aidlc/` tree (INV-L4-016, INV-L4-006 single-writer, INV-L3-041), and never writes the **planning-side governance spine** — the spine return is performed by AI-DWG (`reconciliation/spine-return.md`); Mode 5 only reports that one is pending.

When AI-GCE completes, this structure exists in the user's workspace (conditional artifacts in `[brackets]`):

```
{project-root}/
├── .kiro/
│   ├── steering/                       ← Unchanged (AI-DWG output) + optional compliance-*.md (Step 4b, fileMatch)
│   └── hooks/                          ← GENERATED: ENFORCEMENT-GUIDE.md + 10 installed hooks
│       │                                 Tier 1 (5): pre-code-spec-check, api-contract-check,
│       │                                   security-gate-check ←Tier A, migration-safety ←Tier A,
│       │                                   sensitive-data-check ←Tier A
│       │                                 Tier 2 (3): post-task-governance, segregation-check,
│       │                                   session-end-compliance ←consolidated agentStop sweep
│       │                                 Tier 3 (2): change-readiness-gate, exception-expiry-check
│       │                                 + package-activation-guard  ← generated, enabled: false
│       │                                 + 4 reference-only, NOT installed: module-boundary-check,
│       │                                   domain-layer-purity, coverage-check, naming-check
│       └── [tenant-isolation-check / resilience-gate / tracing-check / event-sourcing-check]  ← conditional
│
├── .compliance-state.json              ← GENERATED: tier tracking, readiness criteria, score history
│
├── management_framework/
│   └── dashboards/
│       ├── DASHBOARDS.md               ← GENERATED (hub marker + index)
│       └── compliance-dashboard.md     ← GENERATED by audit agent (maintained ongoing)
│
└── .governance/                        ← GENERATED BY AI-GCE
    ├── COMPLIANCE_README.md            ← How compliance works in THIS project
    ├── AGENT-GUIDE.md · AGENT_REGISTRY.md · PACKAGE_TERRITORIES.md
    ├── rules/                          ← always rules + [conditional rules per steering signal]
    ├── agents/                         ← compliance-audit-agent.md, project-init-agent.md (+ process agents)
    ├── compliance-log/                 ← schema + exception-workflow + remediation-workflow
    └── [brownfield-baseline.md · incremental-adoption-plan.md]   ← IF brownfield-patterns.md exists
```

---

*AI-GCE v1.1.0 | Created By: Maheri | Inspired By: awslabs/aidlc-workflows (MIT-0) | Reads an AI-DWG workspace, derives a tailored compliance enforcement layer*
