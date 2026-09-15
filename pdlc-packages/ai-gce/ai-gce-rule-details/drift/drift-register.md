<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Drift Register — Schema, Writer, Waivers, Thrash Guard

## Purpose

Defines the **Drift Register** — GCE's live state of all drift entries (open / closed / waived) — its schema, the write rules (GCE is the sole writer — no exceptions), waiver management with expiry + auto-reopen, and the thrash guard that prevents detect→dispose→detect loops.

**Location:** `.governance/drift-register.md` (resolved via `manifest.files.driftRegister`).

**Grounding:** Implements `MIDFLIGHT_DRIFT_GOVERNANCE_DESIGN.md` §5.6, §8.3, §8.4.

---

## MANDATORY: Stage Sub-Role — Audit Specialist

Audit Specialist mindset (immutable trail, one writer, verifiable state). ADDS a dimension.

### Anti-Patterns
- Do NOT let any package other than GCE write the register
- Do NOT delete entries — they transition state (CLOSED/WAIVED/SELF-RESOLVED), never vanish
- Do NOT leave a waiver un-expiring — every waiver is time-boxed
- Do NOT let a `request` entry go quiet — a request past its `wantedBy` with no disposition is escalated, because unlike a detected drift it produces no symptom of its own

---

## GCE is Sole Writer (No Exceptions)

GCE is the ONLY writer of the Drift Register — **no exceptions** (INV-L4-006). No other component ever writes here:
- **Target packages** emit dispositions via the DWG re-baseline channel (not by writing here). They may only **read** their own entry (read-only).
- **AI-FLO** never writes the register. It reads only the routing **envelope** of each entry (`driftId` + `domainTag` + `status`) to hand a package the **address** of its drift — it never writes routing fields, never reads the drift body. FLO records routing decisions in its own `.flo/routing-log.md`.
- **DWG** never writes the register. It writes the baseline; GCE reconciles by reading the baseline.

**Single reconciliation channel:** GCE learns every resolution ONLY from the arriving baseline version (`vN+1` disposition ledger) — never from FLO, never from a package. This keeps the register a single-writer, tamper-evident audit trail.

---

## Drift ID Rule — Namespacing in a Team Set (R2)

**A single workspace's IDs are `DRF-NNN`** (sequential, as shown in the schema below) — unchanged by this rule.

**A workspace that is a member of a per-team set (its `.governance/workspace-manifest.yaml` carries `setMembership`) namespaces its IDs as `DRF-{TEAM}-NNN`**, where `{TEAM}` is the member's own `TEAM-*` slug from the set-manifest (e.g. `DRF-PAYMENTS-003`). This is decided **at the member workspace itself**, at drift-detection time — never renumbered later by the roll-up. It exists because two teams' locally-sequential `DRF-003` entries would otherwise collide once AI-GCE Mode 5 aggregates them into `{slug}-management/rollup/drift-rollup.md` (`generators/cross-workspace-rollup.md`): without the namespace, the roll-up could not tell the two apart, and FLO's set-aware discovery (`../../../ai-flo/ai-flo-rule-details/route/drift-routing.md`) would broker the wrong entry.

A member workspace's own local register still reads and writes `DRF-{TEAM}-NNN` — the namespacing is not something the roll-up adds on the way up; it is how the member numbered its entries from the start.

---

## Register Schema

```yaml
# .governance/drift-register.md
---
registryVersion: 1.0
baselineVersion: v3            # current baseline this register measures against
lastScanTimestamp: {ISO}
projectId: PRJ-{ABBREV}-{YYYY}-{NNN}
---

entries:
  - driftId: DRF-003
    status: OPEN               # see lifecycle states below
    origin: detection          # detection | request — see §Origin below. Default: detection
    classification: HARD       # HARD | ADVISORY
    domainTag: architecture    # architecture|data|infrastructure|ux|product (no governance — see engine)
    elementId: ARCH-003
    elementDescription: "REST API versioning: URI path v{N}"
    baselineVersion: v3        # pinned: detected against this version
    detectedAt: {ISO}
    evidence: "src/api/routes.ts uses header-based versioning instead of URI path"
    # NOTE: no routedTo/routedAt on the register — routing state lives in FLO's .flo/routing-log.md

  - driftId: DRF-004
    status: OPEN-ADVISORY
    classification: ADVISORY
    domainTag: ux
    elementId: ADV-001
    elementDescription: "camelCase for variables"
    baselineVersion: v3
    detectedAt: {ISO}
    evidence: "src/utils/helpers.ts uses snake_case in 3 functions"

  - driftId: DRF-001
    status: CLOSED
    classification: HARD
    domainTag: architecture
    elementId: ARCH-002
    baselineVersion: v2
    detectedAt: {ISO}
    closedAt: {ISO}
    disposition: amend
    cause: design-wrong        # design-wrong | world-moved | requirement-changed — REQUIRED when disposition == amend (§21.3); read from the vN+1 ledger's cause field, never inferred by GCE
    timeToAmend: P12D          # ISO-8601 duration, baselineVersion's detectedAt → closedAt; computed by GCE at closure, not carried in the ledger
    resolvedInVersion: v3       # closure confirmed by reading v3's ledger

  - driftId: DRF-002
    status: WAIVED
    classification: HARD
    domainTag: ux
    elementId: UX-001
    baselineVersion: v3
    detectedAt: {ISO}
    waivedAt: {ISO}
    waiverExpiry: 2026-09-01
    waiverOwner: "design-lead"
    resolvedInVersion: v4
```

---

## Origin — `detection` | `request` (X12)

Every entry records **how it got here**, and there are exactly two ways:

| `origin` | Means | Written by |
|----------|-------|-----------|
| `detection` (default) | AI-GCE's own scan found reality diverging from the baseline | the scan |
| `request` | A team asked for a locked element to change, through its `TEAM_CHARTER.md` change-request section (`ai-dwg/…/mapping/team-charter-generation.md`) | GCE, on receiving the request |

**Everything else about the entry is identical, and that is the design.** A `request` entry carries the same `domainTag`, takes the same four dispositions (Conform / Amend / Waive / Retire), routes through the same domain routes, appears in the same intake digest, and is closed the same way — by reading the arriving baseline's disposition ledger. **No new route, no new disposition, no second register.**

**Why an existing channel rather than a new one.** A change somebody asked for and a change somebody found are the same kind of decision: *should this element be what it currently says it is?* Giving requests their own path would produce a second queue with its own owner, its own cadence and its own backlog — and requests, being the polite half, are the half that waits. Riding the drift channel means a team's request is as visible as a violation, which is exactly the standing it needs.

### The three fields a `request` entry carries that a `detection` entry does not

| Field | Why |
|-------|-----|
| `requestedBy` | the `TEAM-*` that raised it. A detected drift has no requester |
| `requestedAt` | when it was raised — the clock for the response, distinct from `detectedAt` |
| `wantedBy` | the date the requesting team named, and what it blocks. **This is what makes a stale request visible**: an unanswered request has no natural symptom, unlike a detected drift, which keeps being re-detected on every scan |

**A `request` past its `wantedBy` with no disposition is escalated by the intake digest** (`ai-adlc/…/drift-intake/intake-digest.md`), not by the requesting team chasing it. This is the whole mechanical difference between the two origins, and it exists because the failure modes are opposite: a detected drift that nobody dispositions is re-reported forever and becomes noise, while a request that nobody dispositions **goes quiet** — and quiet reads like resolved.

**`origin` never changes after writing.** A request that turns out to describe real drift is still a request; the register records how the item arrived, not what it turned out to be.

### Writer rule is unchanged

**GCE remains the sole writer (INV-L4-006).** A team does not write its request into the register — it raises it through its charter, and GCE records it, exactly as no package writes its own detected drift. The single-writer, tamper-evident trail is the reason the register can be trusted, and a request-shaped exception would end that for the entries most likely to be contested.

---

## Retiring a Whole Bounded Context (J3)

`retire` already exists as a disposition on a single governed element: the element no longer applies and is dropped from the next baseline. **J3 extends the same disposition to a whole bounded context** — a context being decommissioned, folded into another, or replaced. It is the same verb, applied at a coarser scope, and it deliberately does not become a new disposition: a retirement is a retirement whether it removes one element or forty.

```yaml
  - driftId: DRF-021
    status: OPEN
    origin: request                  # usually — a context retirement is normally asked for, not detected
    classification: HARD
    domainTag: architecture
    scope: context                   # element (default, omitted) | context   ← the only new field
    contextId: BC-legacy-billing     # required when scope == context
    elementDescription: "Retire BC-legacy-billing — replaced by BC-billing"
```

`scope: element` is the default and is omitted, so **every existing entry is unchanged**.

### The dependency check — the reason this is not just a bulk element retirement

A context cannot be retired while anything still depends on it. Before a `retire` disposition at `scope: context` may be accepted, four things are checked **and reported individually**, because they fail for different reasons and are fixed by different people:

| # | Check | Source | Blocks retirement when |
|:-:|-------|--------|------------------------|
| 1 | **No consumer of any contract this context publishes** | L2 `contracts/registry.yaml` — every contract whose `owningTeam` owns this context, and its `consumers[]` | any consumer remains, **including a consumer that is itself being retired** — retire it first, in order |
| 2 | **No other context reads an entity this context owns** | the `data-ownership` elements naming this context as `ownedBy` (D5) | any reader remains — data ownership must move or the data must be retired with it |
| 3 | **No inbound context relationship** | `context-registry.md` §3 Context Relationships, rows where this context is upstream | a downstream context still names it — the relationship is removed or repointed first |
| 4 | **No open drift entry against its elements** | this register | any `OPEN` entry remains against an element in this context — resolve or retire those elements first |

**Check 1 is the one that matters most and is the easiest to get wrong.** A contract with an empty `consumers[]` is not proof nobody consumes it; it is proof nobody **recorded** consuming it. Where the registry's consumer list has never been maintained, the check reports **`unmeasurable`, not `pass`** — the same discipline every comparator follows — and retirement waits for a human to confirm, rather than proceeding on an absence.

**A failed check is a report, not a refusal to think about it.** It names each surviving dependency with its owner, because a context retirement is usually blocked by three things that are each somebody's small task, and a single “blocked” verdict tells nobody what to do.

### What retirement does and does not remove

| | |
|---|---|
| **Removed from the next baseline** | every governed element scoped to the context — boundaries, data ownership, contracts it published, its glossary's enforcement |
| **Kept** | the register entries themselves. A retired context's drift history stays readable; retirement is a state, not an erasure (the register never deletes — see the Anti-Patterns above) |
| **Kept** | the context's identity. `BC-legacy-billing` is never reused for a different context, so a later reader of an old artifact resolves the right thing |
| **Not GCE's to do** | the actual removal. GCE records the disposition; **AI-DWG** drops the elements in `vN+1` and logs one `disposition: retire` ledger entry naming the context and the element IDs it removed. Single writer, unchanged (INV-L4-006) |

**Retirement is dispositioned by the architecture gate owner or the board** (`GATE_PROTOCOL.md` §21.13), never by the team that owns the context alone — a context's own team is exactly the party least able to see who still depends on it.

---

## Lifecycle States (Register = GCE-Observable States Only)

The register carries ONLY states GCE can independently determine from its own detection + the arriving baseline. The intermediate routing/digest states are **not** on the register — they live where they are owned (FLO's routing-log; the target package's own state):

```
GCE register view:
  OPEN ─────────────────────────────▶ CLOSED        (GCE verifies via vN+1 ledger)
   │                              └──▶ WAIVED        (GCE reads waiver annotation in vN+1)
   └── (self-resolved) ──────────────▶ SELF-RESOLVED (drift gone without disposition)

Off-register (owned elsewhere, GCE never observes directly):
  ROUTED     — tracked in FLO's .flo/routing-log.md
  IN_DIGEST  — tracked in the target package's own state
```

**Register states:**
| State | Meaning |
|-------|---------|
| `OPEN` | Hard drift, awaiting resolution |
| `OPEN-ADVISORY` | Advisory drift; never blocks |
| `WAIVED` | Hard drift with active unexpired waiver (suppressed) |
| `CLOSED` | Resolved — confirmed via the `vN+1` disposition ledger |
| `SELF-RESOLVED` | Drift disappeared without explicit disposition (logged) |
| `EXPIRED` | Waiver expired → auto-reopened as `OPEN` |
| `ACKNOWLEDGED` | **`ENF-001` only** — the degraded enforcement surface accepted by a named owner with a future expiry (see below). Not available to element findings, which resolve through the baseline's disposition ledger. |

> GCE transitions an OPEN entry only when a **new baseline version arrives** (it reads the ledger, re-measures, then CLOSES/WAIVES) or when re-measurement shows the drift is gone (SELF-RESOLVED). GCE never learns routing/digest progress — that is not its concern.

---

## Write Rules (GCE Only)

Every write below is performed by **GCE and GCE alone**. FLO and packages never write here.

1. **New drift** → append entry, status `OPEN` (hard) or `OPEN-ADVISORY`, pinned to current `baselineVersion`, with evidence.
2. **Closure** (after reading `vN+1` ledger + re-measuring) → status → `CLOSED`, set `disposition`, `closedAt`, `resolvedInVersion`. **When `disposition == amend`:** also set `cause` (copied verbatim from the ledger entry's `cause` field — §21.3, A6; a ledger amend entry with no `cause` is a malformed disposition, reject it and keep the drift `OPEN`) and `timeToAmend` (GCE-computed: `closedAt` − the entry's own `detectedAt`, ISO-8601 duration — never carried in the ledger, since the ledger doesn't know when GCE first detected it).
3. **Waiver** (from `vN+1` waiver annotation) → status → `WAIVED`, set `waiverOwner`, `waiverExpiry`, `resolvedInVersion`.
4. **Self-resolved** → status → `SELF-RESOLVED` (drift gone without disposition).
5. **Never delete** — entries transition; the register is an immutable audit trail.

> There is deliberately **no "routing" write rule**. Routing does not touch the register — FLO records it in `.flo/routing-log.md`.

---

## Waiver Management (Expiry + Auto-Reopen)

Every waiver is time-boxed. Nothing stays waived silently forever.

```
WAIVED entry with waiverExpiry: {date}

On each DFT__ scan:
  IF current_date > waiverExpiry:
    1. status → EXPIRED → DETECTED (re-opened)
    2. Re-measure the element:
       → still drifted? → fresh HARD drift, must be resolved again
       → not drifted?   → SELF-RESOLVED (fixed during the waiver window)
    3. Alert: "⚠️ Waiver expired for DRF-{NNN}. Drift re-opened."
```

**Waiver requirements (enforced):** `waiverOwner` (named) + `waiverExpiry` (mandatory, future date). A waiver without both is invalid — GCE rejects it and keeps the entry OPEN.

---

## Thrash Guard (Loop Prevention)

Prevents Amend → re-baseline → re-measure → new drift on the just-changed element → another Amend → infinite loop.

```
WHEN DWG re-baselines vN → vN+1:
  FOR EACH element changed in vN+1 (via dispositionLedger):
    SUPPRESS drift detection on that element for ONE scan cycle
    (the first DFT__ after re-baseline skips these elements)
  AFTER one scan cycle: suppression lifts; element measured normally
```

GCE reads the ledger's `toVersion == current` entries to know which elements to suppress this cycle. Combined with waiver expiry, the system always converges (settles in at most one extra cycle).

---

## Scan Summary Output

After each scan, GCE reports (console + register `lastScanTimestamp` update). **Coverage comes first** — a finding count means nothing until the reader knows how much of the surface it was counted over:

```
Drift scan vs baseline v{N}:
  📐 Coverage: {measured}/{N} governed elements measured{, {unmeasured} unmeasured — see .governance/drift-coverage.md}
  🆕 {new} new ({H} hard, {A} advisory)
  ✅ {resolved} resolved (closed/self-resolved)
  ⏳ {open} still open ({openHard} hard)
  🔕 {waived} waived ({expiringSoon} expiring within 7 days)
  {IF enforcementSurface == docs-only AND no valid acknowledgement}: ⛔ ENF-001 — enforcement degraded to docs-only
  {IF openHard > 0}: ⛔ Gate blocked — {openHard} unresolved hard drift(s)
  {IF openHard == 0 AND coverage full}: ✅ Gate clear
  {IF openHard == 0 AND coverage partial}: ⚠️ No hard drift found, but {unmeasured} element(s) were not measured — this is not a clean scan
```

**Silent about findings when fully compliant** (zero drift → "✅ All governed elements pass"), **never silent about coverage**. The last line is the one that matters: a scan with no findings and unmeasured elements is not the same as a clean scan, and reporting them identically is what F3 exists to stop.

---

## `ENF-001` — Enforcement Surface Degraded (F4)

A finding about the **governance layer itself** rather than about a governed element. It is raised by `common/build-method-resolution.md` when the resolved `enforcementSurface` is `docs-only` — the state in which AI-GCE has derived rules but has **no mechanism installed to enforce any of them**: no hooks, no sensors, only prose.

```yaml
  - driftId: ENF-001
    status: OPEN                 # or ACKNOWLEDGED (see below)
    classification: HARD         # blocks the gate — F4
    domainTag: infrastructure    # the enforcement mechanism is infrastructure, not a design domain
    elementId: ENF-SURFACE
    elementDescription: "Enforcement surface degraded to docs-only"
    baselineVersion: v3
    detectedAt: {ISO}
    evidence: "buildProfile {value} on platformTargets {list} resolves to docs-only: {which mechanism was expected and why it is unavailable}"
    acknowledgedBy: "{named owner}"     # REQUIRED to move OPEN → ACKNOWLEDGED
    acknowledgedAt: {ISO}
    acknowledgementExpiry: {ISO}        # REQUIRED, future date — same discipline as a waiver
    acknowledgementRationale: "{why running documentation-only enforcement is acceptable for now}"
```

**Why it is HARD rather than a note.** `docs-only` is the one state where every rule AI-GCE derived is inert — the workspace *looks* governed (rules exist, the report renders) and nothing is actually checked. That gap is invisible precisely because everything else looks normal, so it is surfaced as a blocking finding that a named owner must accept with an expiry, exactly like a waiver. **The team may absolutely choose to proceed** — the mechanism does not forbid documentation-only governance, it forbids arriving there *without noticing*.

**Interaction with `INV-L2-022`.** The `hookDefinitions` gate-out guarantee stays conditional on `enforcementSurface`, unchanged; the guarantee is not what F4 alters. What changes is that the condition is now **visible as a finding** rather than only as a field a consumer might read.

**Lifecycle:** `OPEN` → `ACKNOWLEDGED` (owner + rationale + future expiry) → on expiry, auto-reopens as `OPEN`, exactly like a waiver; → `SELF-RESOLVED` when a later scan resolves a real enforcement surface (the workspace gained a platform target, or the sensors were wired). An acknowledgement without a named owner **or** without a future expiry is invalid — GCE rejects it and the finding stays `OPEN`.

---

## Interaction with Other Files

| Related | Relationship |
|---------|--------------|
| `drift/drift-detection-engine.md` | Writes entries; checks waiver + thrash guard here |
| `drift/gate-integration.md` | Reads `OPEN` HARD counts to block gates |
| (AI-FLO) | Reads the routing **envelope** (`driftId`+`domainTag`+`status`) read-only to hand packages an address; never writes the register |
| (target packages) | Read their own entry (read-only) after FLO hands them the address; never write the register |
| (DWG re-baseline) | GCE reads `vN+1` ledger → closes entries + applies thrash suppression |

---

## Output Validation

- [ ] `.governance/drift-register.md` written by **GCE only** — no FLO/package/DWG writes (INV-L4-006)
- [ ] No `routedTo`/`routedAt` fields on the register (routing lives in FLO's routing-log)
- [ ] Register carries only GCE-observable states (`OPEN`/`OPEN-ADVISORY`/`WAIVED`/`CLOSED`/`SELF-RESOLVED`/`EXPIRED`)
- [ ] Closure/waiver set only after reading the `vN+1` baseline ledger
- [ ] Every entry pinned to the baseline version it was detected against
- [ ] Entries transition state; never deleted
- [ ] Every waiver has owner + future expiry (else rejected)
- [ ] Expired waivers auto-reopen + re-measure on next scan
- [ ] Thrash guard suppresses just-changed elements for one cycle
- [ ] Scan summary produced; silent when compliant
- Every `CLOSED` entry with `disposition: amend` carries `cause` (copied from the ledger, never inferred) and a GCE-computed `timeToAmend` (§21.3, A6)
- [ ] Scan summary leads with **coverage**, and a no-findings scan with unmeasured elements is never reported as clean
- [ ] `ENF-001` raised whenever the resolved enforcement surface is `docs-only`; blocks until acknowledged by a named owner with a future expiry; auto-reopens on expiry
