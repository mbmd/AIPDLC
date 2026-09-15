<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Sensor-Wiring Verification — confirm an emitted manifest is actually bound to a stage

> **Load this file** under `buildProfile: aidlc` when AI-GCE runs its post-generation verification (the V1–V10 pipeline, `common/validation-rules.md`). It closes the one failure mode the sensor model has: **a manifest no stage imports never fires, silently.** AI-GCE reads the bootstrap record's `seeded.sensors`, the plugin's **ownership sidecar**, and the target stage's own frontmatter, and reports any emitted manifest that is not bound — a finding, never a silent pass. *(Migrated 2026-09-14: binding moved from a human-applied instruction file to an engine-composed plugin contribution, so this verification now reads **evidence of what the engine did** rather than inferring what a person did.)* This is merged item 26, ledger row A50 (the last new-work item). Loaded **on demand**, never into the always-loaded dispatcher (CC-2). `TR-819`.

## The silent failure this catches

Under `aidlc`, AI-DWG emits the sensor **plugin** — each manifest, its `.ts` worker, and an `adds.sensors` contribution per targeted stage — but **AI-DWG does not edit v2's stage files** (item 25). The binding is applied by the engine's own `aidlc plugin sync`, which the **consumer** runs. The v2 compiler discovers a sensor only through a **stage's import declaration**; a manifest that sits on disk with no stage importing it is **skipped with no error and no warning**. So a governance check can be fully authored, correctly named, and completely inert — the exact silent-drift shape `INV-L1-014` and the frozen naming contract exist to prevent. Someone has to **confirm the binding landed**, and that someone is AI-GCE (it is the continuous compliance companion; AI-DWG is a one-shot generator that has already exited).

**Three ways the binding can be absent, and they are not distinguishable without looking.** (1) The consumer never completed the plugin activation path (`aidlc plugin validate` → `build --harness <h>` → install → `sync`). (2) The sync ran and **silently dropped** the contribution — a mis-indented `adds.sensors` entry is written to a drops log, not raised as an error. (3) The engine was **upgraded**, which restores the stock stage graph and un-binds every plugin-contributed sensor until `plugin sync` is re-run. **All three MUST be reported, and none is ever read as “not yet checked”** — but they are told apart by the evidence, and the report should say which, because the remedies differ.

## What AI-GCE reads — `seeded.sensors` in the bootstrap record

The bootstrap record `.governance/aidlc-bootstrap.yaml` (AI-DWG, item 17; frozen contract §6) carries a `seeded.sensors` field with three states:

| `seeded.sensors` | Meaning | AI-GCE's response |
|---|---|---|
| `none` | No manifests were emitted (e.g. a build method with no sensor surface, or nothing sensor-convertible) | Nothing to verify — pass |
| `manifests-only` | AI-DWG emitted the sensor **plugin**, but its composition into the engine has **not** been confirmed | **Report** each manifest as present-but-unbound; do **not** assume the checks are live (contract §7a Clause 3) |
| `wired` | The engine composed the bindings and left machine-readable proof | Pass — the manifest is bound to a stage. **Bound is not the same as blocking** — see "What this verification asserts" below |

`manifests-only` is the **honest default** AI-DWG writes (item 17): it does not claim the sensors are live because it cannot compose the plugin itself — it has exited before the consumer runs `plugin sync`. AI-GCE's verification is what moves the workspace's understanding from "a plugin exists" to "the sensors fire" — and until it can confirm `wired` **from evidence**, it says so rather than reporting green.

> **`wired` rests on evidence, not on inference.** Before the 2026-09-14 migration, `wired` meant *“someone applied the instruction file”* — a claim about human action that nothing could check directly. It now means *“the engine composed the binding and recorded what it wrote”*, which is a fact on disk. That is the point of the change: the previous definition could only ever be asserted, and an assertion is what let thirteen refused sensors read as wired.

## The verification procedure

Run this under `buildProfile: aidlc` only (no other build method emits v2 sensor manifests — `N/A` elsewhere, per `common/build-method-resolution.md`):

1. **Read the emitted manifest set** — the `aidlc-*.md` files in `<plugin-root>/sensors/` (the frozen §4 registry AI-DWG wrote).
2. **Read the declared bindings** — the `adds.sensors` lists in `<plugin-root>/contributions/<phase>/<stage>.md`. This is what *should* have been composed.
3. **Read `seeded.sensors`** from `.governance/aidlc-bootstrap.yaml`.
4. **Cross-check the pairing declarations** — every `memory/` rule carrying `pairing: aidlc-pdlc-<id>` must name a manifest that exists; a rule paired to a non-existent manifest is a coverage gap (the mirror of a manifest with no rule).
5. **Confirm each declared binding is composed RIGHT NOW.** The two available sources answer different questions, and the order matters:
   a. **the target stage's own frontmatter** — its `sensors:` list carries the id. This is **current state**, and it is authoritative;
   b. **the ownership sidecar** `plugin-contrib-pdlc-sensors.json` — a record of what compose *once wrote*. **Corroborating, never sufficient on its own**;
   c. failing both, `seeded.sensors: wired` as the engine's own confirmation — weakest, and never overrides (a).
   **A declared binding with no frontmatter id is UNWIRED**, whatever the sidecar or `seeded.sensors` say.

> **⚠️ Sidecar present + frontmatter id absent = STALE BINDING, and it has a specific cause.** AI-DLC's plugin lifecycle restores the **stock stage graph on engine replacement**, so an upgrade un-binds every plugin-contributed sensor while leaving the sidecar — a record of a binding that no longer exists — sitting on disk. Reading the sidecar as proof would report `wired` for thirteen sensors that stopped firing at the last upgrade: the original silent-green failure, rebuilt on the new mechanism. **Report this case by name** — *"stale binding: the engine was likely upgraded since the last sync; re-run `aidlc plugin sync`"* — rather than folding it in with a never-built plugin, because the remedy differs and so does what it says about the workspace.
6. **Check the compose drops log even on an apparent pass** — `.aidlc-hooks-health/plugin-compose-pdlc-sensors.drops`. A mis-indented `adds.sensors` entry is **dropped and logged, not failed**, so a sync can report success while binding nothing. A drops entry naming one of our contributions is a finding in its own right, and it is the one failure this pass would otherwise inherit from the model it replaced.
7. **Check the worker resolves** — for each manifest, the `.ts` **basename** in `command:` must exist in the plugin's `tools/`. The dispatcher discards the path and keeps only the basename, so a mismatch resolves to a missing script and the sensor is refused at dispatch even when perfectly bound.
8. **Report the outcome** — see below. This is a **reportable finding**, not a silent pass: an emitted-but-unbound manifest is surfaced to the user exactly like any other V-category failure.

## The report — never a silent green

```
SENSOR-WIRING VERIFICATION (aidlc only)
  Manifests emitted:        {n}  (frozen §4 registry)
  Bindings declared:        {n}  (adds.sensors across contributions/)
  seeded.sensors:           {none | manifests-only | wired}
  Composition evidence:     {sidecar | stage-frontmatter | none}
  Bound (composition confirmed):        {n}/{m}
  Unbound (declared, not composed):     {n}   ← each listed by id + target stage
  Dropped by compose (drops log):       {n}   ← each listed by id + target stage   ⚠️ silent-green class
  Workers unresolvable (basename miss): {n}   ← each listed by id + command basename
  Rules paired to a missing manifest:   {n}   ← each listed by rule id + named pairing
  Verdict: {✅ all bound | ⚠️ {n} sensors emitted but not firing — run `aidlc plugin build` + `aidlc plugin sync`}
```

An `⚠️` verdict names each unbound manifest with its target stage and the command that would compose it. AI-GCE does **not** apply the binding itself — that boundary belongs to the engine's `plugin sync` (item 25); AI-GCE's job is to make the gap **visible** rather than let a governance check silently never run.

> **The most common cause of a fully-unbound report is that the plugin was never built.** The consumer's activation path (`validate` → `build --harness <h>` → install → `sync`) runs on their machine, and on the compiled **Windows** release binary `plugin validate`/`plugin build` have been observed unable to resolve their own bundled compose-hook template — a general engine packaging gap, reproduced against the engine's own shipped example plugin, worked around by running the tooling from a cloned source tree via `bun`. **Say this in the report when every sensor is unbound**, rather than listing thirteen identical findings as if each were its own problem: one unbuilt plugin is one finding with thirteen symptoms.

## What this verification asserts — wiring, not enforcement

**AI-GCE verifies that a sensor is *wired*. It does not, and cannot, assert that the sensor *blocks*.** Those are two different claims and only the first one is ours to make. The distinction matters because a reader who takes `wired` to mean "this check now stops bad work" would be wrong in a way nothing here would correct.

Whether a wired sensor blocks anything is decided by the **build engine**, not by PDLC, and it turns on the sensor's fire moment:

| Fire moment | Declared `blocking` is… | Consequence for this verification |
|---|---|---|
| `fire_on: gate` | **Honoured.** A failing gate-fired sensor holds the gate — verified pass required, with a receipted override the engine's autonomous mode can neither offer nor accept. | `wired` means the check genuinely gates. This is the moment PDLC's three security-class sensors use (`common/gate-fired-sensors.md`). |
| `fire_on: write` | **Not honoured.** The engine's stage protocol states that a write-fired sensor *"remains advisory in this release, even when the manifest declares `blocking`"*. | `wired` means the check reports. It does **not** block, however the manifest is written. |

**The engine's own sensor set is entirely advisory.** Every framework-shipped manifest carries `default_severity: advisory`; none blocks. A blocking sensor exists in a workspace only because **we** authored it. So "sensors are shipped" and "sensors enforce" are separate facts, and only the first is true by default.

**Why this is stated here rather than assumed.** A manifest can be correctly authored, correctly named, correctly bound — everything this file checks — and still never stop anything, because the severity it declares is not the severity the engine applies. That is the same shape as the silent failure this file already exists to catch, one level further down: the first version made a check that never runs look live; this one would make a check that never blocks look enforcing. Reporting `wired` while implying enforcement would reintroduce the problem in a place nobody would look for it again.

> **Verified against the engine at 2.8.1 (2026-09-08).** The write-fired limitation is tracked upstream and was open at that reading. This claim is version-pinned on purpose: if the limitation is lifted, the table above changes, and the change should be detected deliberately rather than assumed. Re-verify before relying on it.

## Promoted lessons are verified here too (R8)

**Durability = enforcement.** When a cross-team learning is promoted (`../templates/learnings-rollup.md` §Promotion), its durable home is a Layer-2 canonical rule, a contract policy, or a spine entry — never v2's memory file, which PDLC neither owns nor can guarantee. Where the promoted rule is mechanisable, it gets a **paired sensor**, and that sensor is verified here like any other.

This closes the loop R8 exists for. A promotion that produced a rule nobody enforces has moved the learning from one place it can silently stop mattering to another:

| Where a promoted learning can go inert | Caught by |
|---|---|
| Rule written, no sensor emitted | The pairing cross-check (step 4) — a rule declaring `pairing: aidlc-pdlc-<id>` whose manifest does not exist |
| Sensor emitted, no stage imports it | The wiring check (step 5) — the silent failure this whole file exists for |
| Rule present but its file is `status: deprecated` | Mode 5's seeded-memory presence check (`flows/set-governance.md` Step 6b) — reported as loudly as a missing rule, because a deprecated rule reads as covered while binding nobody |

**A promoted lesson is verified as a rule, not as a lesson.** Nothing here reads `learnings-rollup.md` or knows a rule's provenance — once promoted, the learning **is** a canonical rule and is checked by exactly the same machinery as every other. Giving promoted rules their own verification path would create a second thing to keep working, and the whole point of promotion is to stop the learning depending on special handling.

---

## Why AI-GCE owns this and AI-DWG does not

AI-DWG is a **one-shot generator**: it emits the workspace and exits, so it cannot observe whether a later binding step succeeded. AI-GCE is the **continuous compliance companion**: it runs its verification pipeline after generation and on every re-derivation, so it is the engine positioned to notice that a manifest never got wired. This is the same division item 25 set, with one seam narrowed by the 2026-09-14 migration — AI-DWG **declares** the binding and emits the worker; the engine's `plugin sync` **applies** it; AI-GCE **verifies** it landed. Three owners, one seam each, no one editing another's files — and the step that used to require a human now does not.

## Preserves capability, only verifies delivery (INV-L2-022)

This item adds a **check on the delivery mechanism**, not a change to any governed capability. It does not move a capability cell — it makes the `aidlc` sensor path honest by ensuring an emitted check is confirmed live rather than assumed live. Ledger A50 flips to ✅ here: its emission half was in place at item 25 (AI-DWG writes the sensor plugin — manifests, `.ts` workers, and the `adds.sensors` contributions that bind them), and its **verification half** — AI-GCE reading `seeded.sensors` and reporting unwired manifests — is what this file adds.

## Interaction with other files

| Related | Relationship |
|---|---|
| `common/build-method-resolution.md` | Names this verification in its `aidlc` column ("**Verify** `seeded.sensors` … landed, §7a Clause 3"); this file is the procedure behind that row |
| `common/validation-rules.md` | The V1–V10 pipeline this runs alongside under `aidlc` — an unwired manifest is a reportable finding like any V-category failure |
| `ai-dwg/…/buildmethod/aidlc/sensor-manifests.md` (item 25) | The **emission half** — writes the plugin (manifests + `.ts` workers + `adds.sensors` contributions); this file is the **verification half** |
| `ai-dwg/…/buildmethod/aidlc/bootstrap-record.md` (item 17) | Owns `seeded.sensors` — the field this verification reads (`none` / `manifests-only` / `wired`) |
| `common/gate-fired-sensors.md` (item 24d) | Defines the three gate-fired sensors whose wiring this verifies |
| `common/aidlc-v2-output-contract.md` §7a Clause 3 (AI-DWG) | The frozen authority for the verification responsibility |
| `../templates/learnings-rollup.md` §Promotion | Where a promoted learning acquires a durable home; if that home is an enforced rule with a sensor, this file verifies it is wired |
| `../flows/set-governance.md` Step 6b | The set-level presence check — the same durability question asked of the *seeded* rules rather than the promoted ones |

## Output validation

- [ ] Runs under `buildProfile: aidlc` only (N/A elsewhere — no other method emits v2 sensor manifests).
- [ ] Reads `seeded.sensors` and treats `manifests-only` as present-but-not-firing (never assumes live).
- [ ] Every emitted manifest is checked for a composed binding; unbound manifests are listed by id + target stage.
- [ ] Composition is confirmed from the **target stage's frontmatter** (current state, authoritative); the ownership sidecar corroborates but is **never sufficient alone**, and `seeded.sensors` never overrides the frontmatter.
- [ ] **Sidecar-present-but-frontmatter-absent is reported as a named STALE BINDING** (likely an engine upgrade since the last sync), distinct from a never-built plugin.
- [ ] The compose **drops log** is read even on an apparent pass (a dropped contribution reports success while binding nothing).
- [ ] Each manifest's `command:` `.ts` **basename** is confirmed present in the plugin's `tools/`.
- [ ] Rules paired to a missing manifest are reported as coverage gaps.
- [ ] An unbound manifest is a **reportable finding**, never a silent pass — including when the cause is a plugin the consumer never built.
- [ ] A wholly-unbound result names the likely unbuilt/unsynced plugin as ONE finding, not one per sensor.
- [ ] AI-GCE does NOT apply the binding — it reports; the consumer's `aidlc plugin sync` applies it.
- [ ] A promoted cross-team learning that became an enforced rule with a paired sensor is verified by this same pass — no separate provenance-aware path.
- [ ] The report claims **wiring only**. It never states or implies that a wired sensor blocks — a write-fired sensor is advisory whatever its manifest declares, and the engine's own sensor set is advisory throughout.

---

*Developer-side design detail · AI-GCE sensor-wiring verification · © Mohammad Maheri*
