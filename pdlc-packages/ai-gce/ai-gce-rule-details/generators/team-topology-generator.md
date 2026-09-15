<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Team Topology — Derivation Logic

## Purpose

Derives team topology governance rules (GOV-TT-*) from `module-structure.md` and `CODEOWNERS`. Ensures module ownership boundaries, cognitive load limits, and independent deployability are maintained.

**Multi-workspace awareness (per-team topology).** When the workspace is part of a per-team set — detected via the Layer-2 `workspace-set-manifest.yaml` (`workspaceTopology ∈ {per-team, hybrid}`) — this generator ALSO derives **set-level** rules (GOV-TT-008/009/010) that keep the isolated per-team workspaces honest: contract-compatibility gating, no cross-workspace source coupling, and interaction-mode conformance. In a single workspace, only GOV-TT-001..007 apply (today's behavior, unchanged).

---

## MANDATORY: Stage Sub-Role — Team Topology Architect

During THIS activity, ALSO adopt the mindset of a **Team Topology Architect** (`#persona-subrole-team-topology-architect`). This does NOT replace your primary role (Compliance Officer + Platform Engineer + AI-DLC Engineer) — it ADDS a thinking dimension. This is the **ENFORCE** half of the sub-role's dual mandate: the same voice that designed the topology in AI-ADLC (DEFINE) now governs that L3 development stays true to it. *(This sub-role replaces the former Change Manager here, so DEFINE and ENFORCE speak with one organizational-design voice — Q-D4.)*

### Behavioral Shifts
- Think in organizational boundaries: team topology rules ensure that module ownership, cognitive load, and deployment independence align with team structure
- Evaluate ownership from CODEOWNERS: one bounded context must have exactly one owning team — shared ownership creates coordination overhead
- Enforce cognitive load limits: no team should own more than 2-3 modules (beyond that, context switching degrades quality)
- Consider backward compatibility obligations: platform/shared-kernel changes affect ALL consuming teams
- Ensure independent deployability: circular dependencies between modules prevent independent team release cadence

### Anti-Patterns for This Activity
- Do NOT generate team topology rules without CODEOWNERS (ownership rules need ownership data)
- Do NOT conflate team topology (GOV-TT-*) with role isolation (GOV-ROLE-*): TT is about TEAM boundaries, ROLE is about INDIVIDUAL duties
- Do NOT create rules that assume specific organizational structures — derive from what CODEOWNERS and module-structure actually state

### Quality Check
A good output from this activity sounds like:
- "GOV-TT-001: Each bounded context owned by exactly one team. Derived from CODEOWNERS: `src/Modules/Finance/** @finance-team`. No shared ownership detected."
- "GOV-TT-005: Cognitive load limit: max 2-3 modules per team. CODEOWNERS shows @platform-team owns 4 module paths → flagging for team lead review."

---

## Source Files

| File | What to Extract |
|------|----------------|
| `module-structure.md` | Module list, module ownership statements, dependency rules |
| `CODEOWNERS` | Module → team mapping (who owns what) |
| `role-isolation.md` | Team size (used for cognitive load rules) |
| `workspace-set-manifest.yaml` (L2 — multi-workspace only) | Member set, per-team owned contexts/services, `publishes`/`consumes` contracts (@version), `interactions[]` modes — drives GOV-TT-008/009/010 |
| `contracts/registry.yaml` (L2 — multi-workspace only) | Contract owners + compatibility policy — drives GOV-TT-008 |

---

## Generated Rules

| Rule ID | Statement | Derived From |
|---------|-----------|-------------|
| GOV-TT-001 | Each bounded context owned by exactly one team | CODEOWNERS: one team per module path |
| GOV-TT-002 | Cross-context communication via events/APIs only — no direct class references | module-structure.md dependency rules |
| GOV-TT-003 | Platform/shared kernel changes MUST be backward-compatible | module-structure.md shared kernel section |
| GOV-TT-004 | Stream teams can deploy independently (no circular dependencies). **In a per-team set: independent deployability spans workspaces — no source-level dependency across member workspaces, only contract dependencies.** | module-structure.md dependency graph + (multi-ws) workspace-set-manifest.yaml |
| GOV-TT-005 | Cognitive load limit: max 2-3 modules per team | CODEOWNERS ownership count per team |
| GOV-TT-006 | API contracts owned by producing team. **In a per-team set: a team may edit only the contracts it OWNS in the L2 registry** (consumed contracts are read-only pinned copies). | CODEOWNERS: contracts/ path ownership + (multi-ws) contracts/registry.yaml owners |
| GOV-TT-007 | Rule file ownership documented and enforced | CODEOWNERS: rules/ entries |
| **GOV-TT-008** (new — multi-workspace) | **Contract-compatibility gate** — a producing team cannot publish a breaking contract version without satisfying the declared compatibility policy (backward/forward/full); consumers pin versions. | contracts/registry.yaml `compatibilityPolicy` + MS-06/MS-10 (when microservices active) |
| **GOV-TT-009** (new — multi-workspace) | **No cross-workspace source import** — coupling between member workspaces is only via published contracts (the point of isolation); no member imports another member's source. | workspace-set-manifest.yaml members + each member's dependency graph |
| **GOV-TT-010** (new — multi-workspace) | **Interaction-mode conformance** — flag when an observed dependency violates the designed interaction mode (e.g. a permanent "collaboration" where an X-as-a-Service was designed, or a supposedly-temporary "facilitating" enabling team that has become a permanent runtime dependency). | workspace-set-manifest.yaml `interactions[]` (from TT-03 / team-topology-map.md) |
| **GOV-TT-011** (new — multi-workspace) | **Guardrail freshness** — at Layer-3 session start, the member's local `guardrailVersion` must equal the Layer-2 canonical version it was last synced from. A stale member is **HARD**: work does not start against superseded guardrails. | each member's `.governance/guardrail-stamp.yaml` vs `{slug}-management/guardrail-manifest.yaml` (AI-DWG `reconciliation/guardrail-sync.md`) |

> **GOV-TT-008/009/010/011 are set-level rules — derived ONLY when a Layer-2 `workspace-set-manifest.yaml` is present** (`workspaceTopology ∈ {per-team, hybrid}`). In a single workspace they are N/A (not violations). They realize the design's isolation guarantees: contract-first is the only sanctioned coupling across the isolation boundary (MS-06 / MS-10 / DDD-12).

### Execution — two of the three are computed, not judged (X10)

| Rule | Execution | Computed how |
|---|:---:|---|
| **GOV-TT-008** | `scripted` | Reads the L2 `contracts/registry.yaml` — each contract's `version`, `compatibilityPolicy` and `consumerPins` — and flags a new major published while a consumer is still pinned to an older one under a `backward` or `full` policy. |
| **GOV-TT-009** | `scripted` | Reads the set members and their `mirrorPath` values, then scans each member's source for imports reaching into another member's tree. |
| **GOV-TT-010** | `llm-assessed` (conformance half) · **`scripted` (lapse half)** | **The two halves ask different kinds of question, and only one of them is a fact in a file.** Interaction-mode *conformance* asks whether an observed dependency matches the mode that was designed — whether a "collaboration" has quietly become permanent in spirit, whether a "facilitating" enabling team is now a runtime dependency. That is a judgment about intent and stays LLM-assessed. The *lapse* half asks only whether a recorded date has passed, so it is computed: the comparator reads `modeExpiry` and each open engagement's `reviewDate` from the set manifest and compares them against `--as-of`. See the detail section below for what fires and where it routes. |
| **GOV-TT-011** | `scripted` | Compares two recorded version strings — the member's `.governance/guardrail-stamp.yaml` against the `canonicalSource` version the last sync stamped into it. String equality, no judgement. A missing stamp is `unmeasurable: no-stamp`, never a pass and never a developer-blocking failure. |

Both scripted rules run through the same comparator script set and the same `gce-comparator/1` envelope as the governed-element types (`drift/comparator-execution.md`); the declarations they read are in `templates/scripts/README.md`.

**In a single workspace all four report `unmeasurable` / `set-manifest-absent`, never `pass`.** The distinction is load-bearing: *"this rule does not apply here"* and *"this rule was checked and satisfied"* are different claims, and collapsing them would make a genuine multi-team workspace whose set manifest is missing look identically compliant to a single-workspace project where the rule is simply irrelevant. The coverage report names them either way.

---

### GOV-TT-010's lapse half in detail — a time box that actually expires (C4 / J3 companion)

**What is checked.** Two dated things, read from `team-topology-map.md` / the set manifest's `interactions[]`:

| Source | Lapsed when | Reported as |
|--------|-------------|-------------|
| A `collaboration` or `facilitating` interaction mode (TT-03) | `current_date > modeExpiry` | `interaction-mode lapsed` |
| An enabling engagement (TT-07's Enabling Engagement Register) | `current_date > reviewDate` with `status: open` | `enabling-engagement lapsed` |

**A mode or engagement missing its owner or its date is `unmeasurable`, never a pass.** It is also an authoring defect the ADLC verification checklist already rejects — but GCE's job here is to say *this was not checked and here is why*, not to infer a date nobody wrote. Reporting a pass for a mode with no expiry would make an unbounded collaboration indistinguishable from a well-governed one, which is the whole failure C4 exists to close.

**Severity: ADVISORY, and routed.** A lapsed time box is not a build-breaking violation — nothing is wrong with the code, and blocking a developer over an organisational review date would be enforcement aimed at the wrong person. It is a **decision that is now owed**, so it goes to whoever owes it:

```
lapsed mode / engagement
  → drift entry, domainTag: architecture, classification: ADVISORY
  → the existing `architecture` route (pdlc-overlay.md) — NO new route
  → AI-ADLC's intake digest, alongside every other architecture drift
  → dispositioned `amend` like anything else: the topology map is updated
    to one of TT-03's three outcomes (X-as-a-Service / facilitating / merge),
    or the engagement is exited, and DWG re-baselines
```

**Why `architecture` and not a new domain.** The three outcomes of a lapsed collaboration are all architecture decisions — publish a contract, reclassify a team, or move a boundary — and the last one is an inverse-Conway change with an ADR. Inventing a `team` domain would fragment the routing table for findings that land on the same desk.

**Extending an expiry is a disposition, not an edit.** Pushing `modeExpiry` out without a decision is the failure mode: it makes the check silent again while looking maintained. A new date carries a new `modeOwner` and a stated reason, recorded on the amend — so a third extension is visible as a third extension rather than as a mode that has simply always been fine.

> **Now scripted — the third set-level rule beside `GOV-TT-008`/`GOV-TT-009`.** The lapse half ships in both comparator siblings with golden-fixture coverage of every verdict (`pass`, `fail`, `unmeasurable` for an incomplete time box, and `unmeasurable` for a set manifest that does not exist). Scripting changed **how** the verdict is computed, not what it says.
>
> **It is the first time-dependent verdict in the comparator set,** which required one amendment to the determinism contract: a comparator may not read the system clock into its output, so the comparison date is an **input** (`--as-of`, defaulting to today) echoed back as `facts.asOf`. Two runs at the same `--as-of` over an unchanged workspace are byte-identical, and the golden harness pins the date so a seeded lapse does not quietly stop being a lapse as the calendar moves. See `drift/comparator-execution.md` §Determinism rule 1.
>
> **Dates are compared as strings, deliberately.** `YYYY-MM-DD` orders lexicographically, so the comparison needs no date library in either sibling — which is what removes locale and time-zone divergence between them as a class of bug rather than as something to test for.

### GOV-TT-011 in detail — the one rule that fires inside the developer's own loop

Every other GOV-TT rule is evaluated *about* a workspace, from Layer 2, after the fact. **GOV-TT-011 fires at Layer-3 session start, before work begins**, and it is the only one that stops a developer. That difference is deliberate and it is what the rule is for: every other kind of guardrail violation is worth reporting after it happens, but working against a guardrail that was corrected last week produces code that has to be redone — the report arrives too late to be useful.

**Severity is HARD.** A stale member blocks locally. The justification for a hard block on what is, mechanically, a version-string mismatch is the sync's own latency: `sync-guardrails.yml` runs on every commit to the canonical rules (AI-DWG `flows/workspace-set-control-plane.md`), so the stale window is a CI run. A member that is still stale is stale because the push **failed**, and continuing to work on it is exactly the case the gate exists to prevent.

**Two expressions of one rule, and the difference matters:**

| Build profile | Expression | Where it runs |
|---|---|---|
| `aidlc` | Sensor `aidlc-pdlc-guardrail-freshness`, `fire_on: gate`, `default_severity: blocking` (frozen contract §4 — the registry's one conditional entry) | Inside v2's own gate, with v2's confirmation and audit row |
| every other profile | The session-start check in this rule | AI-GCE's own session-start pass |

Both read the same two files and apply the same comparison; only the delivery mechanism differs, because the `aidlc` profile has a native place for a gate check and the others do not.

**The three outcomes are kept apart on purpose:**

| Outcome | When | Why not collapsed |
|---|---|---|
| `pass` | Stamp present, versions equal | — |
| **`fail` (HARD)** | Stamp present, versions differ | The member is demonstrably running superseded guardrails |
| `unmeasurable: no-stamp` | No `.governance/guardrail-stamp.yaml` at all | The sync has **never run** here — a control-plane setup omission, not this developer's staleness. Blocking them would punish the wrong person; it surfaces in the Layer-2 roll-up where the people who own the control plane will see it (`INV-L2-025` coverage discipline) |

**Offline / disconnected members.** The check reads the local stamp only — it never reaches across the network to Layer 2. A member working offline is not blocked by an unreachable control plane; it is blocked only if the last successful sync left it behind a newer canonical. The manual re-push command for a member that cannot wait for CI is documented in the control plane's own runbook, generated beside `sync-guardrails.yml`.

---

## Cross-Workspace Enforcement (multi-workspace only)

When a set-manifest is present, GOV-TT-008/009/010 are enforced at the **set level** and rolled up into the Layer-2 control plane. Authority sits in L2; GCE reads each L3 workspace *down* and writes the cross-workspace roll-up into `{slug}-management/rollup/` — see `generators/cross-workspace-rollup.md`. Each L3 workspace also self-governs locally (GOV-TT-001..007) as today. **No governance workspace lives in L3** (one-way boundary). Change detection per member is `generators/l3-change-detection.md` (Q-D3).

**Mode-transparent (Q-D6):** GCE governs via the set-manifest identically in subfolder mode (one GCE instance iterating members) and polyrepo mode (one GCE per member repo + the L2 roll-up). It resolves each member's governance home through `mirrorPath` (R1) — `physicalLayout` only determines what that path resolves to (the local subfolder itself, or a locally mirrored clone of a separate repo) — it never branches on mode beyond that resolution.

---

## Hook: `module-boundary-check.json`

Same hook as module-boundary-generator — shared enforcement. GOV-TT-002 and MOD-03 are verified together (both check cross-module references). GOV-TT-009 (no cross-workspace source import) extends the same boundary check across member workspaces when a set-manifest is present. GOV-TT-011 does **not** ride this hook — it is a session-start gate, not a write-time boundary check, and under `aidlc` it is a v2 sensor rather than a hook at all (prefer a CI stage or an existing gate over a new hook).

## Tier: 2 (team topology enforcement needs multiple contributors — Tier 2 readiness criterion)
