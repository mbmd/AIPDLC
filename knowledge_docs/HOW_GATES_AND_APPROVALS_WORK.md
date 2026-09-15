# How Gates and Approvals Work

**Purpose:** Explains the human-in-the-loop gate mechanism used across all AI-* lifecycle packages — how gates enforce user authority, prevent auto-progression, and maintain governance discipline at every decision point.

---

## What Gates Are

A gate is a structured approval point at the end of every stage in an AI-* lifecycle workflow. The AI presents its work, the user reviews it, and the workflow only advances with explicit user approval. Gates are non-negotiable — no package ever auto-progresses past a gate.

```
┌──────────────────────────────────┐
│  STAGE N EXECUTION                │
│                                   │
│  AI produces the deliverable      │
│  following stage detail rules     │
│                                   │
└───────────────┬──────────────────┘
                │
                ▼
┌──────────────────────────────────┐
│  GATE                             │
│                                   │
│  Summary of what was produced     │
│  Key decisions made               │
│  Items logged to registers        │
│                                   │
│  Options:                         │
│  (a) Approve → proceed            │
│  (b) Revise → iterate             │
│  (c) Reject → backtrack           │
│                                   │
│  ⏸️ WORKFLOW PAUSED               │
│  (awaiting user decision)         │
│                                   │
└───────────────┬──────────────────┘
                │ User chooses
                ▼
┌──────────────────────────────────┐
│  (a) → Advance to Stage N+1      │
│  (b) → Iterate on current stage  │
│  (c) → Return to earlier stage   │
└──────────────────────────────────┘
```

**Mermaid version:**

```mermaid
flowchart TD
    A["Stage N execution<br/>AI produces the deliverable"] --> B{{"Gate<br/>summary + decisions + options"}}
    B -->|"(a) Approve"| C["Advance to Stage N+1"]
    B -->|"(b) Revise"| D["Iterate on current stage"]
    B -->|"(c) Reject"| E["Return to an earlier stage"]
    D --> B
```

**Key principle:** Gates ensure human authority. The AI proposes, the human decides. No governance artifact is finalized without explicit user confirmation.

---

## Why Gates Exist

| Reason | What It Prevents |
|--------|-----------------|
| Human authority | AI making irreversible decisions without oversight |
| Quality assurance | Catching errors before they compound downstream |
| Audit trail | Every advance is a traceable, approved decision |
| Course correction | Allowing the user to redirect before investment deepens |
| Governance discipline | Ensuring PMO/Architecture rigor at every step |

---

## Gate Types

### Stage Gate (Every Stage)

The default gate — present after every stage completes:

```
✅ Stage {N} — {Stage Name} complete.

📄 Produced: {artifact name}
📋 Decisions logged: {count}
📊 Key findings: {summary}

Options:
(a) Approve — proceed to {next stage name}
(b) Revise — provide feedback for this deliverable
(c) Reject — return to {previous stage} with new direction
```

### Phase Gate (Between Phases)

A heavier gate marking the boundary between major workflow phases. Includes a phase completion summary:

```
✅ {PHASE NAME} PHASE COMPLETE

📊 Summary:
   • Documents produced: {n}
   • Decisions logged: {n}
   • Assumptions registered: {n}
   • Open items: {n}

Ready to proceed to {NEXT PHASE NAME}?
  [Yes / Revisit {current phase} / Stop here]
```

### Adaptive Gates (Depth-Dependent)

For simple projects (Minimal depth), some stage gates are lighter:
- Auto-proceed after brief confirmation ("Looks good? [Yes/No]")
- No formal options presentation
- Reduced summary

For complex projects (Comprehensive depth):
- Full formal gate with checklist
- Extended review period
- May require multiple stakeholders

---

## Gate Behavior Rules

| Rule | Enforcement |
|------|-------------|
| Never auto-progress | AI MUST pause and wait for user input at every gate |
| Always present options | User always has Approve / Revise / Reject available |
| Log every gate decision | Gate passage logged in Decision Register with timestamp |
| Update state after approval | State file updated ONLY after user approves |
| Iteration is unlimited | User can request revisions as many times as needed |
| Reject enables backtracking | User can return to any previous stage |

---

## Per-Project Gate Policy

**The founding principle above does not change: no package ever auto-progresses past a gate on its own initiative.** What this section adds is a **user direction** — recorded once, never assumed — that changes the *shape* of the pause at gates the project's own stage table marks `advisory`, while leaving every `locked` gate untouched.

A project records a **Gate Policy** — `full` (the default) or `risk-tiered` — as a shared project parameter, set once at intake and mirrored into every staged package so each one can read it without reaching into another package's state.

**Under `full`:** every gate behaves exactly as described everywhere else in this document. Nothing changes.

**Under `risk-tiered`:** each stage in a package's stage table is already classified `locked` or `advisory` (a design-time classification, made by that package's own domain expertise — not a runtime guess). At a `locked` gate, nothing changes — full review, exactly as under `full`. At an `advisory` gate, the artifact is still written to disk first (Draft-First is never skipped), but instead of pausing for individual approval: the AI writes a short digest (stage, artifact path, a few bullets), records the artifact's front matter as `approvedBy: policy` (never `approvedBy: user` — the record itself tells you which kind of approval this was), logs the decision, and continues to the next stage without waiting. The digest stays open to challenge until the next `locked` gate — at that point, every digest collected since is presented together, right before that gate's own ordinary approval, so the user always sees a complete before/after picture at the moments that actually commit the project (funding, architecture boundaries, contracts) even though the smaller narrative stages in between didn't each stop for a solo review.

Nothing under `risk-tiered` is ever silent — a digest is always written to disk and always listed; "not pausing for individual approval" is not the same as "not recorded."

Switching the policy back to `full` is one logged decision and reopens nothing already approved — whether that approval came from a user or from a digest.

```mermaid
flowchart TD
    Start(["Gate reached"]) --> Policy{"Project Gate Policy?"}
    Policy -->|"full (default)"| FullReview["Full review — every gate<br/>pauses for individual approval"]
    Policy -->|"risk-tiered"| Classify{"Stage classified<br/>locked or advisory?"}
    Classify -->|"locked"| FullReview
    Classify -->|"advisory"| Digest["Write artifact + a short digest<br/>front matter: approvedBy: policy<br/>continue — no pause"]
    Digest --> NextGate{"Is the next gate locked?"}
    NextGate -->|"no, another advisory gate"| Digest
    NextGate -->|"yes"| Batch["Present every digest collected<br/>since the last locked gate,<br/>then this gate's own ordinary approval"]
```

---

## Per-Project Hand-off Mode

Gate Policy governs the gates *inside* a package. A second, separate direction governs what happens at the *boundary between* packages — the moment one package's final gate is approved and the next package is named.

By default, that hand-off waits for you: the AI-Driven Flow Orchestrator (AI-FLO) works out which package is next, checks that the hand-off is clean, and presents it for your confirmation. **Hand-off Mode** lets you change that once, for the whole project. The **first package you run** asks a single question — *"When a package finishes, should FLO start the next one for you in a fresh session, or present the hand-off and wait?"* — and records your answer. Every package after that reads the record and never asks again.

- **`manual`** (the default) — every hand-off waits for you. Nothing about the family changes.
- **`autonomous`** — once a hand-off passes every check (the previous package really is complete, the next one is installed, nothing is on hold, no conflict is open, no unresolved design drift is blocking), FLO starts the next package **in a fresh session** without asking. The final gate's card tells you this is about to happen *before* you approve it, so there is never a surprise.

Three things never change under either setting. **Gates inside a package are untouched** — every stage still stops for your approval exactly as Gate Policy dictates; Hand-off Mode acts only at the boundary. **Nothing is ever forced through** — a hold, a conflict, or blocking drift always returns the hand-off to you, election or not. **Each package still gets its own session** — the next package never loads into the session that just finished, so context stays clean.

The election is a recorded decision, not a preference the AI infers: it is written to the project's decision log the moment you make it, every automated start records that it was authorized by that election (never by a person at the keyboard and never by the AI's own initiative), and `HND__ mode manual` takes it back at any time — one logged decision, effective at the next hand-off, reopening nothing.

```mermaid
flowchart TD
    Finish(["Package's final gate is approved"]) --> Mode{"Hand-off Mode?"}
    Mode -->|"manual (default)"| Wait["FLO works out the next package,<br/>presents the hand-off, waits for confirmation"]
    Mode -->|"autonomous"| Checks{"Every check passes?<br/>previous complete · next installed ·<br/>nothing on hold · no conflict · no blocking drift"}
    Checks -->|"yes"| AutoStart["FLO starts the next package<br/>in a fresh session — no prompt"]
    Checks -->|"no"| Wait
```

### Portfolio-Level Default (§2a R-3)

The election above is per-project. If you run a portfolio of many projects through AI-PPM (AI-Driven Portfolio Prioritization & Management), you can set a **portfolio-wide default** instead of answering the first-package question separately on every project: `HND__ portfolio-default manual | autonomous`. `HND__ portfolio-status` reports the current default, its provenance, and which dispatch authorizations already carry it.

The resolution order at a project's first package is: **the project's own election (if it already made one) → the portfolio default (if AI-PPM set one) → the package's own first-run question.** Setting a portfolio default never overrides a project that has already elected its own mode, and a portfolio that has never set a default behaves exactly as before this capability existed — every project simply falls through to its own first-package question. AI-ADLC, AI-POLC, and AI-UXD each check for the portfolio default as one extra step in their existing Hand-off Mode Behavior elicitation chain.

---

## What Happens at Each Option

### (a) Approve

1. Gate decision logged in Decision Register
2. State file updated: stage marked complete with timestamp
3. Deliverable finalized (saved to output folder)
4. Workflow advances to next stage
5. Next stage's detail file loaded

### (b) Revise

1. AI asks for specific feedback: "What would you like changed?"
2. User provides feedback (text, specific corrections, direction)
3. AI iterates on the deliverable
4. Re-presents the updated version
5. Gate is presented again (same options)
6. Change logged in Change Register (if scope changed) or Decision Register (if approach changed)

### (c) Reject

1. AI asks: "Which stage should we return to?"
2. User specifies target stage (or "start this phase over")
3. State file updated: stages beyond target marked as "needs redo"
4. Issue logged in Issue Register (what went wrong)
5. Workflow returns to the specified stage

```mermaid
flowchart TD
    Gate{"Gate decision"}
    Gate -->|"(a) Approve"| A1["Log in Decision Register"] --> A2["Mark stage complete in state file"] --> A3["Finalize deliverable"] --> A4["Advance to next stage"]
    Gate -->|"(b) Revise"| B1["Ask for specific feedback"] --> B2["User provides feedback"] --> B3["AI iterates on the deliverable"] --> B4["Re-present the updated version"] --> Gate
    Gate -->|"(c) Reject"| C1["Ask which stage to return to"] --> C2["Mark later stages 'needs redo'"] --> C3["Log in Issue Register"] --> C4["Return to the specified stage"]
```

---

## Gate Granularity by Package Type

| Package Type | Gate Frequency | Rationale |
|-------------|---------------|-----------|
| Lifecycle (AI-PILC (Project Initiation Life Cycle), AI-ADLC (Architecture Design Life Cycle)) | Every stage + phase boundaries | Interactive; user makes decisions throughout |
| Generator (AI-DWG (Workspace Generator)) | Before generation + after generation | One-shot; user confirms input and reviews output |
| Engine (AI-GCE (Governance & Compliance Engine)) | Before derivation + after derivation | One-shot; user reviews impact and output |

Generators and engines have fewer gates because they don't have multi-stage linear progression — they read input, transform, and output in one pass.

---

## Gates in the Question Format

During stage execution, structured decisions also use a gate-like pattern:

```markdown
### Q-{nn}: {Question Title}

**Context:** {Why this question matters}

**Options:**
- (a) {Option A}
- (b) {Option B}
- (c) {Option C}

**Recommended:** Option {x}
**Rationale:** {Why recommended}

**Your Decision:** _[awaiting input]_
```

These are micro-gates within a stage — the workflow pauses at each decision point until the user responds.

---

## Phase Gates as Governance Checkpoints

Phase boundaries serve as natural checkpoints for governance reporting:

| Checkpoint | What's Reported |
|-----------|-----------------|
| Inception → Assessment | Source validated, requirements structured |
| Assessment → Justification | Feasibility confirmed, priority set |
| Justification → Authorization | Business case approved, investment justified |
| Authorization → Planning | Charter approved, authority granted |
| Planning → Mobilization | All plans complete, resources confirmed |
| Mobilization → Complete | Package assembled, handoff ready |

These map directly to AI-GCE's phase gate rules (PG-* category) when governance enforcement is active.

---

## Anti-Patterns

| Anti-Pattern | Why It Fails |
|-------------|-------------|
| Auto-approving to "go faster" | Compounds errors; defeats governance purpose |
| Skipping phase gates | Loses the governance checkpoint; audit trail breaks |
| Presenting gates without summaries | User can't make informed decisions |
| Making gates blocking without escape | User must always have Reject/backtrack option |
| Different gate formats per package | Breaks user expectation; learning doesn't transfer |

---

## Related Documents

| Document | Location |
|----------|----------|
| AI-PILC gates (in core workflow) | [`ai-pilc/ai-pilc-rules/core-workflow.md`](../pdlc-packages/ai-pilc/ai-pilc-rules/core-workflow.md) |
| AI-ADLC gates (in core workflow) | [`ai-adlc/ai-adlc-rules/core-workflow.md`](../pdlc-packages/ai-adlc/ai-adlc-rules/core-workflow.md) |
| Question format guide (AI-PILC) | [`ai-pilc/ai-pilc-rule-details/common/question-format-guide.md`](../pdlc-packages/ai-pilc/ai-pilc-rule-details/common/question-format-guide.md) |
| AI-GCE phase gate rules | [`ai-gce/ai-gce-rule-details/generators/phase-gates-generator.md`](../pdlc-packages/ai-gce/ai-gce-rule-details/generators/phase-gates-generator.md) |
| Depth Levels (gate adaptation) | [`knowledge_docs/HOW_DEPTH_LEVELS_WORK.md`](HOW_DEPTH_LEVELS_WORK.md) |

*Knowledge Document | Created: 2026-06-11 | Updated: 2026-09-12 (added the Portfolio-Level Default subsection — `HND__ portfolio-default`, a portfolio-wide fallback for the per-project election, resolved after the project's own election and before the package's first-run question; §2a R-3) — prior 2026-09-08 (added Per-Project Hand-off Mode — the user-elected boundary automation, distinct from Gate Policy) — prior 2026-09-07 (Per-Project Gate Policy section rewritten from placeholder to built mechanism — digest gates, challenge window, phase batching) | Author: [Mohammad Maheri](https:/www.linkedin.com/in/mohammad-maheri-8399565b)*
