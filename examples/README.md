# Examples

**AIFLC · The AI-* PDLC Family**

A worked example programme you can read, render, and take apart — so that "what does this actually produce?" has an answer that is not a screenshot.

| Example | What it shows |
|---|---|
| **[parcel-network/](./parcel-network/)** | A four-team programme with a confirmed context registry, a drift register carrying real dispositions (including amendments with their cause recorded), and a data surface that renders through the actual dashboard and CTO scorecard. |

---

## Read this before you read the example

**Everything here is invented.** The programme, the teams, the contexts, the findings and the numbers were written to illustrate the artifacts' shape. Nothing in this folder is a measurement, a customer, or a pilot result, and nothing here should ever be cited as evidence that the method works.

That distinction matters more than it might appear. This family's whole argument is that a claim without a source is a claim to discount — so an example that quietly reads as a case study would undermine the thing it is demonstrating. The programme is named "example programme" in its own data for exactly that reason.

**What is genuinely real about it:** the *shapes*. The field names, the artifact structures, the disposition vocabulary and the cause tags are the real ones the packages produce and consume. The example is generated through the same renderer a consumer runs, with no manual editing of the output — which is what makes it a test as well as a demonstration.

**When an instrumented programme reports,** its results will be published separately, clearly marked as measurement, and will not live in this folder.

---

## Rendering it yourself

The data surface is `parcel-network/dashboard-data.json`. To produce the CTO scorecard from it:

```bash
python tools/extensions/AIFLC-HtmlExport/scorecard.py \
  --data examples/parcel-network/dashboard-data.json \
  --out scorecard.html
```

The result is a single self-contained HTML file — no network references — that opens from `file://` on a machine with nothing installed. Running it twice produces a byte-identical file.

---

## Why the example includes things that went wrong

A demonstration where every pane is green teaches nothing, and quietly trains the reader to expect the tool to agree with them. This one deliberately contains:

- **A coverage figure below the element count** — 41 of 48 governed elements measured, 7 assessed rather than computed, with the overall fidelity reported as *degraded*. A reader should be able to see at a glance that some of the picture is inferred.
- **A gate still open**, so the median-latency figure is drawn from completed gates only and the queue is visible.
- **Amendments with their causes split** — some because the design was wrong, some because the world moved, some because the requirement changed. These are not the same event and a single "amend rate" would hide the difference that matters.
- **An epic that shipped and was never measured**, and **an epic that met its own kill criterion.** The second is the useful one: the method's value is that the criterion was written down early enough to be embarrassing later.

---

**See also:** [The thirty-minute CTO path](../QUICKSTART_CTO.md) · [The product-owner path](../QUICKSTART_PRODUCT_OWNER.md) · [The project-manager path](../QUICKSTART_PROJECT_MANAGER.md) · [What this family does not do](../README.md#what-this-family-does-not-do)
