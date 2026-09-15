# Parcel Network — Example Programme

**AIFLC · The AI-* PDLC Family** · *Invented for illustration. Not a customer, not a measurement, not a pilot result — see [../README.md](../README.md).*

A parcel delivery operator modernising the systems that take an order, plan a route, run a fleet, and bill for it. Four teams, four bounded contexts, one design of record.

The domain was chosen because its boundaries are genuinely contested rather than decorative: *who owns the address* is a real argument between order capture and route planning, and *when a delivery becomes billable* is a real argument between fleet operations and billing. A domain with obvious boundaries would demonstrate nothing.

---

## The programme

| Team | Context | Owns |
|---|---|---|
| **Order Capture** | `BC-ORDERING` | Consignment intake, addresses, service-level selection |
| **Route Planning** | `BC-ROUTING` | Depot assignment, route construction, re-planning on overflow |
| **Fleet Operations** | `BC-FLEET` | Vehicles, drivers, scans, proof of delivery |
| **Billing** | `BC-BILLING` | Rating, surcharges, invoicing, disputes |

Full detail, including the two boundaries that remain genuinely disputed: **[context-registry.md](./context-registry.md)**

---

## What each artifact in this folder demonstrates

### [`context-registry.md`](./context-registry.md) — the design of record for boundaries

Every context carries its identity key, its owning team, and — the part usually missing — **what it is not allowed to reach into**. Two entries are deliberately left in `disputed` status with the argument recorded on both sides, because a registry that shows only settled boundaries misrepresents how architecture actually proceeds.

### [`drift-register.md`](./drift-register.md) — what the comparators found, and what was decided

Findings with their dispositions. The register shows all four outcomes — conform, amend, waive, retire — because a register that only ever records "fixed" is not being used honestly.

Every **amend** carries a `cause`, and the causes are not interchangeable:

| Cause | Means | Example here |
|---|---|---|
| `design-wrong` | The design was mistaken; the code was right | `DR-014` — routing legitimately needed the address; the boundary was drawn in the wrong place |
| `world-moved` | The design was right when made; circumstances changed | `DR-021` — a carrier API withdrew the field the integration depended on |
| `requirement-changed` | Someone changed what was being asked for | `DR-030` — a new regulatory retention period changed the data model |

**Why the split matters more than the total.** A high amend rate caused by `design-wrong` says the design process is producing bad boundaries. The same rate caused by `world-moved` says the design process is fine and the environment is volatile. These call for opposite responses, and a single "amend rate" figure would recommend the wrong one about half the time.

### [`dashboard-data.json`](./dashboard-data.json) — the surface the control plane renders

The same shape a real programme's data surface takes. Render it:

```bash
python ../../tools/extensions/AIFLC-HtmlExport/scorecard.py \
  --data dashboard-data.json --out scorecard.html
```

The output is self-contained, carries no network reference, and is byte-identical across repeated runs.

---

## What the rendered scorecard shows — and what it refuses to show

**Coverage is stated before findings, not after.** 41 of 48 governed elements measured; 7 assessed rather than computed; fidelity **degraded**. This sits above the findings deliberately: without it, *nothing was found* and *nothing was checked* render identically, and the second one is the dangerous state.

**The gate figures come from completed gates only.** One gate is still open, so it appears in the queue rather than being averaged into a latency figure it has not earned. The 62% "approved by policy" figure is the risk-tiered dial — the share closed by policy rather than by a person reading them — and two of those are still inside their challenge window and can be objected to.

**Two epics report uncomfortable results, and the scorecard does not soften either.** One shipped and was never measured against its own success criterion. One met its kill criterion — the outcome it was betting on did not happen. Neither is hidden, and neither is presented as a failure of the method: the method's contribution is that the criterion existed in writing before anyone knew the answer.

**What it does not show is a delivery-speed claim.** There is no figure anywhere here for reviewer hours, velocity, or cost, because none has been measured. When one exists it will carry its source.

---

## Honest limits of this example

**It has no git history**, so the co-change signal the wedge scan uses — which files change together — cannot be demonstrated from it. Reading the wedge's four evidence signals here gives you three.

**Its numbers are invented,** which means the *relationships* between them are illustrative rather than observed. A real programme's median time-to-amend would not be this tidy.

**It is a single snapshot.** Nothing here shows drift over time, which is the dimension a real control plane is most useful for.
