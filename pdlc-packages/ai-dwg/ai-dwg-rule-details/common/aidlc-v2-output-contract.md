<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# AI-DLC v2 Output Contract (FROZEN) — the `aidlc/` build-method surface

> **Load this file** whenever generating under the AI-DLC build method (`buildProfile: aidlc`), or when AI-GCE / AI-TGE need to know the exact shape AI-DWG emits for AI-DLC v2. This is the **frozen interface** the three packages build against — the equivalent, for the AI-DLC build method, of the frozen interface the spec-driven method already has.

**Status: FROZEN.** Changes here require contract-change deliberation — update this file first, then propagate to AI-DWG, AI-GCE, and AI-TGE together. This file is the committed form of the compatibility design's §18 (build item P0 / merged item 9).

> **Contract-change log.** Every deliberated change to this frozen file is recorded here, newest first, so a consumer can tell what moved and when without diffing history.
>
> | Date | Change | Sections | Reason |
> |---|---|---|---|
> | 2026-09-14 | **§4's emission model migrated from project-tier `.sh` check scripts to plugin-contributed `.ts` workers**, and the wiring model from a human-applied instruction file to an engine-composed `adds.sensors` contribution. `command:` becomes `bun {{HARNESS_DIR}}/tools/aidlc-sensor-<id>.ts`; manifests move from `<project>/{platform-dir}/sensors/` into the emitted plugin's `sensors/`; `.governance/AIDLC_SENSOR_WIRING.md` is **retired** and replaced by `contributions/<phase>/<stage>.md` files carrying `adds.sensors`. §6's `seeded.sensors: wired` is redefined to mean *the engine composed the binding and the ownership sidecar proves it*, rather than *a human ticked an instruction row*. | §4 (location, `command`, wiring), §6 (`seeded.sensors`) | All 13 registry rows emitted `command: bash .governance/sensors/<id>.sh` — a form the dispatcher's `resolveScriptPath()` refuses outright (*“manifest command lacks a .ts script”* → `exit 1`), so **every PDLC sensor was inert, and had been since before the baseline pin**. A live-engine proof run against a real installed AI-DLC 2.8.2 validated the plugin `adds.sensors` seam end to end (validate → build → sync → bind → fire → reverse), which fixes dispatch **and** removes the human wiring step in one change. **Consumers:** **AI-DWG** — changed (`buildmethod/aidlc/sensor-manifests.md` rewritten; `emitter.md` step 5; `templates/aidlc-tree.md` wiring template replaced; `bootstrap-record.md` `seeded.sensors`). **AI-GCE** — changed (`common/sensor-wiring-verification.md` now reads composition evidence; `common/validation-rules.md` V-row; `common/gate-fired-sensors.md` worker path). **AI-TGE** — **unaffected**: it derives from §8/§8a and owns only `pdlc-test-coverage`, whose id, ownership and registry row are untouched — only that manifest's rendering target changes, which AI-TGE does not read. |
> | 2026-09-12 | **§2b's feedforward note corrected — it said B2 does not exist, three days after B2 shipped.** The note read *"detecting that v2 re-decided a locked element anyway is a separate mechanism (design item B2), and until that exists a re-decision surfaces only when a person notices."* **B2 was built on 2026-09-09** — by the §7a Clause 1 split and §7b name pin recorded in the two rows below, implemented as AI-GCE's `engine-design-decision` comparator. The seeding half is unchanged and still `pairing: feedforward-only`; what is no longer true is that nothing checks. | §2b | **The supersession was recorded and the prose was not.** The Clause 1 row below states in terms that it supersedes §2b's "AI-GCE unaffected" assessment — so the author knew, wrote it down in the change log, and left §2b's body saying the opposite. A reader of §2b alone was told there is no verifier; a reader of §7a was told exactly how the verifier is constrained. Propagated the same day to `buildmethod/aidlc/emitter.md`, whose Invariant-6 note carried the same claim. **Consumers:** AI-GCE — unaffected (it already implements the comparator; this corrects the contract's description of it). AI-DWG — changed (`emitter.md` note). AI-TGE — unaffected. |
> | 2026-09-12 | **Two corrections, both to statements this file made that its own consumers contradicted.** **(a) §4 gains the `pdlc-injection-patterns` row** — the registry was frozen at item 9 and the injection sensor was built at item 24d, so its row was never added, while five files already name the id, its pairing and its script. **(b) §7's compliance-log row is reversed**: it read *"Skip generating its own compliance log and process agents"*, which no engine file implements — `common/build-method-resolution.md` keeps the whole observability spine under `aidlc` and narrows only the **re-running** of a check a sensor already ran, and `common/observability-read-and-persist.md` carries a paragraph re-interpreting this very row to mean that. | §4 (row added), §7 (row reworded) | Both defects are the same shape — **a frozen statement that drifted from the behaviour it was freezing**, each discovered while writing the end-to-end PDLC↔AI-DLC knowledge document, which had to read every consumer at once and so saw the disagreement the per-file passes could not. (a) failed silently in both directions (manifest never emitted → a rule paired to a non-existent sensor; or emitted → a registry violation), and (b) described a **capability removal the build's governing principle forbade** — the row would have licensed exactly the subtraction the capability-preservation ledger exists to prevent, and three published documents had already copied it. **Propagation assessed for all three consumers:** **AI-GCE** — changed (README §AI-DLC v2 Sensor Support reworded; the engine's own behaviour was already correct and is unchanged). **AI-DWG** — changed (`buildmethod/aidlc/sensor-manifests.md` registry sentence now lists eleven AI-GCE manifests incl. injection). **AI-TGE** — changed in wording only (`common/traceability-ownership.md` "ten AI-GCE manifests" → eleven); its derivation from §8/§8a and its sole ownership of `pdlc-test-coverage` are untouched. |
> | 2026-09-09 | **§7a Clause 1 scope split + §7b artifact-name pin.** Clause 1's exclusion is narrowed **by writer profile rather than by folder**: the three-writer rules-and-knowledge surface (`memory/*`, engine rule files) stays excluded exactly as before, while the engine's **single-writer design outputs** (`domain-design` → `components`/`decisions`; `contract-design` → `contract-summary`) become comparable — bounded by four constraints: **locked elements only**, absent → `not-applicable`, unparseable → `unmeasurable`, and read-only with no write of any kind into the tree. **§7b (new)** pins the four artifact names, with the four properties a comparator must respect (logical names not filenames · do not derive the `-questions` convention · plugin stages may add names · names are pinned, structure is not). | §7a Clause 1 (narrowed), §7b (new) | (**B2**). The clause read *"the `aidlc/` tree"* while its stated reason covered only *"the rules-and-knowledge surface v2 and the team co-author"* — **it forbade more than its own justification supported**, and B2 sat exactly in the gap. Nobody had opened the question because nothing had needed the answer. Without the split, the §2b marking shipped one day earlier has **no verifier at all** — `locked` stays "a word in YAML" — and a moved boundary is caught only after a sprint of construction by the code-level comparators, which the design calls *"late and lossy"*. **Owner ruling 2026-09-09 (option A), after simulating all three options.** The name pin is the other half: `` recorded that the names were pinned nowhere *including in the watch*, and comparators written against guessed filenames match nothing while reporting *"no re-decision detected"* — indistinguishable from a clean pass. **Propagation assessed for all three consumers:** **AI-GCE** — changed (gains the inception comparator; this supersedes the "AI-GCE unaffected" assessment in the §2b row below, which was correct only while Clause 1 excluded the whole tree). **AI-DWG** — unaffected: it emits the seed and authors no comparator. **AI-TGE** — unaffected: it derives from §8/§8a and owns only `pdlc-test-coverage`. |
> | 2026-09-09 | **§2b design-authority marking** — `locked: true` (v2 affirms) vs `locked: false` **+ a required `delegationBoundary` statement** (v2 may refine within a stated edge), seeded in two places: the policy under `memory/project.md` → `## Architecture`, the per-element marks with the architect-agent knowledge. **No new flag** — the existing `locked` is reused, per the design's own instruction not to add a parallel one. | §2b (new), §3 (routing unchanged, content extended) | (B1). v2's Inception re-derives ground AI-ADLC already decided, and the seeded surface could not say which decisions were settled. **Declared feedforward-only, deliberately:** v2's rules are prose and are not machine-verifiable (its own `pairing: feedforward-only` admission), so the mark is a request and the detection of a re-decision is a **separate, not-yet-built mechanism** (B2 — see the note below). Phrased as an added constraint, never an override, because v2's rule chain is additive with no suppression. **Propagation assessed for all three consumers:** **AI-DWG** — changed (`baseline/baseline-generation.md` gains the field + its validation; `buildmethod/aidlc/emitter.md` gains the emission obligation). **AI-GCE** — unaffected: §7a Clause 1 excludes the `aidlc/` tree from drift detection (`INV-L3-041`), and the marking adds no governed element and no sensor. **AI-TGE** — unaffected: it derives from §8/§8a and owns only `pdlc-test-coverage`. |
> | 2026-09-08 | **`aidlc-pdlc-guardrail-freshness`** added to the §4 registry as the registry's **first conditional entry** (emitted only for a workspace that is a member of a Layer-2 set), and §2 gained the **dated-entry recognition contract** — the shape by which a v2-appended learning entry is told apart from AI-DWG-seeded content. | §2, §4 | (R4 guardrail freshness, R5 memory re-derivation, R6 learnings harvest). Both were behaviours three packages already *described* — “preserve v2-appended dated entries” appears in four files — without anything declaring what one **is**; that made the described behaviour unimplementable. Propagated in the same pass to AI-DWG (`buildmethod/aidlc/memory-reconciliation.md`, `sensor-manifests.md`) and AI-GCE (`common/sensor-wiring-verification.md`, `generators/l3-change-detection.md`); AI-TGE unaffected (it derives from §8/§8a and owns only `pdlc-test-coverage`). |

> **Why this is a separate contract file.** The general `common/output-contract.md` covers what AI-DWG *always* emits (the workspace + steering + docs). This file covers the **conditional** surface emitted **only when `buildProfile: aidlc`** — the `aidlc/` tree, sensor manifests, and the bootstrap record. Keeping it separate stops the always-on contract from implying the `aidlc/` tree is unconditional.

---

## 1. The detection marker — how a consumer knows this contract applies

A consumer reads the workspace manifest at `.governance/workspace-manifest.yaml` and checks one field:

```yaml
buildProfile: aidlc
```

**If and only if** that field reads `aidlc`, everything below is present and this contract applies. The five valid values are `aidlc`, `spec-driven-kiro`, `spec-driven-speckit`, `freestyle`, `manual`; the field is mandatory.

**No new manifest field is introduced.** Consumers dispatch on the two fields that already exist — `platformTargets` for platform capability, `buildProfile` for build method. A third combined field would collapse two independent axes.

---

## 2. Behavioural rules — file and section structure

**Files AI-DWG writes** (under `aidlc/spaces/<space>/`):

| File | Contains |
|---|---|
| `memory/team.md` | Practices that outlive this one project — branching model, review cadence, code style, testing posture |
| `memory/project.md` | This project's specialization — security constraints, architecture rules, domain terminology, accessibility target |
| `memory/phases/ideation.md` | Rules for every Ideation-phase stage |
| `memory/phases/inception.md` | Rules for every Inception-phase stage |
| `memory/phases/construction.md` | Rules for every Construction-phase stage |
| `memory/phases/operation.md` | Rules for every Operation-phase stage |

**File AI-DWG never writes:** `memory/org.md` (v2 supplies org-level defaults).

**Section headings — frozen set.** Plain prose under level-two headings:

| Heading | Source in PDLC | File |
|---|---|---|
| `## Way of Working` | AI-ADLC git workflow + AI-DWG contributing/team-agreement + AI-POLC definition of done | `team.md` |
| `## Code Style` | AI-ADLC technology stack + naming conventions | `team.md` |
| `## Testing Posture` | AI-ADLC quality attributes, or AI-TGE when active | `team.md` |
| `## Deployment` | AI-ADLC infrastructure decisions + AI-DWG CI/CD mapping | `team.md` |
| `## Security` | AI-ADLC security and identity architecture | `project.md` |
| `## Architecture` | AI-ADLC architecture principles + module structure | `project.md` |
| `## Accessibility` | AI-UXD accessibility baseline | `project.md` |
| `## Domain Language` | AI-ADLC ubiquitous language / domain context | `project.md` |
| `## Walking Skeleton` | Optional override only — v2 supplies a default at org level | `project.md` |

**Front-matter on every rule file:**

```yaml
---
status: active                    # active | deprecated | draft
pairing: feedforward-only         # or the id of the sensor that verifies this file's rules
---
```

**`pairing:` is mandatory for us** even though v2 marks it optional: v2's health check reports any unpaired rule as a coverage gap, so omitting it makes a freshly generated workspace look broken on its first health check. `feedforward-only` is the honest declaration that no automated check exists for that file.

**Two surrounding-system behaviours AI-DWG must respect:**

1. **The rules chain is strictly additive** — organization → team → project → phase → stage, nothing overridden. A project rule sits alongside an org default; it does not replace it.
2. **Overlapping headings are reported as possible contradictions.** Keep seeded content specific to this project; do not restate framework defaults (don't write "use trunk-based development" if the org layer already says so).

**Ownership after generation.** These files are `hybrid`: the team edits them, and v2's learning loop appends dated entries to `project.md`/`team.md` at approval gates. AI-DWG reconciliation (Mode 2) treats both as team-modified and preserves additions.

### 2a. Dated-entry recognition — how a v2 append is told apart from seeded content

**Added 2026-09-08.** Four PDLC files already instruct their engines to “preserve v2-appended dated learning entries”, and one now instructs AI-GCE to *harvest* them (the **method learning** change class, `ai-gce/…/generators/l3-change-detection.md`). None of them could be implemented, because nothing said what a dated entry **looks like**. This section says it — and says it as an **observation contract we do not own**, which is what determines its shape.

**We do not control v2's append format.** Freezing an exact syntax would make PDLC wrong the first time v2 changed it, silently: a recogniser that matched nothing would report *no learnings* rather than *format unrecognised*, and re-derivation would then treat a real learning as seeded content and overwrite it. So the contract is a **recogniser with a stated bias**, not a syntax:

| Region of a memory file | Recognised by | Treated as |
|---|---|---|
| **Seeded** | Sits under one of the §2 frozen level-two headings **and** matches what AI-DWG last emitted for that heading (compared against the emission record, not by guesswork) | AI-DWG-owned — re-derivable |
| **Dated append** | Carries a **leading ISO-8601 date** (`YYYY-MM-DD`) at the start of a list item, a level-three heading, or a blockquote, anywhere in the file | v2-owned — **never** re-derived, never edited, never reordered |
| **`<!-- custom -->` block** | The explicit marker | Team-owned — never re-derived (unchanged behaviour) |
| **Anything else** | Everything the three rules above did not claim | **Unrecognised — preserved, and reported** |

**The bias is preserve-on-doubt, and it is the load-bearing part.** An unrecognised region is never re-derived and never treated as absent. It is preserved verbatim and named in the reconciliation report as `unrecognised-region` with its heading and line count. The alternative bias — assume unrecognised means seeded — destroys exactly the content this whole surface exists to protect, and does it silently.

**Version pinning.** Every consumer that reads or preserves these regions records the v2 contract version it assumed (`assumedContractVersion`) beside its output. When v2's format moves, the recorded version is what tells a reader which harvests and reconciliations were performed under the old assumption. A harvest that recognises **zero** dated entries across a member that has been running for a while reports `format-unrecognised`, never `no-learnings` — the two look identical in a count and mean opposite things.

> **This section adds no write.** AI-DWG still never authors a dated entry, and AI-GCE still never writes into the `aidlc/` tree at all (§7a Clause 1, `INV-L3-041`). Recognition is a **read** discipline; it changes what the engines are allowed to overwrite, not what they are allowed to author.

---

### 2b. Design-authority marking — which decisions v2 may revisit, and within what boundary

**Added 2026-09-09 (design item B1).** AI-ADLC decides an architecture; v2's Inception then runs Stage 2.6 Domain Design and Stage 2.8 Contract Design over the same ground. Until now the seeded surface said nothing about which of those decisions were **settled** and which v2 was **welcome to refine** — so v2 had to treat every seeded decision the same way, and a re-decision was indistinguishable from an intended refinement.

**No new flag.** The governed surface already carries `locked` on every element (`baseline/baseline-generation.md`). The marking reuses it, and adds exactly one field:

| Mark | Meaning to v2 | Field state |
|---|---|---|
| **Locked** | A settled decision. v2 is asked to **affirm** it and design within it — not to re-derive it. | `locked: true` |
| **Delegated** | v2 may refine this decision, **within a stated boundary**. | `locked: false` **+ a `delegationBoundary` statement** |

**`delegationBoundary` is a sentence, never a boolean.** It states what may move and what may not — *"the persistence library may change; the persistence boundary may not"* — because a delegation with no stated edge is not a delegation, it is an absence of a decision, and the two look identical in the seed. **The field is required on every Architecture-Package-derived element carrying `locked: false`**; an element that has one without the other is a contract violation AI-DWG reports rather than emits.

#### Where the marking reaches v2 — two places, doing two different jobs

| Place | Carries | Why there |
|---|---|---|
| `memory/project.md` → `## Architecture` (a frozen §2 heading) | **The policy** — how to treat a marked decision | It is a behavioural rule, and §2's heading set is where behavioural rules live |
| `knowledge/aidlc-architect-agent/…` (§3 routing) | **The per-element marks themselves** | Stage 2.6 validates rather than discovers by reading the architect-agent's knowledge; the marks must sit with the decisions they qualify |

Splitting them is deliberate. The policy in one place stays one sentence; repeating it against 40 elements would make the knowledge files argue with themselves the first time it was reworded.

#### The marking is FEEDFORWARD, and that is stated rather than hoped

v2's own boundary is explicit: **rules are feedforward prose and are not verifiable** — nothing machine-checks that the model obeyed one, which is what `pairing: feedforward-only` exists to admit. Two consequences follow, and both are load-bearing:

1. **The rule file carrying this policy declares `pairing: feedforward-only`.** Not as a placeholder — as the honest declaration that PDLC has no deterministic check that v2 affirmed a locked element. Claiming a pairing we cannot perform would make a freshly generated workspace *look* verified.
2. **A locked mark is a request at the point of seeding — and it is now checked afterwards.** PDLC seeds it; v2's model reads it; **nothing in the seeded rule file makes v2 obey it.** That half is unchanged and is why the rule declares `pairing: feedforward-only`.
   **What changed on 2026-09-09 (same day, later than this section was written):** detecting that v2 re-decided a locked element — design item **B2** — **is built.** §7a Clause 1 was split by writer profile to permit it, §7b pinned the artifact names it reads, and AI-GCE implements it as the `engine-design-decision` comparator (`ai-gce/…/drift/element-comparators.md`), firing at v2's **inception gate** against `locked: true` elements only. So a re-decision no longer surfaces *only when a person notices*.
   **This sentence was stale for three days and is the reason to read the change log beside a section, not just the section.** The Clause 1 entry explicitly records that it supersedes this row's "AI-GCE unaffected" assessment — the supersession was written down while this paragraph's body was left saying the opposite.
   **The honest statement now:** PDLC **asks** (feedforward, unverifiable at the rule surface) and **separately checks** (deterministically located, LLM-assessed, at a gate, read-only). Neither half implies the other. Claiming the seed enforces would still be false; claiming nothing checks is now false too.

**The additive chain shapes the wording too.** v2's rule precedence is additive with no override — an inherited org or team rule cannot be suppressed, only competed with. So the seeded policy is phrased as an **added constraint on how to treat marked decisions**, never as an instruction to ignore something v2 already carries. A rule written as an override would not be applied as one; it would simply sit alongside its opposite.

#### What AI-DWG emits, exactly

```markdown
## Architecture

<!-- seeded by AI-DWG -->
Architectural decisions carried into this workspace are marked for design authority.
A decision marked **locked** is settled: affirm it and design within it rather than
re-deriving it. A decision marked **delegated** carries a boundary statement saying
what may be refined and what may not; refine within that boundary and record what
you chose. Where a locked decision appears unworkable, say so at the stage gate
rather than designing around it — changing it is a decision this project takes
outside this workspace.
```

and, against each element in the architect-agent's knowledge:

```markdown
- **ARCH-003** REST versioning: URI path — **locked**
- **ARCH-007** Persistence technology: PostgreSQL — **delegated** · boundary: the
  persistence *library* and its access pattern may change; the persistence
  *boundary* (which context owns which entity) may not.
```

**Advisory elements are marked too, and they are the case that clarifies the rule.** A `naming-convention` element is already `locked: false`; under this section it must now say what its delegation *permits* — *"may deviate where an existing third-party interface dictates; may not introduce a third convention"*. Before, "advisory" meant "we did not enforce this". Now it means "we decided how far this may move", which is a different and more useful statement.

**Out of scope: `outcome` elements.** They are derived from the product backlog, not the Architecture Package, and their advisory status is a deliberate product decision with its own rationale. They carry no `delegationBoundary`.

---

## 3. Per-agent knowledge — routing table

**Routing is the contract; filenames are not.** v2 loads any `.md` in an agent directory. The binding decision is *which directory*.

| Agent directory | What AI-DWG routes here | Upstream source |
|---|---|---|
| `aidlc-shared/` | Project identity, domain context, naming conventions, git workflow | AI-ADLC + AI-DWG |
| `aidlc-product-agent/` | Product vision, roadmap, personas, user journeys, epics, elaborated stories, scope and risks | AI-POLC + AI-UXD |
| `aidlc-architect-agent/` | Technology stack, architecture principles, module structure, C4 views, ADRs, data architecture, integration patterns | AI-ADLC |
| `aidlc-developer-agent/` | API standards, database conventions, error handling | AI-ADLC |
| `aidlc-design-agent/` | Design system, tokens, frontend standards, accessibility baseline, navigation, content guidelines, theming | AI-UXD |
| `aidlc-quality-agent/` | Testing strategy, coverage expectations, performance standards | AI-ADLC, or AI-TGE when active |
| `aidlc-devsecops-agent/` | Security architecture, authN/authZ model | AI-ADLC |
| `aidlc-operations-agent/` | Observability and logging standards | AI-ADLC |
| `aidlc-pipeline-deploy-agent/` | CI/CD standards, deployment gates | AI-ADLC + AI-DWG |
| `aidlc-delivery-agent/` | Definition of done, definition of ready, planning cadence | AI-POLC |
| `aidlc-compliance-agent/` | Data classification, regulatory requirements | AI-ADLC, only when compliance content exists |
| `aidlc-aws-platform-agent/` | Cloud account structure, service constraints | AI-ADLC, only when cloud specifics exist |

**Conditional emission rule.** A directory is created only when there is content for it — an empty agent directory would be indistinguishable from v2's own empty-at-bootstrap state.

**Front-matter on every knowledge file:** the standard PDLC provenance block (`generatedBy: AI-DWG`, `generatedVersion`, `source`, `generatedOn`, `ownership: generated`).

---

## 4. Sensor manifests — full field contract

**Location:** `<plugin-root>/sensors/aidlc-<id>.md` — inside the PDLC sensor **plugin** AI-DWG emits, never inside v2's shipped framework directory (v2 rejects that) and **no longer** in a flat project-tier `sensors/` directory. The plugin is the engine's sanctioned extension seam: `aidlc plugin build` projects it into the harness and `aidlc plugin sync` composes it. *(Migrated 2026-09-14. The project-tier location is **retired**: a manifest there is discovered, but its `command:` is refused at dispatch, so the check never runs.)*

**Naming — a hard contract with a silent failure mode.** The compiler discovers manifests by a pattern requiring the `aidlc-` prefix, and `id:` must equal the filename minus that prefix. A file without the prefix is **silently skipped** — no error, no warning. (This is why `INV-L1-014` guards the three-way reconciliation.)

**Worker naming — a second hard contract, with the same silent shape (added 2026-09-14).** The dispatcher's `resolveScriptPath()` takes **only the basename** of the first `.ts` token in `command:` and joins it to the **engine's own** tools directory — the path written in `command:` is **discarded**. The worker file's basename is therefore the entire binding, and it MUST be `aidlc-sensor-<id>.ts`. A `command:` whose path looks right but whose basename does not match resolves to a file that is not there (*“per-sensor script missing on disk”* → `exit 1`). The `{{HARNESS_DIR}}` prefix is **conventional, not functional** — do not “correct” it on the assumption that the path is what binds.

> **♻️ Rule IDs reconciled with merged item 2 (2026-09-01).** The source-rule-category IDs below use the **item-2-corrected** citations verified against their owning generators (F-I13 / `INV-L5-051`). The compatibility design's §18.4 still carried the pre-correction IDs (`SEC-006`+`LOG-*`, `SEC-001/003/010`, `DATA-012/013/014`); those are stale and are corrected here — this is the "fold the gate-out corrections into the freeze" that makes the contract right the first time rather than corrected after the fact.

| Filename AI-DWG writes | Required `id:` value | Source rule category (owning generator) | Owner |
|---|---|---|---|
| `aidlc-pdlc-architecture.md` | `pdlc-architecture` | `ARCH-*` (architecture-compliance-gen) | AI-GCE |
| `aidlc-pdlc-api-contract.md` | `pdlc-api-contract` | `GOV-API-001` (api-compliance-generator) | AI-GCE |
| `aidlc-pdlc-module-boundary.md` | `pdlc-module-boundary` | `MOD-01/02/03` (module-boundary-generator) | AI-GCE |
| `aidlc-pdlc-data-classification.md` | `pdlc-data-classification` | `SEC-13/14` field-level classification (security-compliance-gen) — *(renamed from `pdlc-data-governance`; classification is a `SEC-*` concern, F-C17)* | AI-GCE |
| `aidlc-pdlc-domain-context.md` | `pdlc-domain-context` | `DOM-*` — section headings + ubiquitous-language term usage (domain-context-generator) | AI-GCE |
| `aidlc-pdlc-domain-purity.md` | `pdlc-domain-purity` | `MOD-02` + `DOM-01` + `DOM-05` — no infrastructure imports in the domain layer. A **different check** from `pdlc-domain-context`; both required | AI-GCE |
| `aidlc-pdlc-sensitive-data.md` | `pdlc-sensitive-data` | `SEC-BASELINE-01` + `SEC-20/21/22` (security-compliance-gen) — *(was `SEC-006`+`LOG-*`, corrected item 2)* | AI-GCE — **paired** with the hook |
| `aidlc-pdlc-auth-presence.md` | `pdlc-auth-presence` | `SEC-01/02/03` + `SEC-BASELINE-02` — auth *presence* only; appropriateness stays with the rule *(was `SEC-001/003/010`, corrected item 2)* | AI-GCE — gate-fired sensor |
| `aidlc-pdlc-injection-patterns.md` | `pdlc-injection-patterns` | `SEC-10/11/12` — input validation, concatenated query/command construction, wildcard CORS origin (security-compliance-gen) *(row added 2026-09-12 — see below)* | AI-GCE — gate-fired sensor |
| `aidlc-pdlc-migration-safety.md` | `pdlc-migration-safety` | `DATA-BASELINE-01/02` + `DATA-02/03` (data-governance-generator) **+ `GOV-DEVOPS-012/013/014` + `GOV-DEVOPS-BASELINE-02`** (devops-generator) — rollback method present *(was `DATA-012/013/014`, corrected item 2; two owning generators, ledger A31)* | AI-GCE — gate-fired sensor |
| `aidlc-pdlc-a11y.md` | `pdlc-a11y` | AI-UXD accessibility baseline (not an AI-GCE generator) | AI-GCE |
| `aidlc-pdlc-test-coverage.md` | `pdlc-test-coverage` | Coverage threshold | **AI-TGE**, not AI-GCE |
| `aidlc-pdlc-guardrail-freshness.md` | `pdlc-guardrail-freshness` | `GOV-TT-011` (team-topology-generator) — local `guardrailVersion` vs the Layer-2 canonical | AI-GCE — gate-fired sensor — **CONDITIONAL** (see below) |

> **No traceability sensor id is frozen** — that ownership is settled at merged item 27 (G3 + read-and-persist), and AI-TGE keeps its own register with its own ID schemes. `pdlc-test-coverage` is safe to freeze because coverage ownership is settled (AI-TGE).

> **`pdlc-injection-patterns` — the row that was missing (added 2026-09-12).** This registry was frozen at merged item 9; the injection sensor was **built later**, at merged item 24d, and its row was never added here. Five files already name it as a real sensor with a real id — `ai-gce/…/common/gate-fired-sensors.md` defines the intermediate (`sensorId: pdlc-injection-patterns`, `fireMoment: gate`) and authors its deterministic script; `ai-dwg/…/buildmethod/aidlc/sensor-manifests.md` names `aidlc-pdlc-injection-patterns` among the three gate-fired pairings and requires the script's emission; `common/enforcement-strength-parameter.md`, `common/non-aidlc-blocking-hooks.md` and `common/build-method-resolution.md` all list injection beside auth presence and migration rollback.
>
> **The omission was not cosmetic, and it failed in the worst available direction.** The emitter writes *exactly* the manifests in this registry, and `INV-L1-014` requires every emitted id to reconcile against a row here. So the absent row forced one of two outcomes, and both are silent: either the manifest is never emitted — leaving the `memory/` rule that declares `pairing: aidlc-pdlc-injection-patterns` pointing at a sensor that does not exist, which v2's health check reports as a coverage gap while the check itself never runs — or it is emitted in violation of the registry, which is the naming-drift class this contract exists to prevent. A rule whose named sensor is missing and a rule whose sensor is present but unbound look identical from inside the workspace.
>
> **Scope of the addition: one row, nothing else.** The id, the source rule family (`SEC-10/11/12`), the owning generator, the gate fire moment and the script were all already decided at item 24d — this records them rather than deciding them. Folding injection into an existing manifest was rejected: it would contradict the pairing name already written into the seeded memory rules, and it would put two unrelated rule families behind one id.

> **`pdlc-injection-patterns` is the second gate-fired security sensor to carry a `blocking` severity under a recorded `block` strength**, alongside `pdlc-auth-presence` and `pdlc-migration-safety`. Its `fire_on: gate` is load-bearing for the same reason theirs is: a write-fired sensor remains advisory whatever severity its manifest declares.

> **`pdlc-guardrail-freshness` is the registry's first CONDITIONAL entry (added 2026-09-08).** Every other row is emitted for every `aidlc` workspace. This one is emitted **only when the workspace is a member of a Layer-2 set** — that is, when its `.governance/workspace-manifest.yaml` carries `setMembership`. A single-workspace project has no Layer-2 canonical guardrail set to be stale against, so the check has no referent there; emitting it anyway would produce a sensor that can only ever return `unmeasurable`, which is worse than absent because it consumes a stage import and reports a permanent non-answer.
>
> **This does not weaken `INV-L1-014`.** That invariant's clause (c) is *“each **build-method-required** registry id ↔ an emitted file”* — already conditional in its own wording. The condition is now **declared** rather than implicit: for `pdlc-guardrail-freshness`, “required” means `setMembership` is present. The invariant's clauses (a) filename ↔ `id:` and (b) emitted id ↔ registry row are unaffected and still exact. A single-workspace `aidlc` project missing this manifest is conformant; a **set member** missing it is a violation, and that is the distinction the condition buys.
>
> **Why a sensor at all, when deliberately routed the drift scan to a CI stage instead** (recorded as ``): the two cases differ in referent, not in preference. The drift scan needs the whole governed-element surface and a comparator envelope — a CI stage already covered every build profile, so a sensor added nothing. Guardrail freshness must fire **at Layer-3 session start, inside the developer's own loop**, before work begins on stale rules; a CI stage runs after the fact, which is the wrong moment for a gate whose entire purpose is to stop work starting against superseded guardrails. `GOV-TT-011` therefore carries both expressions — the session-start check on every profile, and this sensor as its `aidlc`-native form.

**Front-matter fields:** `id` ✅ · `kind: deterministic` ✅ (only accepted value) · `command` ✅ — **must contain a token ending `.ts`**; by convention `bun {{HARNESS_DIR}}/tools/aidlc-sensor-<id>.ts`. The dispatcher appends `--stage`, plus `--output-path`/`--file-path`, and spawns the **resolved** script directly with **no shell** · `default_severity` ✅ (`advisory` default; `blocking` only with `fire_on: gate`) · `description` ✅ · `fire_on` (`write` default / `gate`) · `matches` (glob — a write-fired manifest with no glob never fires; must not be empty) · `category` · `input_schema` · `output_schema` · `timeout_seconds` (30 code / 5 document).

**The `command` field cannot pass its own flags**, and because the dispatcher spawns the resolved script with **no shell**, the `command:` string is never shell-interpreted — pipes, redirects and `&&` in a `command:` are not errors, they are simply never seen. The brownfield baseline date is therefore read by the **worker** from `.governance/baseline-manifest.yaml`, not declared in the manifest.

**Wiring — what makes a manifest run.** A manifest carries no stage-targeting field. Each **stage** declares which sensors it imports; the compiler throws on an unknown id. **A manifest no stage imports never fires.** AI-DWG emits, per targeted stage, a plugin contribution at `<plugin-root>/contributions/<phase>/<stage>.md` carrying `adds.sensors: [<id>, …]`. At `aidlc plugin sync` the compose hook **set-unions** those ids into the target stage's own frontmatter and records what it wrote to an ownership sidecar (`plugin-contrib-<plugin>.json`), which `pruneContributions()` can reverse exactly. **No human edits any stage file, and AI-DWG still edits none.** **AI-GCE verifies the composition landed** (§7a Clause 3) by reading the **target stage's frontmatter** (current state, authoritative) corroborated by the sidecar — machine-readable evidence, not a ticked instruction row. `.governance/AIDLC_SENSOR_WIRING.md` is **retired**.

> **Contribution indentation is load-bearing and fails quietly.** The compose hook parses `adds.sensors` with two anchored patterns — the key at **exactly two spaces**, each entry at **exactly four**. A mis-indented entry is **not an error**: it is dropped, compose writes a line to its drops log, and the sync reports success while binding nothing. That is the same silent-green shape the earlier `.sh`-based dispatch defect had. The emitter MUST write the block at exactly that indentation, and a verification pass MUST read the drops log even on an apparent success.

> **⚠️ The binding does NOT survive an engine upgrade.** AI-DLC restores the **stock stage graph on engine replacement**, so `aidlc plugin sync` MUST be re-run after **every** AI-DLC upgrade or every PDLC sensor reverts to unbound. Two consequences bind on this contract. **First, the emitted workspace MUST say so** — the generated README carries the post-upgrade re-sync step, not just the first-install steps. **Second, the ownership sidecar is NOT proof of current binding**: it records what compose once wrote and survives an upgrade that un-binds the stage, so a verifier trusting it alone would report thirteen live sensors that stopped firing at the last upgrade. The stage's own frontmatter is the authoritative current-state evidence; **sidecar-present-with-frontmatter-absent is a reportable stale binding**, not a pass.

> **The consumer builds and syncs the plugin — and that step can fail on its own.** The activation path is `aidlc plugin validate` → `aidlc plugin build --harness <h>` → install → `aidlc plugin sync`, run by the **consumer**, not by AI-DWG (a one-shot generator that has already exited before any of it happens). On the compiled **Windows** release binary, `plugin validate`/`plugin build` were observed unable to resolve their own bundled compose-hook template — a general packaging gap, reproduced against the engine's **own** shipped example plugin, whose documented workaround is running the tooling from a cloned source tree via `bun`. **This contract does not assume the build succeeded.** An unbuilt or unsynced plugin writes no sidecar and adds no id to any stage frontmatter, so AI-GCE's verification reports it as **unwired**. The failure is therefore **loud** — which is the property that matters, and the one the retired model did not have.

---

## 5. Code knowledge base — the seeded set

**Location:** `aidlc/spaces/<space>/codekb/<repo>/<canonical-name>.md` — keyed per repository, shared across all work items.

| Canonical artifact | Seeded | Source |
|---|:---:|---|
| `business-overview` | ✅ | AI-POLC product vision + scope and risks |
| `architecture` | ✅ | AI-ADLC C4 context and container views |
| `code-structure` | ✅ | AI-DWG's generated source scaffold + canonical module-structure rules |
| `component-inventory` | ✅ | AI-ADLC C4 level-3 component design |
| `technology-stack` | ✅ | AI-ADLC technology-stack decision record |
| `dependencies` | ✅ | AI-ADLC integration architecture |
| `api-documentation` | ✅ | AI-ADLC API architecture |
| `code-quality-assessment` | ⛔ | Records a real code scan — must **never** be fabricated |
| `reverse-engineering-timestamp` | ⛔ | Records **when** a scan ran — a fabricated value can cause v2 to skip a needed scan |

**Conditions:** greenfield only, and only when AI-ADLC is among the present upstream packages. On brownfield, nothing is seeded and v2's Reverse Engineering stage runs against real code.

---

## 6. Bootstrap record — schema

**Location:** `.governance/aidlc-bootstrap.yaml` — inside AI-DWG's governance area, never inside `aidlc/`. AI-DLC v2 does **not** read this file (it has no bootstrap concept); its readers are the human, AI-GCE, and AI-TGE.

```yaml
# .governance/aidlc-bootstrap.yaml
# Generated by AI-DWG — DO NOT EDIT MANUALLY
---
bootstrapVersion: 1
generatedBy: AI-DWG
generatedVersion: {version}
generatedOn: {ISO-8601 timestamp}
projectId: PRJ-{ABBREV}-{YYYY}-{NNN}

recommended_scope: classic          # v2 STOCK scope — 26 of 33 stages, skips all 7 Ideation stages
recommended_depth: standard         # v2 SCOPE DEPTH (report verbosity) — minimal | standard | comprehensive
recommended_test_strategy: standard # v2 TEST VOLUME — minimal | standard | comprehensive; from AI-TGE's advice when active, else inherited from recommended_depth
tge_governance_depth: standard      # AI-TGE's OWN test-governance depth (engine output detail + which of its 12 stages run); present only when AI-TGE active; INDEPENDENT of recommended_test_strategy — same names, different concepts, never derived from each other (merged item 22 / §8.6)

project_type: greenfield            # greenfield | brownfield

pdlc_chain_completeness:
  ilc:  complete | partial | absent
  pilc: complete | partial | absent
  polc: complete | partial | absent
  uxd:  complete | partial | absent
  adlc: complete | partial | absent
  dwg:  complete

seeded:
  memory:    true
  phases:    true
  knowledge: true
  documents: true
  codekb:    true                   # greenfield only — false on brownfield
  sensors:   manifests-only         # manifests-only | wired | none

waivers:
  peerCoverage: full                # full | partial
  enforcementCoverage: full         # full | advisory-only
```

**`sensors: manifests-only`** tells AI-GCE the sensor **plugin was emitted** but its composition into the engine has not been confirmed — AI-GCE reports on that rather than assuming the checks are live. It becomes **`wired` only on machine-readable evidence that the engine composed the binding**: the ownership sidecar `plugin-contrib-<plugin>.json` names the sensor against its target stage, and/or that stage's own frontmatter carries the id. *(Redefined 2026-09-14. `wired` previously meant “a human or the learning loop applied the instruction file”, a state that could only be inferred; it now means “the engine composed it and left proof”, a state that can be read.)* **Only stock v2 scopes are ever recommended** — never a custom one.

---

## 7. What AI-GCE derives from this contract

| AI-GCE behaviour | Driven by |
|---|---|
| Render the sensor-convertible checks as sensors rather than platform hooks | `buildProfile: aidlc` |
| Keep the secrets/PII check as a pre-write blocking hook | Always — only a hook stops a write before it lands (the one genuine pair) |
| Express the non-file-level items (session discipline, role isolation, sprint governance, phase gates) as prose rules | The heading set in §2 + the phase-vocabulary mapping |
| Resolve hook file format | `platformTargets` |
| Verify the sensor plugin actually composed | `seeded.sensors` in the bootstrap record + the `plugin-contrib-<plugin>.json` ownership sidecar |
| **Keep** its compliance log, score, four-band rating, trend, dashboard, drift register, brownfield baseline, exception workflow and process agents — and, where a check runs as a v2 sensor, **read v2's outcome and persist the derived compliance event** rather than re-running the check | `buildProfile: aidlc` — v2's audit is per-work-item with no aggregation layer and no milestone process checks, so it replaces none of these; only the **re-execution** of a check v2 already ran is removed (`ai-gce/…/common/observability-read-and-persist.md`) |
| Read the brownfield baseline date for sensor workers | `.governance/baseline-manifest.yaml` |

---

## 7a. Three cross-engine clauses (added at design §18.7a)

### Clause 1 — The `aidlc/` tree is excluded from drift detection, **except the engine's own design outputs**

`aidlc/spaces/<space>/memory/project.md` has **three writers**: AI-DWG (seeds it), v2's learning loop (appends confirmed corrections), and AI-GCE drift detection (currently ignores it). AI-GCE's behaviour is correct but **correct by accident** — the file simply is not on its governed-element list. **The clause:** the `aidlc/` tree is a **generated-then-team-owned** surface, deliberately excluded from drift detection. Drift covers divergence from the *design baseline* (architecture, data, infrastructure, UX, product) — never the rules-and-knowledge surface v2 and the team co-author. Guarded by `INV-L3-041`.

> **♻️ Scope split (2026-09-09).** The exclusion above was written as *"the `aidlc/` tree"* while its stated reason covers only *"the rules-and-knowledge surface v2 and the team co-author"*. Those are not the same set, and the difference is not academic: **the engine's own inception design outputs are neither rules nor co-authored**, yet the literal wording excluded them. Divergence there is the engine re-deciding ground the Architecture Package already settled — which is precisely the "divergence from the design baseline" this same sentence says drift **does** cover. The clause forbade more than its own justification supported. It is therefore split **by writer profile, not by folder**:

| Sub-surface | Concretely | Writers | Drift |
|---|---|---|---|
| **Rules-and-knowledge** | `memory/project.md`, `memory/team.md`, engine rule files | **Three** — AI-DWG seeds, the engine's learning loop appends, the team hand-edits | **Excluded**, exactly as before. It is *supposed* to evolve; flagging it would be noise. |
| **Engine design outputs** | the `domain-design` stage's `components`, `decisions`; the `contract-design` stage's `contract-summary` | **One** — the engine alone. AI-DWG seeds none of them and the team does not co-author them. | **In scope**, and only as constrained below. |

**Four constraints, each of which must hold. They are what keep this a narrow carve-out rather than a re-opening of the whole tree.**

1. **Locked elements only.** A finding may be raised **only** where an engine design output contradicts a baseline element marked `locked: true` (§2b). An element marked `locked: false` with a `delegationBoundary` is the engine doing exactly what it was invited to do — refinement inside a stated edge is **never** drift. This is what makes the design-authority marking mean something instead of being a word in YAML.
2. **Absent is `not-applicable`, never `pass`.** Both producing stages are **CONDITIONAL** — `domain-design` and `contract-design` do not run on every scope. A project that never ran them must report `not-applicable`; reporting `pass` would let an unexercised path read as a clean one forever.
3. **Unparseable is `unmeasurable`, never `pass`.** This contract pins the artifact **names** (§7b), not their internal structure, which the engine owns and may change without notice. A comparator that cannot parse an artifact reports `unmeasurable` with the reason — the `no-check-declaration` precedent. A comparator matching nothing must never be indistinguishable from a comparator finding nothing.
4. **Read-only, and no write of any kind into the tree.** AI-GCE reads these artifacts and writes findings to its own register. It never edits, annotates, or timestamps anything under `aidlc/`. `INV-L4-019`'s read-only clause is unaffected.

**What did not change.** The three-writer surface is excluded exactly as before; `INV-L3-041` still guards it; harvesting under `INV-L4-019` is untouched; and no engine artifact becomes a *governed element* — these are comparison inputs, not baseline entries.

### Clause 2 — AI-GCE's hand-over contract carries a conditional enforcement-surface guarantee

**♻️ This is the item-2 gate-out correction folded into the freeze.** AI-GCE's gate-out declared `hookDefinitions` **unconditionally**; under `aidlc` some become sensors and the guarantee becomes false. The corrected gate-out:

```yaml
# AI-GCE Gate-Out (extended) — INV-L2-022
emits-type: governance-engine@1        # UNCHANGED — no new capability type
visibility: internal
guarantees:
  - status == complete
  - projectId
  - complianceChecks
  - auditScoring
  - driftDetection
  - enforcementSurface       # NEW — which mechanism is present: hooks | sensors | both | docs-only
  - hookDefinitions          # NOW CONDITIONAL — present when enforcementSurface includes hooks
```

A consumer reads `enforcementSurface` to learn what it can rely on, instead of assuming. *(No consumer today reads `hookDefinitions` unconditionally — the capability is `visibility: internal` and AI-DWG already declares the same field conditionally — so this is a minor bump, not a breaking change; see §V.3 of the merged build order.)*

### Clause 3 — Sensor-wiring verification is AI-GCE's responsibility

AI-DWG emits the sensor **plugin** — manifests, `.ts` workers, and the `adds.sensors` contributions — but does **not** edit v2's stage files. A manifest no stage imports **never fires, silently**. **AI-GCE verifies the composition landed** — an emitted manifest bound to no stage is a reportable finding, not a silent pass. It reads the **target stage's frontmatter** as the authoritative current state, corroborated by the ownership sidecar and `seeded.sensors` (§6) — never the sidecar alone, which survives an engine upgrade that un-bound the stage. *(Install path: the consumer runs `aidlc plugin build` + `aidlc plugin sync`; the engine's compose hook performs the binding. Because that build step can fail independently — see §4 on the Windows packaging gap — AI-GCE MUST treat “no sidecar” as **unwired and reportable**, never as “not yet checked”.)*

---

## 7b. Pinned inception artifact names (the comparison surface for Clause 1)

Clause 1 permits comparison against the engine's design outputs. That is only actionable if the artifacts are **named**, and until now they were not — this contract recorded a count and a naming pattern but never the set. A comparator written against guessed filenames matches nothing and reports *"no re-decision detected"*, which is **byte-identical to a clean pass**. Pinning the names is what turns Clause 1 from a permission into something buildable.

**The two stages whose outputs Clause 1 covers:**

| Stage | Execution | Artifact names |
|---|:-:|---|
| `domain-design` | CONDITIONAL | `components` · `decisions` · `traceability` |
| `contract-design` | CONDITIONAL | `contract-summary` |

**Four properties of these names that a comparator must respect, each of which is a way to get this wrong:**

1. **They are logical names, not filenames.** `traceability` resolves to `traceability.json`; the rest resolve to `<name>.md`. Do not construct a path by appending a fixed extension to every name.
2. **Do not derive the `<stage>-questions` convention.** Most stages declare one, but not all do — it is tradition rather than a parser rule. Deriving it produces confident lookups for files that do not exist.
3. **Plugin-contributed stages may introduce names outside this table.** The set is not closed. The engine's compiler rejects duplicate *consumed* names, so a collision fails loudly rather than silently — but an unrecognised name is `unmeasurable`, not `pass` (Clause 1 constraint 3).
4. **This pins names, never structure.** The engine owns the internal shape of these artifacts and may change it without notice. Any consumer records the `assumedContractVersion` it ran under.

> **Verified against the engine at 2.8.1 (2026-09-08)** — 121 distinct artifact names across 30 producing stages, all conforming to the engine's naming pattern, of which the four above are the inception design outputs. **This is a pin, not a guarantee of currency.** The engine has been measured moving at roughly 100 patch increments per week, so re-verify before relying on it; the build-method watch is the mechanism that re-checks it.

---

## 8. What AI-TGE derives from this contract

| AI-TGE behaviour | Driven by |
|---|---|
| Write the testing strategy as reference material | `knowledge/aidlc-quality-agent/` per §3 |
| Write coverage MUST statements as rules | `memory/team.md ## Testing Posture` per §2 |
| Own the test-coverage sensor manifest | §4 — **AI-TGE owns this one, not AI-GCE** (settles coverage only, not traceability — merged item 27) |
| Record its engine depth and v2's test strategy as **two independent fields** | see below |

**Depth vs test strategy — two independent fields, neither derived from the other** (merged item 22): AI-TGE's **engine depth** controls how much detail the engine produces + which of its twelve stages run (auto-scored from five complexity factors); v2's **test strategy** controls test *volume*. They share three level names and mean different things — a team could want AI-TGE Comprehensive with v2 Minimal. Labelling requirement: qualify as **"test-governance depth"** vs **"test volume strategy"** in any workspace that also runs AI-DLC.

### 8a. AI-TGE's output root — frozen

| What | Frozen path |
|---|---|
| AI-TGE artifacts root | `.governance/test/` |
| Lens findings — AI-LENS facet | `.governance/test/ai-lens/` |
| Lens findings — Automation-Lens facet | `.governance/test/automation-lens/` |
| Agent specifications | `.governance/agents/` (shared with AI-GCE) |

**`.tge/` is the retired path** (migrated at merged item 4; `INV-L2-023`). AI-TGE's gate-out payload-root contradiction is corrected at merged item 11 (its gate-out is the wrong one; every stage body writes `.governance/test/`).

---

*Developer-side frozen contract · AI-DWG · committed from compatibility design §18 at merged item 9 · © Mohammad Maheri*
