<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Stage 1: Capture

**Lead persona:** `#persona-product-manager`
**Sub-role:** None (fast, low-ceremony stage)
**Execution:** ALWAYS
**Purpose:** Log the raw idea fast — before it's lost or loses context.

---

## Why This Stage Exists

Ideas are perishable. The longer between "someone thought of it" and "it's written down in a structured place," the more context bleeds away. Capture is deliberately fast and low-friction — 2 minutes max. Structure comes later (Shape). Right now we just need: what is it, who said it, and where does it go.

---

## Depth Adaptation

| Depth | Capture Behavior |
|-------|-----------------|
| **Minimal** | Accept idea as-is; auto-detect signals; confirm with one question |
| **Standard** | Accept idea; ask 1-2 clarifying questions to improve signal detection |
| **Comprehensive** | Accept idea; ask for additional context (trigger, who benefits, rough scale) before confirming |

---

## Step-by-Step Execution

### Step 1: Check for Existing State

1. Look for `ilc-state.md` at `pdlc-ws/ideas/` (workspace-root-relative — this is the only location)
2. If found:
   - Load state file
   - Check status:
     - If terminal (Routed / Rejected): inform user previous idea is complete; offer to start new
     - If active (any non-terminal status): offer to resume (per `session-continuity.md`)
     - If Parked: offer to revisit or start new
3. If NOT found: proceed to Step 2 (fresh start)

### Step 2: Receive the Raw Idea

Accept the idea in ANY format the user provides:
- Verbal description ("I have this idea for...")
- One-liner ("What about a tool that does X?")
- Pasted document (brief, proposal, feature request, email)
- Backlog item being elevated for evaluation

**Do NOT restructure yet.** Capture the user's exact words/content. Shaping happens in Stage 2.

### Step 3: Auto-Detect Signals

From the raw input, detect:

| Signal | Detection Method | Values |
|--------|-----------------|--------|
| **Scale** | Scope language, stakeholder breadth, time horizon | Small feature / Medium initiative / Large strategic |
| **Clarity** | Specificity, problem/solution articulation, concreteness | Vague notion / Partially formed / Well-articulated |
| **Domain** | Subject matter keywords | architecture / governance / devops / testing / licensing / pmo / general |

### Step 4: Recommend Depth

Based on signals:

| Scale + Clarity | Recommended Depth |
|----------------|-------------------|
| Small + Well-articulated | Minimal |
| Small + Vague | Standard |
| Medium + any clarity | Standard |
| Large + any clarity | Comprehensive |

### Step 5: Configuration Questions

The output location is **fixed** — `pdlc-ws/ideas/` relative to the workspace root. There is no user choice for path. This aligns with `OUTPUT_AND_STATE_CONTRACT.md` §4.

Two configuration questions at most: the depth level (Q-01, always), and — **only if nothing is recorded yet** — the hand-off mode (Q-02, the `project-intake@1.0` ask-once protocol; see below Q-01). The depth question comes first:

```markdown
### Q-01: Depth Level

**Context:** Based on what you've shared, this idea appears to be {scale} in scale and {clarity} in clarity.

**Options:**
- (a) Minimal — fast pipeline, essentials only
- (b) Standard — full evaluation with structured scoring
- (c) Comprehensive — deep analysis, multiple perspectives

**Recommended:** ({recommended}) — {rationale based on signals}
**Rationale:** {explanation}

**Your Decision:** _[awaiting input]_
```

### Q-02: Hand-off Mode (first-touch, ask-once)

Run the `project-intake@1.0` resolve protocol (`contracts/PROJECT_PARAMETER_INTAKE_CONTRACT.md` §3) for `handoffMode`: **read first** — an existing `ilc-state.md` `Handoff Mode` value, or a `handoffMode` row in the ideas spine `Decision_Log`. If present → use it, say so in one line, and **do not ask**. If absent — this idea is the first thing the user has run — ask once:

```markdown
### Q-02: Hand-off Mode

**Context:** When a package finishes (its final gate approved), AI-FLO names the next package in the chain. Should FLO start that next package for you in a fresh session, or present the hand-off and wait for your confirmation? This is recorded once and read by every package after this one; you can change it at any time with `HND__ mode manual | autonomous`. It never affects the gates inside a package.

**Options:**
- (a) **manual** — every hand-off waits for you. (The default.)
- (b) **autonomous** — once a hand-off passes every check (no hold, no conflict, no unresolved HARD drift), FLO starts the next package in a fresh session without asking again.

**Recommended:** (a) unless you already run this chain routinely and want it to keep moving between sessions.

**Your Decision:** _[awaiting input]_
```

Record the answer as `Handoff Mode` in `ilc-state.md` (Step 6) and as a Decision Log row in the ideas spine (`D-{nn} | Hand-off mode: {manual|autonomous}. {rationale}.`). When this idea is routed to a new project, AI-PILC **adopts** the value at its Step 1b — the user is not asked again.

### Step 6: Create State File

Create `ilc-state.md` at `pdlc-ws/ideas/` (workspace-root-relative) with:
- Idea Name: derived from user's input (short title — confirm with user if ambiguous)
- Idea ID: next sequential Register ID, zero-padded to 3 digits (`001`, `002`, …)
- Idea Folder: `{NNN}-{idea-slug}/` (the per-idea subfolder path, relative to `pdlc-ws/ideas/`)
- Status: Captured
- Current Stage: 1
- Depth Level: as confirmed
- Domain Detected: from auto-detection
- Route: pending
- Created: current date
- All other fields: pending

`ilc-state.md` itself stays **flat** at `pdlc-ws/ideas/` (it is the shared marker). Create `pdlc-ws/ideas/` if it does not already exist.

### Step 7: Register the Idea and Create Its Subfolder

1. Add entry to `Idea_Register.md` (Active Ideas table):
   - ID: next sequential number
   - Name: idea title
   - Folder: `{NNN}-{idea-slug}/`
   - Status: Captured
   - Score: —
   - Decision: —
   - Route: —
   - Created: current date
   - If `Idea_Register.md` doesn't exist, create it from template `templates/idea-register.md`.
2. Derive the slug: idea name → lower-case, spaces → hyphens, punctuation stripped (e.g. "Fleet Tracking Portal" → `fleet-tracking-portal`).
3. **Create the per-idea subfolder** `pdlc-ws/ideas/{NNN}-{idea-slug}/`. All this idea's artifacts (Idea Statement, briefs, decision record) will be written here. The folder is keyed by the stable Register ID and is **never renamed** — not even when the idea is parked/rejected/routed (status lives in the Register + artifact metadata, not the folder name). See `core-workflow.md` → "MANDATORY: Output Folder Structure".

### Step 8: Present Capture Summary

```
✅ Idea captured: "{idea_title}"
📊 Scale signal: {small/medium/large}
🔍 Clarity: {vague/partial/well-articulated}
🧭 Domain detected: {domain}
📐 Depth: {Minimal/Standard/Comprehensive}
📁 Output: pdlc-ws/ideas/{NNN}-{idea-slug}/

Idea registered as #{id} in the pipeline.

Ready to shape this idea — turning it into a structured problem statement.
Continue to Shape? [Yes / Adjust depth / Adjust name / Stop here]
```

---

## Gate

**Condition to proceed:** User confirms the capture summary.

**Acceptable user responses:**
- "Yes" / "Continue" / "Shape it" → proceed to Stage 2
- "Adjust depth to {X}" → update state, re-confirm, then proceed
- "Adjust name to {Y}" → update state + register, re-confirm, then proceed
- "Stop here" → state remains Captured; user can resume later

**Post-gate actions:**
1. Log D-01 in Decision Log: "Idea captured and confirmed. Depth: {level}. Title: {name}."
2. Update state file: Current Stage = 2 (ready for Shape)

---

## Transition Message

```
───────────────────────────────────────────────────────
Moving to Stage 2: SHAPE

I'll now ask structured questions to turn your raw idea
into a clear problem/solution statement. This is where
we figure out WHAT the idea actually is.

Activating: Business Analyst lens (ambiguity detection,
requirements structuring)
───────────────────────────────────────────────────────
```

---

## Edge Cases

| Situation | Handling |
|-----------|----------|
| User provides multiple ideas at once | Capture the first; note the others as "pending capture" in state file Pending Decisions; process one at a time |
| Idea is identical to a previously-rejected one | Flag it: "This resembles idea #{X} which was rejected because {reason}. Do you want to proceed anyway (new context) or acknowledge the duplicate?" |
| User provides a fully-formed proposal (already shaped) | Still run Capture (log it), but signal that Shape may be fast: "This looks well-articulated — shaping may go quickly." |
| User doesn't know what to call the idea | Offer a working title derived from the problem space; mark as "title TBD — will refine in Shape" |

---

*Version: 1.0.0 | Part of AI-ILC — AI-Driven Idea Life Cycle*
