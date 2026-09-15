<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Element Comparators — Per-Type Drift Detection Strategies

## Purpose

Defines HOW AI-GCE measures each **governed-element type** against reality. Every element type declared in the DWG baseline has a specific detection strategy: where to look, what to compare, and what counts as divergence. This is the step-2 body of the detection algorithm (`drift/drift-detection-engine.md`).

**Two execution classes.** Eight of the twelve types are **scripted** — computed by `templates/scripts/gce-comparators.{ps1,sh}`, which emits a structured envelope this file says how to read. The other four are **llm-assessed**, performed by the engine directly. The `execution` column below states which is which for every type; the contract behind the split, the envelope shape, the three statuses and the determinism rules live in one place: **`drift/comparator-execution.md`** (read it before changing anything here).

**The rule that governs both classes:** the engine **classifies** a verdict; for a scripted type it never re-derives one. If a script's verdict looks wrong, that is a comparator defect to fix in the script and its golden fixture — never a verdict to quietly correct while classifying.

**Grounding:** Implements `MIDFLIGHT_DRIFT_GOVERNANCE_DESIGN.md` §15. Executable form: (design items F1 / X10), governed by `INV-L2-025`.

---

## MANDATORY: Stage Sub-Role — Audit Specialist + Systems Engineer

Audit Specialist (evidence) + Systems Engineer (structural comparison). ADDS a dimension.

### Anti-Patterns
- Do NOT report style preferences as divergence unless the element declares them
- Do NOT guess when the reality artifact is missing — flag "artifact not found" as evidence, not silent pass
- Do NOT hardcode source paths — resolve via `element.source` + manifest `paths`

---

## Comparator Table

Each governed element carries a `type`. The comparator maps type → detection strategy.

| Element Type | Execution | Locate (reality artifact) | Compare | Divergence = |
|-------------|:---------:|---------------------------|---------|--------------|
| `component-boundary` | `scripted` | `paths.src` directory tree + import graph | Declared modules/dirs exist? Imports respect boundaries? | Missing module, or cross-boundary import |
| `technology-choice` | `scripted` | `package.json` / `pom.xml` / `pyproject.toml` / `Cargo.toml` / `go.mod` | Declared language/framework/runtime present? | Undeclared tech present, or declared tech absent |
| `api-contract` | `scripted` | Route defs / OpenAPI spec / handler signatures | Endpoints match declared contract? Versioning scheme? | Contract mismatch (e.g., header vs URI versioning) |
| `data-model` | `scripted` | Schema files / migrations / ORM entities | Schema matches declared model? | Undeclared tables/fields, or missing declared ones |
| `data-ownership` | `scripted` | Schema/migration/ORM writes, attributed to the module or context that contains them | Is every write to the entity inside the context that owns it? | A context writing an entity it does not own |
| `design-token` | `scripted` | CSS/SCSS vars / design-token JSON / theme files | Token names/values match declared taxonomy? | Off-taxonomy tokens, missing tokens |
| `acceptance-criteria` | `llm-assessed` | Spec/story status + implementation evidence + tests | AC claims match test results? Implementation covers AC? | AC marked done but test fails; behavior missing |
| `naming-convention` | `scripted` | AST/grep scan of source | Identifiers follow declared convention? | Convention violations (advisory by default) |
| `security-pattern` | `llm-assessed` | Auth middleware / token handling / RBAC config | Implementation matches declared strategy? | Missing auth, wrong token strategy, weak crypto |
| `infrastructure` | `scripted` | CI/CD config / IaC / container defs | Infra matches declared architecture? | Undeclared infra, missing declared pipeline stage |
| `nfr-threshold` | `llm-assessed` | Perf configs / load-test results / SLA defs | Thresholds respect declared NFR bounds? | Measured value breaches declared threshold |
| `outcome` | `llm-assessed` | AI-POLC's recorded `measuredOutcome` for the epic (`po.outcomes[]`, written at Stage 16 Step 16.0a) | Measured result vs. `expectedOutcome`/`target`, within tolerance, by `evaluationDate`? | Measured result misses the success criterion, or the kill criterion was hit |
| `engine-design-decision` | `llm-assessed` | External build engine's inception outputs — `domain-design` → `components`/`decisions`/`traceability`, `contract-design` → `contract-summary` (frozen contract §7b; **conditional stages** — absent = `not-applicable`) | Does the engine's own domain/contract design contradict a **`locked: true`** baseline element? `locked: false` + `delegationBoundary` is invited refinement, never a finding | The engine re-decided a settled boundary, ownership or contract — reported at its **inception gate**, before construction |

**Ubiquitous-language enforcement rides inside `naming-convention` (C7).** When a `naming-convention` element declares a `context:` and a `glossary:` root, the comparator additionally reports identifiers inside that context's tree that match a term **defined in another context's glossary and absent from this one's** — the executable half of DDD-11, which `decomposition/ddd-strategic.md` DDD-13 named and left to enforcement.

**What it deliberately does not do is flag every identifier missing from the glossary.** That check would fire on `i`, `parseRow` and `httpClient` in every file of every project, and a check that is wrong far more often than it is right gets switched off within a week — after which the real findings it would have produced are gone too. The narrow rule earns its place because a term that is defined in a *neighbouring* context and used here is exactly the signal DDD-11 is about: the local model has absorbed a foreign word, and the boundary is leaking. It stays **advisory** — a shared word can be a legitimate coincidence, and the person who knows which is a human.

**`data-model` and `data-ownership` read the same files and ask opposite questions (D5).** `data-model` asks *does the schema match what we declared* — it is about shape, and it fails when a table or field is wrong or missing. `data-ownership` asks *who is writing this* — it is about authority, and it fails when the shape is entirely correct and the wrong context wrote it. A programme can pass every `data-model` check while two contexts write the same table, which is the failure the system-of-record decision exists to prevent, so the two are never merged into one comparator. A `data-ownership` element is also **never produced by a candidate baseline** — inferred from the observed writers it could only ever pass (`ai-dwg/…/baseline/baseline-generation.md` §The `data-ownership` Element).

**Two set-level rules run through the same machinery.** `GOV-TT-008` (contract compatibility) and `GOV-TT-009` (no cross-workspace source import) are not element types — they are cross-workspace rules owned by `generators/team-topology-generator.md` — but they are computed by the same script set and read through the same envelope, so a team set's governance is measured the same way a single workspace's is. In a single workspace they resolve `unmeasurable` / `set-manifest-absent`: **the rule does not apply, which is a different statement from the rule passing.**

---

## Comparator Detail (Per Type)

### The scripted eight — one procedure, eight declarations

`component-boundary` · `technology-choice` · `api-contract` · `data-model` · `data-ownership` · `design-token` · `naming-convention` · `infrastructure`

For every one of these the engine performs the **same three steps**, and performs no measurement of its own:

1. **Run** `.governance/scripts/gce-comparators.{ps1|sh}` for the element (`--element <elementId>`), or once with `--all` for the whole scan — one invocation is cheaper and produces the same envelopes.
2. **Read the envelope** — `{type, elementId, status, facts, reason}`, per `drift/comparator-execution.md`.
3. **Classify** — and nothing more:

| Envelope `status` | Engine's action |
|---|---|
| `pass` | No finding. Emit a coverage row with fidelity `✅ Full`. |
| `fail` | A finding. HARD when `locked: true`, ADVISORY when `locked: false`, and ADVISORY unconditionally when `provenance: inferred-from-code`. Evidence string is rendered **from `facts`** — never re-worded from a fresh reading of the workspace. Coverage row `✅ Full`. |
| `unmeasurable` | **No finding and no pass.** Coverage row with fidelity `❌ Unknown` and the envelope's reason code carried through verbatim, so the report says *which* element was not measured and *why*. |

**What each type declares and what its script computes** — the per-type `check:` blocks, the extraction rules per language and manifest format, and the exact facts each comparator emits — is documented once, beside the scripts: `templates/scripts/README.md`. It is not restated here, so there is one description to keep true rather than two that drift.

**Evidence, rendered from facts.** The register's `evidence` string is built from the envelope so that what the team reads is what the script measured:

| Type | `facts` → evidence |
|---|---|
| `component-boundary` | "`src/orders/order.ts:1` imports `payments` — crosses a declared boundary (ARCH-001)." |
| `technology-choice` | "`package.json` adds `@apollo/server` and no longer declares `pg`; baseline ARCH-002 declares Express + Postgres." |
| `api-contract` | "`contracts/openapi.yaml` serves `/orders`; baseline ARCH-003 declares URI-path versioning (`/v1/orders`)." |
| `data-model` | "Migration adds `users.ssn` and drops `orders`; neither matches declared data model DATA-001." |
| `data-ownership` | "`src/billing/repo.ts:44` writes `orders`; DATA-OWN-001 declares `orders` owned by `fulfilment`, writers `[fulfilment]`." |
| `design-token` | "`theme/tokens.css` defines `--color-brand-hot-pink`; not in design-token taxonomy UX-001." |
| `naming-convention` | "`src/catalog/item.ts` declares `format_legacy_price`; ADV-001 declares camelCase." *(advisory — informs, never blocks)* |
| `naming-convention` *(glossary half)* | "`src/catalog/pricing.ts` declares `shipmentManifest`; `manifest` is defined in BC-fulfilment's glossary and absent from BC-catalog's. A term from another context's language is in use here." *(advisory)* |
| `infrastructure` | "CI pipeline is missing the `security-scan` stage declared in INFRA-002." |

### acceptance-criteria
- **Locate:** story/spec status (from `paths.backlog`) + implementation + test results (TGE correlation if available).
- **Compare:** does implementation cover the AC? Does test evidence support a "done" claim? Uses `storyStyle` (EARS/G-W-T) to parse ACs.
- **Evidence:** "PROD-001 AC-003 requires 2FA; `src/auth/login.ts` has no 2FA path. AC unmet."

### security-pattern
- **Locate:** auth middleware, token handling, RBAC/ABAC config.
- **Compare:** implementation vs declared security strategy.
- **Evidence:** "Endpoint `/admin/*` lacks authorization check; baseline SEC-001 requires RBAC on admin routes."

### nfr-threshold
- **Locate:** perf configs, load-test results, SLA definitions.
- **Compare:** measured/configured values vs declared NFR bounds.
- **Evidence:** "Load test p95 = 480ms; baseline NFR-001 declares p95 < 200ms. Breach."
- **Why still assessed:** the comparison itself is arithmetic, but the *measurement* is not — it needs a load run under representative conditions, which governance does not perform and must not fabricate. A threshold checked against a stale or unrepresentative result would be a scripted answer to a question nobody asked. Scriptable the day a workspace declares a trusted results file; until then, assessed with the evidence named.

### outcome (advisory, A2)
- **Locate:** `po.outcomes[]` in `polc-data.json` (or the live `polc-state.md` when POLC has not yet been gathered by DFE), filtered to the entry matching the element's `epic`.
- **Compare:** `measuredOutcome` (if recorded — `measuredAt` non-null) against the element's `expectedOutcome`/`target`, once the current date is on or past `evaluationDate`. **LLM-assessed** — the same evidence class as `acceptance-criteria`, since "within tolerance" for a qualitative outcome (an interview finding, a usage signal) is a judgment call, not a numeric diff. A purely numeric KPI outcome (e.g. a ticket-volume target) may be compared exactly.
- **Divergence =** the measured result misses the success criterion, OR the epic's `killCriterion` condition is met. A `measuredAt` that is still `null` past `evaluationDate` is itself evidence ("outcome never measured") — report it as a `📊 Too early to measure` finding only if `evaluationDate` has not yet passed; once it has, an unmeasured outcome past its date is an `outcome divergence` finding in its own right (the measurement was owed and wasn't taken).
- **Evidence:** "EPIC-003 expected lockout tickets < 15/week by {evaluationDate}; measured 42/week. Outcome divergence."
- **Finding tag:** `outcome divergence`, domain `product` — routes to AI-POLC through the existing `product` route (`pdlc-overlay.md`); no overlay change required.

---

## Comparator Rules

1. **Evidence is mandatory.** Every reported drift carries concrete evidence (file + what diverged). No evidence → no drift entry. For a scripted type the evidence is rendered from the envelope's `facts`, so it says what was measured rather than what was inferred.
2. **Artifact-not-found is evidence, not a pass.** If the reality artifact a governed element *declares* is missing, that's a divergence ("expected artifact absent") — `fail`, never a silent skip, and never `unmeasurable`.
3. **Could-not-measure is neither.** An artifact that exists but cannot be parsed, a stack with no extraction rule, or an element with no `check:` declaration is `unmeasurable`: no finding, no pass, a coverage row with a named reason. Rule 2 and Rule 3 are the two halves of one discipline — **classify by cause before reporting** — and collapsing them is precisely the failure `drift/comparator-execution.md` exists to prevent.
4. **Tech-stack-derived, not generic.** Locate strategies use the actual stack from the manifest — never assume file patterns.
5. **Advisory types never block.** `naming-convention` and other `locked: false` elements inform only.
6. **TGE correlation (when available).** For `acceptance-criteria`, cross-reference TGE test results as additional evidence (see Phase P8 correlation).
7. **The engine never overrides a script.** For a `scripted` type the envelope's `status` is the verdict. Disagreement with it is a comparator defect — fix the script and the fixture that pins its expected behaviour, never the classification.

---

## Extensibility

New element types (from future ADLC extensions or custom governed elements) add a row here + a locate/compare strategy **+ an `execution` class**. The engine (`drift-detection-engine.md`) calls the comparator generically by `element.type`. A new type defaults to `llm-assessed`; making it `scripted` additionally requires a comparator in both script siblings and a golden fixture proving it catches a seeded drift of that type — a type declared `scripted` with no script resolves `unmeasurable`, which is safe but useless, so the declaration and the implementation land together.

**`inferred-from-code` elements are ADVISORY only, unconditionally (R9).** A governed element carrying `provenance: inferred-from-code` (DWG's candidate baseline — `baseline/baseline-generation.md` §Candidate Baseline Variant) is evaluated by the same comparator as its type would normally use (a candidate `component-boundary` uses the `component-boundary` comparator, unchanged), but its divergence is **always** reported as an informational finding, never a BLOCK — this holds regardless of what a future comparator might otherwise decide for a `locked: false` element, because a code-inferred element has never been confirmed by a human at all (a designed `locked: false` element was still a deliberate design choice; an inferred one wasn't chosen, it was guessed). Comparators MUST check `provenance` before `locked` when both are present.

---

## `engine-design-decision` — the external build engine's own inception outputs

> **Execution class: `llm-assessed`.** This type is **deliberately not `scripted`**, and the reason is a boundary worth stating: the frozen contract §7b pins the artifact **names**, but the engine owns their internal **structure** and may change it without notice. A script parsing an unpinned structure would break silently into `unmeasurable` on the engine's next release, or worse, parse the changed shape wrongly and report clean. The LLM reads the engine's design output and judges contradiction; it never computes a verdict from a schema we do not own. This is the same reasoning that keeps `acceptance-criteria`, `security-pattern` and `nfr-threshold` LLM-assessed.

**What it catches.** When the project runs under an external build method, the engine's own inception stages produce a domain model and a set of contracts — over ground the Architecture Package already decided. This comparator reads those outputs and reports a **re-decision**: the engine contradicting a decision PDLC marked settled. It fires at the engine's **inception gate**, before construction, which is the entire point — the same divergence is otherwise caught by the code-level comparators only after a sprint has been built on it.

**Locate.** Per frozen contract §7b, under the engine's record directory:

| Stage | Execution | Artifacts read |
|---|:-:|---|
| `domain-design` | CONDITIONAL | `components` · `decisions` · `traceability` |
| `contract-design` | CONDITIONAL | `contract-summary` |

Names are **logical**, not filenames — `traceability` resolves to `traceability.json`, the rest to `<name>.md`. Do not append a fixed extension to every name, and do not derive a `<stage>-questions` companion: that convention is tradition, not a parser rule.

**Compare.** For each baseline element marked **`locked: true`**, determine whether the engine's design output contradicts it — a bounded context reassigned, an ownership boundary moved, a published contract's shape or owner changed. Report the element, the engine artifact, and the contradicting statement as evidence.

**Four constraints, from frozen contract §7a Clause 1. Each is a way this comparator could otherwise become dishonest:**

| Constraint | Rule | What it prevents |
|---|---|---|
| **Locked only** | Compare **only** elements with `locked: true`. An element with `locked: false` **+ a `delegationBoundary`** is the engine refining inside an edge it was explicitly invited to refine within — **never** a finding. | Flagging the engine for doing its job, which would make the whole delegated-design model unusable and get the comparator switched off. |
| **Absent → `not-applicable`** | Both stages are **CONDITIONAL** and do not run on every scope. If the artifacts are not present, report `not-applicable`. | An unexercised path reading as a clean one forever. |
| **Unparseable → `unmeasurable`** | If an artifact exists but cannot be read as expected, report `unmeasurable` **with the reason**. Never `pass`. | The manufactured green this whole comparator set exists to prevent: *matched nothing* rendering identically to *found nothing*. |
| **Read-only** | Read the artifacts; write findings only to the drift register. Never edit, annotate or timestamp anything under the engine's tree. | Breaking the read-only guarantee the harvest model depends on. |

**Provenance ordering still applies.** An element carrying `provenance: inferred-from-code` is ADVISORY regardless — a guessed element cannot contradict anything, because it was never confirmed by a human. Check `provenance` before `locked`, as everywhere else on this page.

> **Version-pinned by construction.** Every scan records the `assumedContractVersion` it ran under. The artifact-name set was verified against the engine at **2.8.1 (2026-09-08)**; the engine has been measured moving at roughly 100 patch increments per week, so a stale pin is the expected failure mode here, not an exotic one. If the names stop resolving, that surfaces as `unmeasurable` — visible — rather than as silence.

**What changed to make this buildable.** This section previously recorded B2 as *not built*, blocked on three things: the artifact names being pinned nowhere, §7a Clause 1's scope being ambiguous exactly here, and the pin being stale. All three were resolved on 2026-09-09 — the names are pinned in frozen contract §7b from a fresh dated reading, and Clause 1 was split by writer profile through the contract's own change path. The `pairing: feedforward-only` declaration on the seeded policy remains accurate for the *seeding* half: the engine is still only **asked** to honour a locked decision. What is new is that somebody now checks.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `drift/comparator-execution.md` | **The contract** — envelope, statuses, determinism, coverage. This file's authority for everything about the `scripted` class |
| `drift/drift-detection-engine.md` | Calls these comparators in step 2 of the algorithm |
| `drift/drift-register.md` | Evidence strings populate the register `evidence` field |
| `templates/scripts/` | The script set + the per-type `check:` declaration reference |
| `templates/coverage-report.md` | Where measured / unmeasured is disclosed |
| `generators/team-topology-generator.md` | Owns GOV-TT-008/009, computed through the same envelope |
| (DWG `baseline/baseline-generation.md`) | Declares the element types + sources these comparators consume, and the optional `check:` block the scripted ones read |

---

## Output Validation

- [ ] Every baseline element type has a comparator strategy **and** a declared `execution` class
- [ ] Locate strategies resolve via `element.source` + manifest `paths` (no hardcoding)
- [ ] Every reported drift carries concrete evidence; for scripted types it is rendered from the envelope's `facts`
- [ ] Artifact-not-found treated as a divergence, not a silent pass; unparseable/undeclared treated as `unmeasurable` with a reason, not as either
- [ ] No scripted verdict is re-derived or overridden by the engine
- [ ] Every element produces a coverage row — measured or not (`INV-L2-025`)
- [ ] Advisory types produce informational entries only
- [ ] `acceptance-criteria` uses `storyStyle` to parse ACs; correlates TGE results when available
- [ ] `outcome` checks `measuredAt`/`evaluationDate` before comparing; an unmeasured outcome past its evaluation date is reported as its own divergence, not silently skipped
- [ ] `data-ownership` is measured separately from `data-model` (authority vs shape) and is never produced by a candidate baseline
- [ ] `naming-convention`'s glossary half flags only foreign-context terms, never every identifier absent from the glossary; a `naming-convention` element with no `context:`/`glossary:` runs the convention check alone, unchanged
