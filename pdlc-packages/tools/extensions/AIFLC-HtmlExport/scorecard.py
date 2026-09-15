# -*- coding: utf-8 -*-
"""
AIFLC CTO Scorecard - generator
===============================
Renders a single self-contained HTML page from the AI-DFE data surface:
architecture conformance, drift by disposition, amend rate with its cause split,
gate latency, and value realisation against the business case.

WHO IT IS FOR
  A CTO who has installed nothing. The output opens from file:// with no server,
  no CDN and no network, because the moment it needs any of those it stops being
  something you can email to someone.

FIRST PRINCIPLE - this page computes no facts.
  AI-DFE ships COUNTS. This script divides them and shows the division inline, so
  every percentage on the page can be re-derived by hand from the numbers beside it.
  It never reads a workspace file, never re-runs a comparator, and never estimates.

SECOND PRINCIPLE - absent is not zero.
  A metric with no data renders "not measured yet" and says what would make it
  appear. It never renders 0, because a workspace nobody has governed would then
  be indistinguishable from one governed perfectly (INV-L2-021, INV-L2-025).

DEPENDENCIES
  Python 3.8+, standard library only. Deliberately no third-party imports: this has
  to run in a CI job on a clean image without an install step (design item N2).

USAGE
  python scorecard.py --data <dashboard-data.json> --out <scorecard.html>
  python scorecard.py --data-root <dir with REGISTRY.json> --out <scorecard.html>
  python scorecard.py --data <file> --project PRJ-ABC-slug --out <file>
"""

import argparse
import datetime
import html
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TEMPLATE = os.path.join(HERE, "templates", "scorecard.template.html")

# ---------------------------------------------------------------- helpers


def esc(v):
    return html.escape(str(v), quote=True)


def pct(n, d):
    """Percentage, or None when it cannot honestly be computed.

    Returns None rather than 0 for a zero/absent denominator - the caller renders
    that as "not measured yet". A zero denominator means nothing has been counted,
    which is a different statement from a rate of zero.
    """
    if not isinstance(n, (int, float)) or not isinstance(d, (int, float)):
        return None
    if d == 0:
        return None
    return round((n / d) * 100)


def num(v):
    """A genuine 0 survives; None/absent stays None."""
    return v if isinstance(v, (int, float)) else None


def fmt_date(iso):
    if not iso:
        return None
    try:
        return datetime.datetime.fromisoformat(str(iso).replace("Z", "+00:00")).strftime("%d %b %Y")
    except (ValueError, TypeError):
        return str(iso)


def card(value_html, label, definition, source, tone=""):
    """One metric card. `source` is mandatory - an anonymous number is not allowed."""
    return (
        '<div class="card">'
        '<div class="val {tone}">{v}</div>'
        '<div class="lbl">{l}</div>'
        '<div class="def">{d}</div>'
        '<div class="src">{s}</div>'
        "</div>"
    ).format(tone=tone, v=value_html, l=esc(label), d=definition, s=source)


def unmeasured_card(label, definition, why, source):
    return card('<span class="val none">not measured yet</span>', label,
                definition + " <b>" + why + "</b>", source)


def note(text, caution=False):
    return '<div class="note{c}">{t}</div>'.format(c=" caution" if caution else "", t=text)


# ---------------------------------------------------------------- sections


def coverage_banner(cov):
    """Sits above everything because it qualifies everything below it."""
    if not cov:
        return (
            '<div class="banner never"><div class="banner-t">No drift scan has run on this project</div>'
            '<div class="banner-b">Every figure below is therefore either absent or drawn from a partial '
            "record. Until a scan runs, an empty findings table means <b>nothing was checked</b> - it does "
            "not mean nothing is wrong. Run a drift scan before reading this page as a health report.</div></div>"
        )
    fid = cov.get("fidelity") or "unknown"
    measured, total = num(cov.get("measured")), num(cov.get("governedElements"))
    share = pct(measured, total)
    unmeas = num(cov.get("unmeasured")) or 0
    when = fmt_date(cov.get("scannedOn"))

    if fid == "full":
        title = "This scan measured every governed element"
    elif fid == "degraded":
        title = "This scan did not cover the whole design"
    else:
        title = "This scan did not assess its own coverage"

    body = []
    if share is not None:
        body.append("<b>{m} of {t}</b> governed elements were measured ({p}%).".format(
            m=measured, t=total, p=share))
    else:
        body.append("The share of the design that was measured is not recorded.")
    if unmeas:
        body.append(
            "<b>{u}</b> could not be measured. For those elements the absence of a finding is an "
            "absence of <i>measurement</i>, not evidence of correctness.".format(u=unmeas))
    if fid == "unknown":
        body.append("A scan that does not report its own coverage is treated as degraded here, "
                    "never as clean.")
    scripted, llm = num(cov.get("scripted")), num(cov.get("llmAssessed"))
    if scripted is not None and llm is not None:
        body.append(
            "<b>{s}</b> elements were computed by script and <b>{l}</b> assessed by judgement. "
            "The second group is assessed deliberately - acceptance criteria, security patterns, "
            "NFR thresholds and outcomes resist mechanical checking - so a low number there is a "
            "design choice, not a coverage gap.".format(s=scripted, l=llm))
    if when:
        body.append("Scanned <b>{w}</b>{m}.".format(
            w=when, m=" in " + esc(cov["scanMode"]) + " mode" if cov.get("scanMode") else ""))

    return '<div class="banner {f}"><div class="banner-t">{t}</div><div class="banner-b">{b}</div></div>'.format(
        f=esc(fid), t=esc(title), b=" ".join(body))


def headline_cards(gov, po, cov):
    """Architecture conformance, amend rate, gate latency, value realisation."""
    out = []
    dd = (gov or {}).get("driftDispositions") or {}
    domains = dd.get("byDomain") or []

    # --- Architecture conformance rate -------------------------------------
    arch = next((d for d in domains if d.get("domainTag") == "architecture"), None)
    src_drift = "from <code>.governance/drift-register.md</code>"
    if arch:
        den = (arch.get("conform") or 0) + (arch.get("amend") or 0) + (arch.get("waive") or 0)
        p = pct(arch.get("conform"), den)
        if p is None:
            out.append(unmeasured_card(
                "Architecture conformance", "The share of checked architecture elements that matched "
                "the design of record without needing the design or the code to change.",
                "No architecture finding has been resolved yet.", src_drift))
        else:
            tone = "good" if p >= 85 else ("warn" if p >= 60 else "bad")
            out.append(card(
                '{p}%<span class="frac"> ({n}/{d})</span>'.format(p=p, n=arch.get("conform"), d=den),
                "Architecture conformance",
                "The share of checked architecture elements that matched the design of record without "
                "the design or the code having to change. Counts resolved findings only.",
                src_drift, tone))
    else:
        out.append(unmeasured_card(
            "Architecture conformance", "The share of checked architecture elements that matched the "
            "design of record.", "No architecture drift has been resolved yet.", src_drift))

    # --- Amend rate (all domains) ------------------------------------------
    tot = dd.get("totals") or {}
    den = (tot.get("conform") or 0) + (tot.get("amend") or 0) + (tot.get("waive") or 0)
    p = pct(tot.get("amend"), den)
    if p is None:
        out.append(unmeasured_card(
            "Amend rate", "How often reality turned out to be right and the design was changed to match it.",
            "No finding has been resolved yet.", src_drift))
    else:
        out.append(card(
            '{p}%<span class="frac"> ({n}/{d})</span>'.format(p=p, n=tot.get("amend"), d=den),
            "Amend rate",
            "How often the design was changed to match reality rather than the other way round. "
            "Read this together with the cause split below - the headline alone cannot tell you "
            "whether the design was wrong or the world simply moved.",
            src_drift))

    # --- Gate latency -------------------------------------------------------
    med, measured_gates, _queue = gate_stats((gov or {}).get("gateLatency") or [])
    src_gate = "from each package's own stage records"
    if med is None:
        out.append(unmeasured_card(
            "Median gate latency", "Days from work being ready for review to its approval gate closing.",
            "No gate has completed yet.", src_gate))
    else:
        tone = "good" if med <= 2 else ("warn" if med <= 5 else "bad")
        out.append(card(
            '{m}<span class="frac"> days</span>'.format(m=med),
            "Median gate latency",
            "Days from work being ready for review to its approval gate closing, across "
            "{n} completed gate{s}. Governance that is slow gets routed around.".format(
                n=measured_gates, s="" if measured_gates == 1 else "s"),
            src_gate, tone))

    # --- Value realisation --------------------------------------------------
    outcomes = (po or {}).get("outcomes") or []
    src_out = "from the product backlog's epic records"
    measured_out = [o for o in outcomes if o.get("measuredOutcome")]
    if not outcomes:
        out.append(unmeasured_card(
            "Value realisation", "The share of epics whose expected outcome has actually been checked "
            "against what happened.", "No epic carries an outcome hypothesis yet.", src_out))
    elif not measured_out:
        out.append(unmeasured_card(
            "Value realisation",
            "The share of epics whose expected outcome has actually been checked against what happened. "
            "{n} epic{s} carr{y} a hypothesis.".format(
                n=len(outcomes), s="" if len(outcomes) == 1 else "s",
                y="ies" if len(outcomes) == 1 else "y"),
            "None has reached the point where its result could be observed.", src_out))
    else:
        p = pct(len(measured_out), len(outcomes))
        out.append(card(
            '{p}%<span class="frac"> ({n}/{d})</span>'.format(p=p, n=len(measured_out), d=len(outcomes)),
            "Outcomes measured",
            "The share of epics whose expected outcome has been checked against what actually happened. "
            "This measures honesty about results, not success - a disproved hypothesis still counts.",
            src_out))
    return "\n".join(out)


def gate_stats(entries):
    days = []
    queue = 0
    for e in entries:
        if not e.get("approvedOn"):
            queue += 1
            continue
        if not e.get("draftedOn"):
            continue
        try:
            a = datetime.datetime.fromisoformat(str(e["approvedOn"]).replace("Z", "+00:00"))
            d = datetime.datetime.fromisoformat(str(e["draftedOn"]).replace("Z", "+00:00"))
            days.append((a - d).total_seconds() / 86400.0)
        except (ValueError, TypeError):
            continue
    if not days:
        return None, 0, queue
    days.sort()
    n = len(days)
    med = days[n // 2] if n % 2 else (days[n // 2 - 1] + days[n // 2]) / 2
    return round(med, 1), n, queue


def disposition_table(gov):
    dd = (gov or {}).get("driftDispositions") or {}
    domains = dd.get("byDomain") or []
    if not domains:
        return note("<b>Not measured yet.</b> The drift register holds no resolved findings, so there "
                    "are no dispositions to report. This is the expected state before the first "
                    "governance pass - it is not a score of zero.")
    rows = ['<table><thead><tr><th>Domain</th><th>Conform</th><th>Amend</th><th>Waive</th><th>Retire</th></tr></thead><tbody>']
    for d in domains:
        rows.append(
            "<tr><td>{dom}</td><td>{c}</td><td>{a}</td><td>{w}</td><td>{r}</td></tr>".format(
                dom=esc(d.get("domainTag", "?")),
                c=num(d.get("conform")) if num(d.get("conform")) is not None else "-",
                a=num(d.get("amend")) if num(d.get("amend")) is not None else "-",
                w=num(d.get("waive")) if num(d.get("waive")) is not None else "-",
                r=num(d.get("retire")) if num(d.get("retire")) is not None else "-"))
    t = dd.get("totals")
    if t:
        rows.append(
            '<tr class="total"><td>all domains</td><td>{c}</td><td>{a}</td><td>{w}</td><td>{r}</td></tr>'.format(
                c=num(t.get("conform")), a=num(t.get("amend")),
                w=num(t.get("waive")),
                r=num(t.get("retire")) if num(t.get("retire")) is not None else "-"))
    rows.append("</tbody></table>")
    rows.append('<div class="src">Source: <code>.governance/drift-register.md</code>, '
                "closed and waived entries only. Open findings are not counted here because they "
                "have no disposition yet.</div>")
    return "\n".join(rows)


def amend_table(gov):
    dd = (gov or {}).get("driftDispositions") or {}
    domains = dd.get("byDomain") or []
    if not domains:
        return note("<b>Not measured yet.</b> No finding has been resolved, so there is no amend rate "
                    "to split.")
    rows = ['<table><thead><tr><th>Domain</th><th>Amend rate</th><th>design wrong</th>'
            "<th>world moved</th><th>req. changed</th><th>median days</th></tr></thead><tbody>"]
    for d in domains:
        den = (d.get("conform") or 0) + (d.get("amend") or 0) + (d.get("waive") or 0)
        p = pct(d.get("amend"), den)
        c = d.get("amendByCause") or {}
        med = d.get("medianTimeToAmendDays")
        rows.append(
            "<tr><td>{dom}</td><td>{p}</td><td class=\"key\">{dw}</td><td>{wm}</td><td>{rc}</td><td>{m}</td></tr>".format(
                dom=esc(d.get("domainTag", "?")),
                p=('{0}%<span class="frac"> ({1}/{2})</span>'.format(p, d.get("amend"), den)
                   if p is not None else "<i>not measured yet</i>"),
                dw=num(c.get("designWrong")) if num(c.get("designWrong")) is not None else "-",
                wm=num(c.get("worldMoved")) if num(c.get("worldMoved")) is not None else "-",
                rc=num(c.get("requirementChanged")) if num(c.get("requirementChanged")) is not None else "-",
                m=med if isinstance(med, (int, float)) else "-"))
    rows.append("</tbody></table>")
    rows.append(note(
        "<b>Only the <span class=\"key\">design wrong</span> column speaks to whether designing up "
        "front was worth it.</b> An amend because the world moved, or because the requirement itself "
        "changed, is the process working as intended - the design was updated when reality gave it new "
        "information. Reading the headline amend rate as a failure rate would count those as mistakes "
        "and make the metric argue against the very practice it exists to test."))
    rows.append('<div class="src">Source: <code>.governance/drift-register.md</code>; the cause tag and '
                "elapsed time are recorded on each amend at the moment it is dispositioned.</div>")
    return "\n".join(rows)


def gate_block(gov):
    entries = (gov or {}).get("gateLatency") or []
    med, measured, queue = gate_stats(entries)
    policy = (gov or {}).get("gatePolicy") or "full"
    if med is None and not entries:
        return note("<b>Not measured yet.</b> No approval gate has completed. Latency is measured from "
                    "the moment a stage is ready for review to the moment its gate is approved.")
    parts = ['<div class="cards">']
    parts.append(card(
        '{m}<span class="frac"> days</span>'.format(m=med) if med is not None
        else '<span class="val none">not measured yet</span>',
        "Median time to approve",
        "Across {n} completed gate{s}.".format(n=measured, s="" if measured == 1 else "s"),
        "from each package's stage records"))
    parts.append(card(str(queue), "Gates awaiting approval",
                      "Work that is ready but not yet through its gate. A number that climbs is the "
                      "earliest sign governance has become the bottleneck.",
                      "from each package's stage records"))
    if policy == "risk-tiered":
        dr = (gov or {}).get("digestRatio")
        parts.append(card(
            "{0}%".format(round(dr * 100)) if isinstance(dr, (int, float))
            else '<span class="val none">not measured yet</span>',
            "Approved by policy",
            "The share of gates closed by the risk-tiered policy rather than by a person reading them. "
            "This is the dial that trades review load against scrutiny.",
            "derived from the same gate records"))
    parts.append("</div>")
    if policy != "risk-tiered":
        parts.append(note(
            "Gate policy on this project is <b>{p}</b>, so every gate is approved by a person. The "
            "share approved by policy is not shown because under this policy it is always zero by "
            "definition - it is not a number that can move.".format(p=esc(policy))))
    pend = (gov or {}).get("pendingDigests") or []
    if pend:
        parts.append(note(
            "<b>{n}</b> gate{s} approved by policy {is_} still inside the challenge window and can be "
            "objected to.".format(n=len(pend), s="" if len(pend) == 1 else "s",
                                  is_="is" if len(pend) == 1 else "are")))
    return "\n".join(parts)


def outcomes_block(po):
    outcomes = (po or {}).get("outcomes") or []
    if not outcomes:
        return note("<b>Not measured yet.</b> No epic carries an outcome hypothesis. The business case "
                    "cannot be checked against results until each epic records what it expected to "
                    "achieve and how that would be validated.")
    rows = ['<table><thead><tr><th>Epic</th><th>Expected</th><th>Observed</th><th>Measured</th></tr></thead><tbody>']
    for o in outcomes:
        observed = o.get("measuredOutcome")
        rows.append(
            "<tr><td>{e}</td><td>{x}</td><td>{o}</td><td>{w}</td></tr>".format(
                e=esc(o.get("epicId", "?")),
                x=esc(o.get("expectedOutcome") or o.get("successCriterion") or "-"),
                o=esc(observed) if observed else "<i>not yet observable</i>",
                w=esc(fmt_date(o.get("measuredAt")) or "-")))
    rows.append("</tbody></table>")
    unmeasured = [o for o in outcomes if not o.get("measuredOutcome")]
    if unmeasured:
        rows.append(note(
            "<b>{n} of {t}</b> epic{s} have not reached the point where the result can be observed. "
            "They are pending, not failing - an outcome recorded as unknown is the honest state until "
            "the work has been live long enough to tell.".format(
                n=len(unmeasured), t=len(outcomes), s="" if len(outcomes) == 1 else "s")))
    rows.append('<div class="src">Source: the product backlog\'s epic records; each hypothesis is set '
                "when the epic is written and the observed result is filled in on re-entry, not "
                "retrospectively.</div>")
    return "\n".join(rows)


def footer_notes(cov, gov):
    n = []
    if not cov:
        n.append("<p><b>This project has never been scanned for drift.</b> Treat every governance "
                 "figure above as provisional.</p>")
    elif (cov.get("unmeasured") or 0) > 0:
        n.append("<p><b>{u} governed element{s} could not be measured in the last scan.</b> The "
                 "conformance and drift figures above describe only what was measured.</p>".format(
                     u=cov["unmeasured"], s="" if cov["unmeasured"] == 1 else "s"))
    if not (gov or {}).get("setHealth"):
        n.append("<p>This is a single-workspace project, so the cross-team figures (guardrail "
                 "freshness, seeded-rule survival, promotion yield) do not apply and are omitted "
                 "rather than shown as zero.</p>")
    n.append("<p>Percentages on this page are computed from the counts printed beside them, so every "
             "figure can be re-derived by hand. No number here is benchmarked against any other "
             "organisation, because no such benchmark exists that would survive scrutiny.</p>")
    return "\n".join(n)


# ---------------------------------------------------------------- driver


def resolve_payload(args):
    """Return the dashboard payload dict, from an explicit file or via REGISTRY.json."""
    path = args.data
    if not path and args.data_root:
        reg_path = os.path.join(args.data_root, "REGISTRY.json")
        if not os.path.isfile(reg_path):
            sys.exit("No REGISTRY.json in {0} - run the AI-DFE aggregation first.".format(args.data_root))
        with open(reg_path, encoding="utf-8") as fh:
            reg = json.load(fh)
        entry = (reg.get("files") or {}).get("dashboard-data.json")
        if not entry:
            sys.exit("REGISTRY.json has no dashboard-data.json entry - the data surface is not "
                     "populated yet.")
        path = os.path.join(args.data_root, os.path.basename(entry.get("path", "dashboard-data.json")))
    if not path or not os.path.isfile(path):
        sys.exit("Data file not found: {0}".format(path))
    with open(path, encoding="utf-8") as fh:
        doc = json.load(fh)
    return doc.get("data", doc), path


def main():
    ap = argparse.ArgumentParser(description="Generate the AIFLC CTO scorecard (self-contained HTML).")
    ap.add_argument("--data", help="path to dashboard-data.json")
    ap.add_argument("--data-root", help="directory holding REGISTRY.json")
    ap.add_argument("--project", help="project id; defaults to the first active project")
    ap.add_argument("--out", required=True, help="output .html path")
    args = ap.parse_args()

    data, src_path = resolve_payload(args)
    projects = data.get("projects") or []
    if not projects:
        sys.exit("No projects in the data surface - nothing to report on.")

    if args.project:
        proj = next((p for p in projects if p.get("id") == args.project), None)
        if not proj:
            sys.exit("No project with id {0}. Available: {1}".format(
                args.project, ", ".join(p.get("id", "?") for p in projects)))
    else:
        proj = next((p for p in projects if p.get("status") == "active"), projects[0])

    gov = proj.get("governance") or {}
    po = proj.get("po") or {}
    cov = gov.get("coverage")

    with open(TEMPLATE, encoding="utf-8") as fh:
        tpl = fh.read()

    generated = fmt_date(data.get("generated")) or datetime.date.today().strftime("%d %b %Y")
    out_html = (tpl
                .replace("{{PROJECT_NAME}}", esc(proj.get("name") or proj.get("id") or "Project"))
                .replace("{{GENERATED}}", esc(generated))
                .replace("{{COVERAGE_BANNER}}", coverage_banner(cov))
                .replace("{{HEADLINE_CARDS}}", headline_cards(gov, po, cov))
                .replace("{{DISPOSITION_TABLE}}", disposition_table(gov))
                .replace("{{AMEND_TABLE}}", amend_table(gov))
                .replace("{{GATE_BLOCK}}", gate_block(gov))
                .replace("{{OUTCOMES_BLOCK}}", outcomes_block(po))
                .replace("{{FOOTER_NOTES}}", footer_notes(cov, gov)))

    out_dir = os.path.dirname(os.path.abspath(args.out))
    if out_dir and not os.path.isdir(out_dir):
        os.makedirs(out_dir)
    with open(args.out, "w", encoding="utf-8") as fh:
        fh.write(out_html)

    print("Scorecard written: {0}".format(args.out))
    print("  project: {0}".format(proj.get("name") or proj.get("id")))
    print("  source:  {0}".format(src_path))
    if not cov:
        print("  NOTE: no drift scan on record - the page says so rather than showing zeros.")


if __name__ == "__main__":
    main()
