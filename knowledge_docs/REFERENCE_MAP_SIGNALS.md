# Reference Map: Downstream Signals

**Purpose:** Complete lookup table of all downstream signals in the AI-* Family chain — who sends, who receives, what event, what's affected, and what action is expected.

---

## All Signals

| # | From | To | Event | Affected Files | Action Required |
|---|------|----|----|--------|------|
| 1 | AI-ADLC (Architecture Design Life Cycle) | AI-DWG (Workspace Generator) | `architecture-revised` | Changed AP artifact(s) | Reconcile workspace (Mode 2) |
| 2 | AI-ADLC | AI-DWG | `container-added` | New container in AP | Add module structure + steering |
| 3 | AI-ADLC | AI-DWG | `container-removed` | Removed container in AP | Flag related steering for removal |
| 4 | AI-ADLC | AI-DWG | `extension-activated` | `adlc-state.md` (extensions list) | Run Mode 4 (Extension Enrichment) |
| 5 | AI-ADLC | AI-DWG | `extension-deactivated` | `adlc-state.md` (extensions list) | Flag extension steering for removal |
| 6 | AI-ADLC | AI-TGE (Test Governance Engine) | `architecture-revised` | Changed AP artifact(s) | Update test register (Stage 10) |
| 7 | AI-DWG | AI-GCE (Governance & Compliance Engine) | `steering-files-updated` | List of changed `rules/` files | Re-derive rules for affected files |
| 8 | AI-DWG | AI-GCE | `steering-files-added` | New `rules/` file(s) | Derive rules for new file(s) |
| 9 | AI-DWG | AI-GCE | `steering-files-removed` | Deleted `rules/` file(s) | Flag derived rules as orphaned |
| 10 | AI-DWG | AI-TGE | `steering-files-updated` | Changed rule files | Refresh test strategy alignment |
| 11 | AI-POLC (Product Ownership Life Cycle) | AI-DWG | `backlog-updated` | Changed PBP artifacts | Refresh workspace enrichment (DoR/DoD) |
| 12 | AI-UXD (UX Design) | AI-POLC | `personas-updated` | Changed UXP personas/journeys | Refresh backlog prioritization context |
| 13 | AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) | AI-UXD | `feedback-received` | Runtime usability feedback | Feed into next UX iteration |
| 14 | AI-DLC | AI-POLC | `story-feedback` | Implementation complexity discovery | Feed into backlog refinement |

---

## Signal Format (Standard)

```markdown
⚡ DOWNSTREAM SIGNAL
   From: {source package}
   To: {target package}
   Event: {event-type}
   Affected files: [{file1}, {file2}]
   Change summary: {human-readable description}
   Action required: {what receiver should do}
   Timestamp: {ISO-8601}
   Trigger: {what upstream event caused this signal}
```

---

## Signal Chains (Cascading)

| Trigger | Chain |
|---------|-------|
| ADR revised in AI-ADLC | ADLC → DWG (`architecture-revised`) → GCE (`steering-files-updated`) |
| Extension activated | ADLC → DWG (`extension-activated`) → GCE (`steering-files-added`) |
| Extension deactivated | ADLC → DWG (`extension-deactivated`) → GCE (`steering-files-removed`) |
| Personas updated | UXD → POLC (`personas-updated`) → DWG (`backlog-updated`) |
| Container added | ADLC → DWG (`container-added`) → GCE (`steering-files-updated`) → TGE (test register update) |

```mermaid
flowchart LR
    subgraph C1["ADR revised"]
        A1["AI-ADLC"] -->|"architecture-revised"| D1["AI-DWG"] -->|"steering-files-updated"| G1["AI-GCE"]
    end
    subgraph C2["Extension activated"]
        A2["AI-ADLC"] -->|"extension-activated"| D2["AI-DWG"] -->|"steering-files-added"| G2["AI-GCE"]
    end
    subgraph C3["Extension deactivated"]
        A3["AI-ADLC"] -->|"extension-deactivated"| D3["AI-DWG"] -->|"steering-files-removed"| G3["AI-GCE"]
    end
    subgraph C4["Personas updated"]
        U4["AI-UXD"] -->|"personas-updated"| P4["AI-POLC"] -->|"backlog-updated"| D4["AI-DWG"]
    end
    subgraph C5["Container added"]
        A5["AI-ADLC"] -->|"container-added"| D5["AI-DWG"] -->|"steering-files-updated"| G5["AI-GCE"] --> T5["AI-TGE: test register update"]
    end
```

---

## One-Time Handoffs (Not Signals)

These are NOT signals — they're one-time data flows that don't repeat:

| From | To | What's Passed | Why Not a Signal |
|------|----|--------------|------------------|
| AI-ILC (Idea Life Cycle) | AI-PILC (Project Initiation Life Cycle) | Idea Brief | One-time handoff; ILC doesn't update after routing |
| AI-PILC | AI-POLC | PIP | One-time handoff; PIP doesn't change after completion |
| AI-ADLC (initial) | AI-DWG (initial) | Full AP | First generation, not a delta signal |

**Signals exist only where UPDATES flow** — where the source might change AFTER the initial handoff.

---

## Fabric Signal: FLO → DFE Data-Refresh (a distinct mechanism)

Separate from the package-to-package downstream signals above, the fabric engines have their own
signal: AI-Driven Flow Orchestrator (AI-FLO) emits a **data-refresh signal** into
`{family}-ws/data/signals/` whenever a package advances, and AI-Driven Data Fabric Engine (AI-DFE)
consumes it to run a scoped data refresh. This is a **fire-and-forget file inbox**, not a downstream
reconciliation signal — it keeps the data surface and dashboards fresh without a manual `DAT__`.

| From | To | Event | File written | Consumer action |
|------|----|-------|--------------|-----------------|
| AI-FLO | AI-DFE | `gate-complete` / `stage-advance` | `{family}-ws/data/signals/flo-refresh-{epoch-ms}.signal.md` | Scoped `gather → shape → distribute` for the named package, FIFO, then archive |

Full contract and the `dfeRefreshGranularity` setting → *How FLO → DFE Auto-Refresh Works*.

---

## Related Documents

| Document | Location |
|----------|----------|
| Pattern: Downstream Signaling | [`knowledge_docs/PATTERN_DOWNSTREAM_SIGNALING.md`](PATTERN_DOWNSTREAM_SIGNALING.md) |
| How Chain Handoff Works | [`knowledge_docs/HOW_CHAIN_HANDOFF_WORKS.md`](HOW_CHAIN_HANDOFF_WORKS.md) |
| How GCE Rederivation Works | [`knowledge_docs/HOW_GCE_REDERIVATION_WORKS.md`](HOW_GCE_REDERIVATION_WORKS.md) |
| When to Trigger Re-Derivation | [`knowledge_docs/WHEN_TO_TRIGGER_REDERIVATION.md`](WHEN_TO_TRIGGER_REDERIVATION.md) |
| How FLO → DFE Auto-Refresh Works | [`knowledge_docs/HOW_FLO_DFE_AUTO_REFRESH_WORKS.md`](HOW_FLO_DFE_AUTO_REFRESH_WORKS.md) |

*Knowledge Document | Created: 2026-06-12 | Updated: 2026-09-05 (added the FLO → DFE data-refresh fabric signal) | Author: [Mohammad Maheri](https://www.linkedin.com/in/mohammad-maheri-8399565b)*
