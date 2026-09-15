---
artifact: drift-register
programme: Parcel Network (example programme)
projectId: PRJ-EXAMPLE-PARCEL-001
status: active
generatedBy: "AI-GCE"
lastScan: 2026-09-08
---

# Drift Register — Parcel Network (example programme)

> **Invented for illustration.** Not a customer, not a measurement. See [../README.md](../README.md).

What the comparators found when the code was checked against the [context registry](./context-registry.md) and the rest of the design of record — and what was decided about each finding.

**Totals:** 23 conform · 6 amend · 3 waive · 1 retire.

---

## Why this register shows four outcomes and not one

A finding is not automatically a defect. When reality and the design of record disagree, exactly one of them is wrong, and deciding *which* is the entire judgement:

| Disposition | Means |
|---|---|
| **Conform** | The design was right. The code changed to match it. |
| **Amend** | The code was right, or circumstances changed. The design of record changed to match reality — with the reason recorded. |
| **Waive** | Both stand, deliberately, for a stated period. A waiver carries an owner and an expiry, and reopens itself. |
| **Retire** | The governed element no longer describes anything anyone cares about. It is removed rather than perpetually reported. |

A register whose entries are all `conform` is not a well-governed programme; it is a programme where nobody is allowed to say the design was wrong.

---

## Closed entries

### DR-014 — Route Planning reads consignment records directly

| | |
|---|---|
| **Domain** | `architecture` |
| **Detected** | 2026-08-19 |
| **Element** | `component-boundary` · `BC-ROUTING` → `BC-ORDERING` |
| **Finding** | Route construction imports the consignment aggregate in 11 places to obtain address detail, crossing a declared boundary. |
| **Disposition** | **`amend`** |
| **Cause** | `design-wrong` |
| **Closed** | 2026-08-26 · `timeToAmend` **7 days** |

**Why amend and not conform.** The obvious response was to make routing stop. The team asked the harder question first — *why does it keep doing this?* — and the answer was that routing genuinely needs delivery-point detail that only exists inside the consignment record, because the design never gave that detail a home of its own. Forcing conformance would have produced eleven workarounds and the same problem in a less visible form.

The design of record was amended: a published delivery-point projection now exists as a first-class element. The boundary did not move; the thing crossing it was given a legitimate way through. This is the disputed boundary in the context registry surfacing as code.

---

### DR-021 — Carrier integration reads a withdrawn field

| | |
|---|---|
| **Domain** | `data` |
| **Detected** | 2026-08-22 |
| **Element** | `data-model` · third-party carrier handover schema |
| **Finding** | The integration maps a `serviceCode` field the upstream carrier API no longer returns. |
| **Disposition** | **`amend`** |
| **Cause** | `world-moved` |
| **Closed** | 2026-09-04 · `timeToAmend` **13 days** |

**Nothing was wrong when this was designed.** The field existed, the mapping was correct, and the design was right on the day it was made. An external party changed, which is not a design failure and should never be counted as one — which is exactly why the cause tag exists. Counted as a bare "amend", this entry would have made the architecture look worse than it is.

---

### DR-030 — Retention period on scan events

| | |
|---|---|
| **Domain** | `data` |
| **Detected** | 2026-08-25 |
| **Element** | `data-model` · scan event store |
| **Finding** | Scan events are retained for a shorter period than the design of record now requires. |
| **Disposition** | **`amend`** |
| **Cause** | `requirement-changed` |
| **Closed** | 2026-09-03 · `timeToAmend` **9 days** |

A regulatory retention requirement changed. Neither the design nor the code was wrong; the question being answered changed underneath both.

---

### DR-037 — Billing reaches into fleet records

| | |
|---|---|
| **Domain** | `architecture` |
| **Detected** | 2026-08-28 |
| **Element** | `component-boundary` · `BC-BILLING` → `BC-FLEET` |
| **Finding** | Dispute handling queries the fleet scan store directly rather than consuming published delivery events. |
| **Disposition** | **`waive`** |
| **Owner** | Billing team lead |
| **Expires** | 2026-11-30 — reopens automatically |

**Waived deliberately, with an end date.** Dispute handling needs scan detail that the published events do not currently carry, and the correct fix — enriching the published event — belongs to Fleet Operations, whose next capacity is in November. Waiving it records the decision, names who made it, and guarantees it comes back rather than quietly becoming permanent.

**A waiver is a decision, not a dismissal.** An untracked exception and a recorded one look identical in the code and completely different in six months.

---

### DR-041 — Legacy depot-code validation rule

| | |
|---|---|
| **Domain** | `data` |
| **Detected** | 2026-08-30 |
| **Element** | `validation-rule` · depot code format |
| **Finding** | Code does not enforce the depot-code format the design of record specifies. |
| **Disposition** | **`retire`** |
| **Closed** | 2026-09-01 |

The depot-numbering scheme this rule described was replaced before the programme began. The element was governing a concept that no longer exists, and every scan was faithfully reporting it. Retired rather than fixed — the alternative is a register that trains its readers to skip entries.

---

## Open entries

### DR-046 — Order Capture publishes an unversioned event

| | |
|---|---|
| **Domain** | `architecture` |
| **Detected** | 2026-09-05 |
| **Element** | `integration-contract` · `ConsignmentAccepted` |
| **Finding** | The published event carries no schema version, so consumers cannot detect a breaking change. |
| **Status** | `OPEN` — awaiting disposition at the next gate |

---

## Coverage — what was not checked

Of 48 governed elements, **41 were measured** and **7 were assessed rather than computed** (acceptance criteria and security patterns, which have no scripted comparator). Overall fidelity: **degraded**.

**This section is not optional and not a footnote.** Without it, the 23 conforming elements above read as "the programme is 23-for-23 clean", when the accurate statement is "23 conformed, 7 were never mechanically checked, and nobody should confuse the two."
