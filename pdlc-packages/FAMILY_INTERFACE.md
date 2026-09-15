# FAMILY_INTERFACE.md — PDLC (Product Development Life Cycle)

> **What this file is:** The public interface of the AI-* PDLC Family. Neighbors discover this family by finding this file. It declares which packages are seams (Tier 1 — bindable cross-family) and lists all members (Tier 2 — informational only). Gate detail lives in each package's gate contract (pointers below).

---

```yaml
interfaceVersion: 1.0
family: PDLC
familyRepo: AIPDLC
familyName: Product Development Life Cycle
description: "Idea → governed code: the full product development journey from raw idea through architecture, UX, backlog, workspace generation, governance, testing, and portfolio management."
```

---

## Tier 1 — Seam Packages (bindable cross-family)

> Only packages listed here may participate in cross-family communication. Each entry declares its capability types and points to its gate contract. No gate detail here — gate contracts are authoritative.

### Seam-In (what this family can RECEIVE from other families)

| Package | Consumes Types | Gate Contract |
|---------|---------------|---------------|
| **AI-ILC** (Idea Life Cycle) | `capability-input@^1` | `ai-ilc/ai-ilc-rules/core-workflow.md § Gate Contract` |
| **AI-PILC** (Project Initiation Life Cycle) | `validated-business-case@^1` | `ai-pilc/ai-pilc-rules/core-workflow.md § Gate Contract` |
| **AI-POLC** (Product Ownership Life Cycle) | `enterprise-okr@^1` | `ai-polc/ai-polc-rules/core-workflow.md § Gate Contract` |
| **AI-PPM** (Project Portfolio Management) | `initiative-portfolio@^1` | `ai-ppm/ai-ppm-rules/core-engine.md § Gate Contract` |

> AI-POLC/AI-PPM seam-in added 2026-07-13 — closes gaps G1/G2 (SXLC AI-OKR → PDLC AI-POLC, SXLC AI-SIP → PDLC AI-PPM were asserted by SXLC's `FAMILY_BINDINGS.md` but had no matching PDLC-side declaration).

### Seam-Out (what this family can SEND to other families)

| Package | Emits Type | Marker | Gate Contract |
|---------|-----------|--------|---------------|
| **AI-DWG** (Workspace Generator) | `development-workspace@1` | `dwg-state.md` | `ai-dwg/ai-dwg-rules/core-workflow.md § Gate Contract` |
| **AI-PPM** | `portfolio-state@1` | `ppm-state.md` | `ai-ppm/ai-ppm-rules/core-engine.md § Gate Contract` |
| **AI-PPM** | `delivery-feedback@1` | `ppm-state.md` | `ai-ppm/ai-ppm-rules/core-engine.md § Gate Contract` |

> `delivery-feedback@1` seam-out added 2026-07-13 — closes gap G3 (SXLC AI-SPR declared this as an inbound loop-back but PDLC never declared the matching outbound seam). **Extended 2026-09-08 (A5):** AI-POLC also contributes into this same capability — epic-level measured outcomes (`po.outcomes[].measuredOutcome`, recorded at `ai-polc-rule-details/operations/acceptance-feedback.md` §Step 15.1e / `operations/value-metrics.md` §Step 16.0a) flow out through it via AI-PPM's `ppm-state.md`, rather than opening a second channel.

---

## Tier 2 — Roster (informational only — NOT bindable across families)

| Package | Tagline | Type | Visibility |
|---------|---------|------|:----------:|
| AI-ILC | Decide it | Interactive workflow (lifecycle) | internal (+ external seam-in) |
| AI-PILC | Initiate it | Interactive workflow (lifecycle) | internal (+ external seam-in) |
| AI-ADLC (Architecture Design Life Cycle) | Design it | Interactive workflow (lifecycle) | internal |
| AI-UXD (UX Design) | Design UX | Interactive workflow (lifecycle) | internal |
| AI-POLC | Own it | Interactive workflow (lifecycle) | internal (+ external seam-in) |
| AI-DWG | Prepare it | One-time generator | internal (+ external seam-out) |
| AI-GCE (Governance & Compliance Engine) | Guard it | Adaptive governance engine | internal |
| AI-TGE (Test Governance Engine) | Test it | Test governance engine | internal |
| AI-PPM | Govern it | Adaptive portfolio engine | internal (+ external seam-in + seam-out) |
| AI-FLO (Flow Orchestrator) | Route it | Active orchestration engine | internal |

---

## Intra-Family Chain (forward execution order)

> Declares this family's **forward execution order** so tooling can classify internal capability
> edges as **forward** (producer precedes consumer) or **feedback / enrichment** (producer follows
> consumer — an expected back-flow, not a cycle). Overlays are wildcard observers (`consumes: "*"`)
> with no chain position. Each family declares its own order, so the classification is family-agnostic.

```yaml
intraFamilyChain: [AI-ILC, AI-PILC, AI-PPM, AI-POLC, AI-UXD, AI-ADLC, AI-DWG, AI-GCE, AI-TGE]
overlays: [AI-FLO, AI-DFE]
```

> Forward spine: **AI-ILC → AI-PILC → AI-POLC → AI-UXD → AI-ADLC → AI-DWG → AI-GCE / AI-TGE**, with **AI-PPM** as the portfolio consumer of idea + project signals. A reciprocal match such as **AI-ADLC → AI-UXD** (`architecture-design` flowing back to enrich UX) is feedback, not a cycle — the forward edge is **AI-UXD → AI-ADLC** (`ux-design`).

---

## Notes

- A neighbor discovers this family by finding THIS file (it self-declares `family` + root location).
- Binding is by **capability type**, never by family or marker name.
- Gate detail (mandatory/optional/guarantees) lives in each seam package's gate contract (pointers in Tier 1).
- Only Tier 1 packages may be bound to from outside this family.
- Internal-only packages (`visibility: internal`) auto-bind within the family via capability match but are never exposed cross-family.
- This file conforms to `GATE_PROTOCOL.md` `interfaceVersion: 1.0`.

---

*Part of the AIFLC (AI Full Life Cycle) Communication Fabric · Conforms to GATE_PROTOCOL.md protocolVersion 1.2.0*
