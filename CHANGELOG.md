# Changelog

All notable changes to **AIFLC — the AI-* PDLC (Product Development Life Cycle) Family** are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html) with a
pre-release (beta) suffix until the first stable release.

> **Versioning note.** This changelog tracks the **family** release version (`0.1.0-beta.N`).
> Individual packages carry their own semantic versions (currently 1.0.0–1.1.0); those are
> recorded in each package's README, not here.

## [Unreleased]

<!-- New user-facing changes accrue here as they land, then get promoted to a version + date at release. -->

## [0.1.0-beta.7] — 2026-09-15

### Added

- **A portfolio can now set one hand-off default instead of answering the same question per project.**
  Running several projects under AI-PPM and want them all to hand off between packages the same way?
  `HND__ portfolio-default manual | autonomous` sets it once at the portfolio level. AI-ADLC, AI-POLC
  and AI-UXD check it before asking — never overriding a project's own already-recorded choice, and
  never reaching AI-ILC or AI-PILC, which always run before a project is registered with the portfolio
  at all. See [How Gates and Approvals Work](knowledge_docs/HOW_GATES_AND_APPROVALS_WORK.md).

- **A governance view you can hand to someone, and a scorecard that refuses to flatter you.** The
  dashboard gains a **Gov** tab with four panes: what drift was found and what was decided about it
  (conform / amend / waive / retire, per domain), how often the *design* had to change rather than
  the code, how long approval gates actually take, and — in a multi-team program — whether every
  team is building against the same rules. Alongside it, the publisher now generates a **scorecard**:
  one self-contained page with no external references at all, which opens from a file on a machine
  with nothing installed, so it can be sent to someone who has adopted none of this. Templates ship
  for publishing both in CI, and the build works anywhere that can copy a directory — an internal
  bucket is as valid as a hosted page.

  Three things about it are deliberate and worth knowing before you read a number on it.

  **"Not measured yet" is never shown as zero.** Every figure has two distinct empty states that are
  never collapsed: *not measured yet* means nothing has produced this figure, and the page says what
  would make it appear; `0` means it was measured and the answer was zero. A dashboard that renders
  both as `0` lets a project nobody has governed look identical to one governed perfectly — and the
  first is the one that urgently needs someone to notice.

  **Coverage sits above the findings, not below them.** Each scan reports what it actually measured,
  because otherwise an empty findings table means either *nothing is wrong* or *nothing was checked*,
  and those look the same. Where elements could not be measured they are named and counted, and
  excluded from both halves of every ratio rather than quietly folded into one.

  **The amend rate is always split by cause.** Only amends caused by the design being *wrong* say
  anything about whether designing up front paid off. An amend because the world moved, or because
  the requirement itself changed, is the process working — counting those as failures would make the
  measure argue against the practice it exists to test.

  Nothing here is required. The control plane is optional, generated from your repository rather than
  being a place your data lives, and no gate anywhere consults it. If it is never built, goes stale,
  or is deleted, every gate still passes exactly as before.

  See [How to Use the Dashboard § The Gov Tab — Governance Panes](knowledge_docs/HOW_TO_USE_THE_DASHBOARD.md#the-gov-tab--governance-panes).

- **Guardrails that cannot go quietly stale, and team learnings that travel.** In a multi-team
  program, every team's workspace is generated from one canonical guardrail set held in the
  control plane. That set is now re-pushed automatically whenever it changes, each team's copy is
  stamped with the version it carries, and a team whose copy is behind is **stopped at session
  start** rather than warned — a warning about stale guardrails arrives at the same moment as the
  code written against them. A workspace where the sync has never run is reported as "not set up"
  rather than "out of date", and does not block anyone. Alongside this, the control plane now
  collects what the teams have **learned** while building. When two or more teams record the same
  lesson it comes up as a **candidate** in the normal architecture or product-ownership review —
  never applied automatically — and if it is adopted, it travels only as far as it needs to:
  to that team, that bounded context, that contract's consumers, or everyone. An adopted lesson
  becomes a real guardrail, contract policy, or recorded decision — something the system checks —
  rather than a note in a file. Single-workspace projects are unaffected: none of this exists there.

  See [How Team-Aligned Workspaces Work § Guardrails Cannot Go Quietly Stale](knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md#guardrails-cannot-go-quietly-stale).
- **Build-phase governance entries come back to the planning record (the spine return).** Generating
  a development workspace copies your project's governance registers — decisions, issues, risks,
  lessons — into it, because a development workspace is opened as its own root and cannot see the
  planning folder. Until now the planning-side record simply ended on the day the workspace was
  generated. It no longer does: entries written during the build are appended back into the
  planning registers on each reconciliation, so the planning record is the continuous story of the
  whole project. It is append-only (nothing existing is edited), IDs are never renumbered, running
  it twice changes nothing, and both copies keep existing and keep being written to. In a
  multi-team program the control plane also reports, per team, whether a return is outstanding.

  See [How to Prepare a Development Workspace § The Governance Record Comes Back (the spine return)](knowledge_docs/HOW_TO_PREPARE_A_DEVELOPMENT_WORKSPACE.md#the-governance-record-comes-back-the-spine-return).

- **Team-aligned workspace generation — one clean workspace per team, governed from a shared
  control plane.** For organizations that design around Team Topologies, AI-ADLC now offers an
  opt-in extension that models team types, interaction modes, and how they align to the
  architecture, and mints shared team / bounded-context / service identities that the rest of
  the chain can reference. AI-POLC and AI-UXD can tag backlog items and UX work with the same
  identities so everything slices consistently by team. At generation time, AI-DWG can then build
  a Layer-2 control plane — a shared contract registry and workspace-set index — plus one clean,
  self-contained workspace per team, each carrying only the contracts that team actually produces
  or consumes. AI-GCE extends its guardrails to keep every team workspace aligned with the shared
  contracts and flags cross-team boundary violations. The default is unchanged: nothing about this
  is generated unless you choose it, and a project that leaves it off gets exactly the single
  monorepo workspace it always has. See [How Team-Aligned Workspaces Work § The Two-Layer Model](knowledge_docs/HOW_TEAM_ALIGNED_WORKSPACES_WORK.md#the-two-layer-model).
- **Three project parameters captured once at intake — Program Profile, Program Type, and Gate
  Policy.** Alongside the existing Delivery Method question, AI-PILC (or AI-POLC, when PILC is
  absent) now offers to record whether a program spans more than one team (Program Profile),
  what kind of program it is — build / COTS / brownfield / regulated / data-ml / SaaS-platform /
  migration (Program Type) — and whether gates should require full approval at every step or use
  a lighter, still-logged review for advisory decisions (Gate Policy). All three are optional,
  asked once, and inherited by every downstream package that needs them — nothing changes for a
  project that leaves them at their defaults. AI-ADLC can also propose Program Profile on its own,
  from the architecture it designs, if the project didn't set it earlier.
- **Candidate bounded contexts derived from an existing codebase, plus a compliance scan that
  needs no design at all.** AI-DWG's brownfield detection can now derive candidate bounded
  contexts straight from code — folder/import-graph clustering, git history, CODEOWNERS, and
  database write patterns — each candidate carrying its evidence and a confidence score, never
  a verdict. AI-ADLC's Container Design stage consumes these as a starting proposal instead of a
  blank page when a brownfield repository is attached. And AI-GCE can now be pointed directly at
  a repository with no PDLC design at all and return a real, evidence-based drift report grouped
  by candidate context in minutes — nothing is installed or enforced by this scan; it names the
  next step (confirm the contexts, generate a real workspace) rather than replacing it.

  See [How AI-DWG (Workspace Generator) Brownfield Detection Works § Candidate Bounded Contexts From Code](knowledge_docs/HOW_DWG_BROWNFIELD_DETECTION_WORKS.md#candidate-bounded-contexts-from-code-2026-09-07).
- **Per-project Gate Policy — a lighter review for advisory decisions, never for the ones that
  commit the project.** A project can now record `Gate Policy: risk-tiered` (alongside the
  default `full`) at intake. Under `full`, nothing changes anywhere — every gate behaves exactly
  as it always has. Under `risk-tiered`, stages whose output doesn't itself commit funding,
  architecture boundaries, or a contract (each package's own domain expertise decides which of
  its stages qualify) write their draft as always, then log a short digest and continue instead
  of pausing for an individual approval; the digest stays open to challenge until the next
  stage that DOES commit something, where every accumulated digest is presented together right
  before that gate's own ordinary approval. Nothing is ever silent — a digest is always written
  and always listed. A new `GTP__` command lets you challenge one digest back into a normal gate,
  or switch the policy — one logged decision, and it never reopens anything already approved.
  "Express" (Minimal depth + risk-tiered policy) is the fast combination, not a fourth depth
  level. AI-DFE's dashboard can now show a gate-latency view and the digest ratio per project.
- **A multi-team program now gets real governance across the whole team set, not just inside
  each team's own workspace.** AI-GCE can be installed once directly into a team set's shared
  control plane, where it now runs a fifth mode — Set Governance — that reads every team's
  workspace down (including a team whose workspace lives in its own separate repository, through
  a locally kept, automatically refreshed copy) and writes one cross-team compliance, drift, and
  contract-conformance summary. It never writes into any team's own workspace and never blocks a
  developer — each team's own compliance layer still does that. Drift entries originating in a
  multi-team program now carry which team they came from, so two teams' locally-numbered findings
  never collide once rolled up.
- **Every epic now carries a stated bet, and a wrong one is caught instead of shipping silently.**
  AI-POLC now requires four fields on every epic, alongside its acceptance criteria: a hypothesis
  (what outcome is expected, and for whom), a validation method (an interview, a smoke test, a
  usage signal, an adoption metric, or a deliberately recorded decision to proceed without
  evidence), a success criterion, and a kill criterion. This replaces what used to be an opt-in
  analytics extension — the analytics-dependent KPI tracking, benefits realization, and experiment
  loops stay opt-in exactly as before, but the hypothesis itself is no longer optional. Once a
  release ships and the outcome is measurable, AI-POLC records what actually happened; a result
  that misses the target is now flagged the same way any other design drift is, routed back to
  product ownership, and resolved through the same review it already uses for other divergences.
  Tracked over a project's decisions, this produces a single number — how often a design change
  happened because the original decision was wrong, versus because the world moved or a
  requirement genuinely changed — that AI-DFE can now report per project.
- **An idea's evidence travels forward instead of being re-asked for.** AI-ILC's go/no-go decision
  now asks "what is the cheapest evidence that would change this decision, and did we obtain it?"
  and records the answer — an interview, a smoke test, a spike, a prototype, or an honestly-recorded
  decision to accept the risk — in an Evidence Brief that hands forward to AI-PILC. AI-PILC runs
  the identical check at its own feasibility stage whether or not an idea came through AI-ILC first
  (every project passes through AI-PILC even when AI-ILC was skipped), and treats any evidence
  still owed as its first task rather than a footnote.
- **AI-POLC now reads delivery progress by contract instead of assuming a fixed folder.** When
  chained with AI-DLC, AI-POLC resolves the current build method from the workspace's own
  declaration and reads that method's actual progress records — including AI-DLC v2's own record
  layout — rather than a hardcoded folder name that predates it. On a multi-team program, this
  read happens once per team so progress is never attributed to the wrong owner, and if the
  declared location genuinely can't be found, AI-POLC says so rather than presenting a stale read
  as current.
- **Let AI-FLO run the hand-offs for you — if you say so, once.** The first package you run now
  asks a single question: when a package finishes, should AI-FLO start the next one for you in a
  fresh session, or present the hand-off and wait for your confirmation? Answer `manual` (the
  default) and nothing changes — every hand-off waits, exactly as before. Answer `autonomous` and,
  whenever a hand-off passes every check (the previous package really is complete, the next one is
  installed, nothing is on hold, no conflict is open, no unresolved design drift is blocking), FLO
  starts the next package without asking again; your next session opens straight into it. Every
  package after the first reads your recorded answer and never re-asks. Three things never change
  either way: the gates *inside* a package still stop for you exactly as Gate Policy dictates; a
  hold, a conflict, or blocking drift always returns the hand-off to you; and each package still
  gets its own session. Every automated start records that it was authorized by your election —
  never by the AI's initiative — and `HND__ mode manual` takes it back at any time, reopening
  nothing.

  See [How Chain Handoff Works § Who Starts the Next Package](knowledge_docs/HOW_CHAIN_HANDOFF_WORKS.md#who-starts-the-next-package).
- **Say "continue" from anywhere, and every gate looks the same.** The family's always-loaded
  session orchestrator now acts as a single entry point: "continue" (or "where was I") rescans every
  package's state, reports where the project stands — with the next step, its owning package, open
  approvals, open drift, and pending hand-offs, each row naming its source — and opens the one
  package that's next. Plain requests route the same way ("what's blocking release?", "split this
  service into its own context"). It keeps a one-page derived view you can delete at any time
  without losing anything, offers three presentation lenses (product owner, architect, project
  manager) that change what's shown first and never who approves what, and skips packages you
  haven't installed rather than failing. Every package now presents its gates as one fixed card —
  package and stage, artifact, evidence, open gaps, the approval verbs, and provenance — and at a
  package's final gate the card says what happens after you approve, before you approve. The
  packages themselves are not merged: each keeps its trigger, its rules, and its state file, and
  every one still works with the orchestrator absent.

- **A quick-start for each of the three people who ask different questions.** Three one-page
  paths now sit alongside the README. `QUICKSTART_CTO.md`: point the governance engine at an
  existing repository and get back candidate bounded contexts, an advisory drift report and a
  scorecard — without adopting anything, and without an external build engine. Each page also
  states plainly **what it does not tell you**, including the one readers most want: the
  project-manager path says that nothing here produces a date, and why.
  `QUICKSTART_PRODUCT_OWNER.md` runs a rough idea to a brief carrying a hypothesis, a validation
  method and a kill criterion, with anything still unevidenced arriving as the first task of
  project initiation rather than a footnote. `QUICKSTART_PROJECT_MANAGER.md` runs a source
  document to a charter, a RACI and a risk register through the sixteen initiation stages, naming
  which three artifacts are locked once approved. **The thirty-minute figure quoted for the CTO
  path is a design target, not a measurement** — it is stated as such on the page itself rather
  than in a footnote, and the measurement is outstanding.

- **A worked example programme you can read end to end.** `examples/parcel-network/` is a
  four-team programme — ordering, routing, fleet and billing — chosen because its boundaries are
  genuinely contested: who owns the address, and when a delivery becomes billable, are real
  arguments, and both are recorded as **disputed** rather than quietly settled. It ships a context
  registry (with what each context may *not* reach into), a drift register exercising all four
  dispositions and all three amendment causes, and the dashboard data behind a fully populated
  scorecard. **It is deliberately not all-green:** coverage is degraded, one gate is still open,
  one epic shipped unmeasured, and one met its kill criterion — a demonstration where everything
  passes teaches you to expect agreement. Its own honest-limits section names what it cannot show:
  without a long commit history, one of the four evidence signals behind context derivation
  cannot be demonstrated.

- **A `wedge` installation bundle, so the documented CTO path can actually run.** The repository
  scan follows two workspace-generator files that neither the `governance` nor the `control-plane`
  bundle installs, so the published instructions could not execute from any bundle a reader would
  plausibly pick. `wedge` installs exactly what that path needs. The install guide also gained the
  `control-plane` bundle row, which shipped earlier but had never been documented.

- **Contract tests at every seam, owned by the team that would be broken.** In a multi-team
  programme, one consumer-driven contract test is derived per contract and consumer from the
  shared registry — **owned by the consuming team and run against the producer's published
  version**, because a producer's own suite can be entirely green while a change breaks a consumer
  that pinned an older shape. A contract with no consumers yields no test and is reported as such
  rather than passing silently. Alongside it, a programme-level test strategy names an owning team
  for shared test data, the environment strategy, and every end-to-end journey. Single-workspace
  projects are untouched: none of this exists there.

- **Integration Landscape and system-of-record ownership become designed, owned artifacts.**
  Architecture design gains an Integration Landscape as a versioned object with a supersede-never-
  edit lifecycle, and a step that records the system of record, the data contract at each seam,
  and lineage. From that, **data ownership becomes a governed element**: a context writing an
  entity it does not own is now reported as drift by a script rather than noticed by someone
  reading a diagram. A write reached through an indirection the check cannot recognise is reported
  as **unsupported**, never as passing.

- **Terms that mean different things in different contexts are caught.** Where a context declares
  a glossary, an identifier contradicting it is flagged. Deliberately narrow: it flags only terms
  belonging to a *foreign* context, never every identifier absent from a glossary, and a context
  with no glossary of its own says so rather than flagging everything — a check that is wrong more
  often than right gets switched off, taking its true findings with it.

- **A team can ask for a locked decision to change.** From its own team charter, a team raises a
  request against a locked element; it travels the **existing** drift channel with the same four
  dispositions, the same routing and the same review — no new process, no parallel queue. The one
  difference is that a request is escalated when it goes **stale**, because detected drift gets
  louder by repetition while an unanswered request goes quiet, and quiet reads like resolved. A
  **decline is recorded as a decision with a stated reason, never as silence.** Escalation to an
  architecture board is a step with five named triggers, not another thing to install.

- **Retiring a whole bounded context, with the dependencies checked first.** Retirement is blocked
  while a published contract still has a consumer, an entity still has a reader, an inbound
  relationship exists, or a drift entry is open — and **all four are reported individually with
  their owners**, not as one aggregate "blocked". Once cleared, the ledger lists every removed
  element explicitly and the context's identifier is not reusable. A contract whose consumer list
  was never maintained reports as **unmeasurable**, not as clear: an unrecorded consumer is not an
  absent one.

- **A migration or brownfield programme gets a migration workstream; a greenfield one never sees
  it.** Initiation gains a conditional stage producing a Migration Workstream Plan behind its own
  gate. The gate refuses approval while any entity lacks a strategy, any decision to abandon data
  lacks a sign-off, or any reconciliation rule lacks a numeric tolerance, a named business
  signatory and a stated branch for when it fails — the part a reconciliation plan usually omits.
  A `build` programme produces no artifact and no trace of the stage.

- **Delegated gate approval, and time-boxed team interaction modes.** Gates can now name an owner
  per domain, so a decision is approved by the person who owns that domain rather than always the
  same person — this changes **who approves, never whether**. Separately, team interaction modes
  and enabling-team engagements now carry an owner, an expiry and an intended end state; when one
  lapses it surfaces as advisory architecture drift. A mode missing its owner or expiry reports as
  unmeasurable rather than passing, because an unbounded collaboration must not read as a governed
  one.

  **Two new things you will see in the documents themselves.** The Team Topology Map's interaction
  modes table replaces its old free-text *End Condition* column with three columns that can actually
  be checked — **Mode Owner**, **Expiry** and **Intended End State** — and there is now an
  **Enabling Engagement Register**, a document in its own right, produced whenever an enabling team
  exists and omitted entirely when none does. Each engagement records the capability being
  transferred, a review date, a named owner, and an **observable** exit condition — one that someone
  outside the two teams involved could judge. *"The team feels confident"* does not qualify; *"the
  receiving team has shipped two changes to this service without assistance"* does. A mode that is
  permanent by design (`x-as-a-service`) carries no dates and is never flagged.

  The lapse check is also now **computed by the same scripts as the rest of drift detection**,
  rather than assessed. Comparing two dates is arithmetic, and a verdict that two scans of an
  unchanged project could disagree about is not a verdict worth reporting. The scan takes the date
  it is judging against as an input and prints that date alongside the result, so a finding that
  says *"lapsed"* can be re-derived by whoever reads it.

### Changed

- **What happens to a rule seeded into an external build engine is now explicit.** When a workspace
  is generated for an external AI development engine, the seeded behavioural-rule files are shared
  with that engine and the team, who both write to them. Regeneration now refreshes only the seeded
  content that is still exactly as seeded; anything the engine appended, anything the team marked as
  its own, and anything that cannot be positively identified is left untouched. A seeded section a
  team has edited is **reported by name** — not silently kept and not overwritten — because it means
  the corrected rule never reached that team. The README now states plainly what this family does
  and does not guarantee about an external engine retaining a lesson, and that the control plane
  only ever reads a team's workspace down, never up.

- **Drift detection is now computed by scripts you can read, and every scan says what it could
  not measure.** AI-GCE previously decided every drift verdict by reading and judging your
  workspace, which meant two scans of an unchanged project could disagree. Seven of the governed
  element types — component boundaries, technology choices, API contracts, data models, design
  tokens, naming conventions and infrastructure — plus the two cross-team rules are now measured
  by small, dependency-free scripts installed into `.governance/scripts/`, in both a PowerShell
  and a bash version. They are read-only, never touch the network, and read only the files your
  governed elements name; the engine interprets their output and never overrules it. The result
  is a drift register that reproduces exactly on a re-run, so an entry appearing means your
  project changed. Acceptance criteria, security patterns, non-functional thresholds and business
  outcomes stay judgment-based on purpose — each asks a question no file can answer, and a
  scripted stand-in would give a confident answer to the wrong question. Alongside this, every
  scan now writes a **coverage report** (`.governance/drift-coverage.md`) listing every governed
  element and whether it was actually measured: a passing element still produces no finding, but
  an element the engine could not check is reported as unmeasured with a reason, never counted as
  compliant. "No drift found" and "nothing could be checked" used to look identical; they no
  longer do. The drift scan also runs as a stage in your generated pipeline on every pull request,
  on every build method. Finally, a workspace that ends up with governance rules but **no
  mechanism to enforce them** (documentation only — no automation hooks, no build-engine sensors)
  now raises a blocking finding that a named owner must acknowledge with an expiry date, instead
  of that state being visible only to someone who thought to check a manifest field. Choosing to
  run documentation-only governance is still entirely supported; arriving there without noticing
  is what this prevents.

- **Context Registry is now produced for every project, and a multi-team program gets Team
  Topologies and per-team workspaces by default.** AI-ADLC now mints a Context Registry
  (`context-registry.md`, renamed from `team-context-registry.md`) with at least one bounded
  context identity for **every** project at Container Design — this used to exist only for
  projects that opted into the Team Topologies extension. A project recorded as a `multi-team`
  program (the Program Profile added above) now gets Team Topologies modelling, a domain-discovery
  question (Event Storming by default), and — once the registry holds two or more bounded
  contexts — Strategic Domain Design (named context relationships, Anti-Corruption Layer
  decisions, and a per-context glossary) automatically, with no opt-in question; a `single-team`
  project's behavior is unchanged. AI-DWG's per-team workspace question now defaults to per-team
  for a `multi-team` program (opting for a single workspace instead just needs a one-line reason),
  and each team's charter gained two new sections: the architecture decisions that bind it and
  links to its bounded contexts' glossaries. AI-POLC, AI-UXD, and AI-DWG all read the renamed
  registry; the old filename still resolves for one release.
- **License — the PDLC family is now plain Apache License 2.0.** The `LICENSE` file carries the
  full, unmodified Apache 2.0 text (earlier releases shipped only the short header, which licence
  scanners could not identify). `NOTICE` now holds the copyright and attribution notices and the
  family scope only. The former "Attribution Addendum" wording, which asked for a visible
  "Built on AIFLC" notice in derivative products, is withdrawn: redistributions keep `NOTICE` as
  Apache 2.0 Section 4(d) requires, and saying *Built with AIFLC* is welcome and voluntary. A new
  `TRADEMARK_POLICY.md` explains permitted uses of the AIFLC name and the optional badge. Nothing
  you could do under the earlier wording is restricted now. `LICENSING_FAQ.md`, `CLA.md`,
  `CONTRIBUTORS.md`, `CONTRIBUTING.md`, and every package README were aligned.

- **The README now opens with the question you came with.** It leads with the four questions
  different readers actually arrive asking — will AI break my architecture, when does it ship, did
  we get the value, what is my portfolio risk — then the mechanism, then an honest list of what
  this family **does not do**, then installation. The positioning is stated once: this is the
  management plane around your build process, not a replacement for it.

- **Every number in the documentation now carries a source, or has gone.** A sweep of the
  explanatory documents found thirty-five quantitative claims; the thirty that could not be
  sourced were rewritten or removed rather than left standing, and the five with real sources were
  kept and cited. If a figure remains, it either names where it came from or says plainly that it
  is a target that has not yet been measured. Economics claims in particular are not made ahead of
  evidence.

- **Portfolio management now models what a multi-team programme actually has.** Benefits
  aggregation is no longer an opt-in extension — it is always on, because every epic now carries a
  stated bet and a measured outcome, which turns portfolio value into something read rather than
  commissioned. Dependency mapping and capacity/demand switch on automatically for a multi-team
  programme, since a programme spanning teams has cross-team dependencies and contended capacity
  by definition. Programme cadence is three review moments sized from the dependency graph — an
  empty graph means none are needed. A single-team portfolio is unchanged in every respect, and
  the remaining extensions stay opt-in exactly as before.

- **Platform and enabling teams are treated as what they are.** A platform team runs the ordinary
  product-ownership flow with other teams as its users. An **enabling team is excluded from the
  capacity view entirely**, because its utilisation would compute to zero and report it as
  underutilised — a team with no backlog by design is not an idle team.

- **What a workspace generated for an external build engine may and may not decide.** Elements the
  architecture locks are marked as such where the engine and its agents will read them, and an
  element that is *delegated* must now carry an explicit statement of the boundary it is delegated
  within. Generation **stops with a named error** rather than emitting a delegation with no stated
  limit. This is stated as guidance the engine is asked to follow, not as an enforced check —
  claiming an automated guarantee that does not exist would make a fresh workspace look verified
  when it is not.

### Fixed

- **Gate-latency and digest-ratio only ever measured half the chain.** The Gov tab's approval-gate
  timing and digest-ratio figures were computed only from AI-PILC, AI-ADLC and AI-UXD; AI-POLC,
  AI-ILC and AI-TGE never emitted the data those figures need, so a project including them was
  measured as if they did not exist. All six packages now emit it, and the design-to-first-release
  figure — which starts its clock at the earliest recorded gate — no longer skips a project's actual
  starting package when that package is one of the three.

- **AI-TGE's test-governance status table was missing two of the eight metrics it tracks.** The
  Register Stats summary reported six metrics; Tests Failing and Tests Overridden were silently
  absent from the table, even though both are tracked and used elsewhere in the same package's
  reporting. Both are now present.

- **A prior package's recorded hand-off election could silently stop carrying forward.** AI-POLC
  and AI-ILC's own hand-off-mode check was reading a field neither package actually wrote, so a
  project that had already elected `manual` or `autonomous` earlier in the chain could be asked
  again once one of these two packages ran — the record existed, it just wasn't being kept. Both
  packages now write the field their own check reads.

- **The scorecard under-reported every drift decision.** The governance data publishes drift
  dispositions under one field name and the scorecard and dashboard read a slightly different one,
  so a programme that had genuinely recorded conform / amend / waive / retire decisions rendered
  as **"not measured yet"** — the exact confusion the coverage banner exists to prevent, arriving
  from the opposite direction. All four read sites are corrected. The bundled demo fixture could
  never have surfaced this, because it carries no dispositions at all: with the data absent, a
  reader that works and a reader that never reads the field produce identical output. The worked
  example programme added in this release is what caught it.

- **Three dead links in the README.** The role quick-starts were linked before they were written.
  They now exist.

- **Published files no longer point at paths that do not exist for you.** Seven cross-references
  in the governance engine, the product-ownership intake, the gate protocol and the governance
  framework document pointed into locations that only exist in the authoring workspace. A reader
  following any of them landed in a directory they do not have.

- **AI-DLC v2 governance sensors now actually run.** Every sensor check this build method emits —
  covering architecture boundaries, API contracts, module boundaries, data classification, domain
  context and purity, sensitive-data handling, authentication presence, injection patterns,
  migration safety, accessibility, and test coverage — described itself correctly but never
  executed: the way each check was published wasn't a form the AI-DLC engine would run, so all
  thirteen checks were silently inert no matter what your workspace and code actually looked like.
  Checks are now emitted through AI-DLC's own supported extension mechanism and bind into your
  project automatically — no manual wiring step required. **Known limitation:** four of these
  checks are configured to run at a stage's approval gate rather than on every file write, and that
  gate-time path currently fails to execute on the standard installed AI-DLC engine — an issue in
  the engine itself, not in the checks. The gate still fails safe rather than approving anything on
  a check that could not run; we've reported the issue upstream and will remove this note once it's
  fixed. See [How AI-DLC v2 Support Works § 3. Sensor manifests](knowledge_docs/HOW_AIDLC_V2_SUPPORT_WORKS.md#3-sensor-manifests).

- **Two more broken README links.** The build-with-AIFLC attribution note in the workspace
  generator and governance engine package READMEs pointed one folder too shallow at
  `TRADEMARK_POLICY.md`. Fixed.

## [0.1.0-beta.6-r3] — 2026-09-05

### Added

- **Knowledge base — seven new how-it-works guides for the AI-DLC v2 feature set.** The knowledge
  base gained documentation for capabilities that shipped in beta.6: how AI-DLC v2 support works
  end to end, how team-aligned workspaces are produced across the design chain, how the lens system
  (AI Lens, Automation Lens, agentic coverage) applies domain facets, how workspace HTML publishing
  works, how draft-first gates operate, how the AI-FLO / AI-DFE fabric auto-refreshes, and how
  artifact-quality rules are enforced. These document existing behaviour — no package behaviour changed.

### Fixed

- **Documentation — corrected the retired test-governance output path.** Test-governance docs and
  references that still pointed at the former top-level `.tge/` folder now point at
  `.governance/test/`, matching where AI-TGE actually writes.
- **Documentation — architecture-extension coverage brought current.** The architecture-extension
  guides now describe the full set of opt-in patterns (adding Domain Storytelling, Wardley Mapping,
  and deep Threat Modeling) and note that cross-service consistency (Saga) is handled by the core
  workflow. The AI-DWG, AI-GCE, and AI-TGE package READMEs were refreshed to match.

## [0.1.0-beta.6-r2] — 2026-09-05

### Added

- **Knowledge doc — how the PDLC chain feeds AI-DLC.** A new interaction document explaining the
  chain-to-AI-DLC handoff, exactly where AI-DWG sources each piece it hands over, and how AI-GCE and
  AI-TGE run alongside AI-DLC.
- **Knowledge doc — AI-GCE governance vs AI-DLC sensors.** A new comparison document covering the
  enforcement model (AI-GCE registers findings by default, with one opt-in pre-write exception for
  secrets/PII), what maps to sensors vs behavioural rules, and what each does the other cannot.

### Fixed

- **Dashboard — sample data replaced with generic placeholders.** The AIFLC PDLC Dashboard's
  seed and demo content previously carried example values from an internal sample project. It now
  ships with neutral, generic placeholder data.
- **Documentation — internal references removed from published files.** The family README, the
  lens registry, and several shared package reference files carried pointers to internal build-side
  locations. Those references have been rewritten so every published file is self-contained.
- **Published surface — additional internal-reference scrub.** Always-loaded orchestrator files, the
  extensions manifest, the governance-contract header, and an AI-GCE core file were cleaned of
  build-side paths and internal identifiers so every published file is self-contained.

## [0.1.0-beta.6] — 2026-09-01

AI-DLC (AI-Driven Development Life Cycle — Amazon's open-source build lifecycle) v2 support across
the build-and-govern surface. AI-DWG (AI-Driven Workspace Generator, 1.1.0), AI-GCE (AI-Driven
Governance & Compliance Engine, 1.1.0), and AI-TGE (AI-Driven Test Governance Engine, 1.1.0) gain
the ability to target AI-DLC v2 as a build method — the generated workspace
is now pre-seeded in the shape v2 reads, governance checks can run as v2 sensors, and test
governance re-targets to v2's coverage outcome — while every other build method is unchanged.

### Added

- **AI-DWG — AI-DLC v2 support.** When a project's build method is AI-DLC, the generated
  workspace now includes the `aidlc/` tree that AI-DLC v2 reads: behavioural rules at team,
  project and per-phase scope; per-agent reference knowledge routed to the agent that needs it;
  your full design documents placed where AI-DLC can catalogue them; and a pre-seeded code
  knowledge base on greenfield projects. AI-DLC's own stages then affirm this context instead
  of interviewing you for it from scratch.
- **AI-DWG — GitHub SpecKit support.** Choosing the SpecKit build method now generates
  `.specify/memory/constitution.md` from your canonical rules.
- **AI-DWG — the build method is now an explicit question.** It is asked once during setup and
  confirmed on any regeneration, because it decides whether a whole folder tree is generated.
  Five values are recognised: `aidlc`, `spec-driven-kiro`, `spec-driven-speckit`, `freestyle`,
  and `manual`. `manual` names what an unset field previously implied.
- **AI-GCE — enforcement surface is now discoverable.** The hand-over contract reports which
  enforcement mechanism is present — platform hooks, AI-DLC sensors, both, or documentation
  only — so downstream tooling can read what it can rely on instead of assuming.
- **AI-GCE — AI-DLC sensor support.** Where a governance check can run as a deterministic
  AI-DLC sensor, AI-GCE now emits the rule, its pairing declaration and an executable check
  script. Three checks that had been consolidated away to reduce noise are restored as
  individual per-file checks.

### Changed

- **AI-TGE — degraded runs now say so.** Previously, running AI-TGE against a workspace whose
  layout it did not recognise produced a coverage report that looked complete but was derived
  from file timestamps and contained no story coverage, with no warning. A degraded run is now
  clearly reported as degraded in the report, the artifact and the state file.
- **AI-TGE — test-governance depth and test volume are separate settings.** They previously
  shared the names Minimal, Standard and Comprehensive while meaning different things: how much
  detail AI-TGE produces, versus how many tests AI-DLC generates. They are now independent and
  labelled distinctly.
- **AI-TGE — output location.** Artifacts are written under `.governance/test/`. The former
  top-level `.tge/` folder is retired.
- **AI-GCE — progressive tier activation under AI-DLC.** Because AI-DLC binds checks per stage
  rather than by team maturity, tier *scheduling* is suspended when the build method is AI-DLC;
  all checks activate together. Tier *assessment* — the readiness bands and score targets — is
  retained as dashboard reporting. Tier scheduling is unchanged for every other build method.

### Fixed

- **AI-GCE — hook inventory corrected.** Several internal listings disagreed about which hooks
  ship, and named some that had been converted to on-demand agents. The listings now agree, and
  a verification check that could fail on a correctly generated workspace has been corrected.
- **AI-TGE — hand-over contract corrected.** It described generated test *cases*; AI-TGE
  produces test *requirements* and never writes test code. Its declared output location now
  matches where it actually writes, and the Architecture Package is declared as an input.
- **Documentation — AI-DLC version references.** References to AI-DLC v1 across the family have
  been updated to reflect current AI-DLC.

## [0.1.0-beta.5] — 2026-08-09

First published changelog record for the AI-* PDLC Family — 11 injectable workflow packages that
take an AI coding assistant from a raw idea to a governed, ready-to-build workspace, with a human
approval gate at every step. Earlier pre-public betas (beta.1–beta.4) are folded into this entry.

### Added

**Packages (11, each independently installable and self-contained)**
- Portfolio layer — **AI-ILC** (evaluate raw ideas → routed Idea / Feature / Change-Request Brief; 6-stage funnel with intent routing), **AI-PILC** (raw requirement → Project Initiation Package; mints `projectId`; 6 gated phases), **AI-PPM** (many PIPs → portfolio governance, prioritization, dispatch; 5 phases / 10 stages + 7 opt-in extensions).
- Project layer — **AI-POLC** (→ Product Backlog Package; 6 phases / 16 stages + story elaboration + 7 extensions), **AI-UXD** (→ UX Design Package; personas → journeys → flows → design system, W3C tokens, WCAG 2.2 baseline), **AI-ADLC** (→ Architecture Package; C4 + ADRs + 10 opt-in extensions incl. DDD, Event Storming, CQRS, STRIDE threat modeling), **AI-DWG** (→ ready-to-code workspace; generate / reconcile / brownfield modes over 27 transforms).
- Quality companions — **AI-GCE** (→ compliance & enforcement layer: hooks, rules, process agents, audit log; 3-tier progressive maturity; Team Topologies enforcement), **AI-TGE** (→ test-governance layer: strategy, register, coverage, debt, defects; architecture-derived).
- Fabric engines — **AI-FLO** (edge router: reads state markers, routes the next hop, validates gates, flags conflicts; advisory), **AI-DFE** (data fabric: gathers Markdown → schema-validated JSON at `pdlc-ws/data/` for dashboards and roll-ups).

**Cross-cutting lenses (AI · Automation · Agentic)**
- **AI Lens** (`AI-Powered` / `No-AI`; toggle `_AILENS_`) — designs AI features across the chain: model-serving / RAG architecture, human-in-the-loop AI UX, AI governance & testing.
- **Automation Lens** (`Automated` / `Manual`; toggle `_AUTOLENS_`) — designs automated features: workflow automation and approval / monitoring / override UX.
- **Agentic** (derived where both lenses are active) — tool-use, memory, and reasoning-loop guidance; tool-permission / kill-switch governance; trajectory / step-cap testing.
- Threaded end-to-end: AI-PILC records the modes in the governance spine (`Lens_Status.md`) → AI-POLC tags features (`aiFeature` / `automationFeature`, derived `agenticProfile`) → AI-UXD / AI-ADLC design the facets → AI-DWG provisions scaffolding → AI-GCE / AI-TGE govern and test the tagged features via Layer-3 agents (`AIG__` / `ATG__` governance, `AIQ__` / `ATQ__` quality), including EU AI Act obligations. Adding a lens is a registry-only change.

**Chain & composition**
- Sequential chain AI-PILC → AI-POLC → AI-UXD → AI-ADLC → AI-DWG → AI-GCE + AI-TGE, with the optional portfolio layer (AI-ILC ⇢ AI-PILC ⇢ AI-PPM).
- Standalone or composable — each package runs alone or detects a sibling's output markers to enrich its work; a missing predecessor degrades gracefully.
- Produces the ready-to-code workspace that AI-DLC (Amazon's open-source build lifecycle) consumes.

**Workflow model**
- Human-in-the-loop approval gate at every stage — the AI proposes, you decide.
- Senior domain personas (PMO, CTO, DevOps, QA) so output reads as senior work.
- Three adaptive depth tiers (Minimal / Standard / Comprehensive).
- Brownfield-aware mode for injecting packages into existing codebases.

**Governance, fabric & triggers**
- Management Framework spine (shared governance; `LRN__` logs a lesson), Naming & Ownership convention, and Communication Fabric (family bindings, gate contracts, capability seams).
- Always-loaded session orchestrator that routes intent; deterministic package-activation keys (`_ILC_` … `_DFE_`) and the `_ACTIVE_` status key.
- Per-package governance / audit agents (e.g. `IQA__`, `ADA__`, `WIA__`, `TGV__`, `CVR__`, `DOD__`, `CRV__`) with tiered availability (Tier 1 / 2 / 3).
- Fabric health / integrity agents: `FHC__` / `FIA__` (AI-FLO), `DHC__` / `DFA__` (AI-DFE).

**Data, dashboards & multi-project**
- AI-DFE data surface via `DAT__` (gather → shape → distribute), with `DFA__` / `DHC__` integrity and readiness checks.
- Multi-project workspaces with the `_APROJ_` active-project switch and `projectId` correlation threaded throughout.
- Dashboard Framework plus extensions (AIFLC-PDLC-Dashboard, AIFLC-CommandBoard).

**Tooling, install & docs**
- Workspace HTML publishing — a browsable, self-contained shadow site via `HTM__` (AIFLC-HtmlExport extension); `.md` stays the single source of truth.
- Family upgrade agent `UPG__` — retrofits new output-feature improvements (clickable reference links, table + diagram pairing, lens tagging, and more) into an existing `pdlc-ws/` workspace, non-destructively and idempotently.
- Clickable reference links and table + Mermaid visual pairing in generated artifacts.
- Isolated `pdlc-ws/` output keeps the workspace root clean.
- Install guides for 8 platforms (Kiro, Amazon Q Developer, Cursor, Claude Code, Cline, GitHub Copilot [partial], OpenAI Codex, VS Code Agent) plus an interactive installer (PowerShell + Bash); whitepapers and 90+ HOW / WHY knowledge documents.

**Legal**
- Apache 2.0 license with Attribution Addendum + NOTICE; CONTRIBUTING, CLA, SECURITY policy, and a rollback policy.

### Known limitations
- GitHub Copilot support is partial (workspace-level instructions only).
- Additional assistants (Windsurf, Augment Code, Tabnine, JetBrains AI Assistant, Sourcegraph Cody, Continue, Aider) are expected to work but are not yet validated.

[Unreleased]: https://github.com/mbmd/AIPDLC/compare/v0.1.0-beta.6-r3...HEAD
[0.1.0-beta.6-r3]: https://github.com/mbmd/AIPDLC/compare/v0.1.0-beta.6-r2...v0.1.0-beta.6-r3
[0.1.0-beta.6-r2]: https://github.com/mbmd/AIPDLC/compare/v0.1.0-beta.6...v0.1.0-beta.6-r2
[0.1.0-beta.6]: https://github.com/mbmd/AIPDLC/compare/v0.1.0-beta.5...v0.1.0-beta.6
[0.1.0-beta.5]: https://github.com/mbmd/AIPDLC/releases/tag/v0.1.0-beta.5
