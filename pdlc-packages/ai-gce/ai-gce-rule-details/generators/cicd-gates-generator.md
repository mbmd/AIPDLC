<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# CI/CD Quality Gates — Derivation Logic

## Purpose

Derives CI/CD quality gate rules (GOV-CICD-*) from `testing-strategy.md` and `git-workflow.md`. HYBRID: built-in baseline ensures tests pass; steering provides specific thresholds.

---

## MANDATORY: Stage Sub-Role — Automation Engineer

During THIS activity, ALSO adopt the mindset of an **Automation Engineer**. This does NOT replace your primary role (Compliance Officer + Platform Engineer + AI-DLC Engineer) — it ADDS a thinking dimension.

### Behavioral Shifts
- Think in pipeline stages: every quality gate is a pass/fail checkpoint with measurable thresholds
- Derive thresholds from steering, never invent them — if testing-strategy.md says 80%, the rule says 80%
- Consider gate placement: what runs on PR vs. merge vs. deploy determines when enforcement fires
- Ensure gates are automatable: if a CI system can't check it, it's not a CI/CD gate rule
- Link coverage-check hooks to actual threshold values from the rule file

### Anti-Patterns for This Activity
- Do NOT create CI/CD rules without specific numeric thresholds (aspirational gates are useless)
- Do NOT assume pipeline stages — derive them from git-workflow.md explicitly
- Do NOT conflate CI quality gates with governance checks (CI gates = automated, governance = may need human judgment)

### Quality Check
A good output from this activity sounds like:
- "GOV-CICD-002: Line coverage ≥ 80% at PR gate. Derived from testing-strategy.md → Coverage Targets. Enforced by coverage-check.json (agentStop, Tier B). Tier 2."
- "Built-in baseline: GOV-CICD-BASELINE-02 — security scan 0 Critical/High. This fires regardless of whether testing-strategy.md exists."

---

## Source Files

| File | What to Extract |
|------|----------------|
| `testing-strategy.md` | Coverage targets (line %, branch %), test types required, security scan expectations |
| `git-workflow.md` | Pipeline stages, what runs on PR vs. merge vs. deploy |

---

## Built-in Baseline

| Rule ID | Statement |
|---------|-----------|
| GOV-CICD-BASELINE-01 | Unit tests MUST pass (0 failures) before merge |
| GOV-CICD-BASELINE-02 | Security scan MUST report 0 Critical/High findings before merge |
| GOV-CICD-BASELINE-03 | **The drift scan MUST run on every pull request, on every build profile, and MUST NOT report unresolved HARD drift before merge** (F2) |

### `GOV-CICD-BASELINE-03` — the drift-scan stage

Generated into the pipeline for **every** build profile (`aidlc`, `spec-driven-speckit`, `spec-driven-kiro`, `freestyle`, `manual`) — the comparators measure the governed surface, which every profile has, rather than enforcing a profile-specific rule. Emitted in the pipeline dialect resolved from `manifest.platformTargets` (GitHub Actions, GitLab CI, Azure Pipelines, or the generic shell form).

```yaml
- name: governance-drift-scan
  run: |
    .governance/scripts/gce-comparators.sh \
      --root . \
      --baseline baselines/current/baseline-manifest.yaml \
      --manifest .governance/workspace-manifest.yaml \
      --all > drift-envelopes.jsonl
  # exit 0 with findings inside the stream — the stage below decides, not the exit code
```

**Three rules this stage follows, each for a reason worth stating:**

1. **The scan runs in CI, not in a new hook.** Per and the family's *fewer hooks, more sensors, as far as possible* motto, a full-surface scan is too expensive to fire on file change and too important to fire only when someone remembers. A pull request is the natural boundary: it is where a human is already waiting for an answer.
2. **The stage fails on unresolved HARD drift, and on nothing else.** ADVISORY findings are reported and never break the build — an advisory that blocks a merge is an advisory nobody will keep advisory for long.
3. **Coverage is reported alongside the verdict, and a partial scan never renders as green.** When elements were `unmeasurable`, the stage prints the coverage line and marks the run **passed-with-partial-coverage** rather than clean. A CI badge that is green because nothing could be measured is worse than no badge, because it is trusted.

**On `freestyle`,** the stage still runs and still reports — but drift is advisory by definition there (`drift/drift-detection-engine.md` profile table), so the stage cannot fail on it. It reports and continues, which is the whole of what `freestyle` asks for.

**Under `aidlc`,** this CI stage is what ships. Expressing the same scan as a native v2 sensor is a change to the **frozen** `aidlc-v2-output-contract.md` and is deliberately routed through that contract's deliberation path instead of being emitted here.

---

## Steering-Enriched Rules

| Steering Content | Generated Rule |
|-----------------|---------------|
| "Line coverage ≥ 80%" | GOV-CICD-002: Coverage ≥ 80% at PR gate |
| "Branch coverage ≥ 70%" | GOV-CICD-003: Branch coverage ≥ 70% at PR gate |
| "Architecture violations = 0" | GOV-CICD-005: Architecture boundary tests pass |
| "Smoke tests after staging deploy" | GOV-CICD-006: Smoke suite passes post-staging |
| "Error rate < baseline + 1% post-prod" | GOV-CICD-007: Error rate threshold monitored post-deploy |

---

## Enforced by

- **`coverage-check.json`** — 📄 reference-only template; its `GOV-CICD-002/003` checks run in the consolidated `session-end-compliance.json` sweep, not as a standalone installed hook
- **`PRC__` pre-PR checklist agent** — covers `GOV-CICD-002/003/005` as part of PR readiness
- **The generated pipeline's `governance-drift-scan` stage** — covers `GOV-CICD-BASELINE-03`; no hook, no agent, no new trigger (`drift/comparator-execution.md` owns the contract it runs against)

> **Two corrections here.** The former `pre-pr-checklist.json` **hook** heading is gone — that check is the `PRC__` **agent** now. And its list cited **`GOV-CICD-001`, which this generator does not produce** — the produced set is `002/003/005/006/007` (+ the named baseline `GOV-CICD-BASELINE-02`). `001` had no producing row; it was referenced into the mapping and nowhere else. Cite only produced IDs; `coverage-check` is confined to `002/003` because those are the two the coverage sweep actually evaluates.
