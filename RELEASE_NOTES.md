# Release Notes — AIFLC · The AI-* PDLC (Product Development Life Cycle) Family

Repository: [mbmd/AIPDLC](https://github.com/mbmd/AIPDLC) · Part of [AIFLC](https://github.com/mbmd/AIFLC) (AI Full Life Cycle)

> Human-readable notes for each release. For the terse, structured record see [CHANGELOG.md](./CHANGELOG.md).

---

## v0.1.0-beta.7 — 2026-09-15

**Multi-team programmes get a governed second layer; every programme gets a shorter feedback
loop.** This is the largest release since the family's first publication. Two themes run through
it: organizations that design around multiple teams now get a real, governed second layer instead
of one workspace stretched thin, and every programme — single-team or many — gets tighter feedback
between what was decided and what actually happened.

**For a multi-team programme.** AI-ADLC can now model team types, interaction modes, and how they
align to the architecture, minting shared team / bounded-context / service identities the rest of
the chain references. AI-DWG builds a Layer-2 control plane — a shared contract registry and
workspace-set index — plus one clean workspace per team, carrying only the contracts that team
actually produces or consumes. AI-GCE gained a fifth mode, Set Governance, that reads every team's
workspace and writes one cross-team compliance, drift, and contract-conformance summary without
ever writing back into a team's own workspace. Guardrails pushed into each team's workspace are now
version-stamped and re-pushed automatically on change; a workspace whose copy has gone stale is
stopped at session start, not merely warned. Cross-team learnings surface as candidates for the
normal architecture or product-ownership review — never applied automatically — and, once adopted,
travel only as far as they need to. Contract tests are derived per contract and consumer and owned
by the consuming team, because a producer's own green suite says nothing about a consumer pinned to
an older shape. All of this is opt-in: a single-team project sees none of it.

**For every programme.** Every epic now carries a stated hypothesis, a validation method, a success
criterion and a kill criterion — a bet with a name, checked later against what actually shipped, so
a design change gets tagged as "the original decision was wrong" only when it actually was, not
whenever the world moved. An idea's supporting evidence now travels forward from AI-ILC into
AI-PILC instead of being re-asked for. Drift detection for seven governed element types plus two
cross-team rules is now computed by small, dependency-free scripts you can read yourself, rather
than judged — the same project scanned twice now produces the same register, and every scan reports
what it could not measure instead of letting "clear" and "unchecked" look identical. A workspace
that ends up with governance rules but no way to enforce them now raises a blocking finding rather
than sitting invisible in a manifest field.

**Three parameters, asked once.** AI-PILC (or AI-POLC, when PILC is skipped) now offers to record a
Program Profile (single- or multi-team), a Program Type (build, COTS, brownfield, regulated,
data-ml, SaaS-platform, migration), and a Gate Policy (`full`, or a lighter `risk-tiered` review for
decisions that don't themselves commit funding, architecture boundaries, or a contract). All three
default to today's behaviour and are inherited automatically by every package that needs them.

**A single entry point, and something to hand a stakeholder.** The always-loaded session
orchestrator now answers "continue" (or "where was I") from anywhere: it rescans every installed
package's state and opens the next one, showing what's blocking release and what's still open along
the way. A new governance dashboard "Gov" tab and a self-contained CTO scorecard — no external
references, opens from a plain file — report drift-by-disposition, the cause-split rate of design
changes that were actually wrong, and gate latency, always distinguishing "not measured yet" from a
genuine zero. Three one-page quick-starts (CTO, product owner, project manager) and a `wedge`
installer bundle mean the documented fast paths can actually run, and a worked four-team example
(`examples/parcel-network/`) is deliberately not all green, because a demonstration where everything
passes teaches you to expect agreement.

**Licensing.** The `LICENSE` file now carries the full, unmodified Apache License 2.0 text (earlier
releases shipped only the short header). The former "Attribution Addendum" — which asked for a
visible "Built on AIFLC" notice in derivative products — is withdrawn; saying *Built with AIFLC*
remains welcome and voluntary, never required. A new `TRADEMARK_POLICY.md` explains permitted uses
of the AIFLC name.

**Fixed.** AI-DLC v2's thirteen governance sensor checks — previously published in a form the
engine never actually executed — now bind into a generated project automatically through AI-DLC's
own extension mechanism. Gate-latency and digest-ratio dashboard figures, previously computed from
only half the chain, are now emitted by all six staged packages. A recorded hand-off election
(`manual`/`autonomous`) could silently stop carrying forward for two packages; both now write the
field their own check reads. The scorecard under-reported every drift decision due to a field-name
mismatch between the governance data and its readers — caught by the worked example added in this
release, which is the first fixture to carry real dispositions. Ten broken or internal-only links
across the README and package documentation are fixed.

See [CHANGELOG.md](./CHANGELOG.md) for the full structured list, including the licensing rewrite
details and every fixed cross-reference.

---

## v0.1.0-beta.6-r2 — 2026-09-05

**Documentation additions + published-surface cleanup (patch).** Two new knowledge documents
explain how the family works with AI-DLC: one on how the whole PDLC chain feeds AI-DLC and where
AI-DWG sources each piece it hands over, and one comparing AI-GCE governance with AI-DLC's sensor
system (including the precise enforcement model — AI-GCE registers findings by default, with a
single opt-in pre-write exception for secrets/PII). Alongside these, several always-shipped files
were scrubbed of internal build-side references so every published file stays self-contained. No
package behaviour changes — this is a documentation and hygiene patch on top of `beta.6`.

---

## v0.1.0-beta.6 — 2026-09-01

**AI-DLC v2 support across the build-and-govern surface.** Three packages step to `1.1.0` — AI-DWG
(AI-Driven Workspace Generator), AI-GCE (AI-Driven Governance & Compliance Engine) and AI-TGE
(AI-Driven Test Governance Engine) — so the family can target AI-DLC (AI-Driven Development Life
Cycle — Amazon's open-source build lifecycle) v2 as a build method. When you choose AI-DLC,
AI-DWG now pre-seeds the workspace in the shape v2 reads (behavioural rules, per-agent knowledge,
your design documents, and a code knowledge base on greenfield projects), so v2's own stages affirm
that context instead of interviewing you from scratch. AI-GCE can run its governance checks as
deterministic AI-DLC sensors and reports which enforcement surface is present, and AI-TGE re-targets
its coverage to v2's outcome. **Every other build method is unchanged** — the build method is now an
explicit setup question with five recognised values, and nothing new appears unless the method calls
for it. GitHub SpecKit is also supported (generates a constitution from your canonical rules).

Also in this release: AI-TGE degraded runs are now clearly reported rather than looking complete;
AI-TGE's test-governance depth and AI-DLC's test volume are separated into independent settings;
AI-TGE output moves under `.governance/test/`; and several internal corrections (AI-GCE hook
inventory, AI-TGE hand-over contract, AI-DLC version references). See [CHANGELOG.md](./CHANGELOG.md)
for the full structured list.

---

## v0.1.0-beta.5 — 2026-08-09

The current public beta of the PDLC family: **11 injectable workflow packages** that guide an
AI coding assistant through professional software delivery — from a raw idea to a governed,
ready-to-build workspace — with a human approval gate at every step. No plugins, no APIs,
no lock-in: just markdown files your AI reads. These notes describe the full feature set as of
`beta.5` (earlier betas are folded in).

### What's inside

Eleven packages across two layers, plus two fabric engines:

- **Portfolio layer** — AI-ILC (AI-Driven Idea Life Cycle — evaluate ideas), AI-PILC (AI-Driven Project Initiation Life Cycle — initiate a project), AI-PPM (AI-Driven Project Portfolio Management — govern a portfolio)
- **Project layer** — AI-POLC (AI-Driven Product Ownership Life Cycle — own the backlog), AI-UXD (AI-Driven UX Design — design UX), AI-ADLC (AI-Driven Architecture Design Life Cycle — design architecture), AI-DWG (generate the workspace)
- **Quality, alongside the build** — AI-GCE (compliance governance), AI-TGE (test governance)
- **Fabric** — AI-FLO (AI-Driven Flow Orchestrator — routes handoffs), AI-DFE (AI-Driven Data Fabric Engine — data fabric for dashboards and roll-ups)
- **Cross-cutting lenses** — an AI Lens and an Automation Lens (and derived Agentic coverage) that, when switched on, make every design package apply the matching facet

The chain: **AI-PILC → AI-POLC → AI-UXD → AI-ADLC → AI-DWG → AI-GCE + AI-TGE**. Each package's
output is the next one's input — and each also runs standalone.

### Highlights

- **Human at every gate** — the AI proposes, you decide. Nothing auto-progresses.
- **Chained decisions** — context flows forward so nothing is lost, re-asked, or silently ignored.
- **Standalone or composable** — run a single package or the whole chain; siblings enrich each other through output markers, and a missing predecessor degrades gracefully.
- **AI & Automation lenses** — flip on the AI Lens (`_AILENS_`) or Automation Lens (`_AUTOLENS_`) and every package designs the matching facet: model-serving/RAG and AI UX, or workflow automation and control UX; where both apply, agentic coverage is derived. Dedicated governance and quality agents — `AIG__` (AI Governance — EU AI Act / responsible-AI checks) and `AIQ__` (AI Quality & Drift — golden-set eval, drift detection), plus `ATG__` (Automation Governance — audit trail, kill-switch checks) and `ATQ__` (Automation Quality — idempotency, exception-path verification) — check the tagged features, EU AI Act obligations included.
- **Professional quality** — each package embeds a senior domain persona (PMO, CTO, DevOps, QA).
- **Governance derived, not bolted on** — AI-GCE derives compliance from the architecture; AI-TGE derives test strategy from the workspace; a shared Management Framework spine and Communication Fabric tie the chain together.
- **Data, dashboards & multi-project** — AI-DFE publishes a clean data surface (`DAT__`) for dashboards and roll-ups, and workspaces can hold many projects with the `_APROJ_` switch.
- **Browsable HTML** — publish the whole workspace as a self-contained HTML shadow with `HTM__`; your `.md` files stay the source of truth.
- **Stays current** — the `UPG__` upgrade agent retrofits new output-feature improvements into an existing workspace, non-destructively.
- **Adaptive depth** — Minimal / Standard / Comprehensive tiers scale to project complexity.
- **Brownfield-aware** — a first-class mode for injecting packages into an existing codebase.
- **File-based & portable** — everything is markdown: version-controlled, auditable, yours. Outputs land in `pdlc-ws/`, keeping your project root clean.
- **Feeds the build** — produces the ready-to-code workspace that AI-DLC (Amazon's open-source build lifecycle) consumes.

### Getting started

1. Clone this repo into a temporary `.aiflc-src/` folder (not your workspace root).
2. Run the installer from the repo root and pick the packages you want:
   - Windows: `.\installer\install.ps1`
   - macOS / Linux: `./installer/install.sh`
3. Delete `.aiflc-src/`. Packages install under `.aiflc/pdlc/`; outputs are written to `pdlc-ws/`, so your workspace root stays clean.
4. In your AI IDE, activate a package — e.g. `Using AI-PILC, help me initiate this project from my requirements.`

See the [README](./README.md) and [INSTALL_GUIDE.md](./INSTALL_GUIDE.md) for the full platform matrix and per-package steps.

### Supported platforms

Kiro (reference implementation), Amazon Q Developer, Cursor, Claude Code, Cline, OpenAI Codex,
and the VS Code agent framework ship with install steps. GitHub Copilot is **partial**
(workspace-level instructions only). Other assistants (Windsurf, Augment Code, Tabnine,
JetBrains AI Assistant, Sourcegraph Cody, Continue, Aider) are expected to work but are not
yet validated.

### Known limitations (beta)

- This is a **beta** — package interfaces and outputs may change before the stable 1.0.
- GitHub Copilot support is partial.
- **Brownfield use:** back up first and try a test branch — packages generate files into your
  workspace. See the Brownfield Deployment Warning in the [README](./README.md).

### License

**Apache License 2.0** — free for personal, commercial, educational, and organizational use;
modify and redistribute freely. Redistributions keep the copyright and attribution notices in
[NOTICE](./NOTICE) (Apache 2.0 Section 4(d)); a visible *Built with AIFLC* credit is welcome and
voluntary (see [TRADEMARK_POLICY.md](./TRADEMARK_POLICY.md)). See [LICENSE](./LICENSE) for full terms.

---

*Part of [AIFLC](https://github.com/mbmd/AIFLC) — the AI Full Life Cycle.*
