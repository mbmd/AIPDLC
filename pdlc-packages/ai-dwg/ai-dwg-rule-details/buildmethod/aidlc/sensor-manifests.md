<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Sensor Manifests — emission as a plugin, and the contributions that bind them

> **Load this file** during step 5 of the `aidlc/` emitter. Authority: `common/aidlc-v2-output-contract.md` §4. **Completed at merged item 25**, and **migrated on 2026-09-14 from project-tier `.sh` check scripts to plugin-contributed `.ts` workers** (see "What changed and why" below). It establishes the emitter call site, the naming contracts, the plugin seam, and the binding responsibility, plus the per-manifest field population, the `.ts` worker emission, and the pairing declarations. Depends on merged item 23 (the neutral-format intermediate this renders from) and item 24a (the strength→mechanism resolution that decides which checks become sensors).

## What changed and why (2026-09-14) — read this before editing anything below

Every manifest this emitter produced was **inert, and had been from the start**. The manifests set `command: bash .governance/sensors/<id>.sh`; the engine's sensor dispatcher (`resolveScriptPath()`) accepts **only** a token ending `.ts`, or the token pair `engine sensor-*`. Anything else is refused with *"manifest command lacks a .ts script"* and `exit 1`. A `.sh` command has neither form. Thirteen correctly-named, correctly-registered, correctly-paired governance checks never ran, and nothing reported it — the exact silent-drift shape the naming contract and `INV-L1-014` exist to prevent, landing one layer below where anyone was looking.

Three further hard stops sat behind that one, and they are why "just change `bash` to `bun`" would not have been enough:

| Hard stop | Consequence |
|---|---|
| Even given a `.ts` token, **only the basename survives** — it is joined to the **engine's own** tools directory | A project-tier path is **structurally unreachable**. Where the script sits cannot be expressed in `command:` at all |
| `spawnSync` runs with **no `shell: true`** | The `command:` string never reaches a shell, so it is not a shell line however it is written |
| A non-bundled sensor whose resolved script is absent is refused | The worker has to be somewhere the engine already looks — which, for anything we author, means a **plugin** |

The plugin contribution seam is the engine's **sanctioned** extension path, and it was validated end to end against a real installed AI-DLC 2.8.2 (validate → build → sync → bind → fire → reverse cleanly). It fixes dispatch **and** removes the human wiring step in the same change, which is why the instruction-file model below is retired rather than repaired.

## Location — the emitted plugin, not a project-tier directory

AI-DWG emits **one plugin** carrying all applicable sensors:

```
<plugin-root>/
├── .aidlc-plugin/plugin.json              ← declares the contributes map
├── sensors/aidlc-<id>.md                  ← one manifest per emitted sensor
├── tools/aidlc-sensor-<id>.ts             ← one worker per emitted sensor
└── contributions/<phase>/<stage>.md       ← one per targeted stage; carries adds.sensors
```

The manifest path is `<plugin-root>/sensors/aidlc-<id>.md` — **never** inside the engine's shipped framework directory (it rejects that), and **no longer** in a flat project-tier `sensors/` directory. This remains the **only** tool-scoped part of the `aidlc/` tree: the emitter calls the active platform adapter as a **path-resolution service** to learn where the plugin root and `{{HARNESS_DIR}}` are for this platform (the seam described in `buildmethod-model.md`). Everything else in the tree is tool-neutral.

`plugin.json` declares exactly three contribution kinds — **no stages and no scopes**. A sensors-only plugin was confirmed to validate and compose cleanly:

```json
{
  "name": "pdlc-sensors",
  "version": "{version}",
  "description": "PDLC governance sensors emitted by AI-DWG.",
  "dependencies": ["core"],
  "aidlc": {
    "contributes": {
      "overlays": "contributions/",
      "sensors": "sensors/",
      "tools": "tools/"
    }
  }
}
```

## Naming — two hard contracts, both with SILENT failure modes

**Manifest naming.** The compiler discovers manifests by a pattern requiring the `aidlc-` prefix, and the `id:` field must equal the filename **minus that prefix**. A file without the prefix is **silently skipped — no error, no warning**. This is why `INV-L1-014` guards the three-way reconciliation (filename ↔ `id:` ↔ the frozen registry), and why TR-819 is P1-BLOCKER.

**Worker naming (added 2026-09-14).** `resolveScriptPath()` takes **only the basename** of the first `.ts` token in `command:` and joins it to the engine's own tools directory — **the path in `command:` is discarded**. The worker's basename is therefore the entire binding, and it MUST be `aidlc-sensor-<id>.ts`. A `command:` whose path reads plausibly but whose basename does not match resolves to a file that is not there (*"per-sensor script missing on disk"* → `exit 1`).

> **`{{HARNESS_DIR}}` in `command:` is conventional, not functional.** It is written because it documents where the worker lives after `plugin build` copies it, not because the dispatcher reads it. MUST NOT be "corrected" to some other path on the assumption that the path is what binds — it is not, and changing it changes nothing, which is precisely what makes the mistake durable.

## The manifest set — frozen registry (contract §4, item-2-corrected IDs)

The emitter writes exactly the manifests in the frozen registry, with the `id:` values fixed there. The owning generators + corrected rule IDs are in the contract; the emitter does not re-derive them. (The set includes `pdlc-architecture`, `pdlc-api-contract`, `pdlc-module-boundary`, `pdlc-data-classification`, `pdlc-domain-context`, `pdlc-domain-purity`, `pdlc-sensitive-data`, `pdlc-auth-presence`, `pdlc-injection-patterns`, `pdlc-migration-safety`, `pdlc-a11y` — AI-GCE-owned — and `pdlc-test-coverage` — AI-TGE-owned.)

> **`pdlc-injection-patterns` joined the registry on 2026-09-12, not on 2026-09-01.** This file has named `aidlc-pdlc-injection-patterns` among the three gate-fired pairings, and required its worker's emission, since item 25 — while the frozen §4 registry (frozen at item 9, before the sensor was built at item 24d) carried no row for it. The row now exists. Nothing about the emission changes; what changes is that the emitter is now *permitted* to emit what this file already told it to, and `INV-L1-014`'s three-way match can actually close.

### The one conditional manifest — `pdlc-guardrail-freshness` (contract change 2026-09-08)

`aidlc-pdlc-guardrail-freshness.md` is the **only** row in the registry that is not emitted unconditionally. Emit it **when and only when** `.governance/workspace-manifest.yaml` carries `setMembership` — i.e. this workspace is a member of a Layer-2 set and therefore *has* a canonical guardrail set it can be stale against. Skip it entirely for a single workspace; the check has no referent there, and a sensor that can only ever return `unmeasurable` is worse than an absent one because it still consumes a stage import.

| Field | Value for this manifest |
|---|---|
| `id` | `pdlc-guardrail-freshness` |
| `kind` | `deterministic` (a version-string comparison — no judgement) |
| `fire_on` | `gate` — it must fire **before work starts**, not on a write |
| `default_severity` | `blocking` (permitted precisely because `fire_on: gate`) |
| `matches` | omitted — gate-fired manifests may omit the glob |
| `category` | `governance` |
| `command` | `bun {{HARNESS_DIR}}/tools/aidlc-sensor-pdlc-guardrail-freshness.ts` |
| `timeout_seconds` | `5` — a document check, not a code scan |

**The worker** (`tools/aidlc-sensor-pdlc-guardrail-freshness.ts`, emitted alongside the manifest on the same division of labour as every other worker — AI-DWG emits, the engine binds) reads the two values named in `reconciliation/guardrail-sync.md` §"Where `guardrailVersion` actually lives": the member's own `.governance/guardrail-stamp.yaml` and the canonical version the last sync pushed into it. It compares strings and reports `pass: false` when they differ. It does **not** reach across the network to the Layer-2 control plane — a Layer-3 workspace cannot assume it can see Layer 2, and a sensor that fails when the network is down would block a developer for a reason unrelated to guardrails. Freshness of the *stamp itself* is the CI job's responsibility (`flows/workspace-set-control-plane.md` §`sync-guardrails.yml`); this sensor only reads what that job left behind, and reports `unmeasurable: no-stamp` when there is no stamp file at all rather than passing.

> **Why `unmeasurable: no-stamp` rather than a failure.** A missing stamp means the sync has never run in this workspace, which is a *setup* problem, not a *staleness* problem — and blocking a developer's gate on it would punish the wrong person for a control-plane omission. It surfaces as a coverage gap in AI-GCE's roll-up, where the people who own the control plane will see it.

## Wiring — what makes a manifest actually fire

A manifest is a **pure capability descriptor** with no stage-targeting field. Each **stage** declares which sensors it imports; the compiler resolves those declarations and throws on an unknown id. **A manifest no stage imports never fires.** So the emitter ALSO writes, per targeted stage, a contribution file:

```markdown
---
target: {stage-slug}
plugin: pdlc-sensors
adds:
  sensors:
    - pdlc-{id}
---
```

At `aidlc plugin sync`, the compose hook **set-unions** those ids into the target stage's own frontmatter and records what it wrote to an ownership sidecar (`plugin-contrib-pdlc-sensors.json`), which the engine's own prune path can reverse exactly. **No human edits any stage file, and AI-DWG still edits none** — it does not own the engine's stage files, and under this model it does not need to.

> **⚠️ Indentation is load-bearing and fails QUIETLY.** The compose hook parses this block with two anchored patterns — the `sensors:` key at **exactly two spaces**, each entry at **exactly four**. A mis-indented entry is **not an error**: it is dropped, compose writes a line to its drops log, and the sync reports success while binding nothing. That is the same silent-green shape as the defect this whole migration fixes. The emitter MUST write the block at exactly that indentation, and any verification MUST read the drops log **even on an apparent pass**.

**Target-stage selection.** The stage a sensor binds to derives from its `fire_on` + `category`, exactly as the retired instruction file's `target stage` column did — a gate-fired security sensor binds at the phase gate stage, a write-fired architecture sensor binds at the construction write stage. What changed is not *how the target is chosen* but *who applies it*: the engine now does, from a declaration, rather than a human from an instruction row.

**`.governance/AIDLC_SENSOR_WIRING.md` is RETIRED.** It existed only because nothing could apply the binding automatically. Do not emit it, and do not reintroduce an "applied? ☐" column anywhere — a tick box is a claim about human action, and the sidecar is evidence about engine action. **AI-GCE verifies the composition landed** (contract §7a Clause 3) by reading the sidecar and the target stage's frontmatter.

### The consumer builds and syncs — and that step can fail on its own

AI-DWG is a one-shot generator: it writes the plugin and exits. Activation is the **consumer's** four-step path, on the consumer's machine:

```bash
aidlc plugin validate <plugin-root>
aidlc plugin build <plugin-root> --harness {harness}
# install the built projection via the harness's plugin mechanism, then:
aidlc plugin sync
```

> **⚠️ The binding does not survive an AI-DLC upgrade — the generated README MUST carry the re-sync step.** Engine replacement restores the **stock stage graph**, un-binding every plugin-contributed sensor. `aidlc plugin sync` therefore has to be re-run after **every** AI-DLC upgrade, not only at first install. This is the one operational obligation the plugin model adds over the retired project-tier model, and it fails in the familiar direction if skipped: the sensors stop firing and nothing announces it. Emit it as a numbered step in the workspace's own README, beside the install steps — not as a footnote.

> **Windows caveat — state it in the generated README, do not hide it.** On the compiled **Windows** release binary, `plugin validate` / `plugin build` were observed unable to resolve their own bundled compose-hook template. This is a **general packaging gap in the engine**, not a defect in what AI-DWG emits — it was reproduced against the engine's own shipped example plugin. The documented workaround is running the plugin tooling from a cloned source tree via `bun`.
>
> **The emission does not assume the build succeeded, and that is the whole safeguard.** An unbuilt or unsynced plugin writes no ownership sidecar and adds no id to any stage frontmatter, so AI-GCE's verification reports it as **unwired** — a loud, visible setup finding. This is the property the retired model lacked: a `.sh` manifest sat on disk looking installed and was refused invisibly at dispatch. A plugin that fails to build **looks** unbuilt. Never report a sensor as live on the strength of having emitted it.

---

## Rendering a manifest FROM the neutral intermediate (merged item 25)

Each manifest is a **render of AI-GCE's neutral intermediate** (`ai-gce/…/rendering/neutral-intermediate.md`, merged item 23) into the engine's §4 field set — the sensor render of the same source the hook render draws from. The emitter never re-derives the check; it re-expresses the intermediate's `checkLogic` + `glob` into the manifest's `command` + `matches`. This is the same "re-express, never re-derive" boundary the whole build holds, and the 2026-09-14 migration **did not move it** — only the rendering target changed, from a `.sh` script to a `.ts` worker. The mechanism decision (is this check a sensor at all, and gate- or write-fired?) is already made by AI-GCE's `common/strength-to-mechanism.md` (merged item 24a) — the emitter reads the resolved mechanism, it does not decide it.

### Field population — intermediate → §4 front-matter

| Manifest field | Populated from | Rule |
|---|---|---|
| `id` | the frozen registry (contract §4) | Never invented — equals filename minus `aidlc-`. `INV-L1-014` guards the three-way match |
| `kind` | fixed | Always `deterministic` — the only value the engine accepts (it rejects LLM-evaluated sensors at parse time) |
| `command` | the intermediate's `checkLogic`, rendered as a `.ts` worker | **MUST contain a token ending `.ts`**: `bun {{HARNESS_DIR}}/tools/aidlc-sensor-<id>.ts`. No flags — the dispatcher appends `--stage`/`--file-path`/`--output-path`. Only the **basename** binds |
| `matches` | the intermediate's `glob` (DERIVED from `tech-stack.md` + `module-structure.md`) | A write-fired manifest with an empty `matches` **never fires** — must not be empty. Gate-fired manifests may omit it |
| `fire_on` | the intermediate's `fireMoment` | `write` (default) or `gate` — the three gate-fired security sensors (item 24d) carry `gate` |
| `default_severity` | the resolved strength + `fire_on` | `advisory` default; `blocking` **only** with `fire_on: gate` (a write-fired sensor cannot block — that is the secrets/PII pre-write hook's job, item 24c) |
| `description` | the intermediate's `statement` | One line, human-readable |
| `category` | the intermediate's `class` | `security` / `data` / `architecture` / … |
| `input_schema` / `output_schema` | the check's I/O shape | Per the engine's schema convention |
| `timeout_seconds` | check target | 30 for a code check, 5 for a document check |

### The pairing declaration (depends on item 24a)

Every mechanisable rule AI-GCE emits to `memory/` carries a `pairing:` field — either `pairing: aidlc-pdlc-<id>` (the sensor that verifies it) or `pairing: feedforward-only` (no automated check exists). The manifest and the rule name **the same `aidlc-pdlc-<id>`**, so the engine's health check can report any rule whose named sensor is not bound as a **visible coverage gap** rather than a silent orphan. The three gate-fired sensors' pairings (`aidlc-pdlc-auth-presence`, `aidlc-pdlc-injection-patterns`, `aidlc-pdlc-migration-safety`) come straight from `ai-gce/…/common/gate-fired-sensors.md` (item 24d); the emitter reads them, it does not mint them.

### The `.ts` worker emission (division of labour)

For every emitted manifest the emitter also writes a worker at `<plugin-root>/tools/aidlc-sensor-<id>.ts`. Workers are **deterministic** (pattern match / structural check only — no judgement, so they clear the engine's parse-time filter) and are **templates**: the glob and per-language patterns DERIVE from `tech-stack.md`. Most check bodies already exist in their owning AI-GCE generators; the **injection** check is the one AI-GCE authored fresh (item 24d, covering `SEC-10/11/12`).

**The worker's contract with the dispatcher** — get this wrong and the failure is, again, quiet:

| Worker behaviour | Dispatcher's reading |
|---|---|
| `exit 0` + stdout JSON with `pass: false` | **FAILED** — a detail file is written under `<record>/.aidlc-sensors/<stage-slug>/` |
| `exit 0` + stdout JSON with `pass: true` | **PASSED** |
| Anything else (non-zero exit, unparseable stdout) | **PASSED, with a script-error note** — i.e. a crashing worker reads as a pass |

> **That third row is why a worker must not signal failure by exiting non-zero.** The `.sh` model's `exit 1` convention is exactly inverted here: under this dispatcher a non-zero exit is not "the check failed", it is "the check is broken", and it resolves to **PASSED**. Every emitted worker MUST exit 0 and express its verdict in the JSON `pass` field, and MUST wrap its own I/O so an unreadable input produces a reported `unmeasurable`, never a throw.

The dispatcher appends `--stage <slug>`, plus `--output-path`/`--file-path`. The worker reads the brownfield baseline date from `.governance/baseline-manifest.yaml` itself, since `command:` cannot carry flags.

> **Why this still honours "no automation in v1" rather than overturning it.** AI-GCE never owns a running event loop; it ships a **declaration** (the manifest + the `pairing:`) and a **worker**. What the migration adds is that the *binding* is now also a declaration (`adds.sensors`) applied by the engine's own compose step, rather than an instruction a human retypes. The check still appears inside the engine's own flow, at a gate, with its confirmation and audit row. We auto-fire nothing.

## Output validation

- [ ] Every manifest in the frozen registry (contract §4) is emitted with `id` = filename minus `aidlc-` (INV-L1-014 three-way match).
- [ ] `kind: deterministic` on every manifest; no LLM-evaluated sensor.
- [ ] Every `command` contains a token ending `.ts`; **no `.sh` command is emitted anywhere** (regression check for the retired project-tier form).
- [ ] Every `command`'s `.ts` **basename** is exactly `aidlc-sensor-<id>.ts` and a worker of that basename exists in `tools/`.
- [ ] Write-fired manifests carry a non-empty `matches`; `default_severity: blocking` appears ONLY with `fire_on: gate`.
- [ ] Each manifest and its paired `memory/` rule name the same `aidlc-pdlc-<id>` (or the rule carries `pairing: feedforward-only`).
- [ ] `.aidlc-plugin/plugin.json` declares `overlays`/`sensors`/`tools` and **no stages, no scopes**.
- [ ] One `contributions/<phase>/<stage>.md` per targeted stage, `adds.sensors` at **exactly two-space key / four-space entry** indentation.
- [ ] Every emitted worker exits 0 and reports its verdict via the JSON `pass` field — **never** by a non-zero exit (which reads as PASSED).
- [ ] `.governance/AIDLC_SENSOR_WIRING.md` is **NOT** emitted; no "applied? ☐" tick column is reintroduced.
- [ ] The generated README states the consumer's `validate` → `build` → install → `sync` path, the **post-upgrade re-sync obligation**, and the Windows packaging caveat.
- [ ] `checkLogic` + `glob` in each manifest match the neutral intermediate exactly (re-expression, not re-derivation).

---

*Developer-side design detail · AI-DWG `aidlc/` sensor manifests · © Mohammad Maheri*
