# How Drift Intake Works

**Purpose:** Explains how the AI-* Family handles *midflight design drift* — when the code in a live workspace quietly diverges from the approved design baseline — through a single, closed reconciliation loop: AI-GCE (Governance & Compliance Engine) detects and logs it, AI-FLO (Flow Orchestrator) routes it by address, the owning design package digests it into a decision (Conform / Amend / Waive), AI-DWG (Workspace Generator) bakes that decision into a new baseline, and AI-GCE closes it. One writer per step, reconciled through the baseline.

---

## What Drift Intake Solves

Every project starts from an approved design — an architecture, a UX design, a product backlog. That design becomes the **baseline**: the governed truth the workspace is measured against. But as delivery proceeds, reality moves. A team switches a library, a service reaches across a boundary the design forbids, an API changes shape. When those changes happen **without acknowledgment**, the design on paper and the code in the repo silently disagree. That gap is **drift**.

The danger is not the change itself — designs are supposed to evolve. The danger is *silence*: governance keeps enforcing a design that no longer matches reality, and nobody decided that on purpose.

Drift intake is the family's mechanism for making every divergence an explicit, owned decision. Nothing is auto-fixed and nothing is ignored — each drift is routed to whoever owns that design domain, digested into a deliberate disposition, and reconciled back into the baseline so governance and reality re-align.

---

## The Roles: One Job Each

Drift intake is a shared discipline, not a package. Several packages each own exactly one part of the loop:

| Package | Role in the loop | Writes |
|---------|------------------|--------|
| **AI-GCE** | **Detector.** Measures reality against the baseline, classifies and tags each divergence, logs it to the drift register, and later closes it | the drift register |
| **AI-FLO** | **Broker.** Holds the "which domain belongs to which package" map; hands each package the *address* of its drift | the routing log |
| **AI-ADLC (Architecture Design Life Cycle) / AI-POLC (Product Ownership Life Cycle) / AI-UXD (UX Design)** | **Disposers.** Digest their domain's drift and decide Conform / Amend / Waive | their own artifacts |
| **AI-DWG** | **Re-baseliner.** Pulls each decision and bakes it into the next baseline version | the baseline |

**Single-writer rule:** each artifact has exactly one writer. GCE writes the register, FLO writes the routing log, each design package writes its own output, DWG writes the baseline. No component ever writes another's artifact. That is what keeps the loop honest.

> Note on GCE: it is the detector and register-writer, never a disposer. Its own governance layer isn't part of the baseline, so it can't "drift" — a stale or edited rule is a re-derivation matter, not drift.

---

## The Governing Principle

> **Intake is a PULL, brokered by address, reconciled through the baseline.**

Nothing is ever *pushed* to a package. A package asks the router "any drift for me?"; the router returns the **address** of the drift (a pointer, never the body); the package reads the drift **directly from the register** (read-only), digests it, writes its decision to **its own artifact**, and emits a "digest ready" signal. AI-DWG later pulls that signal and bakes the decision into the next baseline. AI-GCE learns the resolution **only** from that new baseline — never from the router or the package directly.

---

## The Loop, End to End

```
① Package → FLO:  "Any drift for me?"
② FLO → Package:  ADDRESS only  { driftId, address: "<register>#DRF-NNN" }
③ Package → GCE:  reads the full drift record DIRECTLY from the register (READ-ONLY)
④ Package:        digests → decides Conform / Amend / Waive
⑤ Package:        writes disposition to its OWN artifact + emits "digest ready"
⑥ DWG → FLO:      "Any digested drift ready?" → FLO returns ready addresses
⑦ DWG:            reads each disposition → bakes it into baseline vN+1
⑧ GCE:            reads vN+1 → verifies → CLOSES the register entry
```

The **detection path** adds one read: the package reads the drift body from GCE at the address FLO supplied. The **return path** is `package → FLO → DWG → GCE` — GCE is the *last* actor and learns the outcome only from the baseline DWG wrote.

A package **never** writes the register, writes the baseline, reads the router's private routing log, or pushes to another package. A package **only** reads its drift from the register (read-only), writes its own artifact, and emits its own "digest ready" signal.

```mermaid
sequenceDiagram
    participant Pkg as Owning package
    participant FLO as AI-FLO (router)
    participant GCE as AI-GCE (register)
    participant DWG as AI-DWG

    Pkg->>FLO: 1. "Any drift for me?"
    FLO-->>Pkg: 2. Address only: driftId, register#DRF-NNN
    Pkg->>GCE: 3. Reads the full drift record directly (read-only)
    Pkg->>Pkg: 4. Digests, decides Conform / Amend / Waive
    Pkg->>Pkg: 5. Writes disposition to its own artifact,<br/>emits "digest ready"
    DWG->>FLO: 6. "Any digested drift ready?"
    FLO-->>DWG: Ready addresses
    DWG->>DWG: 7. Reads each disposition,<br/>bakes it into baseline vN+1
    GCE->>GCE: 8. Reads vN+1, verifies,<br/>CLOSES the register entry
```

---

## Step 1 — Detect (AI-GCE)

GCE is the sole detector. It reads the workspace manifest to locate the baseline and the reality artifacts, then measures every governed element against its approved definition. For each divergence it:

1. **Checks suppression** — skips anything already waived and unexpired, or re-baselined this cycle (a guard against thrashing).
2. **Classifies** — `HARD` (a locked element; blocks the gate) or `ADVISORY` (informs, never blocks).
3. **Tags a domain** — `architecture` · `data` · `infrastructure` · `ux` · `product` — the tag that decides routing.
4. **Logs** a register entry pinned to the current baseline version.

Detection is deliberately **not** continuous — it runs on demand, at session end, as a gate pre-check, and as a stage in your pipeline on every pull request. Constant re-measuring would fight the delivery flow, so drift is checked at natural checkpoints. AI-GCE detects and logs; it never fixes.

### Most of the measuring is done by scripts, not by judgment

Seven of the governed-element types — component boundaries, technology choices, API contracts, data models, design tokens, naming conventions and infrastructure — plus the two cross-team rules are measured by small, readable scripts that AI-GCE installs into your workspace at `.governance/scripts/`. The scripts emit structured facts; the engine reads those facts and decides what kind of finding they are. It does not re-measure and it does not overrule them.

**Why this matters to you:** it makes the register *reproducible*. Two scans of an unchanged workspace produce the same entries, so a finding that appears means something in your project changed — not that the check was run twice. The scripts are read-only, never touch the network, need nothing installed, and read only the files your governed elements name.

The remaining four types — acceptance criteria, security patterns, non-functional thresholds and business outcomes — stay judgment-based, deliberately. Each asks a question no file can answer on its own: whether an implementation satisfies criteria written in prose, whether code realises a security strategy, what the system actually does under load, whether the expected business result arrived. Scripting a stand-in for those questions and reporting the stand-in's answer as the real one would be worse than assessing them openly.

### The scan tells you what it could *not* measure

A passing element produces no finding — that silence is intentional and unchanged. But every scan also writes a **coverage report** (`.governance/drift-coverage.md`) listing every governed element and whether it was actually measured.

This closes a gap that used to be invisible. Previously, a scan that found nothing and a scan that *could* measure nothing looked identical: both were quiet. Now an element the engine could not check is reported as **unmeasured, with a reason** — the element declares nothing machine-checkable, the file could not be parsed, the language is one the scanner has no rules for — and it is never counted as compliant. The summary says so directly: *"no hard drift found, but 4 elements were not measured — this is not a clean scan."*

One distinction is worth internalising, because the two situations need opposite responses: an artifact your baseline **declares but that is missing** is a genuine finding (the design said it must exist), while an artifact that **exists but could not be read** is unmeasured. The first is drift in your project; the second is a gap in the checking.

---

## Step 2 — Route by Address (AI-FLO)

The router alone owns the `domainTag → package` map. Packages do **not** hardcode which domains they own — they ask the router and receive only the addresses that belong to them. Keeping topology in one place means both the detector and the disposers stay free of routing knowledge.

The reference mapping (the router's overlay is the canonical source):

| domainTag | Owning package |
|-----------|----------------|
| architecture · data · infrastructure | AI-ADLC |
| ux | AI-UXD |
| product | AI-POLC |

Crucially, the router carries **only the pointer**, never the drift body. It reads just enough of the register envelope (id, domain tag, status) to resolve the owner, then hands back an address. The package fetches the body itself. There is no `governance` domain — governance can't drift, so GCE never appears as a routing target.

**In a multi-team program, the register the router reads is the cross-team roll-up.** For a single team's workspace, the register lives where AI-GCE always writes it. When the project is built as a team-aligned set, AI-FLO instead reads the one cross-team roll-up written by AI-GCE's Set Governance mode from the control plane — the routing map, the pull model, and the "pointer only" discipline are all unchanged; only the register's location shifts, and each entry additionally carries which team it came from.

---

## Step 3 — Digest into a Disposition (the owning package)

Having read the drift body, the owning package maps the drifted element to its design intent and chooses exactly one disposition. What differs between packages is only the *decision logic* — the interface is identical family-wide.

| Disposition | Meaning | Who decides / ceremony |
|-------------|---------|------------------------|
| **Conform** | The approved design is still correct; reality is wrong and must be brought back. No design change. | Package may auto-resolve — **low ceremony**, logged |
| **Amend** | The design intent genuinely changed; the baseline truth itself should move. | Requires a gate / approval — **high ceremony**, design review + sign-off |
| **Waive** | The divergence is tolerated for now as acknowledged debt. | Requires a signed exception — **highest ceremony**: named owner + mandatory future expiry; auto-reopens on expiry |

The ceremony scales with risk: Conform restores the approved truth (safest), Amend moves the truth (needs a decision), Waive tolerates a known gap (must be time-boxed and owned). A waiver missing an owner or a future expiry is **invalid** — the detector rejects it and the entry stays open.

**Example (architecture domain):** an API element is declared with path-based versioning, but the code uses header-based versioning and the team confirms header-based is now intended → **Amend**: update the API design artifact, record a decision (an architectural change is a decision, not an edit), and signal ready. Had there been no decision to change it → **Conform**: the design stands, restore the code. Were migration simply out of scope this sprint → **Waive**: named owner, expiry at sprint end, scoped to that module.

**Every Amend also records *why*:** the design was mistaken, the world moved since the design was set, or a stakeholder deliberately changed the requirement. Recording this distinction is what turns "how often do we Amend?" into a meaningful signal instead of an ambiguous one — only the first cause is evidence the upfront design itself was wrong; the other two are the design correctly adapting to new information.

```mermaid
flowchart TD
    Drift["Owning package reads the drift"] --> Decide{"What does<br/>this divergence mean?"}
    Decide -->|"design still correct,<br/>reality is wrong"| Conform["Conform: bring reality back<br/>low ceremony, may auto-resolve"]
    Decide -->|"design intent<br/>genuinely changed"| Amend["Amend: move the baseline truth<br/>high ceremony, gate + sign-off"]
    Decide -->|"tolerate for now<br/>as acknowledged debt"| Waive["Waive: named owner + mandatory expiry<br/>highest ceremony, auto-reopens on expiry"]
```

**Example (product domain — the `outcome` element):** an epic states the outcome it expects and how that outcome will be checked. Once the release ships and the result is measured, if the measured result misses what was expected, that's a drift entry like any other — tagged to the product domain, routed to product ownership, and resolved the same way. Because nobody could have confirmed this in advance (the outcome was, by definition, a bet on the future), this element type is always advisory: a miss informs the product owner and opens a decision, it never blocks a developer's gate the way a broken architectural boundary would.

---

## Step 4 — Emit "Digest Ready" (the owning package)

The package writes its disposition to **its own artifacts** and emits a machine-readable "digest ready" signal in its own state:

```yaml
digest-ready:                 # in the package's own state file
  - driftId: DRF-003
    dispositionType: amend
    outputAddress: "<package-output>#DRF-003"   # where DWG reads the payload
    readyAt: {ISO}
```

The router later returns these addresses to AI-DWG; DWG reads the payload from `outputAddress`. Again, the router carries the pointer, not the payload — and the package has written only its own artifact, never the register or the baseline.

---

## Step 5 — Re-baseline (AI-DWG) and Close (AI-GCE)

AI-DWG pulls each ready disposition (via the router) and bakes it into baseline `vN+1` with a ledger entry. Only then does AI-GCE act again: it reads the new baseline and verifies the outcome — never trusting the disposition blindly, always re-measuring.

| Disposition | GCE confirms by |
|-------------|-----------------|
| **Conform** | Re-measure the element vs the same baseline → drift is gone |
| **Amend** | Re-measure the element vs the new `vN+1` element → they match |
| **Waive** | Read the tolerated-divergence annotation → owner present + expiry unexpired |

The register entry then moves to its final state. GCE is the last actor and learns the resolution **only** from the baseline DWG produced — closing the loop that GCE opened.

---

## The Lifecycle of One Drift Entry

| State | Owned by | Meaning |
|-------|----------|---------|
| `OPEN` / `OPEN-ADVISORY` | GCE register | Detected, unresolved |
| `ROUTED` | FLO routing log | Owning package resolved |
| `IN_DIGEST` | package state | Package is deciding |
| `CLOSED` / `WAIVED` / `SELF-RESOLVED` / `EXPIRED` | GCE register | Reconciled from the new baseline |

The full reconciliation chain is a macro loop: **GCE (detect) → FLO → package → FLO → DWG → GCE (close via baseline)**.

```mermaid
stateDiagram-v2
    [*] --> Open: GCE detects and logs
    Open --> Routed: FLO resolves the owning package
    Routed --> InDigest: package is deciding
    InDigest --> Closed: Conform or Amend,<br/>re-measured and matched
    InDigest --> Waived: Waive accepted,<br/>owner + expiry recorded
    Waived --> Expired: expiry passes
    Expired --> Open: auto-reopens
    InDigest --> SelfResolved: package auto-resolved (Conform)
    Closed --> [*]
    SelfResolved --> [*]
```

---

## Why It Works This Way

| Design choice | Why it matters |
|---------------|----------------|
| **Pull, never push** | Each package controls when it digests drift; nothing interrupts it uninvited |
| **Address-only routing** | The body has exactly one home (the register); the router can't become a second, drifting copy |
| **Single writer per artifact** | No component can corrupt another's data — the loop's integrity is structural, not a matter of discipline |
| **Reconcile through the baseline** | GCE learns outcomes only from the baseline, so the design of record and enforcement can never silently disagree |
| **Ceremony scales with risk** | Restoring truth is cheap; moving truth needs a decision; tolerating a gap must be owned and time-boxed |
| **Detect at checkpoints, not continuously** | Drift checks happen at natural pauses, so governance never fights the delivery flow |

---

## Related Documents

| Document | Location |
|----------|----------|
| How the Flow Orchestrator Works | [`knowledge_docs/HOW_FLOW_ORCHESTRATOR_WORKS.md`](HOW_FLOW_ORCHESTRATOR_WORKS.md) |
| How GCE Compliance Audit Works | [`knowledge_docs/HOW_GCE_COMPLIANCE_AUDIT_WORKS.md`](HOW_GCE_COMPLIANCE_AUDIT_WORKS.md) |
| How GCE Re-Derivation Works | [`knowledge_docs/HOW_GCE_REDERIVATION_WORKS.md`](HOW_GCE_REDERIVATION_WORKS.md) |
| Pattern: Non-Destructive Reconciliation | [`knowledge_docs/PATTERN_NON_DESTRUCTIVE_RECONCILIATION.md`](PATTERN_NON_DESTRUCTIVE_RECONCILIATION.md) |
| Pattern: Downstream Signaling | [`knowledge_docs/PATTERN_DOWNSTREAM_SIGNALING.md`](PATTERN_DOWNSTREAM_SIGNALING.md) |
| When to Trigger Re-Derivation | [`knowledge_docs/WHEN_TO_TRIGGER_REDERIVATION.md`](WHEN_TO_TRIGGER_REDERIVATION.md) |
| What If Architecture Changes Break Governance | [`knowledge_docs/WHAT_IF_ARCHITECTURE_CHANGES_BREAK_GOVERNANCE.md`](WHAT_IF_ARCHITECTURE_CHANGES_BREAK_GOVERNANCE.md) |
| How to Handle Architecture Changes Mid-Project | [`knowledge_docs/HOW_TO_HANDLE_ARCHITECTURE_CHANGES_MID_PROJECT.md`](HOW_TO_HANDLE_ARCHITECTURE_CHANGES_MID_PROJECT.md) |
| How Team-Aligned Workspaces Work | [`knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md`](HOW_TEAM_ALIGNED_WORKSPACES_WORK.md) |

---

*Knowledge Document | Created: 2026-07-05 | Updated: 2026-09-08 (multi-team programs: the router reads the cross-team roll-up instead of a single register; added the Amend cause tag and the `outcome` element) | Author: [Mohammad Maheri](https:/www.linkedin.com/in/mohammad-maheri-8399565b)*
