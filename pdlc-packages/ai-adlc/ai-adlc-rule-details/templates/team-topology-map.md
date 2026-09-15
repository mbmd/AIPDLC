<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Team Topology Map

**Document Status:** {Draft / Review / Approved}
**Version:** {n.n}
**Date:** {YYYY-MM-DD}
**Author:** {Role}
**Extension:** team-topologies (opt-in) · **Produced at:** Stage 5 (Container Design)

> Produced only when the `team-topologies` extension is active (profile-gated for `multi-team`, opt-in for `single-team`). Models the teams, their types, and their interaction modes, and pairs with `context-registry.md` (formerly `team-context-registry.md`) — the authoritative Bounded-Context ↔ Team ↔ Service ownership map, minted for every project.

---

## 1. Teams

| # | Team ID | Name | Type | Owned Contexts (BC-*) | Owned Services (SVC-*) | Cognitive-Load Budget |
|---|---------|------|------|-----------------------|------------------------|-----------------------|
| 1 | TEAM-{slug} | {name} | stream-aligned \| platform \| enabling \| complicated-subsystem | {BC-slug, ...} | {SVC-slug, ... or n/a} | {e.g. max N contexts} |

**Team-type rules:** stream-aligned teams are the majority (TT-01); each non-stream-aligned team states why (TT-01); no context is owned by more than one team (TT-02).

---

## 2. Interaction Modes

| # | From Team | To Team | Mode | Sanctioned Coupling (contract) | Mode Owner | Expiry | Intended End State |
|---|-----------|---------|------|-------------------------------|------------|--------|--------------------|
| 1 | TEAM-{slug} | TEAM-{slug} | collaboration \| x-as-a-service \| facilitating | {contract ref — for x-as-a-service} | {named role — collaboration/facilitating only} | {YYYY-MM-DD — collaboration/facilitating only} | x-as-a-service \| facilitating \| merge |

**Interaction rules:** every team-to-team dependency names exactly one mode (TT-03); enabling engagements are temporary (TT-07); X-as-a-Service points at a published contract (TT-10).

**A `collaboration` or `facilitating` mode is a waiver, and carries all three of Mode Owner, Expiry and Intended End State (TT-03).** A mode missing any of the three is **invalid**, not merely undocumented — exactly as a drift waiver missing its owner or its expiry is rejected rather than accepted with a note. Recorded without them, a collaboration reads as designed, and reading as designed while being unbounded is the precise failure this rule exists to catch.

- **Mode Owner** is a **named role, never "both teams"** — that is how a mode with two owners becomes one with none.
- **Expiry** is a **date**, not a sprint count and not "end of the quarter", because a date is what a check can compare.
- **Intended End State** is which of the three TT-03 outcomes this is heading for: publish a contract (**x-as-a-service**), reclassify and set an enabling engagement (**facilitating**), or move the boundary (**merge** — an inverse-Conway finding with an ADR).

`x-as-a-service` takes **none** of the three: it points at a published contract and is meant to be permanent. A permanent collaboration is the thing being prevented; a permanent service relationship is the goal.

> **Reaching the expiry is not a failure.** A collaboration that reaches its date means the teams learned what they needed and now owe a decision. **"Extend it again" is not one of the three outcomes** without a new owner and a stated reason — a lapsed mode is detected by AI-GCE's `GOV-TT-010` and routed as ordinary `architecture` drift, dispositioned `amend` like anything else. Pushing the date out without a decision makes the check silent again while looking maintained.

---

> **`facilitating` modes pair with the Enabling Engagement Register.** Where a mode is `facilitating`, the engagement's capability, exit condition, review date, owner and status are recorded in **`enabling-engagements.md`** (`templates/enabling-engagements.md`), produced only when an `enabling` team exists. It is a separate artifact deliberately — this map is the topology picture; the register is the live list of engagements with dates a check can compare. Do not restate its rows here.

---

## 3. Topology Diagram

```mermaid
graph TB
    subgraph Stream-Aligned
        T1["TEAM-{slug}<br/>(stream-aligned)"]
        T2["TEAM-{slug}<br/>(stream-aligned)"]
    end
    subgraph Platform
        P1["TEAM-{slug}<br/>(platform — X-as-a-Service)"]
    end
    subgraph Enabling
        E1["TEAM-{slug}<br/>(enabling — facilitating)"]
    end

    T1 -- "x-as-a-service ({contract})" --> P1
    T2 -- "x-as-a-service ({contract})" --> P1
    E1 -. "facilitating (temporary)" .-> T1
```

> Follow `diagram-standards.md`. Solid edges = runtime/contract dependency (collaboration, X-as-a-Service); dotted edges = facilitating (temporary, non-runtime).

---

## 4. Conway Alignment

| Bounded Context (BC-*) | Fracture Plane (from DDD-08) | Owning Team | Aligned? | Inverse-Conway Move (if not) |
|------------------------|------------------------------|-------------|:--------:|------------------------------|
| BC-{slug} | {context boundary} | TEAM-{slug} | ✅ / ⚠️ | {required reorg, or "—"} |

**Alignment rules:** team boundaries mirror fracture planes (TT-06); splits follow the DDD context map, not the org chart (TT-08). Flag mismatches as inverse-Conway maneuvers.

---

## 5. Narrative Description

{2–4 paragraphs: the shape of the team topology, why teams are typed as they are, where the platform reduces cognitive load, which collaborations are temporary, and any inverse-Conway move the architecture requires from the organization.}

---

*Generated by AI-ADLC · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
