---
artifact: context-registry
programme: Parcel Network (example programme)
projectId: PRJ-EXAMPLE-PARCEL-001
programProfile: multi-team
status: approved
generatedBy: "AI-ADLC (Stage 5 — Container Design)"
generatedOn: 2026-08-27
---

# Context Registry — Parcel Network (example programme)

> **Invented for illustration.** Not a customer, not a measurement. See [../README.md](../README.md).

The confirmed bounded contexts for this programme, one per team. Each entry records what the context owns, what it may not reach into, and how confident the boundary is.

Boundaries here were **confirmed by people**, not inferred. Where a wedge scan would produce candidates stamped `inferred-from-code` and left unlocked, these carry `confirmed` provenance because a human argued about them and decided.

---

## BC-ORDERING — Order Capture

| | |
|---|---|
| **Owning team** | Order Capture |
| **Provenance** | `confirmed` |
| **Status** | `settled` |
| **Owns** | Consignment intake, sender and recipient records, address capture and validation, service-level selection |
| **Must not reach into** | Route construction (`BC-ROUTING`), rating logic (`BC-BILLING`) |
| **Publishes** | `ConsignmentAccepted`, `AddressValidated` |

**Ubiquitous language note.** A *consignment* here is the commercial agreement to move goods. It is **not** the physical parcel — `BC-FLEET` calls that an *item*, and one consignment can become several items. The two words were used interchangeably for the first six weeks of the programme and produced two defects before the registry made the distinction explicit.

---

## BC-ROUTING — Route Planning

| | |
|---|---|
| **Owning team** | Route Planning |
| **Provenance** | `confirmed` |
| **Status** | `disputed` — see below |
| **Owns** | Depot assignment, route construction, re-planning on overflow, capacity modelling |
| **Must not reach into** | Consignment records (`BC-ORDERING`) beyond the published delivery-point projection |
| **Publishes** | `RoutePlanned`, `DepotOverflowDetected` |

> ### Disputed boundary — who owns the address
>
> **Order Capture's position:** the address belongs to the consignment. It is captured with the order, validated at capture, and corrections are a customer-service action on the order record.
>
> **Route Planning's position:** the address as captured is a *postal* address, and routing needs a *delivery point* — which entrance, which access code, which time window the driver can actually reach. These are not the same object and treating them as one forces routing to re-derive the useful half on every plan.
>
> **Current state:** unresolved. Routing consumes a published delivery-point projection rather than reading consignment records directly, which is a working compromise, not an agreement. `DR-014` in the drift register is this argument surfacing as a boundary violation and being resolved as `design-wrong` — the design, not the code, was in the wrong place.
>
> **Recorded because it is unresolved.** A registry showing only settled boundaries would suggest this programme knows something it does not.

---

## BC-FLEET — Fleet Operations

| | |
|---|---|
| **Owning team** | Fleet Operations |
| **Provenance** | `confirmed` |
| **Status** | `settled` |
| **Owns** | Vehicles, drivers, shift assignment, scan events, proof of delivery |
| **Must not reach into** | Invoicing (`BC-BILLING`), route construction (`BC-ROUTING`) |
| **Publishes** | `ItemScanned`, `DeliveryAttempted`, `DeliveryCompleted` |

---

## BC-BILLING — Billing

| | |
|---|---|
| **Owning team** | Billing |
| **Provenance** | `confirmed` |
| **Status** | `disputed` — see below |
| **Owns** | Rating, surcharge application, invoice generation, dispute handling |
| **Must not reach into** | Fleet records (`BC-FLEET`) beyond published delivery events |
| **Publishes** | `ConsignmentRated`, `InvoiceIssued` |

> ### Disputed boundary — when a delivery becomes billable
>
> **Billing's position:** `DeliveryCompleted` is the billable event. It is published, it is unambiguous, and it is what the invoice cites.
>
> **Fleet Operations' position:** a completed delivery can later be reversed — a mis-scan, a rejected consignment, a proof-of-delivery challenge. Treating the first event as final means Billing invoices things that did not happen and then handles it as a dispute, which is expensive and visible to the customer.
>
> **Current state:** unresolved. Billing waits a settlement interval before rating, which reduces the problem without deciding whose model is right. Both teams describe the current arrangement as temporary, and have done for some time.

---

## What this registry does not claim

**A settled boundary is not a correct boundary.** Two of these four are marked settled because nobody is currently arguing, which is a weaker statement than it appears.

**The registry does not enforce anything by existing.** Enforcement comes from the comparators checking code against these declarations. A boundary written here and never checked is documentation, not governance — and the [drift register](./drift-register.md) is where the checking shows up.
