<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Drift Coverage Report — Template

> **Emitted to** `.governance/drift-coverage.md` on every drift scan (`DFT__`, session-end drift check, gate pre-check).
> **What it answers:** not *"is there drift?"* — the drift register answers that — but ***"what did this scan actually measure, and what could it not?"***
> Contract: `../drift/comparator-execution.md`. Governed by `INV-L2-025`; disclosure pattern per `INV-L2-021`.

---
generatedBy: AI-GCE
generatedVersion: {version}
source: baselines/current/baseline-manifest.yaml
generatedOn: {ISO-date}
ownership: generated
---

**Type:** Drift Coverage Report
**Generated:** {ISO-date}
**Engine:** AI-GCE v{version}
**Scan mode:** {DFT__ quick / DFT__ standard / DFT__ deep}
**Baseline version:** {vN}
**Build profile:** {aidlc / spec-driven-speckit / spec-driven-kiro / freestyle / manual}
**Enforcement surface:** {hooks / sensors / both / docs-only}
**Coverage fidelity:** {✅ Full / ⚠️ Degraded / ❌ Unknown}
**Project:** {projectId}

{IF Coverage fidelity is not ✅ Full — this banner is MANDATORY and sits HERE, above the summary:}
> ⚠️ **PARTIAL SCAN — this report does not cover every governed element.**
> {n} of {N} governed elements could not be measured:
> - **{elementId}** ({type}) — {reason code}: {reason}
>
> **Therefore unverified:** these elements are neither compliant nor drifted in this scan — they are **unknown**. An absent finding for them is an absence of measurement, not an absence of drift.
> {IF ❌ Unknown:} Coverage was not assessed for this scan, so it is reported as degraded.
>
> Per-element detail: the **Coverage by Element** table below.

---

## Scan Summary

| Metric | Value |
|--------|:-----:|
| Governed elements in baseline | {N} |
| **Measured** (pass or fail) | **{n}** |
| **Unmeasured** (`unmeasurable`) | **{n}** |
| Coverage | **{n}%**{⚠️ if any element unmeasured} |
| Findings — HARD | {n} |
| Findings — ADVISORY | {n} |
| Scripted elements | {n} of {N} |
| LLM-assessed elements | {n} of {N} |

> **Coverage % is not a compliance score.** It is the share of the governed surface this scan could actually look at. A workspace can be 100% compliant on 40% coverage — that is a scan that verified very little, and the number says so rather than implying a clean bill of health.

---

## Coverage by Element

Every governed element appears here — passing, failing, or unmeasured. **This is the table that replaces silence:** a passing element still produces no *finding*, and it always produces a row.

| Element | Type | Execution | Fidelity | Verdict | Reason (when not measured) |
|---------|------|:---------:|:--------:|:-------:|---------------------------|
| {ARCH-001} | {component-boundary} | {scripted} | {✅ Full} | {pass} | — |
| {ARCH-003} | {api-contract} | {scripted} | {✅ Full} | {fail → DRF-{NNN}} | — |
| {DATA-002} | {data-model} | {scripted} | {❌ Unknown} | {not measured} | {no-check-declaration: the element names no schema location to read} |
| {SEC-001} | {security-pattern} | {llm-assessed} | {✅ Full} | {pass} | — |
| {SET-009} | {GOV-TT-009} | {scripted} | {❌ Unknown} | {not measured} | {set-manifest-absent: single-workspace project — rule does not apply} |

**Fidelity values** (identical to AI-TGE's Observation Fidelity, deliberately — one vocabulary across both engines):

| Value | Meaning |
|-------|---------|
| **✅ Full** | A comparator returned a verdict. The result is a measurement. |
| **⚠️ Degraded** | Measured in part — e.g. three of five modules scanned, two in a language with no import rules. `facts.unscannedFiles` says how much. |
| **❌ Unknown** | Not measured. **The initial value for every element**, so an element the scan skips is reported unknown, never clean. |

**`❌ Unknown` is read as `⚠️ Degraded` by every consumer** — the gate, the dashboard, the state file, this report. Absence of a measurement is never read as absence of drift.

---

## Why Elements Were Not Measured

{IF every element was measured:} Nothing. Every governed element in the baseline was measured this scan.

{OTHERWISE — grouped by cause, because the causes need different fixes:}

| Reason code | Elements | What it means | What resolves it |
|-------------|:--------:|---------------|------------------|
| `no-check-declaration` | {n} | The baseline describes the element in prose but declares nothing machine-checkable. | Add a `check:` block to the element (see the governance scripts' README). The gap is in the **governed surface**, not the code. |
| `unsupported-stack` | {n} | The comparator has no extraction rule for this stack or language. | Extend the comparator, or accept the element as assessed rather than scripted. |
| `parse-failed` | {n} | The declared artifact exists but could not be read. | Check the artifact's format; a generated or templated file may not be readable as committed. |
| `source-unreadable` | {n} | The comparator script set itself was not found or could not run. | Reinstall the governance scripts — **until then no scripted element is being checked at all**. |
| `set-manifest-absent` | {n} | A set-level rule in a single-workspace project. | Nothing. The rule does not apply here; it is reported unmeasured rather than passed so that a genuine multi-team workspace missing its manifest is still visible. |
| `schema-unrecognised` | {n} | The element declares a value the comparator does not implement (e.g. an unsupported naming convention). | Correct the declaration, or extend the comparator. |

> **The distinction that makes this table worth reading.** A **declared artifact that is absent** is not in this table — it is a **finding** in the drift register, because the baseline said it must exist and it does not. This table is only for *"the check did not happen"*, never for *"the check happened and failed"*.

---

## Determinism Statement

| Field | Value |
|-------|-------|
| Scripted comparators run | {n} |
| Script set version | {schema version — `gce-comparator/1`} |
| Re-run stability | Identical input produces an identical register. Comparator output carries no timestamp and no absolute path by contract. |

Two scans of an unchanged workspace against an unchanged baseline produce the same verdicts. A register entry that appears or disappears therefore means **the workspace or the baseline changed** — never that the scan was run twice.

---

## Completeness & Downstream Resolution

### What this scan measured completely

- Every governed element listed `✅ Full` above — each compared against its declared truth by a comparator that returned a verdict.
- The disposition state of every open register entry (re-measured this scan, per `drift/drift-detection-engine.md`).

### What is partial — and where it gets resolved

| What is partial | Why | Where it gets resolved |
|---|---|---|
| {element or element group} | {reason code} | {the specific action — add a `check:` block, reinstall the script set, extend the comparator} |

### What is out of scope

- **Whether the baseline is right.** This report measures reality against the governed surface; it never questions the surface. A wrong baseline produces confident findings about the wrong thing — that is what an Amend disposition is for.
- **Code quality, test coverage, and performance.** Governed-element conformance only. Test accountability belongs to AI-TGE; its own coverage report is a separate artifact with a separate question.
- **Anything not in the baseline.** An ungoverned part of the workspace is not measured and is not claimed to be — which is why the count of governed elements is stated above rather than a bare percentage.

---

*Generated by AI-GCE · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
