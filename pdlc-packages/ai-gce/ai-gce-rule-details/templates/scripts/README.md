<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# AI-GCE Comparator Scripts — what they read, what they promise, and how to declare a check

Two feature-equivalent siblings compute the deterministic half of the drift scan:

| File | Runs on | Requires |
|------|---------|----------|
| `gce-comparators.sh` | macOS, Linux, WSL, Git Bash | bash 3.2+, POSIX `awk`, `grep`, `sed`, `sort`, `find` — all standard, nothing to install |
| `gce-comparators.ps1` | Windows PowerShell 5.1+, PowerShell 7+ | no modules |

AI-GCE installs whichever the workspace's platform needs into `.governance/scripts/` at generation time, and the drift scan invokes it. The engine reads the output; it never re-derives the measurement. The contract behind that split — the envelope, the three statuses, the determinism rules — is `../../drift/comparator-execution.md`.

---

## What these scripts promise an adopter

A governance package that ships executable scripts is asking for a particular kind of trust, so the guarantees are stated plainly and are enforced by the build-side harness rather than merely asserted here.

| Guarantee | What it means | How it is kept honest |
|-----------|---------------|-----------------------|
| **Read-only** | The scripts never create, modify or delete anything in your workspace. All output goes to stdout. | No write call exists in either script; the harness runs them over fixtures and diffs the tree. |
| **Offline** | No network call, ever. No telemetry, no version check, no remote schema fetch. | No network primitive is used in either script. |
| **Dependency-free** | Nothing to install, nothing vendored, no package manager touched. | Only the standard shell utilities listed above. |
| **Deterministic** | The same workspace produces byte-identical output on every run and on both platforms. | Verified per release: two runs per fixture, plus a bash-vs-PowerShell byte diff. |
| **Readable** | Under a thousand lines of ordinary shell in each sibling, meant to be read before it is trusted. | No minification, no generated code, no obfuscation. |

**What they read:** the baseline manifest you point them at, the workspace manifest (for `paths.src` only), and the files a governed element's own `check:` block names. Nothing else in the workspace is opened.

---

## Invocation

```
gce-comparators.sh  --root <workspace-root> --baseline <baseline-manifest.yaml> \
                    [--manifest <workspace-manifest.yaml>] [--type <type>|--all] [--element <id>]

gce-comparators.ps1 -Root <workspace-root> -Baseline <baseline-manifest.yaml> `
                    [-Manifest <workspace-manifest.yaml>] [-Type <type>] [-Element <id>]
```

Output is JSON Lines on stdout, one envelope per governed element. Diagnostics go to stderr and are never mixed into the stream.

**Exit codes:** `0` — every selected element produced an envelope, *including elements that failed*; a drift finding is a successful measurement. `2` — the run itself could not happen (missing baseline, unreadable root). The engine tells *"the check found drift"* from *"the check did not happen"* by reading the envelope, never by reading the exit code.

---

## Declaring a check — the `check:` block

A governed element becomes machine-checkable by carrying an optional `check:` block, written by AI-DWG at baseline generation from the Architecture Package (see `ai-dwg/…/baseline/baseline-generation.md`) and editable by the owning team afterwards like any other baseline field.

**An element with no `check:` block is reported `unmeasurable` with reason `no-check-declaration` — never `pass`.** That is the honest outcome: the governed surface described the element in prose and never said what to compare against, so nothing about it was verified, and the coverage report says so by name. Adding a `check:` block is how an element moves from *described* to *measured*.

### `component-boundary`

```yaml
check:
  modules: [payments, orders, catalog]    # directories under paths.src
  allowedEdges: [payments->catalog]       # every other cross-module import is a violation
```
Checks that each declared module directory exists, then scans import statements inside each module for references to the other declared modules. Files in a language the scanner has no rules for are counted in `facts.unscannedFiles` — a partial measurement, disclosed as partial. A declared module directory that does not exist is `fail` (`artifact-absent`), not `unmeasurable`.

### `technology-choice`

```yaml
check:
  manifest: package.json                  # optional; auto-detected when omitted
  required: [express, pg]
  forbidden: ["@apollo/server"]
```
Reads the dependency names out of `package.json`, `pyproject.toml`, `requirements.txt`, `pom.xml`, `Cargo.toml`, `go.mod` or `build.gradle`. A declared manifest that is absent is `fail`; a stack with no recognised manifest is `unmeasurable` (`unsupported-stack`).

### `api-contract`

```yaml
check:
  spec: contracts/openapi.yaml
  versioning: uri-path                    # uri-path | header | none
  endpoints: ["/v1/orders", "/v1/orders/{id}"]
```
Reads the `paths:` section of the OpenAPI document, checks every declared endpoint is present, and checks the versioning scheme actually in use against the declared one. A spec that exists but yields no readable paths is `unmeasurable` (`parse-failed`) — a spec that is absent is `fail`.

### `data-model`

```yaml
check:
  schemaPaths: [db/migrations]            # directories or files
  entities: [users, orders]
  forbiddenFields: [users.ssn]
```
Scans schema, migration and ORM files for each declared entity, and for fields the baseline forbids (an undeclared PII column being the case that matters). A declared schema location that does not exist is `fail`.

### `data-ownership`

```yaml
check:
  entity: orders                          # the storage name, not the domain label
  ownedBy: fulfilment                     # the single system-of-record context
  writersAllowed: [fulfilment]            # optional; defaults to [ownedBy]
  schemaPaths: [src, db/migrations]       # optional; defaults to paths.src
```
Finds every **write** to the entity — SQL `INSERT INTO` / `UPDATE` / `DELETE FROM` / `CREATE TABLE` / `ALTER TABLE` / `DROP TABLE`, and ORM active-record calls (`orders.create(`, `.update(`, `.save(`, `.upsert(`, `.destroy(`, `.delete(`, `.bulkCreate(`) — then attributes each write site to the first path segment under `paths.src`, exactly as `component-boundary` attributes imports. A write from a module outside `writersAllowed` is the finding. **Reads are never matched**, because a reader is never a violation.

Three outcomes are deliberately kept apart:

| Situation | Result | Why |
|---|---|---|
| A declared `schemaPaths` location is absent | `fail` (`artifact-absent`) | The element named a place to look and it is not there |
| **No write to the entity is recognised anywhere** | `unmeasurable` (`unsupported-stack`) | An entity nothing writes and an entity written through a shape the scanner cannot read produce the same silence. Reporting `pass` would manufacture a green result for an unread stack |
| Writes found outside `paths.src` (migrations, seeds, scripts) | counted in `facts.unattributedWriteSites`, **not** a violation | They cannot be attributed to a context, so calling them foreign would be a guess. A partial measurement, disclosed as partial — the same treatment `component-boundary` gives `unscannedFiles` |

**This is not `data-model` with a different name.** `data-model` asks whether the schema matches the declared shape; `data-ownership` asks who wrote it. A schema can match perfectly while two contexts both write it, which is the failure a system-of-record decision exists to prevent.

### `design-token`

```yaml
check:
  tokenFiles: [src/theme/tokens.css]
  prefix: "--color-"                      # optional; narrows the scan to one taxonomy branch
  allowed: ["--color-brand-primary", "--color-brand-secondary"]
```
Extracts CSS custom properties and JSON token keys, then reports both off-taxonomy tokens (present, not allowed) and missing tokens (allowed, not present).

### `naming-convention` *(advisory by default)*

```yaml
check:
  convention: camelCase                   # camelCase | PascalCase | snake_case | kebab-case
  appliesTo: [src]
  context: BC-catalog                     # OPTIONAL — enables the ubiquitous-language half
  glossary: architecture/glossary         # OPTIONAL — the directory of {BC-slug}.md glossaries
```
Extracts `function` / `def` / `const` / `let` / `var` declarations and tests each identifier. A convention outside the four supported is `unmeasurable` (`schema-unrecognised`) rather than silently ignored.

**The ubiquitous-language half (C7)** runs only when **both** `context` and `glossary` are declared. It reports identifiers in this context's tree that use a term **defined in another context's glossary and absent from this context's own** — the leak DDD-11 is about. Omit either field and the envelope is byte-identical to the convention-only output; nothing changes for an element that did not opt in.

| Situation | Result |
|---|---|
| `glossary` root absent | `fail` (`artifact-absent`) — the element named a place to look |
| Root present, **this context has no glossary file** | Convention check runs; the language half reports `glossaryStatus: own-glossary-absent` with an empty conflict list. Every term would otherwise read as foreign, which is a wall of noise rather than a measurement |
| Both present | `glossaryStatus: measured`, with `foreignTermsRead` and `glossaryConflicts` in the facts |

**What it does not do: flag identifiers that are simply missing from the glossary.** That would fire on `i`, `parseRow` and `httpClient` in every file of every project, and a check that is wrong far more often than it is right gets switched off — taking its real findings with it. Only **multi-word** glossary terms are additionally skipped, because they cannot appear as a single identifier word.

Findings here are **advisory** like the rest of `naming-convention`: a shared word is sometimes a genuine coincidence, and only a person can tell which.

### `infrastructure`

```yaml
check:
  pipelineFiles: [.github/workflows/ci.yml]
  requiredStages: [build, test, security-scan]
```
Confirms each declared pipeline stage appears in the pipeline definition. Case-insensitive substring match, so stage naming style does not cause false findings.

### `GOV-TT-008` — contract compatibility *(team sets only)*

```yaml
check:
  registry: contracts/registry.yaml       # the Layer-2 control plane's registry
```
Reads each contract's `version`, `compatibilityPolicy` and `consumerPins`, and flags a contract published at a new major while a consumer is still pinned to an older one under a `backward` or `full` policy. **In a single-workspace project there is no registry, and the result is `unmeasurable` (`set-manifest-absent`), not a violation** — the rule does not apply, and saying so is different from passing it.

### `GOV-TT-009` — no cross-workspace source import *(team sets only)*

```yaml
check:
  setManifest: workspace-set-manifest.yaml
```
Reads the set members and their `mirrorPath` values, then scans each member's source for imports that reach into another member's tree. Members may couple through published contracts only; that isolation is the point of a per-team workspace. Absent set manifest → `unmeasurable`, as above.

### `GOV-TT-010` — interaction-mode and enabling-engagement time boxes *(team sets only)*

```yaml
check:
  setManifest: workspace-set-manifest.yaml
```
Reads every `collaboration` / `facilitating` interaction mode and every **open** enabling engagement, and reports the ones whose time box has run out — `modeExpiry` or `reviewDate` earlier than the comparison date. `x-as-a-service` carries no dates by design and is never a finding: it points at a published contract and is meant to be permanent.

**A mode or engagement missing its owner or its date is `unmeasurable`, never a pass** (`incomplete-timebox`), and that distinction is the rule's whole point — reporting an unbounded collaboration as passing would make it indistinguishable from a governed one. A date that is not `YYYY-MM-DD` (a sprint count, "end of Q3") is treated the same way: recorded, but not comparable. Absent set manifest → `unmeasurable` (`set-manifest-absent`), as above.

**This is the one comparator whose verdict depends on the date it is run.** It takes `--as-of <YYYY-MM-DD>` (default: today) and echoes it as `facts.asOf`, so a verdict can be re-derived. Runs at the same `--as-of` are byte-identical; the golden harness pins the date. Dates are compared **as strings** — `YYYY-MM-DD` sorts chronologically — so neither sibling needs a date library and neither can diverge on locale or time zone. See `../../drift/comparator-execution.md` §Determinism rule 1.

---

## The four types these scripts deliberately do not compute

`acceptance-criteria`, `security-pattern`, `nfr-threshold` and `outcome` are assessed by the engine, not scripted, and that is a design position rather than an unfinished task — each asks a question with no deterministic source today (does the implementation satisfy prose acceptance criteria; does this code realise the declared security strategy; what does the system actually measure under load; did the business result materialise). Scripting a proxy and reporting the proxy's answer as the real one is the failure these scripts exist to avoid. See `../../drift/comparator-execution.md`.

---

## If you edit a comparator

The comparators are governed by golden fixtures on the build side: a set of small workspaces with seeded drift and a committed expected result. A comparator change that alters any expected verdict fails that harness until the expectation is deliberately updated, and the two siblings are diffed against each other byte-for-byte so they cannot drift apart. If you fork these scripts for your own workspace, keep an equivalent fixture — a comparator with no test is a governance check nobody is governing.

---

*Generated by AI-GCE · AIFLC PDLC Family · © Mohammad Maheri · https://github.com/mbmd/AIFLC*
