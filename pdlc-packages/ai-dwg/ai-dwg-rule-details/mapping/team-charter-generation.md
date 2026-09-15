<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Mapping: Team Assignment → TEAM_CHARTER.md (per-team scope statement)

## Purpose

Generate a `TEAM_CHARTER.md` at the root of each Layer-3 per-team workspace — the one file a team reads first that states, in one place, **what it owns and what it must move**: its owned bounded contexts/services, the contracts it produces, the contracts it consumes (pinned version + producing team), its interaction modes, and its team type. This is how each team becomes "aware of what it needs to move" without reading the whole set.

**Output:** `{project_root}/{slug}-workspaces/{team}/TEAM_CHARTER.md`

**Condition:** Generate IF `workspaceTopology ∈ {per-team, hybrid}` (Config Gate Q4), one per team member. SKIP for `single`.

**Cluster:** Multi-workspace (per-member, Layer-3). Runs during per-team generation.

---

## MANDATORY: Stage Sub-Role — Team Topology Architect + Workspace Architect

Team Topology Architect (`#persona-subrole-team-topology-architect` — the team's scope + seams) layered with Workspace Architect (day-1 clarity). ADDS a dimension — does NOT replace the primary role.

### Behavioral Shifts
- State the team's scope so a developer joining this workspace understands ownership + seams in one read.
- Make the contracts the team produces vs. consumes explicit (with pinned versions + producing teams).
- Keep it to the team's own slice — no cross-workspace bookkeeping (that lives in the L2 control plane).

### Anti-Patterns
- Do NOT restate the whole set (that is the L2 `WORKSPACE_SET_CONTEXT_MAP.md`).
- Do NOT list contracts the team neither produces nor consumes.
- Do NOT invent ownership not in `context-registry.md`.

---

## Source Inputs

| Source | What to Extract | Used For |
|--------|-----------------|----------|
| AP `context-registry.md` (formerly `team-context-registry.md`) | This team's `TEAM-*`, type, owned `BC-*`/`SVC-*`, produces/consumes contracts, §3 Context Relationships for this team's `BC-*` | The charter body + Architecture Decisions section |
| AP `team-topology-map.md` | This team's interaction modes (TT-03) | Interaction section |
| AP ADR register (`adlc-state.md` ADR Register) | ADRs whose subject references one of this team's owned `BC-*` | Architecture Decisions section (C10) |
| AP `architecture/glossary/{BC-slug}.md` (one per owned `BC-*`, produced only when strategic design is active) | This team's per-context glossaries | Glossary section (C10) |
| L2 `contracts/registry.yaml` | Pinned versions + producing team of each consumed contract | Consumed-contracts table |

---

## Target Structure: TEAM_CHARTER.md

```markdown
---
generatedBy: AI-DWG
generatedVersion: "{version}"
source: "context-registry.md + team-topology-map.md + contracts/registry.yaml"
generatedOn: "{ISO-date}"
ownership: generated
projectId: "{project-id}"
team: "TEAM-{slug}"
---

# Team Charter: TEAM-{slug}

## Team Type
{stream-aligned | platform | enabling | complicated-subsystem} — {one line: why this type}

## What This Team Owns
- **Bounded Contexts:** {BC-slug, BC-slug}
- **Services:** {SVC-slug, ... or n/a}
- **Modules (in `src/`):** {module paths — the team's 1..N services as modules within this workspace}

## Contracts This Team PUBLISHES (its "team API")
| Contract | Format | Version | Compatibility Policy |
|----------|--------|---------|----------------------|
| {contract ref} | {openapi/asyncapi/json-schema} | {semver} | {backward/forward/full} |

## Contracts This Team CONSUMES
| Contract | Producing Team | Pinned Version | Local (read-only) copy |
|----------|----------------|----------------|------------------------|
| {contract ref} | TEAM-{slug} | @{semver} | `contracts/{...}` |

## Interaction Modes
| With Team | Mode | Notes / end condition |
|-----------|------|-----------------------|
| TEAM-{slug} | collaboration \| x-as-a-service \| facilitating | {contract ref for x-as-a-service; **owner + expiry date + intended end state** for the other two — TT-03, sourced verbatim from `team-topology-map.md`} |

## Architecture Decisions That Bind This Team
{ADRs from the AP whose subject touches one of this team's owned `BC-*` — filtered, not the full register}

| ADR | Title | Binds BC | Summary |
|-----|-------|----------|---------|
| ADR-{nnn} | {title} | BC-{slug} | {one-line decision summary} |

{"None recorded yet" if no ADR references this team's contexts.}

## Glossary
{Links to this team's per-context glossaries — one per owned `BC-*`, only present when strategic design produced them (2+ bounded contexts project-wide)}

| Bounded Context | Glossary |
|------------------|----------|
| BC-{slug} | `architecture/glossary/{BC-slug}.md` |

{"N/A — single bounded context, no glossary produced" if strategic design did not run.}

## What This Team Must Move
{Plain-language summary: the slice of the product this team is accountable for delivering —
its contexts, the contracts it must publish for others, and the ones it depends on. This is
the team's mandate in the wider set. Cross-workspace status/governance lives in the L2 control
plane (`{slug}-management/`), not here.}

## Asking for a Change to Something You Do Not Own

Most of this charter describes things you cannot change: contracts other teams publish,
architecture decisions taken above you, guardrails pushed down from the control plane.
`locked: true` on a governed element means the same thing here — you may not edit it.

**It does not mean the answer is no. It means the answer is not yours.** This section is how
you ask, and it exists because the alternative is what teams do when there is no path: work
around the element locally, and the workaround becomes drift somebody detects months later
with no record of why it was needed.

**Raise a change request when** you need a contract you consume to change shape, an
architecture decision that binds you to be revisited, a guardrail relaxed for a reason
specific to your context, or a bounded-context boundary moved.

**How:** open a change request against the element, using the ID it carries in this charter:

```markdown
## Change Request — {element ID, e.g. ARCH-003 or the contract ref}

**Raised by:** TEAM-{slug}          **Date:** {ISO}
**Element:** {ID} — {what it currently says}
**What we need:** {the specific change}
**Why:** {the concrete situation that makes the current form unworkable — evidence, not preference}
**What we have tried:** {including "nothing yet, this is the first step"}
**Impact if declined:** {what you will do instead — this is the workaround the decision is choosing between}
**Wanted by:** {date, and what it blocks}
```

**Where it goes.** The request enters the **same drift-intake channel** every detected drift
uses — it is recorded in the drift register with `origin: request` rather than
`origin: detection`, and routed by its domain (`architecture`, `product`, `ux`) to the package
that owns that domain. **No new route, no new channel, no side conversation.** Requested and
detected changes reach the same desk, are dispositioned with the same four dispositions
(Conform / Amend / Waive / Retire), and appear in the same digest — because a change somebody
asked for and a change somebody found are the same kind of decision, and giving requests their
own path is how they end up in a backlog nobody reviews.

**What you are owed.** A named owner, and a decision — Amend (the element changes and DWG
re-baselines), Waive (you get a time-boxed exception with an owner and an expiry), or declined
with a reason. **"No response" is not one of the outcomes**, and a request with no decision by
its `Wanted by` date is escalated by the digest, not by you chasing it.

**What you may not do while you wait:** implement the change locally against the locked
element. That is precisely the drift this path exists to prevent, and it will be detected.
```

---

## Transformation Rules

### Rule 1: One Charter Per Team
Exactly one `TEAM_CHARTER.md` at each L3 workspace root. It is the first file a team reads.

### Rule 2: Produced vs. Consumed Are Explicit
Publishes = the contracts this team owns (editable only at the L2 source). Consumes = pinned-version contracts owned by other teams (local copy is read-only).

### Rule 3: Team's Own Slice Only
The charter covers only this team's scope + seams. The set-wide view is the L2 `WORKSPACE_SET_CONTEXT_MAP.md`.

### Rule 4: Interaction Modes From the Topology Map
Each interaction row names exactly one mode (TT-03), sourced from `team-topology-map.md`.

### Rule 5: Architecture Decisions Are Filtered, Never the Full Register (C10)
List only ADRs whose subject references one of this team's owned `BC-*`. Do not restate the whole ADR register — a team reads its charter to know what binds it, not to re-derive the architecture.

### Rule 7: The Change Path Is Stated, Not Assumed (X12 / H5)
Every charter carries the “Asking for a Change to Something You Do Not Own” section, **including when this team consumes nothing and owns everything in its slice** — architecture decisions and guardrails bind it regardless. The section names the existing drift-intake channel and the `origin: request` marker; it never invents a new route, a new disposition, or a second register. A charter that lists what a team cannot change without saying how to ask is what produces local workarounds, which surface later as drift with no record of the need behind them.

### Rule 6: Glossary Links, Never Inlined Content (C10)
Link to `architecture/glossary/{BC-slug}.md`; do not copy glossary content into the charter — the glossary is a living document maintained at its own path, and a copy would drift.

---

## Edge Cases

| Situation | Response |
|-----------|----------|
| `workspaceTopology: single` | SKIP — no per-team charter in a single workspace |
| No `context-registry.md` (CODEOWNERS fallback) | Populate ownership from CODEOWNERS/MS-01; contracts section best-effort from `contracts/` ownership; Architecture Decisions and Glossary sections show "N/A — no context registry" |
| Platform team | teamType: platform; "publishes" lists the platform capabilities offered X-as-a-Service |
| Team consumes nothing | Consumed-contracts table shows "none — self-contained" |
| No ADR references this team's `BC-*` | Architecture Decisions section shows "None recorded yet" — not an error |
| Strategic design did not run (single bounded context project-wide) | Glossary section shows "N/A — single bounded context, no glossary produced" |

---

## Output Validation

- [ ] Runs only when `workspaceTopology ∈ {per-team, hybrid}`
- [ ] One `TEAM_CHARTER.md` at each L3 workspace root
- [ ] Owned `BC-*`/`SVC-*` + modules listed
- [ ] Publishes table (with compatibility policy) + Consumes table (with producing team + pinned version) present
- [ ] Interaction modes sourced from `team-topology-map.md` (one mode per row)
- [ ] Architecture Decisions section present, filtered to this team's owned `BC-*` (or "None recorded yet")
- [ ] Glossary section present, linking this team's per-context glossaries (or "N/A — single bounded context")
- [ ] "What This Team Must Move" summary present; no cross-workspace bookkeeping in the charter
- [ ] "Asking for a Change to Something You Do Not Own" section present, naming the existing drift-intake channel + `origin: request` — no new route, no second register (Rule 7)
- [ ] Provenance front-matter + projectId + team stamped

---

*Generated by AI-DWG · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
