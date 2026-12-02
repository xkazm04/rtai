// Recorded states (enemy_register.json) merged with what the register computes, and every rule the
// pipeline enforces. evaluate() is pure: lint calls it without evidence (table stages only),
// register.mjs with it (every computed stage).
import { compute, EVIDENCE, HAND, TABLE } from './stages.mjs';
import { spawnSets } from './spawn.mjs';

export const STAGE_IDS = ['data', 'behaviour', 'sheets', 'facings', 'hit_react', 'deaths_by_type', 'fatality', 'audio',
  'silhouette', 'dots', 'tells', 'ttk_band', 'react_matrix', 'feet_scale'];
export const judgeOf = (id) => (TABLE[id] ? 'table' : EVIDENCE[id] ? 'evidence' : HAND.includes(id) ? 'hand' : null);
export const keyOf = (kind, stage) => `${kind}/${stage}`;

/** wk03 CB-08 (call C2 B): a `decided` stage cites a dated decision line, `[YYYY-MM-DD] ...` or
 *  `docs/decisions.md:<line>`, in its `decision` field. */
export const DECISION_CITE = /^(\[\d{4}-\d{2}-\d{2}\] \S|docs\/decisions\.md:\d+)/;
const HELD = ['waived', 'decided'];

/** One cell: {recorded, computed, effective, detail, evidence, issue?, stale?}. A `decided` stage is a
 *  fail the owner chose to keep (a dated decision line), not debt: it is never counted as a waiver. */
export function cell(kind, status, rec, got) {
  const out = { recorded: rec.state, computed: got?.state ?? null, detail: got?.detail ?? rec.note ?? '',
    reason: rec.reason ?? '', evidence: rec.evidence ?? got?.evidence ?? '', decision: rec.decision ?? '' };
  out.effective = got ? (got.state === 'fail' && HELD.includes(rec.state) ? rec.state : got.state) : rec.state;
  if (rec.state === 'waived' && !rec.reason) out.issue = 'waived without a reason';
  if (rec.state === 'decided' && !DECISION_CITE.test(rec.decision ?? '')) out.issue = 'decided without a dated decision line';
  if (got?.state === 'fail' && rec.state === 'pass') out.issue = `recorded pass, computed fail: ${got.detail}`;
  if (got?.state === 'pass' && rec.state === 'fail') {
    // a kind still in the pipeline may be ahead of its record: a note, so --sync can catch it up
    out[status === 'deployed' ? 'issue' : 'stale'] = `recorded fail, computed pass (${got.detail}): record pass`;
  }
  if (got?.state === 'pass' && HELD.includes(rec.state)) out.stale = `${rec.state === 'waived' ? 'waiver' : 'decided stage'} no longer needed (${got.detail}): record pass`;
  if (!got && rec.state === 'pass' && judgeOf(rec.stage) === 'hand' && !rec.evidence) out.issue = 'hand pass without evidence';
  if (status === 'deployed' && out.effective === 'fail' && !out.issue) out.issue = `deployed with an unwaived fail: ${out.detail}`;
  return out;
}

function checkStages(register, issues) {
  const ids = register.stages.map((s) => s.id);
  if (ids.join() !== STAGE_IDS.join()) issues.push(`stages must be, in order: ${STAGE_IDS.join(', ')} (got ${ids.join(', ')})`);
  for (const s of register.stages) {
    if (s.judge !== judgeOf(s.id)) issues.push(`stage ${s.id}: judge "${s.judge}", the tool computes it as "${judgeOf(s.id)}"`);
  }
}

/** squad.signature (the old schema enum of kind lists, R4): every '+'-joined id is a kind. */
export function signatureIssues(squad, ids) {
  const value = squad?.signature ?? 'none';
  if (value === 'none' || value === 'all') return [];
  return value.split('+').filter((k) => !ids.includes(k)).map((k) => `enemies.json squad.signature names ${k}, not a kind`);
}

function spawnIssues(register, inp, rows, issues) {
  const sets = spawnSets(register.spawners ?? [], inp.table, inp.enemies);
  for (const s of sets) {
    if (s.error || !s.kinds.length) issues.push(`spawner ${s.id}: ${s.error ?? `${s.table} ${s.path ?? s.rule} resolves no kinds`}`);
    for (const kind of s.kinds) {
      const row = rows.find((r) => r.kind === kind);
      if (!row) issues.push(`spawner ${s.id} spawns ${kind}, which has no register row`);
      else if (row.status !== 'deployed') issues.push(`spawner ${s.id} spawns ${kind}, which is ${row.status}: only deployed kinds may be spawned`);
      else if (row.failing.length) issues.push(`spawner ${s.id} spawns ${kind}, which fails ${row.failing.length} check(s) above`);
    }
  }
  return sets;
}

/** The waiver ratchet: a waived key not in the baseline is new (needs --accept-waiver). */
export function ratchet(waived, baseline) {
  const base = new Set(baseline?.waivers ?? []);
  return {
    added: waived.filter((k) => !base.has(k)),
    removed: [...base].filter((k) => !waived.includes(k)),
  };
}

export function evaluate(inp, evidence = null, baseline = null) {
  const { register } = inp;
  const issues = [];
  const notes = [];
  checkStages(register, issues);
  const ids = inp.enemies.map((r) => r.id);
  for (const id of ids) if (!register.kinds.some((k) => k.id === id)) issues.push(`${id}: enemies.json kind with no register row`);
  for (const k of register.kinds) if (!ids.includes(k.id)) issues.push(`${k.id}: register row with no enemies.json kind`);
  issues.push(...signatureIssues(inp.table('enemies')?.squad, ids));
  const rows = register.kinds.map((k) => {
    const stages = {};
    const failing = [];
    for (const id of STAGE_IDS) {
      const rec = { ...(k.stages?.[id] ?? { state: 'fail', reason: 'not recorded' }), stage: id };
      const c = cell(k.id, k.status, rec, compute(id, k.id, k, inp, evidence));
      stages[id] = c;
      if (c.issue) failing.push(`${id}: ${c.issue}`);
      if (c.stale) notes.push(`${keyOf(k.id, id)}: ${c.stale}`);
    }
    return { kind: k.id, status: k.status, stages, failing };
  });
  for (const r of rows) for (const f of r.failing) issues.push(`${r.kind} ${f}`);
  const sets = spawnIssues(register, inp, rows, issues);
  const waived = rows.flatMap((r) => STAGE_IDS.filter((s) => r.stages[s].recorded === 'waived').map((s) => keyOf(r.kind, s)));
  const { added, removed } = ratchet(waived, baseline);
  for (const k of added) issues.push(`${k}: new waiver (the count may only shrink): fix it, or node tools/enemy/register.mjs --accept-waiver="<why>"`);
  if (removed.length) notes.push(`tighten: ${removed.length} waiver(s) gone (${removed.join(', ')}): run node tools/enemy/register.mjs --update`);
  const decided = rows.flatMap((r) => STAGE_IDS.filter((s) => r.stages[s].recorded === 'decided').map((s) => keyOf(r.kind, s)));
  return { rows, sets, waived, decided, issues, notes };
}
