<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Drift Detection Engine — Detect, Classify, Tag, Verify

## Purpose

Defines how AI-GCE detects **midflight design drift** — reality in the generated workspace diverging from the DWG baseline (the governed surface) without acknowledgment. GCE is the **sole detector**. It measures reality against the current baseline version, classifies each divergence, tags it with a domain for routing, logs it to the Drift Register, and later verifies dispositions by re-reading the re-baselined version.

**GCE never fixes drift.** Detect + log + verify. Resolution belongs to the target package (via AI-FLO routing); DWG owns re-baselining.

**Two things this engine emits, and they answer different questions.** The **drift register** answers *"what diverged?"* and stays silent about anything compliant. The **coverage report** (`.governance/drift-coverage.md`, from `templates/coverage-report.md`) answers *"what did this scan actually look at?"* and is never silent — every governed element gets a row, measured or not. Before (design item F3) only the first existed, so a scan that measured nothing and a scan that found nothing produced the same reassuring quiet. They are now distinguishable.

**Trigger:** `DFT__` (on-demand, primary) + session-end (the destination `agentStop`/`Stop` drift hook — NOT the internal build `SEG__`) + gate pre-check. No continuous file-event hooks (detection is expensive; continuous firing fights the flow).

**Grounding:** Implements `MIDFLIGHT_DRIFT_GOVERNANCE_DESIGN.md` §5, §8.

---

## MANDATORY: Stage Sub-Role — Audit Specialist

Audit Specialist mindset (evidence-based detection, no false positives, verify-don't-trust). ADDS a dimension — does NOT replace the primary Compliance/Governance role.

### Behavioral Shifts
- Drift is reality diverging from an *approved* element without acknowledgment — the danger is silence, not change
- **Silent findings, explicit coverage** — a passing element produces NO *finding*, and it always produces a *coverage row*. What was never measured is stated, never implied.
- Detect and log; never fix. Never trust a disposition blindly — re-measure.
- For a scripted element, the script measures and the engine classifies. Reading the workspace yourself to second-guess an envelope is not diligence; it is the non-determinism the script set exists to remove.

### Anti-Patterns
- Do NOT fix drift (that's the target package's job after routing)
- Do NOT flag a waived (unexpired) or thrash-guarded element
- Do NOT hardcode paths — discover the workspace via `.governance/workspace-manifest.yaml`

---

## Discovery (Manifest-Driven)

GCE's FIRST action: read `.governance/workspace-manifest.yaml` to locate everything.

```
1. Read .governance/workspace-manifest.yaml
   → files.baselineManifest → the governed surface to measure against
   → files.driftRegister → where to log
   → paths.rules / paths.src / paths.backlog / … → where reality lives
   → platformTargets → enforcement mechanism (see gate-integration.md)
   → storyStyle → AC format for acceptance-criteria elements
2. Read the current baseline (files.baselineManifest → baselines/current/)
   → governedElements (hard) + advisoryElements
   → dispositionLedger (waivers, prior closures)
```

GCE NEVER hardcodes `rules/` or file paths — the manifest is the discovery contract. (Legacy fallback: if no manifest, warn + use the legacy scan — see `common/workspace-reading-guide.md`.)

---

## Detection Algorithm

```
Read baseline.current (governedElements + advisoryElements + dispositionLedger)
Initialise EVERY element's coverage fidelity to ❌ Unknown        ← fail-closed (comparator-execution.md)

RUN the scripted comparators ONCE for the whole scan:
  .governance/scripts/gce-comparators.{ps1|sh} --root . --baseline <current> --manifest <manifest> --all
  → a JSONL envelope per scripted element
  IF the script set is absent or cannot run:
    → every scripted element stays ❌ Unknown, reason `source-unreadable`
    → NEVER fall back to assessing those types by reading the workspace (comparator-execution.md)

FOR EACH element in governedElements + advisoryElements:
  1. OBTAIN a verdict:
     - execution == scripted     → read this element's envelope (status + facts + reason)
     - execution == llm-assessed → LOCATE + COMPARE per element-comparators.md
  2. IF status == unmeasurable (or no envelope arrived):
     → coverage row: fidelity ❌ Unknown + the reason code, verbatim
     → NO finding and NO pass. Continue to the next element.
  3. IF status == fail (divergence — including a declared artifact that is absent):
     a. WAIVER CHECK — is this element WAIVED and unexpired in the ledger?
        → YES: skip (suppressed until expiry) — coverage row still written
     b. THRASH GUARD — was this element re-baselined in the current cycle?
        → YES: skip (one-cycle suppression — drift-register.md) — coverage row still written
     c. CLASSIFY:
        - element.provenance == inferred-from-code → ADVISORY, unconditionally
        - element.locked == true   → HARD  (blocks gate)
        - element.locked == false  → ADVISORY (informs, never blocks)
     d. TAG domain: architecture | data | infrastructure | ux | product
        (from the element's parent category in the baseline)
     e. RENDER evidence from the envelope's facts (scripted) or the assessment (assessed)
     f. LOG to Drift Register (new entry, pinned to current baselineVersion)
     g. coverage row: fidelity ✅ Full (or ⚠️ Degraded when facts report a partial scan)
  4. IF status == pass: element PASSES — no finding (silent), coverage row ✅ Full

FOR EACH existing OPEN entry in the register:
  - Re-measure: still drifted?
    → NO (gone without explicit disposition): mark SELF-RESOLVED
    → YES: remains OPEN
    → UNMEASURABLE this scan: entry stays OPEN, unchanged, and the coverage report
      names it. An entry is NEVER self-resolved by a scan that could not measure it.

EMIT the coverage report (.governance/drift-coverage.md) + update gce-state.md → ## Drift Coverage
```

> **Step 3's waiver and thrash-guard skips still write a coverage row.** A suppressed finding is a deliberate silence about *drift*; it is not a silence about *measurement*. Otherwise a long-lived waiver would slowly make the scan look narrower than it is.
>
> **The last register rule is the one most easily got wrong.** A drift that cannot be measured this scan has not gone away — treating "I could not check" as "it is fixed" would silently close real findings, which is the most expensive failure this engine can have.

---

## Classification

| Classification | Governed element | Gate effect | Urgency |
|----------------|------------------|-------------|---------|
| **HARD** | `locked: true` | BLOCKS gate pass | Resolve before next gate |
| **ADVISORY** | `locked: false` | Never blocks | Deferrable |

Advisory sits as `OPEN-ADVISORY` — surfaced at session-end/gate as informational. Hard MUST reach Conform/Amend/Waive before the gate passes.

---

## Domain Tagging (for AI-FLO Routing)

GCE tags each entry with the owning design domain — the signal FLO uses to route to the target package. GCE does NOT name the target package (keeps GCE free of topology; FLO owns routing).

| Domain Tag | Owning design domain |
|------------|----------------------|
| `architecture` | Architecture decisions, tech choices, component boundaries |
| `data` | Data models, schema, migrations (arch sub-domain) |
| `infrastructure` | CI/CD, deployment, observability (arch sub-domain) |
| `ux` | Design tokens, UI patterns, a11y, navigation |
| `product` | Acceptance criteria, story scope, epics, value metrics |

> **No `governance` domain.** GCE's own governance layer is not a DWG baseline element (DWG doesn't generate it — GCE derives it), so it cannot drift. Stale/hand-edited rules are handled by GCE **re-derivation** (`re-derivation/selective-regeneration.md`), never the drift loop.

---

## GCE Verification (Confirm Each Disposition)

After DWG re-baselines (vN → vN+1) carrying a disposition, GCE re-reads the new baseline to confirm closure. **Two of three are self-verifying; only Waive is trust-based.**

| Disposition | How GCE confirms | Method |
|-------------|------------------|--------|
| **Conform** | Re-measure element vs SAME baseline version → drift gone | Automatic — element now matches |
| **Amend** | Re-measure vs NEW element in vN+1 → matches | Automatic — reality matches new truth |
| **Waive** | Read tolerated-divergence annotation in vN+1 → valid | Trust-based — check owner + unexpired expiry |
| **Retire** | Element removed from surface; files in `obsolete/` | Automatic — element no longer governed |

GCE reads the new baseline to learn every resolution (the ledger entry says what to expect; GCE confirms by measuring). One channel, one source of truth.

---

## Detection Depth by Scan Mode

| Mode | Elements checked | Use |
|------|------------------|-----|
| `DFT__ quick` | Top-N highest-risk hard elements | Mid-session sanity check |
| `DFT__` (standard) | All hard-governed elements | Normal gate check |
| `DFT__ deep` | All (hard + advisory) | Pre-release thorough scan |

---

## Build-Profile Detection Depth (Active)

GCE reads `buildProfile` from `.governance/workspace-manifest.yaml` to tune **detection depth**. **Backward-compatible default:** when `buildProfile` is **absent** (legacy workspaces, or DWG did not populate it), GCE uses **Standard** mode — unchanged from prior behavior. `freestyle` — the only profile that lightens detection — is set upstream **only on explicit opt-in**, never auto-derived from the delivery method. The build *discipline* drives cadence here; the timing multiplier (POLC planning surface) never does.

| Build Profile | Detection Depth |
|---------------|-----------------|
| (absent — manual / AI-assisted — default) | Standard (all hard-governed elements) |
| `aidlc` | Standard (all hard-governed elements) |
| `spec-driven` | Deep (hard + advisory) |
| `freestyle` *(explicit opt-in only)* | Advisory-only (drift logged, never blocks) |

---

## Coverage Disclosure — the three destinations

Coverage is disclosed in **all three** places at once, the same requirement `INV-L2-021` places on AI-TGE's Observation Fidelity. One is not enough: a reader of the scan summary should not have to open a state file to learn the scan was partial.

| Destination | Where | Carries |
|-------------|-------|---------|
| **The coverage artifact** | `.governance/drift-coverage.md` | The banner, the per-element table, and the grouped reasons |
| **The state file** | `gce-state.md` → `## Drift Coverage` | Fidelity, measured/unmeasured counts, and the per-element rows — the durable record |
| **The scan summary** | The `DFT__` console output (below) | The one-line coverage figure, **before** any finding count |

**Fail-closed, in both directions:** every element starts at `❌ Unknown` and reaches `✅ Full` only by a comparator returning a verdict, so a scan that forgets an element over-warns rather than under-warns; and every consumer — the gate, the dashboard, this engine — reads `❌ Unknown` exactly as it reads `⚠️ Degraded`.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `drift/comparator-execution.md` | The envelope, the three statuses, determinism, and the coverage vocabulary this engine applies |
| `drift/element-comparators.md` | Per-type comparison strategies + the `execution` class used in step 1 |
| `templates/coverage-report.md` | The coverage artifact this engine emits every scan |
| `templates/scripts/` | The comparator script set the scan invokes once per run |
| `drift/drift-register.md` | Register schema, waiver management, thrash guard |
| `drift/gate-integration.md` | Gate Step 0 uses HARD-drift counts from the register |
| `templates/agents/drift-detect-agent.md` | The `DFT__` agent that runs this engine |
| (DWG) | Owns baseline + re-baseline; GCE reads it |
| (AI-FLO) | Reads register domain tags → routes to target package |

---

## Output Validation

- [ ] Workspace discovered via `.governance/workspace-manifest.yaml` (no hardcoded paths)
- [ ] Every governed element produces a **coverage row**; passing ones produce no **finding**
- [ ] Scripted elements read from the comparator envelope; no scripted verdict re-derived by the engine
- [ ] An `unmeasurable` element is reported with its reason code — never passed, never counted as a finding
- [ ] A missing script set degrades every scripted element to `❌ Unknown` / `source-unreadable`, never to LLM assessment
- [ ] Coverage disclosed in the artifact **and** `gce-state.md` **and** the scan summary — all three
- [ ] An OPEN entry that could not be re-measured stays OPEN (never SELF-RESOLVED)
- [ ] Waived (unexpired) + thrash-guarded elements skipped
- [ ] Each divergence classified HARD/ADVISORY + domain-tagged
- [ ] Entries logged to the drift register, pinned to baseline version
- [ ] Existing OPEN entries re-measured (self-resolved detected)
- [ ] Dispositions verified by re-reading vN+1 (Waive = annotation check)
- [ ] Detection depth selected by `buildProfile` (Standard when absent — backward-compatible)
