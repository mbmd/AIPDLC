# The Thirty-Minute Path — For a CTO or Chief Architect

**AIFLC · The AI-* PDLC Family**

> *Is AI quietly dismantling my architecture?*

This page answers that question against a repository you already have, without asking you to adopt a methodology, migrate anything, or run a single design stage first.

You will point a scan at an existing codebase and get back two things: **candidate bounded contexts inferred from the code itself**, and **a drift report saying where the code crosses boundaries nobody chose**. Then, if you want a page to hand to someone else, **a self-contained scorecard** that opens in a browser with nothing installed.

**Nothing is enforced. Nothing is blocked. No file is written into your project's governance path.** This is a read.

---

## What you need

| | |
|---|---|
| **A repository** | Any language. Works best with a real commit history — one of the four evidence signals is which files change together. |
| **An AI coding assistant** | Any platform this family supports (Kiro, Cursor, Claude Code, Amazon Q, Cline, Codex, Copilot, VS Code agent frameworks). |
| **Python 3** | Only for the final scorecard page. The scan itself needs nothing. |

---

## Step 1 — Install the two packages the scan reads

From a clone of this repository:

```powershell
# Windows
.\installer\install.ps1 -TargetWorkspace "<path-to-the-repo-you-want-scanned>" -Platform <your-platform> -Bundle wedge
```

```bash
# macOS / Linux
./installer/install.sh --target <path-to-the-repo-you-want-scanned> --platform <your-platform> --bundle wedge
```

Add `--dry-run` (or `-DryRun`) first if you want to see what it would place before it places anything.

The `wedge` bundle is **AI-GCE + AI-DWG**. AI-GCE runs the scan; AI-DWG is there only as the *source of the two rule files* that infer candidate contexts and a candidate baseline from code. No workspace is generated and no design stage runs.

---

## Step 2 — Point the scan at the repository

In your assistant, with the repository open:

> **"Using AI-GCE, scan this repo — show me drift with no design yet."**

Any of these phrasings reach the same entry point: *scan this repo* · *what would governance find here* · *show me drift with no design yet*.

AI-GCE recognises that there is no design of record anywhere — no installed compliance layer, no architecture package — and takes its wedge path instead of its normal one. It then does three things in order.

**It infers candidate contexts.** Four independent signals, not one: how folders and the import graph cluster, which files change together in git history, what `CODEOWNERS` says if it exists, and which parts of the code write to which parts of the schema. Where the signals agree, confidence is high; where they disagree, it says so and flags a boundary question rather than picking a winner.

**It infers a candidate baseline.** Every element it records is stamped `provenance: inferred-from-code` and left unlocked, because nobody confirmed any of it — it was guessed from evidence, not chosen.

**It runs the real comparators against that baseline.** The same boundary comparators a fully installed compliance layer would use. Because the baseline is inferred rather than designed, every finding is **advisory, unconditionally** — a code-inferred element can never produce a blocking result. There is nothing yet for it to block.

Everything it writes goes under `.governance-candidate/` in the scanned repository. That path is deliberately not `.governance/`, which is reserved for a real installed layer, and nothing else in the family reads `.governance-candidate/` as authoritative.

---

## Step 3 — Read the result

The report groups findings **by candidate context, not by rule category**. That framing is the point. You are not being handed "12 naming issues"; you are being handed:

> *your `payments` context imports 6 times from inside `orders/internal/` — a boundary neither of you asked for*

Three questions are worth asking of the output, in this order:

1. **Do the candidate contexts match how your teams are actually organised?** Where they do not, you are looking at a Conway's-law mismatch that predates any AI.
2. **Which boundary crossings are load-bearing?** Some are deliberate and fine. The report cannot tell the difference; you can.
3. **What did it fail to measure?** Every scan reports its own coverage. A quiet report and an unmeasured report are different things, and the output is built so you can never confuse them.

---

## Step 4 — Produce the scorecard (optional)

If there is a dashboard data surface on record, one command turns it into a single page:

```bash
python tools/extensions/AIFLC-HtmlExport/scorecard.py --data <path-to-dashboard-data.json> --out scorecard.html
```

The result is **one self-contained HTML file with no external references** — no CDN, no fonts, no network call. It opens from `file://` on a machine that has installed none of this, which is what makes it the thing you can forward.

If no drift scan is on record, the page says exactly that. It does not show you zeros.

---

## How long this takes

The mechanical steps are: one install, one scan, one optional command. The reading is the part that varies — a large repository with disagreeing signals deserves more than a glance at the boundary questions.

**We are not going to give you a measured number here.** No instrumented programme has reported yet, so any figure would be an assertion dressed as evidence. The thirty minutes in the title is the target this path was designed against, not a measurement, and it will be replaced with a real distribution once there is one. If you run it, the time you get is worth more than the time we would have claimed.

---

## What this does *not* tell you

**It does not tell you the candidate contexts are right.** They are inferred from evidence and unconfirmed by any human. Treat a high-confidence candidate as a good question, not an answer.

**It does not check code no candidate element covers.** The coverage report says what was reached. Anything outside it is unmeasured, not clean.

**It does not enforce anything.** No gate consults this. No build fails because of it. Deleting `.governance-candidate/` costs you nothing but the scan time.

**It does not measure your delivery economics.** Nothing here says anything about reviewer hours, velocity, or cost, and nothing in this family will until an instrumented programme reports.

---

## If the answer was uncomfortable

The scan is deliberately the cheapest possible entry point, so the next step is a choice rather than a commitment:

| You want | Do this |
|---|---|
| The candidate contexts turned into a real, confirmed context registry | Run **AI-ADLC** Stage 5 (Container Design) against the repository |
| A full development workspace generated from that confirmed architecture | Then run **AI-DWG** |
| An installed, enforced compliance layer instead of an advisory read | Then re-run **AI-GCE** against that generated workspace |

Each step is separately reversible and separately gated. You are never more committed than the last one you approved.

---

**See also:** [Installation Guide](./INSTALL_GUIDE.md) · [What this family does not do](./README.md#what-this-family-does-not-do) · [The product-owner path](./QUICKSTART_PRODUCT_OWNER.md) · [The project-manager path](./QUICKSTART_PROJECT_MANAGER.md)
