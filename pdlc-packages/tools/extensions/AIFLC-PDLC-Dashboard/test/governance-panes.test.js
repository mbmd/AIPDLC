// Harness for the governance panes.
// Stubs just enough DOM to run renderGovernance() headlessly.
const fs = require('fs');
const path = process.argv[2];
const src = fs.readFileSync(path, 'utf8');

// Extract only the governance block so we don't need the whole dashboard's globals.
const start = src.indexOf('// === GOVERNANCE TAB');
const end = src.indexOf('function renderStatsRight() {');
if (start < 0 || end < 0) { console.error('FAIL: governance block not found'); process.exit(1); }
const block = src.slice(start, end);

let out = '';
const document = { getElementById: () => ({ set innerHTML(v) { out = v; }, get innerHTML() { return out; } }) };
let selectedProject = null;

const fn = new Function('document', 'getSel', block + '; return renderGovernance;');
// rebind selectedProject through a getter the block can see
const wrapped = new Function('document', 'selectedProjectRef',
  'var selectedProject = selectedProjectRef;' + block + '; return renderGovernance;');

function run(project) {
  out = '';
  const render = wrapped(document, project);
  render();
  return out;
}

let pass = 0, fail = 0;
function check(name, cond, detail) {
  if (cond) { pass++; console.log('  PASS  ' + name); }
  else { fail++; console.log('  FAIL  ' + name + (detail ? ' :: ' + detail : '')); }
}

// ---------- Fixture 1: full data, every field present ----------
const full = {
  id: 'p1', name: 'Full',
  governance: {
    gatePolicy: 'risk-tiered',
    gateLatency: [
      { package: 'AI-PILC', stage: 'Intake', gateTier: 'standard', draftedOn: '2026-01-01T00:00:00Z', approvedOn: '2026-01-03T00:00:00Z', approvedBy: 'maheri' },
      { package: 'AI-ADLC', stage: 'Define', gateTier: 'high', draftedOn: '2026-01-05T00:00:00Z', approvedOn: '2026-01-11T00:00:00Z', approvedBy: 'policy' },
      { package: 'AI-UXD', stage: 'Flows', gateTier: 'low', draftedOn: '2026-01-06T00:00:00Z', approvedOn: null, approvedBy: null }
    ],
    digestRatio: 0.5,
    pendingDigests: [{ package: 'AI-ADLC' }],
    driftDisposition: {
      byDomain: [
        { domainTag: 'architecture', conform: 10, amend: 4, waive: 1, retire: 0, amendByCause: { designWrong: 1, worldMoved: 2, requirementChanged: 1 }, medianTimeToAmendDays: 3.5 },
        { domainTag: 'product', conform: 6, amend: 0, waive: 0, retire: 0, amendByCause: { designWrong: 0, worldMoved: 0, requirementChanged: 0 }, medianTimeToAmendDays: null }
      ],
      totals: { conform: 16, amend: 4, waive: 1, retire: 0 }
    },
    setHealth: {
      guardrailFreshness: { current: 4, measured: 5, unmeasured: 1 },
      seededSectionsPresentActive: { presentActive: 9, measured: 10, missing: 1, deprecated: 0, unmeasured: 2 },
      lessonsPromotedOverHarvested: { promoted: 3, harvested: 12, declined: 4, candidate: 2, unmeasured: 0 }
    },
    coverage: { governedElements: 22, measured: 18, unmeasured: 4, scripted: 14, llmAssessed: 4, fidelity: 'degraded', findingsHard: 2, findingsAdvisory: 5, scanMode: 'standard', baselineVersion: 'v3', scannedOn: '2026-09-08T00:00:00Z' }
  }
};

console.log('\nFixture 1 - full data');
const h1 = run(full);
check('all four pane titles render',
  ['Drift by disposition', 'Amend rate', 'Gate latency', 'Set health'].every(t => h1.includes(t)));
check('coverage banner shows measured share', h1.includes('82% of the baseline'), 'expected round(18/22)=82');
check('coverage flags the 4 unmeasured', h1.includes('<b>4</b> unmeasured'));
check('degraded fidelity class applied', h1.includes('gov-fid-degraded'));
check('amend rate computed per domain', h1.includes('27%'), 'expected round(4/15)=27');
check('a genuine zero renders as 0, not as unmeasured',
  h1.includes('>0<') && !/product[\s\S]{0,400}not measured yet/.test(h1));
check('median of [2,6] days is 4', h1.includes('>4<'));
check('the unapproved gate is excluded from the median', !h1.includes('>2.7<'));
check('queue counts the unapproved gate', /gates awaiting approval/.test(h1) && h1.includes('>1<'));
check('digest ratio shown under risk-tiered', h1.includes('50%') && h1.includes('approved by policy'));
check('set health percentages', h1.includes('80%') && h1.includes('90%') && h1.includes('25%'));
check('unmeasured members disclosed', h1.includes('1 excluded, unmeasurable'));
check('every pane names a source', (h1.match(/gov-source/g) || []).length === 4);

// ---------- Fixture 2: governance absent entirely ----------
console.log('\nFixture 2 - no governance at all');
const h2 = run({ id: 'p2', name: 'None', governance: null });
check('renders not-measured, not a zero dashboard', h2.includes('not measured yet'));
check('no stray 0% appears', !h2.includes('0%'));

// ---------- Fixture 3: partial - scanned nothing vs never scanned ----------
console.log('\nFixture 3 - governance present, everything unmeasured');
const h3 = run({ id: 'p3', name: 'Partial', governance: {
  gatePolicy: 'full', gateLatency: [], digestRatio: null, pendingDigests: [],
  driftDisposition: null, setHealth: null, coverage: null } });
check('four unmeasured blocks, one per pane', (h3.match(/not measured yet/g) || []).length >= 4);
check('single-workspace set health explains itself', h3.includes('not a set'));
check('no digest ratio under full policy', !h3.includes('approved by policy (digest)'));
check('no gates yet says so, rather than explaining a ratio it is not showing', h3.includes('No gate has completed yet'));
check('never emits a bare 0%', !h3.includes('>0%<'));

// ---------- Fixture 5: full policy WITH completed gates ----------
// This is where the "why is there no digest ratio" explanation actually has to appear:
// the pane is showing gate metrics, so its absence needs accounting for.
console.log('\nFixture 5 - full policy, gates completed');
const h5 = run({ id: 'p5', name: 'FullPolicy', governance: {
  gatePolicy: 'full',
  gateLatency: [{ package: 'AI-PILC', stage: 'Intake', gateTier: 'standard', draftedOn: '2026-01-01T00:00:00Z', approvedOn: '2026-01-02T00:00:00Z', approvedBy: 'maheri' }],
  digestRatio: 0, pendingDigests: [], driftDisposition: null, setHealth: null, coverage: null } });
check('digest metric is absent under full policy', !h5.includes('approved by policy (digest)'));
check('and its absence is explained', h5.includes('always 0 by definition'));
check('gate metrics still render', h5.includes('median days to approve') && h5.includes('>1<'));

// ---------- Fixture 4: measured zero must NOT read as unmeasured ----------
console.log('\nFixture 4 - measured, and the answer is genuinely zero');
const h4 = run({ id: 'p4', name: 'Zero', governance: {
  gatePolicy: 'risk-tiered', gateLatency: [], digestRatio: null, pendingDigests: [],
  driftDisposition: { byDomain: [{ domainTag: 'data', conform: 0, amend: 0, waive: 0, retire: 0, amendByCause: { designWrong: 0, worldMoved: 0, requirementChanged: 0 }, medianTimeToAmendDays: null }], totals: { conform: 0, amend: 0, waive: 0, retire: 0 } },
  setHealth: null,
  coverage: { governedElements: 0, measured: 0, unmeasured: 0, scripted: 0, llmAssessed: 0, fidelity: 'full', findingsHard: 0, findingsAdvisory: 0, scanMode: 'quick', baselineVersion: 'v1', scannedOn: '2026-09-08T00:00:00Z' } } });
check('zero-element baseline does not divide by zero', h4.includes('an unknown share of the baseline'));
check('a measured zero row still renders its zeros', h4.includes('gov-domain'));
check('amend rate with zero denominator says not measured', /not measured yet/.test(h4));

console.log('\n' + pass + ' passed, ' + fail + ' failed');
process.exit(fail ? 1 : 0);
