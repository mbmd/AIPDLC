<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Drift Intake Digest — AI-ADLC (Architecture Domain)

## Purpose

Defines how AI-ADLC **receives, digests, and resolves** drift routed to the architecture domains. AI-ADLC implements the `drift-intake@1.0` interface (see `contracts/DRIFT_INTAKE_CONTRACT.md`); this file carries ONLY the architecture-specific decision logic. The interface shape, authority matrix, and communication model are the contract's — not repeated here.

**Domains owned:** `architecture` · `data` · `infrastructure` (from the `driftRouting` table AI-FLO owns).

**Grounding:** `contracts/DRIFT_INTAKE_CONTRACT.md` (`drift-intake@1.0`) + `MIDFLIGHT_DRIFT_GOVERNANCE_DESIGN.md` §7 under the baseline-brokered pull model (INV-L4-006).

---

## MANDATORY: Sub-Role — Systems Engineer (+ Security/Data/API as the drift dictates)

Digest under the CTO/Architect primary + the sub-role matching the drifted element: `#persona-subrole-systems-engineer` (boundaries/containers/components), `#persona-subrole-security-architect` (auth/identity), `#persona-subrole-data-architect` (data/schema), `#persona-subrole-api-designer` (API/integration). ADDS a lens — never replaces the primary.

### Anti-Patterns
- Do NOT write the drift register or the baseline — disposition goes to ADLC's OWN artifacts, then DWG re-baselines (INV-L4-006).
- Do NOT read FLO's routing-log — learn of drift ONLY by querying FLO (address) + reading GCE's register.
- Do NOT hardcode "which domains are mine" — ask FLO; it returns only what belongs to AI-ADLC.
- Do NOT Amend without a formal ADR — an architectural change to absorb drift is a decision, not an edit.

---

## Step 1 — Pull (Contract §3, Direction 1)

```
1. Ask AI-FLO: "Any drift for AI-ADLC?"
2. FLO returns ADDRESS(es) only: { driftId, address: "<register>#DRF-NNN" }
3. FOR EACH address: read the drift body DIRECTLY from GCE's register (READ-ONLY):
     driftId · elementId · classification · domainTag · evidence · baselineVersion · elementDescription
4. Confirm domainTag ∈ {architecture, data, infrastructure} (sanity — FLO already resolved ownership)
```

No push arrives; ADLC pulls. The body is read from GCE, never relayed by FLO.

---

## Step 2 — Digest: Architecture-Domain Decision Guidance

Map the drifted element to its architectural intent, then choose ONE disposition. Guidance by element type:

| Drifted element (`domainTag`) | Typical source of truth (AP) | Decision lens |
|-------------------------------|------------------------------|---------------|
| `technology-choice` (architecture) | `04_Technology_Stack.md` + ADR | Was the stack decision deliberately changed, or did an implementation shortcut diverge? |
| `component-boundary` (architecture) | `11_Component_Diagram_C4L3.md`, `03_Container_Diagram_C4L2.md` | Did the module/boundary genuinely need to move, or is code crossing a boundary it shouldn't? |
| `api-contract` (architecture) | `08_API_Architecture.md` + ADR | Is the new API shape the intended evolution, or an unsanctioned break? |
| `data-model` / schema (data) | `07_Data_Architecture.md` + ADR | Did the data design evolve, or did the implementation drift from the approved schema? |
| `integration` / topology (infrastructure) | `09_Integration_Architecture.md`, `10_Infrastructure_Deployment.md` | Is the deployment/integration change adopted, or accidental? |

### Choosing the disposition (authority per contract §5)

- **Conform** — the approved architecture is still correct; reality is wrong. The implementation must be brought back to the baseline element. ADLC records the expectation; no design change. *Low ceremony.*
- **Amend** — the architectural intent genuinely changed. Update the source AP artifact **and write/replace the governing ADR** (context → options → decision → consequences), then let DWG re-baseline. *High ceremony — this is an architecture decision (Rule 3), gate/approval required.*
- **Waive** — acknowledged technical debt: the divergence is tolerated for now, with a named owner and a mandatory future expiry. *Highest ceremony — time-boxed; auto-reopens on expiry.*

> Amend on any `technology-choice`, `component-boundary`, or `api-contract` element ALWAYS produces an ADR — an architectural change without an ADR violates ADLC Rule 3.

---

## Step 2a — Requested Changes and the Architecture Board (X12 / H5)

An entry carrying `origin: request` (`ai-gce/…/drift/drift-register.md` §Origin) reached this digest because a team asked for a locked element to change, rather than because a scan found reality diverging from it. **It is dispositioned exactly like any other entry** — same four dispositions, same ADR rule, same `digest-ready` emission. Two things differ, and both are about the fact that a person is waiting.

### The disposition means something slightly different when the origin is a request

| Disposition | On a detected drift | On a requested change |
|-------------|---------------------|-----------------------|
| **Conform** | reality is wrong; bring the code back | **the request is declined** — the element stands as designed. The decline is written with its reason, because a team that asked and heard nothing back learns not to ask |
| **Amend** | the design genuinely changed; update the AP + ADR | **the request is granted** — the element changes and DWG re-baselines. Same ADR obligation |
| **Waive** | tolerated debt, time-boxed | **the request is granted as an exception for this team only** — named owner, mandatory future expiry, scope limited to the requesting team's context |
| **Retire** | the element no longer applies | the element is dropped entirely (see the context-level form in `drift/drift-register.md`) |

**A decline is a decision, not silence.** Record it as a Conform with the reason stated against the request, so the requesting team can read *why* and — the part that matters — so a second team raising the same request later finds the answer instead of re-litigating it.

### When it goes to the architecture board (H5)

Most requests are settled by whoever owns the element (the gate-owner map, `GATE_PROTOCOL.md` §21.13). A request is **escalated to the architecture board** — or, where no board exists, to the named architecture gate owner — when any of these is true:

| Trigger | Why it needs more than one person |
|---------|-----------------------------------|
| The change would alter a contract **other teams consume** | the decision binds parties who are not in the conversation |
| The change moves a **bounded-context boundary** | it is a Conway decision (TT-06/TT-08), not a local one |
| Two teams have raised **conflicting** requests against the same element | there is no owner-level answer that satisfies both |
| The element's owner **is the requesting team's counterparty** in a dispute | an owner deciding a request against their own interest is not a decision anyone will trust |
| The request is past its `wantedBy` **and unresolved** | the owner-level path has already failed |

**The board is a step, not a package.** It is a named decision forum whose ruling is written back as one of the four dispositions above, into this same digest, with the same `digest-ready` emission. It does not get its own queue, its own artifact, or its own route — a governance body with a private backlog is how decisions stop being traceable. Where a programme has no board, the escalation target is the architecture gate owner, and that is a complete answer, not a degraded one.

### Escalating a stale request

**Every digest run checks open `request` entries against their `wantedBy` date.** One past it and undispositioned is escalated per the table above and reported at the top of the digest, above the drift list.

**This check exists because a request has no natural symptom.** A detected drift is re-found on every scan and grows louder by repetition; an unanswered request goes quiet, and quiet is indistinguishable from resolved. Without this step the change path would exist, be documented, be used once by each team, and then be abandoned — which is worse than not having it, because the team already tried.

---

## Step 2b — Learning Promotion Candidates (set mode only, R7)

**Runs only when the project is a per-team set** (`workspaceTopology ∈ {per-team, hybrid}`); otherwise this step does not exist and nothing changes. Read `{slug}-management/rollup/learnings-rollup.md` (AI-GCE Mode 5, `templates/learnings-rollup.md`) and present its `promotionState: candidate` rows for a decision **inside this same digest**, alongside the drift dispositions above.

### Why the candidates arrive here and not in a queue of their own

A separate approval queue is a second thing to remember to look at, and the first symptom of forgetting is a register that grows and is never read — which is exactly the failure the learnings roll-up was built to fix. Promotion candidates therefore ride **this** ceremony: AI-ADLC already digests architecture-domain change with a Conform / Amend / Waive vocabulary, and a method learning about *how the team builds* is the same kind of judgement made by the same person in the same sitting.

### What a candidate is, and what it is not

A learning recorded by **two or more members** is flagged `candidate`. That flag changes how the row is *presented* and nothing else. It is **evidence, not a verdict** — two teams may have hit the same problem, copied each other, or both be wrong the same way. Promoting on a count would make the guardrail set a majority vote among the teams the guardrails exist to constrain (a router advises; it does not act on a condition).

### The decision

For each candidate, decide **three** things and record all three:

| Decide | Options | Note |
|---|---|---|
| **Promote?** | promote / decline | A decline is recorded **with its reason** and is not re-proposed as new on the next pass |
| **Scope** | `team-local` / `context-level` / `seam-level` / `program-level` / `org-level` | The roll-up's proposal is mechanical and is frequently wrong in one direction: a learning that looks `team-local` because one team wrote it is often `program-level` because the others have the same problem and have not written it down |
| **Durable home** | canonical rule / contract policy / spine entry | Required on every promotion (R8). *"Everyone agrees this is good practice"* is not a destination — leaving it in v2's memory is precisely what makes a learning perishable |

**Routing follows the confirmed scope, not the proposed one:** team-local stays in that team's own memory; context-level goes to the owning team's scoped rules and that context's glossary; seam-level becomes contract-registry policy reaching **only** the producer and the consumers the registry lists; program-level becomes a canonical guardrail for every member; org-level is recorded as a **hand-off** to the org owner — `memory/org.md` is on the frozen contract's never-write list, and recording it as promoted while never writing it would be a lie the register tells its next reader.

Routing by scope rather than broadcasting every learning to every team is a **cognitive-load** decision (TT-04): a guardrail set that grows with every team's every lesson stops being read, and an unread guardrail enforces nothing.

### Recording

A promotion is a decision, so it is logged like one — a `Decision_*` spine entry naming the learning ID (`L-NNN`), the confirmed scope, the durable home, and the decider. AI-GCE then reflects `promotionState`/`promotedTo` in the next Mode 5 pass by reading that decision; **this package never writes `learnings-rollup.md`** (it is AI-GCE's artifact — `INV-L4-006` single writer).

> **A promotion that lands as an enforced rule is verified like any other rule.** Where the durable home is a canonical rule with a paired sensor, AI-GCE's `common/sensor-wiring-verification.md` confirms the sensor is actually wired — a promoted lesson whose rule nobody imported has simply moved from one place it can silently stop mattering to another.

---

## Step 3 — Emit (Contract §4.3–4.5)

Write the disposition to AI-ADLC's OWN artifacts, then signal readiness:

| Disposition | ADLC writes (own artifacts) | Then |
|-------------|-----------------------------|------|
| Conform | Note the restore expectation in the Workbook / relevant AP section (element unchanged) | emit `digest-ready` (type: conform) |
| Amend | Update the source AP doc (`04`/`07`/`08`/`11`/…) + add/replace `ADR/ADR-{NNN}_*.md` + log a `Decision_*` spine entry | emit `digest-ready` (type: amend, `changedElement` + rationale + `cause`) |
| Waive | Record the waiver (owner + future expiry + scope) in `adlc-state.md` / Workbook | emit `digest-ready` (type: waive, owner+expiry+scope) |

**Every Amend disposition classifies its `cause`** (§21.3, A6) — required, one of: `design-wrong` \| `world-moved` \| `requirement-changed`. DWG carries it into the baseline's `dispositionLedger`; GCE copies it into the register's closed entry. Only `design-wrong` counts against the upfront design in the Amend-rate metric.

```yaml
digest-ready:                 # in adlc-state.md (ADLC's own state)
  - driftId: DRF-003
    dispositionType: amend
    cause: design-wrong        # design-wrong | world-moved | requirement-changed — required on every amend
    outputAddress: "adlc-state.md#DRF-003"   # where DWG reads the disposition payload
    readyAt: {ISO}
```

DWG later pulls this via FLO (Contract §3, Direction 2), reads the payload from `outputAddress`, and bakes it into baseline `vN+1`. GCE then reads `vN+1` and closes the register entry. **AI-ADLC never writes the register or the baseline.**

---

## Step 4 — Examples

**Example A — `api-contract` drift → Amend.**
`DRF-003`: `08_API_Architecture.md` declares URI-path versioning; code uses header-based versioning, and the team confirms header-based is now intended. → **Amend**: update `08_API_Architecture.md`, write `ADR-014_API_Versioning_Strategy.md` (context/options/decision/consequences), log a Decision spine entry, emit `digest-ready(amend)`. DWG re-baselines; the new governed element matches reality; GCE closes.

**Example B — `component-boundary` drift → Conform.**
`DRF-007`: a service imports across a module boundary the C4 L3 design forbids, with no decision to change the boundary. → **Conform**: the boundary stands; record the restore expectation; emit `digest-ready(conform)`. DWG carries a ledger entry (design unchanged); GCE re-measures vs the same element and closes when the import is removed.

**Example C — `technology-choice` drift → Waive.**
`DRF-011`: a legacy module still uses the pre-migration library. Migrating now is out of scope this sprint. → **Waive**: owner = `platform-lead`, expiry = end of Sprint 8, scope = that module only; record in `adlc-state.md`; emit `digest-ready(waive)`. GCE confirms the annotation (owner + unexpired expiry); the waiver auto-reopens at expiry.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `contracts/DRIFT_INTAKE_CONTRACT.md` | The `drift-intake@1.0` interface + authority matrix this file implements |
| (AI-FLO `route/drift-routing.md`) | Answers ADLC's inbox query with drift addresses; polls ADLC's `digest-ready` for DWG |
| (AI-GCE `templates/learnings-rollup.md`) | The candidate rows Step 2b presents — read-only; ADLC never writes that artifact |
| (AI-GCE `flows/set-governance.md` Step 6a) | Where candidates are produced, one Mode 5 pass earlier |
| (AI-GCE `drift/drift-register.md`) | The register ADLC reads (read-only) for the drift body; GCE closes entries from the baseline |
| (AI-DWG `mapping/team-charter-generation.md`) | Where a team raises a change request — the source of every `origin: request` entry that arrives here (X12) |
| (AI-DWG `reconciliation/re-baseline.md`) | Pulls ADLC's disposition via FLO; bakes into `vN+1` |
| `decisions/technology-stack.md` · `design/api-architecture.md` · `design/data-architecture.md` · `design/component-design.md` | The AP artifacts an Amend updates |
| `assembly/package-assembly.md` | ADR + spine logging conventions an Amend follows |

---

## Output Validation

- [ ] Drift pulled by querying FLO (address) + reading GCE register (read-only) — never scanned/pushed
- [ ] Disposition written to ADLC's OWN artifacts (AP docs / ADR / `adlc-state.md`) — never the register or baseline
- [ ] Every Amend on a tech-choice / boundary / API element produces an ADR (Rule 3)
- [ ] Waivers carry named owner + mandatory future expiry
- [ ] `digest-ready` signal emitted in `adlc-state.md` with `driftId` + `dispositionType` + `outputAddress`
- [ ] No read of FLO's routing-log; drift state learned only from GCE register + own digest
- [ ] Every `origin: request` entry is dispositioned like any other — same four dispositions, same ADR rule, same `digest-ready`; a decline is recorded as a **Conform with its reason stated**, never as silence
- [ ] Open `request` entries checked against `wantedBy` on every run; any past it and undispositioned is escalated and reported **above** the drift list — an unanswered request produces no symptom of its own
- [ ] Board escalation writes its ruling back as one of the four dispositions **in this digest** — no separate queue, artifact or route for the board
- [ ] Set mode only: promotion candidates presented in this digest — never a separate approval queue
- [ ] Every promotion records **promote/decline + confirmed scope + durable home + decider**; a decline keeps its reason and is not re-proposed
- [ ] `org-level` recorded as a hand-off, never as a write to `memory/org.md`
- [ ] `learnings-rollup.md` is read, never written (`INV-L4-006`)
