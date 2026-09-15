# The Product-Owner Path — From a Rough Idea to a Brief That Can Be Killed

**AIFLC · The AI-* PDLC Family**

> *Did we actually get the value we said we would?*

That question is unanswerable later unless something was written down earlier. This path is the earlier part: you arrive with a rough idea and leave with a brief that states what you are betting on, how you would find out, and **what result would make you stop** — recorded before anyone is invested in the answer.

The last of those is the one most processes skip. A criterion that would kill the idea is worth nothing written after you have already built the thing.

---

## What you need

| | |
|---|---|
| **A rough idea** | Genuinely rough is fine. A sentence is enough to start. |
| **An AI coding assistant** | Any platform this family supports. |
| **The `portfolio` or `design` bundle** | `portfolio` (AI-ILC + AI-PILC + AI-PPM + AI-FLO) is the smaller of the two and enough for this path. |

```bash
./installer/install.sh --target <your-workspace> --platform <your-platform> --bundle portfolio
```

---

## Step 1 — Put the idea in

> **"Using AI-ILC, evaluate this idea."**

AI-ILC (Idea Life Cycle) takes the idea through capture, shaping, scoring and a Go/No-Go decision. You are not asked to write a business case. You are asked questions, and the answers become the record.

---

## Step 2 — Answer the cheapest-evidence question honestly

At the approval gate, one question does most of the work:

> **"What is the cheapest evidence that would change this decision, and did we obtain it?"**

The brief records candidates cheapest-first — a stakeholder interview, a smoke test, a technical spike, a working prototype — and for each one whether it was *considered* and whether it was *obtained*. Those are two separate columns on purpose.

**"Accepted risk — no evidence sought" is a valid answer.** It is a recorded, deliberate choice with a rationale, never a silent default. The point is not to force evidence-gathering onto every idea; it is to make skipping it visible to the person who later asks why this did not work.

---

## Step 3 — Take the Evidence Brief

AI-ILC produces an **Evidence Brief** at the gate — for *every* decision, including a park or a reject, because a parked idea's evidence record still has value when the idea comes back in eighteen months.

The brief carries:

| Section | What it holds |
|---|---|
| **Hypothesis** | What outcome this is betting on, and for whom |
| **Cheapest evidence considered** | The table above — considered and obtained, tracked separately |
| **Evidence obtained** | What was actually learned, and how it changed or confirmed the decision |
| **Evidence still owed** | What has not been gathered, what it would change if it came back negative, who owns it, by when, and whether it blocks |
| **Kill criteria** | The result that would mean this should not proceed *even though it was approved here* |

**"Evidence still owed" is not a footnote.** If the idea becomes a project, AI-PILC's Feasibility Assessment treats every row in that table as its first task, with the same owner, target date and blocking discipline as any other feasibility condition. An unanswered question does not quietly evaporate at the handoff.

---

## Step 4 — If it becomes a project, the brief travels

Approved and routed to a new project, the brief moves with the handoff: AI-PILC detects it at intake and its feasibility stage **reads it instead of re-running the scoring rubric**. You do not answer the same questions twice, and the second stage cannot quietly disagree with the first without saying so.

If the work started as an RFP and skipped ideation entirely, AI-PILC produces the same brief itself at Feasibility Assessment. One mechanism, two entry points, identical shape.

---

## Step 5 — The hypothesis follows the work down to the epics

Later, when the backlog exists, **every epic carries the same four things** — a hypothesis, a way to validate it, a definition of success, and a criterion that would kill it. This is required, not optional.

Then a comparator checks the thing nobody checks: **whether anyone went back and looked.** An epic that shipped and was never revisited against its own success criterion is reported as product drift. Not a failure — a question that was asked and never answered.

That is what makes *"did we get the value?"* answerable at all. The answer exists because the question was recorded at the point where it was cheap to record, and something later insisted on returning to it.

---

## What this does *not* do

**It does not tell you what to build.** It governs a discovery practice; it does not replace one. No part of this generates ideas, prioritises markets, or tells you which hypothesis is a good bet.

**It does not make evidence appear.** It makes the absence of evidence visible and attributable. Those are different services, and only the second one is honest to promise.

**It does not make users respond faster.** It can shorten the time to a decision and make the reasoning behind it explicit. How long the world outside takes to answer is unaffected.

**It does not enforce your kill criteria.** Nothing automatically stops an initiative that met its own kill condition. It reports that the condition was met, to the people who can decide. Automation that killed initiatives on a threshold would be trusted for exactly as long as it took to be wrong once.

---

**See also:** [Installation Guide](./INSTALL_GUIDE.md) · [What this family does not do](./README.md#what-this-family-does-not-do) · [The thirty-minute CTO path](./QUICKSTART_CTO.md) · [The project-manager path](./QUICKSTART_PROJECT_MANAGER.md)
