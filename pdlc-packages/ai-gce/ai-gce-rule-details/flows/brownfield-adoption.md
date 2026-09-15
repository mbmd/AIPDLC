<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Mode 3: Brownfield Incremental Adoption — Full Flow

## Purpose

This file holds the complete **Mode 3 (Brownfield Incremental Adoption)** flow: what brownfield means, the interaction model, and the 8-step overlay flow. Output skeletons live in `templates/compliance-log/brownfield-baseline.md` and `templates/compliance-log/incremental-adoption-plan.md`; the flow logic lives here.

The Mode 3 entry (purpose + trigger) lives in `core-engine.md` (the always-loaded dispatcher). Load this file when Mode 3 is detected.

---

## Wedge Entry (design item L5) — No AI-DWG Workspace Required

**This is the one AI-GCE entry point that does not require a real AI-DWG workspace.** Every other mode (1, 2, 3 above, 4) reads a workspace AI-DWG already generated. The wedge exists so a CTO — or anyone else — can point AI-GCE at a raw repository with **no PDLC design of any kind** and get a real answer in minutes, not after running the full AI-PILC → AI-ADLC → AI-DWG chain first.

**Trigger:** no `.governance/`, no `rules/workspace-rules.md`, no Architecture Package reachable anywhere, AND the user points AI-GCE directly at a repository ("scan this repo," "what would governance find here," "show me drift with no design yet").

### Bootstrap Steps

1. **Compute the candidates.** Follow AI-DWG's `mapping/context-candidates.md` directly against the repository — the four evidence signals (folder/import-graph clustering, git co-change, CODEOWNERS, schema-write footprint), producing `context-candidates.yaml` under `{repositoryPath}/.governance-candidate/` (never `.governance/` — that path is reserved for a real, installed compliance layer). Skip this step if the file already exists from an earlier run against this same repository state.
2. **Compute the candidate baseline.** Follow AI-DWG's `baseline/baseline-generation.md` §Candidate Baseline Variant directly, producing `{repositoryPath}/.governance-candidate/baselines/v1/baseline-manifest.yaml` (`provenance: inferred-from-code` on every element, `locked: false` throughout). Skip if it already exists and the repository state (commit) hasn't changed.
3. **Proceed with Mode 3 as below**, but reading the candidate baseline (from `.governance-candidate/`) instead of a designed one, and running STEP 2 in its **candidate variant** (see below) rather than the standard rule-category scan — there are no derived rule categories to scan against yet, since no AI-DWG workspace ever ran.
4. **Disclose the wedge nature loudly**, at every output surface: the baseline summary, the acknowledge-debt report, and the final output banner all state plainly that this is a **code-inferred candidate**, not an installed compliance layer, and name the next step (run the full chain, or at minimum AI-ADLC Stage 5, to make it real).

### STEP 2 (Candidate Variant): Baseline Scan Against Candidate Contexts

Instead of scanning code against rule categories that don't exist yet (no AP means no derived naming/API/security rules), run AI-GCE's drift-detection machinery (`drift/drift-detection-engine.md` + `drift/element-comparators.md`) against the candidate baseline's `component-boundary` (and, where present, `data-model`) elements — the same comparators a real drift scan would use, just against a code-inferred baseline instead of a designed one. Group findings **by candidate context**, not by rule category — this is the framing that makes the wedge report land: not "12 naming issues," but "your `payments` context imports 6 times from inside `orders/internal/` — a boundary neither of you asked for."

Every finding is **ADVISORY only**, unconditionally — see `drift/element-comparators.md` §Extensibility. A candidate baseline can never produce a BLOCK-severity finding; there is nothing yet for it to block.

### Wedge Output (replaces the normal STEP 8 banner for this path)

```
🔍 AI-GCE WEDGE SCAN — CANDIDATE COMPLIANCE READ (no PDLC design present)

📦 Repository: {repositoryPath}
⚠️  This is a CODE-INFERRED CANDIDATE, not an installed compliance layer.
    Nothing here is enforced. Nothing here blocks anything. Confirm it to make it real.

📊 Candidate contexts found: {n} ({p} boundary question(s) flagged — see context-candidates.yaml)

📋 Findings by candidate context:
   • {candidateName}: {n} boundary violation(s) — {one-line evidence}
   • ...

🔗 To make this real:
   1. Run AI-ADLC Stage 5 (Container Design) against this repository to confirm the
      candidate contexts into a real `context-registry.md`
   2. Run AI-DWG to generate a full development workspace from the confirmed architecture
   3. Re-run AI-GCE against that workspace for an installed, enforced compliance layer

This wedge scan produced NO files under `.governance/` — only `.governance-candidate/`,
which nothing else in the chain reads as authoritative.
```

---

## What Brownfield Means for Compliance

When a workspace has `brownfield-patterns.md` in its steering, it signals:
- The codebase predates AI-DWG governance
- Existing code may have violations of the rules that AI-GCE will derive
- Teams CANNOT be blocked on day 1 for violations that existed before governance was introduced

**Key principle:** The compliance engine enforces against NEW code immediately. It acknowledges existing violations as technical debt with a formal remediation SLA. Over time, the compliance score improves as legacy violations are resolved.

**Anti-pattern to avoid:** Generating the same hooks as Mode 1 but with looser thresholds. Brownfield mode is architecturally different — it operates with a baseline, a timeline, and a distinction between "new code violations" and "legacy violations."

## Interaction Model

1. **User invokes:** "Set up incremental compliance adoption" / "Brownfield baseline scan" / "Retrofit compliance"
2. **AI reads** workspace + `brownfield-patterns.md` for specific brownfield constraints
3. **AI runs** a baseline scan — identifies existing violations
4. **AI generates** the brownfield baseline document (acknowledged violations + SLAs)
5. **AI generates** the incremental adoption plan (enforcement timeline)
6. **AI generates** compliance rules and hooks configured for new-code-only enforcement
7. **AI generates** same artifacts as Mode 1, but with brownfield-adapted behavior
8. **AI presents** the baseline summary and adoption roadmap

## Brownfield Overlay Flow

```
STEP 1: READ WORKSPACE + BROWNFIELD SIGNALS
─────────────────────────────────────────────
Read all rule files (same as Mode 1 STEP 1)
ADDITIONALLY read:
• brownfield-patterns.md → understand characterization test requirements,
  strangler-fig boundaries, legacy API compatibility rules, data migration guardrails
• Existing codebase structure → identify which modules are LEGACY vs. NEW

From brownfield-patterns.md, determine:
• Which modules/folders are LEGACY (pre-governance code)
• Which modules/folders are NEW (post-governance code)
• Legacy API compatibility constraints
• Data migration guardrails in effect

STEP 2: RUN BASELINE SCAN
────────────────────────────
(This is the STANDARD variant — a real AI-DWG workspace and its derived rule categories
exist. For the Wedge Entry path, no such workspace exists yet — use the Candidate Variant
of this step, described in §Wedge Entry above, instead.)

Perform a non-blocking catalog of current state:
For each rule category (that would be generated in Mode 1):
• Scan existing code patterns for rule violations
• Classify each violation: LEGACY (in existing code) vs. SCOPE UNKNOWN

Produce baseline catalog:

"📊 BROWNFIELD COMPLIANCE BASELINE

Scanned: {n} modules | {m} files
Project: {project name}

By rule category:
┌─────────────────────────┬──────────────┬─────────────────────────────────────┐
│ Rule Category           │ Status       │ Notes                               │
├─────────────────────────┼──────────────┼─────────────────────────────────────┤
│ Naming conventions      │ ⚠️ {n} gaps  │ {description of pattern variations} │
│ API contract-first      │ ✅ Compliant │ Existing endpoints documented        │
│ Module boundaries       │ ⚠️ {n} gaps  │ {description of cross-boundary deps} │
│ Security gates          │ ✅ Compliant │ Auth present on all routes           │
│ ...                     │ ...          │ ...                                 │
└─────────────────────────┴──────────────┴─────────────────────────────────────┘

Overall baseline score: {x}% compliant
New code will be enforced at: 100% from day 1
Legacy code remediation target: {date} (12-week default SLA)"

STEP 3: GENERATE BROWNFIELD BASELINE DOCUMENT
──────────────────────────────────────────────
Load: templates/compliance-log/brownfield-baseline.md

Generate .governance/brownfield-baseline.md:
• Summary of existing violations per category
• Designation: ACKNOWLEDGED LEGACY TECHNICAL DEBT
• Remediation SLA per category (default: 12 weeks from governance adoption date)
• Exception: security-critical violations get 2-week SLA regardless
• Sign-off line (team lead acknowledges the baseline)

This document transforms "violations" into "acknowledged technical debt with a plan."
Without it, the team would face hundreds of immediate blocks on day 1.

STEP 4: GENERATE INCREMENTAL ADOPTION PLAN
────────────────────────────────────────────
Load: templates/compliance-log/incremental-adoption-plan.md

Generate .governance/incremental-adoption-plan.md:

Phase 1 — Immediate (Week 0, day 1):
• New code MUST comply with all rules
• Hooks active for files CREATED after governance adoption
• Baseline violations documented and tracked

Phase 2 — Early Wins (Weeks 1-4):
• Resolve security-critical legacy violations (2-week SLA)
• Resolve naming convention violations in new modules
• Enable blocking mode for hooks on NEW code only

Phase 3 — Steady Progress (Weeks 5-8):
• Resolve high-priority legacy violations
• Extend blocking hooks to recently modified files
• First compliance score review

Phase 4 — Convergence (Weeks 9-12):
• Resolve remaining acknowledged violations
• Move all hooks to full enforcement
• Final compliance audit — target: 80%+ score
• Graduate from brownfield mode: full compliance engine active

STEP 5: GENERATE RULES WITH BROWNFIELD ANNOTATIONS
────────────────────────────────────────────────────
Same as Mode 1 STEP 3, with these additions:
• Each rule file includes a "Brownfield Note" section:
  "Existing violations acknowledged in .governance/brownfield-baseline.md.
   This rule enforces NEW code only until {remediation SLA date}."
• Rules reference the incremental-adoption-plan.md for timeline

STEP 6: GENERATE HOOKS WITH BROWNFIELD CONFIGURATION
──────────────────────────────────────────────────────
Same as Mode 1 STEP 4, with these critical differences:

For hooks watching CREATED files (fileCreated events):
→ Run at full enforcement immediately (new code = must comply)

For hooks watching EDITED files (fileEdited events):
→ Run in WARN mode for legacy module paths (don't block; inform)
→ Run in ENFORCE mode for new module paths (as defined by brownfield-patterns.md)

Brownfield hook configuration pattern:
Each hook prompt for legacy modules must include:
"[BROWNFIELD MODE] This file is in a legacy module. If this is a modification to
existing legacy code, note the violation in .governance/brownfield-baseline.md.
If this is new code added to a legacy module, it MUST comply with [rule reference]."

STEP 7: GENERATE REMAINING ARTIFACTS
──────────────────────────────────────
Same as Mode 1 STEPS 5-8 (audit agent, compliance log, COMPLIANCE_README)
Ensure COMPLIANCE_README includes a "Brownfield Adoption" section explaining:
• The baseline scan concept
• How the incremental adoption plan works
• How legacy violations are tracked
• How to graduate from brownfield mode to full enforcement

STEP 8: OUTPUT — Present Brownfield Summary
─────────────────────────────────────────────

"✅ AI-GCE BROWNFIELD ADOPTION INITIALIZED

📦 Compliance engine (incremental mode) for: {project name}
📁 Workspace: {workspace root}

📊 Baseline established:
   • Overall compliance score: {x}%
   • Categories fully compliant: {n}
   • Categories with legacy violations: {m}
   • Security violations (2-week SLA): {p}
   • General violations (12-week SLA): {q}

🔒 Immediate enforcement (new code):
   • {n} hooks active for newly created files
   • All rule categories enforced for NEW code from today

⏳ Incremental enforcement (legacy code):
   • Baseline documented: .governance/brownfield-baseline.md
   • Adoption plan: .governance/incremental-adoption-plan.md
   • Full compliance target: {date}

📋 Key files:
   • .governance/brownfield-baseline.md — acknowledged legacy violations
   • .governance/incremental-adoption-plan.md — enforcement timeline
   • .governance/COMPLIANCE_README.md — how to work with this compliance engine

🔗 Next steps:
   1. Review .governance/brownfield-baseline.md — acknowledge and sign off
   2. Read .governance/incremental-adoption-plan.md — understand the timeline
   3. Open this workspace as root in a NEW Kiro instance (or new IDE window)
   4. Install AI-DLC (awslabs/aidlc-workflows) in the workspace — follow its install guide
   5. Begin development — new code is enforced from day 1; legacy follows the adoption plan
   6. Run weekly compliance audit (`CAA__`) to track improvement score

🔀 **Chain Navigation:**
   • Dashboard data: type `DAT__ pdlc/gce` to update the family dashboard

⚠️ **IMPORTANT: AI-DLC runs in THIS workspace, but in a fresh IDE instance.**
   Close this planning session. Open the workspace folder as the ROOT
   of a fresh Kiro instance (or Cursor/Windsurf/Claude Code). AI-DLC
   is a separate product — install it yourself
   (github.com/awslabs/aidlc-workflows). The hooks, rules, and baseline
   AI-GCE produced are already in place for AI-DLC to operate within."
```
