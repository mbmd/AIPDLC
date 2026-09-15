<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# ILC State — {Idea_Name}

## Workflow State
| Field | Value |
|-------|-------|
| **Idea Name** | {name} |
| **Idea ID** | {NNN — zero-padded Register ID} |
| **Idea Folder** | {NNN}-{idea-slug}/ |
| **Status** | {Captured / Shaped / Evaluated / Scoped / Approved / Routed / Parked / Rejected} |
| **Current Stage** | {1-6 or Complete} |
| **Depth Level** | {Minimal / Standard / Comprehensive} |
| **Domain Detected** | {architecture / governance / devops / testing / licensing / pmo / general} |
| **Route** | {pending / new-project / change-request / feature-backlog} |
| **Brief File** | {relative path under Idea Folder, or pending} |
| **Evidence Brief File** | {relative path under Idea Folder — always produced at Stage 5, A4} |
| **Created** | {ISO date} |
| **Last Updated** | {ISO date} |
| **Producer Version** | AI-ILC v1.0.0 |

## Completed Stages
| # | Stage | Status | Completed | Key Output |
|---|-------|:------:|:---------:|-----------|
| 1 | Capture | 🔄 Active | — | |
| 2 | Shape | ⏳ Pending | — | |
| 3 | Evaluate | ⏳ Pending | — | |
| 4 | Scope | ⏳ Pending | — | |
| 5 | Approve | ⏳ Pending | — | |
| 6 | Route & Handoff | ⏳ Pending | — | |

## Pending Decisions
- {Any unresolved question or deferred choice, or "None"}

## Configuration
| Field | Value |
|-------|-------|
| **Output Root** | pdlc-ws/ideas/ |
| **Project Exists?** | {Yes / No / Unknown} |
| **Project Name** | {name if known, or N/A} |
| **Gate Policy** | {full (default) / risk-tiered / n/a} (ILC runs before intake, so there is normally no `pilc-state.md`/`polc-state.md` to mirror from; stays `n/a` unless the user explicitly directs `risk-tiered` for this idea's own Stage 5 Approve gate) |
| **Handoff Mode** | {manual (default) / autonomous} (elicited here at Capture Q-02 when ILC is the first package the user runs; a user direction recorded in the ideas spine Decision Log; AI-PILC adopts it at Step 1b on a `new-project` route; change with `HND__ mode`) |
| **Challenge Window Open Since** | {ISO-date / n/a} |
| **Pending Digests** | {list of `{stage, path}` / none} |

## Score (populated after Stage 3)
| Criterion | Score |
|-----------|:-----:|
| Problem Clarity | {1-5 or —} |
| User Need | {1-5 or —} |
| Strategic Fit | {1-5 or —} |
| Differentiation | {1-5 or —} |
| Feasibility | {1-5 or —} |
| Reusability | {1-5 or —} |
| Chain Value | {1-5 or —} |
| **Total** | **{n}/35 or —** |

---

*Template Version: 1.0.0 | AI-ILC — AI-Driven Idea Life Cycle*
