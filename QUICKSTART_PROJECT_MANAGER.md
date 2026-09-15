# The Project-Manager Path — From a Requirement or an RFP to a Governed Start

**AIFLC · The AI-* PDLC Family**

> *When does it ship, and what is in the way?*

You have a requirements document, an RFP response, or a stakeholder's brief. What you need is the set of artifacts that make a project answerable rather than optimistic: a charter, a scope statement, a RACI, and a risk register that someone will actually keep.

This path produces them from what you already have, in sixteen stages, with a human gate on every one.

---

## What you need

| | |
|---|---|
| **A source document** | An RFP, a requirements doc, a brief, a statement of work. Rough is workable; the first stages exist to find out how rough. |
| **An AI coding assistant** | Any platform this family supports. |
| **The `portfolio` or `design` bundle** | `portfolio` (AI-ILC + AI-PILC + AI-PPM + AI-FLO) is enough for this path. |

```bash
./installer/install.sh --target <your-workspace> --platform <your-platform> --bundle portfolio
```

---

## Step 1 — Start it

> **"Using AI-PILC, initiate a project."**

Point it at your source document. Stage 1 sets up the workspace and registry; Stage 2 ingests the source and, importantly, **assesses its own complexity and picks a depth**. A small internal tool and a regulated multi-vendor programme do not get the same ceremony, and you are asked to confirm the call rather than having it made silently.

---

## Step 2 — Let the assessment stages disagree with you

Stages 4 to 7 are where the value is, and they are the ones under time pressure people skip.

**Requirements Analysis** produces findings ranked 🔴 critical, 🟠 major, 🟡 minor, 🟢 informational. It is looking for what is missing, contradictory, or assumed — not summarising what is there.

**Clarification Cycle** runs *only if* the analysis found something critical or three-plus majors. It is adaptive on purpose: a clean source document does not earn a round of questions.

**Feasibility Assessment** scores the project out of 100 and returns proceed, changes-needed, or halt. If an Evidence Brief arrived from an earlier idea-evaluation stage, this stage **reads it rather than re-running its own rubric** — and any evidence recorded as *still owed* becomes an action item here, with an owner, a target date, and a blocking flag.

**Prioritization** applies MoSCoW and produces a ranked order.

Each stage ends at a gate. The gate is where you approve, amend, or stop — the AI proposes, it does not decide.

---

## Step 3 — The authorization artifacts

| Stage | You get | Gate |
|:--:|---|---|
| **8** | Business Case | case approved |
| **9** | **Project Charter** | charter approved |
| **10** | Stakeholder Register | confirm / approve (adaptive) |
| **11** | Scope Statement + WBS | scope approved |
| **12** | Resource Plan + ROM budget | plan approved |
| **13** | **Risk Register** | register approved |
| **14** | **RACI + Communications Plan** | governance approved |
| **15** | Kickoff Agenda | materials approved |
| **16** | Final Project Initiation Package | — (final assembly) |

Stages 8, 9 and 11 are **locked** artifacts: once approved, changing them goes through a recorded change path rather than a quiet edit. The rest stay advisory and are expected to move as the project learns.

---

## Step 4 — Hand off

The completed Project Initiation Package is the input the rest of the chain reads. From here the work forks in whatever direction the project needs — a product backlog, a UX design package, an architecture package, and eventually a generated development workspace — each one picking up the `projectId` minted at Stage 1 and threading it through every downstream marker, log and dashboard.

You do not have to decide that now. The package is a complete, useful artifact on its own.

---

## About the schedule question

The title of this page asks when it ships, and it is worth being straight about which half of that this path answers.

**What it gives you:** a scope statement and WBS, a resource plan with a rough order-of-magnitude budget, a ranked priority order, and a risk register naming what could move the date — all of it produced from the actual source document rather than from a template someone filled in from memory.

**What it does not give you:** a date. Nothing here estimates velocity, and no claim in this family about delivery speed is backed by measurement yet, because no instrumented programme has reported. When one has, the numbers will appear with their source attached. Until then, a figure without a source is a figure to discount — including one of ours.

---

## What this does *not* do

**It does not manage the project.** This is initiation. It produces the artifacts a project needs to start well; keeping them alive afterwards is a practice, not a package.

**It does not replace your PMO.** It produces artifacts in a conventional shape so your existing governance can consume them. It has no opinion about your stage gates, your reporting line, or your tooling.

**It does not decide anything.** Every one of the sixteen stages ends at a human gate. An AI that approved its own charter would be a liability dressed as a convenience.

---

**See also:** [Installation Guide](./INSTALL_GUIDE.md) · [What this family does not do](./README.md#what-this-family-does-not-do) · [The thirty-minute CTO path](./QUICKSTART_CTO.md) · [The product-owner path](./QUICKSTART_PRODUCT_OWNER.md)
