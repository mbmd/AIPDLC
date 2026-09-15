<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Comparator Execution — the envelope, the three statuses, and what "scripted" means

## Purpose

AI-GCE measures every governed element in one of two ways, and this file is the single definition of the difference.

A **scripted** comparator is computed by a script that AI-GCE ships and the workspace runs. The script emits structured facts; **the engine reads them and classifies the finding — it never re-derives the measurement itself.** An **llm-assessed** comparator is a judgment the engine performs directly, because no deterministic source for it exists yet.

This split exists because a measurement an LLM performs is not reproducible: the same workspace read twice can yield two different verdicts, and a governance register that changes when nothing changed is not an audit trail. Where a fact is mechanically decidable — does this module directory exist, does this dependency appear in the lockfile, does this import cross a declared boundary — it is decided by a script, once, the same way every time.

**Governed by `INV-L2-025`** [comparator determinism + coverage]. This file is the canonical definition that invariant is checked against; `drift/element-comparators.md`, `drift/drift-detection-engine.md`, `generators/team-topology-generator.md`, `templates/coverage-report.md` and the script set itself all point here rather than restating the rules, so there is one statement to keep correct instead of six that drift.

**Load** whenever the drift scan runs (`DFT__`, session-end drift check, gate pre-check) — the engine needs the envelope contract to interpret script output, and the coverage rules to report what it could not measure.

---

## The two execution classes

| Class | Who computes the verdict | Types |
|-------|--------------------------|-------|
| **`scripted`** | A shipped script. The engine reads its envelope and classifies. | `component-boundary` · `technology-choice` · `api-contract` · `data-model` · `data-ownership` · `design-token` · `naming-convention` · `infrastructure` — plus the three set-level rules `GOV-TT-008` (contract compatibility), `GOV-TT-009` (no cross-workspace source import) and `GOV-TT-010` (interaction-mode / enabling-engagement time boxes, the lapse half only) |
| **`llm-assessed`** | The engine, reading evidence and judging. | `acceptance-criteria` · `security-pattern` · `nfr-threshold` · `outcome` |

**The four `llm-assessed` types are not a backlog to be burned down on principle.** Each stays assessed *until a deterministic source exists* for it: an acceptance criterion is prose measured against behaviour, a security pattern is an architectural judgment about whether an implementation realises a strategy, an NFR threshold needs a measurement run that governance does not perform, and an outcome asks whether a business result materialised. Scripting any of these today would mean scripting a proxy for the real question and reporting the proxy's answer as the real one — the precise failure this file exists to prevent, one level up.

> **Moving a type from `llm-assessed` to `scripted` is a contract change**, not a refactor: it changes what the register's verdicts mean. It requires the deterministic source to be named, a comparator to be written, and a fixture workspace with a seeded drift of that type proving the comparator catches it.

---

## The envelope — one shape for every scripted check

Every scripted comparator emits one JSON object per governed element, one object per line (JSON Lines). The engine reads the stream; nothing else about a comparator's internals is part of the contract.

```json
{"schema":"gce-comparator/1","type":"component-boundary","elementId":"ARCH-001","status":"fail","facts":{"declaredModules":3,"modulesFound":3,"crossBoundaryEdges":[{"from":"payments","to":"orders/internal","at":"src/payments/refund.ts:12"}]},"reason":"1 import crosses a declared boundary"}
```

| Field | Meaning |
|-------|---------|
| `schema` | `gce-comparator/1` — the envelope version. An unrecognised value is read as `unmeasurable`, never parsed optimistically. |
| `type` | The governed-element type, or the set-rule id (`GOV-TT-008` / `GOV-TT-009` / `GOV-TT-010`). |
| `elementId` | The element this verdict is about, verbatim from the baseline. |
| `status` | `pass` · `fail` · `unmeasurable` — exactly three, defined below. |
| `facts` | What the script actually measured. Machine-readable, type-specific, and the **only** basis for the engine's evidence string. |
| `reason` | One human sentence. **Mandatory for `fail` and `unmeasurable`**; omitted for `pass`. |

**The engine's job on reading an envelope:** classify (`fail` + `locked: true` → HARD; `fail` + `locked: false` → ADVISORY; `provenance: inferred-from-code` → ADVISORY unconditionally, per `element-comparators.md`), tag the domain, render the evidence string from `facts`, and write the register entry. **The engine never re-measures a scripted element, and never overrides a script's `status` from its own reading of the workspace.** If the engine believes the script is wrong, that is a comparator defect to be fixed in the script and its golden fixture — not a verdict to be quietly corrected at classification time.

---

## The three statuses — and the cause distinction that makes them honest

| Status | Meaning | Register effect |
|--------|---------|-----------------|
| **`pass`** | The comparator ran, the element's declared facts were checked, and reality matched. | No finding. **Always a coverage row.** |
| **`fail`** | The comparator ran and reality diverged — *including the case where a declared artifact is absent*. | A finding, classified HARD or ADVISORY. |
| **`unmeasurable`** | The comparator could not perform the check at all. | **Never a finding, never a pass** — a coverage row with `❌ Unknown` fidelity and a named reason. |

### Absent is `fail`. Unparseable is `unmeasurable`. Undeclared is `unmeasurable`.

These three look alike from inside a script and mean entirely different things to a reader, so the comparator MUST classify by cause before it reports — the same discipline AI-TGE applies in `observation-fidelity.md` Rule F2.

| Cause | Example | Status | Why |
|-------|---------|:------:|-----|
| **The declared artifact is absent** | The element declares `src/payments/` as a module; the directory does not exist | `fail` | The baseline says this must exist. Its absence *is* the divergence — this is `element-comparators.md` Comparator Rule 2 ("artifact-not-found is evidence, not a pass"), unchanged. |
| **The artifact exists but cannot be analysed** | An OpenAPI spec in a format the script cannot parse; a language the import scanner has no rules for | `unmeasurable` | Nothing was learned about the element. Reporting `pass` would assert compliance never checked; reporting `fail` would accuse a project of a divergence never observed. |
| **The element carries no `check:` declaration** | An `api-contract` element with a prose `description` and nothing machine-checkable | `unmeasurable` | The baseline never said what to compare against. The gap is in the governed surface, not the code — and naming it is how it gets fixed. |

**Reason codes** (the `reason` field leads with one of these, then a human sentence): `artifact-absent` *(fail)* · `no-check-declaration` · `unsupported-stack` · `parse-failed` · `source-unreadable` · `set-manifest-absent` · `schema-unrecognised`.

> **The single most important line in this file:** an element that could not be measured is **never** reported as compliant. Every path through every comparator ends in one of the three statuses, and the path that means *"I do not know"* is a distinct value with a reason attached — not an absence of output.

---

## Determinism — the acceptance test

**Two runs of a comparator over an unchanged workspace, at the same `--as-of` date, produce byte-identical output.** This is checkable, and it is checked (`TR-862`, and the golden-workspace harness gates every comparator change).

**The principle, of which the six rules below are instances:** a comparator's output is a **pure function of its declared inputs**. It may read the workspace, the baseline, and the arguments it was given — and nothing else. Every rule that follows is a way that *ambient state the caller never supplied* leaks into a verdict and makes it vary when the project did not.

Read the principle first when a new case arises. A list of prohibitions is a lossy compression of the rule it stands for, and when a legitimate case satisfies the principle while tripping a listed symptom, the list wins by default — because the list is what gets enforced. That happened once already, with the time-dependent verdict in rule 1.

What that principle requires of every comparator:

1. **No clock reads in the envelope; an injected date is not a clock read.** The scan time belongs to the register and the coverage report, which AI-GCE writes; a comparator that calls `now()` and emits the result would make every run differ, so there is deliberately no `measuredAt` field and no comparator may read the system clock into its output.

   **The one sanctioned exception is `asOf`, and it is an input rather than a reading.** A comparator whose verdict is genuinely time-dependent — today only `GOV-TT-010`, whose whole subject is whether a time box has expired — takes the comparison date as a parameter (`-AsOf` / `--as-of`, defaulting to today when omitted) and echoes it in `facts.asOf`. Two runs with the same `--as-of` over an unchanged workspace remain byte-identical, which is what this rule protects; the golden-workspace harness pins `--as-of` for exactly that reason, so a fixture's expectation never rots as the calendar moves past a seeded date.

   **Why it is echoed rather than hidden.** A `fail` that says *"lapsed"* is not re-derivable unless the reader knows which date it was judged against — the same principle that makes every scorecard figure carry a definition and a source date. A verdict the reader cannot reconstruct is one they must simply trust, which is the opposite of what a computed comparator is for.

   *(Amended 2026-09-11, `` `R-4`. Before this, the rule read "No timestamps in the envelope" without qualification — written when no comparator was time-dependent, and `GOV-TT-011`, the nearest thing to one, compares two version strings with no date arithmetic at all. `GOV-TT-010`'s lapse half is the first genuinely time-dependent verdict in the set, so the rule needed to say which of the two things it was actually forbidding.)*
2. **No absolute paths.** Every path in `facts` is relative to the workspace root, so the same workspace checked out at two locations yields the same output.
3. **Sorted everything.** Elements in input order; arrays inside `facts` sorted by a stated key; object keys emitted in the fixed order the envelope table lists. Never rely on a filesystem's directory ordering — enumerate, then sort.
4. **`LF` line endings and UTF-8**, on every platform, regardless of the shell the sibling script runs in.
5. **No network, ever.** A comparator reads the workspace and nothing else. A check that needs a remote answer is not a comparator (see `common/gate-fired-sensors.md` for checks that legitimately fire elsewhere).
6. **No writes.** Comparators are read-only over the workspace; they emit to stdout. The engine owns every write.

---

## Coverage — what replaces silence

A passing element produces **no finding** and it always produces a **coverage row**. This is the change F3 makes: *silence about findings* is preserved (the family's silent-when-compliant tenet), while *silence about what was measured* is removed.

Coverage reuses AI-TGE's Observation Fidelity vocabulary verbatim — `✅ Full` / `⚠️ Degraded` / `❌ Unknown` — deliberately, so a reader who has learned one engine's disclosure has learned the other's. The values are defined at `ai-tge/ai-tge-rule-details/common/observation-fidelity.md`; their meaning per governed element here is:

| Fidelity | When |
|----------|------|
| **`✅ Full`** | A comparator ran and returned `pass` or `fail`. The verdict is a measurement. |
| **`⚠️ Degraded`** | The comparator ran but part of the element could not be checked (e.g. three of five modules scanned; two in a language with no import rules). A partial measurement, disclosed as partial. |
| **`❌ Unknown`** | `unmeasurable`, or no comparator ran at all. **The initial value for every element**, so an element the scan forgets is reported unknown rather than clean. |

**Fail-closed, both directions:** the initial value is `❌ Unknown` and `✅ Full` is only ever earned by a comparator that actually returned a verdict; and every consumer — the coverage artifact, `gce-state.md`, the user-facing scan summary, the gate — reads `❌ Unknown` exactly as it reads `⚠️ Degraded`. Absence of a measurement is never read as absence of drift.

**Disclosed in three places, per `INV-L2-021`'s pattern:** the coverage artifact (`.governance/drift-coverage.md`, from `templates/coverage-report.md`), the state file (`gce-state.md` → `## Drift Coverage`), and the user-facing scan summary. One is not enough — a reader of the summary should not have to open a state file to learn the scan was partial.

---

## How the engine invokes the script set

The comparator set ships as `templates/scripts/gce-comparators.ps1` and `gce-comparators.sh` — **feature-equivalent siblings**, installed into the workspace's governance folder at generation time (`.governance/scripts/`). The engine runs whichever matches the platform.

```
gce-comparators.{ps1|sh} --root <workspace-root> --baseline <baseline-manifest.yaml> --manifest <workspace-manifest.yaml> [--type <type>|--all] [--element <elementId>]
```

Output: the JSONL envelope stream on stdout. Diagnostics on stderr, never mixed into the stream. Exit code `0` when every element produced an envelope — **including when elements failed**: a `fail` is a successful measurement, and a non-zero exit is reserved for the script itself being unable to run (a missing baseline, an unreadable root). The engine distinguishes *"the check found drift"* from *"the check did not happen"* by the envelope, never by the exit code.

Full script documentation, per-type `check:` declarations, and the safety guarantees adopters need: `templates/scripts/README.md`.

---

## What the engine does when the script set is absent

A workspace generated before this release, or one where an adopter removed the scripts, has no comparator binaries to run. The engine does **not** fall back to assessing the scripted types itself.

Every scripted element is reported `unmeasurable` / `❌ Unknown` with reason `source-unreadable`, and the scan summary states plainly that the script set was not found and how to reinstall it. A silent fallback to LLM assessment would produce a register indistinguishable from a scripted one while carrying none of the determinism guarantee that makes the register trustworthy — the same shape of failure as a plausible report over unresolved inputs.

---

## Interaction with other files

| Related | Relationship |
|---------|--------------|
| `drift/element-comparators.md` | The per-type table + strategies; carries the `execution` column this file defines |
| `drift/drift-detection-engine.md` | Runs the scan; emits coverage per this file; classifies envelopes |
| `drift/drift-register.md` | Where findings land; `ENF-001` shape for a degraded enforcement surface |
| `templates/coverage-report.md` | The emitted coverage artifact — hosts the fidelity table |
| `templates/scripts/README.md` · `gce-comparators.{ps1,sh}` | The script set itself, and the `check:` declaration reference |
| `generators/team-topology-generator.md` | GOV-TT-008/009 — set-level rules computed through this same envelope |
| `common/build-method-resolution.md` | Resolves the enforcement surface; `docs-only` raises `ENF-001` |
| `ai-tge/…/common/observation-fidelity.md` | The fidelity vocabulary this file reuses rather than re-invents |
| (AI-DWG) `baseline/baseline-generation.md` | Emits the optional per-element `check:` block the scripted comparators read |

---

## Output validation

- [ ] Every governed-element type is declared `scripted` or `llm-assessed` — no type is silently unclassified
- [ ] Every scripted verdict arrives as a `gce-comparator/1` envelope; the engine classifies but never re-measures
- [ ] Exactly three statuses; `unmeasurable` always carries a reason code
- [ ] A declared-but-absent artifact is `fail`; an unparseable or undeclared one is `unmeasurable` — the three causes are never collapsed
- [ ] Comparator output contains no timestamp, no absolute path, and no unsorted collection
- [ ] Every governed element produces a coverage row, pass or fail or unmeasured
- [ ] Initial fidelity is `❌ Unknown`; `❌ Unknown` is read as `⚠️ Degraded` by every consumer
- [ ] Coverage is disclosed in the artifact **and** `gce-state.md` **and** the scan summary — all three
- [ ] A missing script set degrades to `unmeasurable` + a stated reason, never to silent LLM assessment

---

*Developer-side design detail · AI-GCE comparator execution contract · © Mohammad Maheri*
