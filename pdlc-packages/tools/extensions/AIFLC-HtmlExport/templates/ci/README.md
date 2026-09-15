<!-- Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE. -->
# Publishing the control plane in CI

These are **templates you copy into your own project**, not workflows that run here. Each one builds the static control plane — the browsable workspace shadow and the CTO scorecard — and publishes it as plain files.

> **Why templates rather than active workflows.** A workflow shipped live in this repository would run against a data surface this repository does not have, and fail on every push. Copy the one that matches your platform into your own project, where the data surface exists.

## The rule these templates exist to keep

**No server is required for any gate to pass.** The control plane is a static site. It is generated from files already in your repository, published as more files, and read in a browser. Nothing in the method depends on it being up: if the site is stale, missing, or never built at all, every gate still works exactly the same way, because the design of record lives in the repository and the comparators run in CI.

This matters more than it sounds. A governance dashboard that becomes load-bearing turns into an outage that blocks delivery. This one cannot, by construction.

## What you get

| Artifact | Built by | What it is |
|---|---|---|
| Workspace shadow | `publish.py` | Every Markdown artifact rendered as a browsable, cross-linked site with diagrams intact |
| CTO scorecard | `scorecard.py` | One self-contained page: conformance, drift by disposition, amend rate with its cause split, gate latency, value realisation |

The scorecard is a single HTML file with no external references at all — no CDN, no fetch, no fonts. It opens from `file://` on a machine with nothing installed, so it can simply be emailed to someone who has not adopted any of this.

## Pick your platform

| Platform | Template | Hosting |
|---|---|---|
| GitHub | `github-pages.yml.template` | GitHub Pages, or upload the artifact anywhere |
| GitLab | `gitlab-ci.yml.template` | GitLab Pages |
| Anything else | either template's build steps | Copy the output directory to an internal bucket, a web server, or a shared drive |

The build half is identical everywhere: run two Python scripts against your data surface. Only the publish half differs, and the last row is not a lesser option — copying a directory to an internal bucket is the right answer for most organisations, and needs no platform features at all.

## Prerequisites

1. **Python 3.8+.** `scorecard.py` uses the standard library only. `publish.py` needs `markdown` (and optionally `PyYAML`).
2. **A populated data surface.** The scorecard reads the aggregated dashboard data your data-fabric pass produces. Without it the page still builds — and says plainly that nothing has been measured, rather than showing zeros.

## What the page does when there is no data

It says so. Every figure has two distinct empty states, and they are never collapsed:

- **"not measured yet"** — nothing has produced this figure. The page names what would make it appear.
- **`0`** — it *was* measured, and the answer is zero.

A dashboard that renders both as `0` lets a project nobody has governed look identical to one governed perfectly. That is the failure these templates, and the scorecard itself, are built to avoid.

## Scheduling

Both templates run on push and on a weekly schedule. The schedule matters: a scorecard's credibility rests on its date, and a page that silently stopped updating three months ago is worse than no page, because it still looks current. Every figure on the generated page carries the date of the record it came from for exactly this reason.
