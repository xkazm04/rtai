import assert from 'node:assert/strict';
import test from 'node:test';
import { inputs, register } from './view_fixture.test.mjs';
import { cell, evaluate, ratchet, signatureIssues, STAGE_IDS } from './merge.mjs';

const got = (state, detail = 'd') => ({ state, detail, evidence: 'e' });

test('cell: a recorded pass the tool computes as fail is a contradiction', () => {
  assert.match(cell('k', 'deployed', { state: 'pass', stage: 'data' }, got('fail', 'gone')).issue, /recorded pass, computed fail: gone/);
});

test('cell: a recorded fail that now passes must be recorded pass', () => {
  assert.match(cell('k', 'deployed', { state: 'fail', stage: 'data' }, got('pass')).issue, /record pass/);
  const ahead = cell('k', 'in_pipeline', { state: 'fail', stage: 'data' }, got('pass'));
  assert.equal(ahead.issue, undefined, 'a kind in the pipeline may be ahead of its record');
  assert.match(ahead.stale, /record pass/);
});

test('cell: a waiver on a computed fail is waived; on a computed pass it is stale, not an issue', () => {
  const waived = cell('k', 'deployed', { reason: 'n35 baseline: x', state: 'waived', stage: 'data' }, got('fail'));
  assert.equal(waived.effective, 'waived');
  assert.equal(waived.issue, undefined);
  const stale = cell('k', 'deployed', { reason: 'r', state: 'waived', stage: 'data' }, got('pass'));
  assert.equal(stale.effective, 'pass');
  assert.equal(stale.issue, undefined);
  assert.match(stale.stale, /waiver no longer needed/);
});

test('cell: a deployed kind cannot carry an unwaived fail; an in_pipeline kind can', () => {
  assert.match(cell('k', 'deployed', { state: 'fail', stage: 'facings' }, null).issue, /deployed with an unwaived fail/);
  assert.equal(cell('k', 'in_pipeline', { state: 'fail', stage: 'facings' }, null).issue, undefined);
});

test('cell: a waiver needs a reason and a hand pass needs evidence', () => {
  assert.equal(cell('k', 'deployed', { state: 'waived', stage: 'facings' }, null).issue, 'waived without a reason');
  assert.equal(cell('k', 'deployed', { state: 'pass', stage: 'facings' }, null).issue, 'hand pass without evidence');
  assert.equal(cell('k', 'deployed', { evidence: 'a.md', state: 'pass', stage: 'facings' }, null).issue, undefined);
});

test('ratchet: a waived key not in the baseline is new; a baseline key no longer waived tightens', () => {
  assert.deepEqual(ratchet(['a/x', 'b/y'], { waivers: ['a/x', 'c/z'] }), { added: ['b/y'], removed: ['c/z'] });
  assert.deepEqual(ratchet(['a/x'], null), { added: ['a/x'], removed: [] });
});

test('squad.signature lists only kinds (the old schema enum, one list of kinds)', () => {
  assert.deepEqual(signatureIssues({ signature: 'all' }, ['a']), []);
  assert.deepEqual(signatureIssues({ signature: 'a+b' }, ['a']), ['enemies.json squad.signature names b, not a kind']);
  assert.deepEqual(signatureIssues(undefined, []), []);
});

test('evaluate: the fixture world is clean', () => {
  const r = evaluate(inputs(), null, { waivers: [] });
  assert.deepEqual(r.issues, []);
  assert.deepEqual(r.sets.map((s) => [s.id, s.kinds]), [['g', ['bot', 'cop']]]);
});

test('evaluate: an in_pipeline kind a wave can spawn is an issue; excluded it is not', () => {
  const reg = register();
  reg.kinds[1].status = 'in_pipeline';
  const r = evaluate(inputs({ register: reg }), null, { waivers: [] });
  assert.deepEqual(r.issues, ['spawner g spawns bot, which is in_pipeline: only deployed kinds may be spawned']);
  const tables = { gauntlet: { roster_exclude: ['bot'], tier_map: {}, tier_unlock_wave: [1, 3] } };
  assert.deepEqual(evaluate(inputs({ register: reg, tables }), null, { waivers: [] }).issues, []);
});

test('evaluate: every enemies.json kind needs a row and every row a kind', () => {
  const reg = register({ kinds: [register().kinds[0], { ...register().kinds[0], id: 'old' }] });
  const r = evaluate(inputs({ register: reg }), null, { waivers: [] });
  assert.ok(r.issues.includes('bot: enemies.json kind with no register row'));
  assert.ok(r.issues.includes('old: register row with no enemies.json kind'));
  assert.ok(r.issues.includes('spawner g spawns bot, which has no register row'));
});

test('evaluate: a new waiver fails until accepted; a dropped one is a tighten note', () => {
  const reg = register();
  reg.kinds[0].stages.facings = { reason: 'n35 baseline: x', state: 'waived' };
  const fresh = evaluate(inputs({ register: reg }), null, { waivers: [] });
  assert.deepEqual(fresh.issues, ['cop/facings: new waiver (the count may only shrink): fix it, or node tools/enemy/register.mjs --accept-waiver="<why>"']);
  assert.deepEqual(evaluate(inputs({ register: reg }), null, { waivers: ['cop/facings'] }).issues, []);
  const gone = evaluate(inputs(), null, { waivers: ['cop/facings'] });
  assert.deepEqual(gone.issues, []);
  assert.match(gone.notes[0], /^tighten: 1 waiver\(s\) gone \(cop\/facings\)/);
});

test('evaluate: a deployed kind failing a table stage blocks its spawner', () => {
  const inp = inputs();
  delete inp.enemies[0].signature;
  const r = evaluate(inp, null, { waivers: [] });
  assert.deepEqual(r.issues, [
    'cop behaviour: recorded pass, computed fail: no movement signature (enemies.json `signature`)',
    'spawner g spawns cop, which fails 1 check(s) above',
  ]);
});

test('evaluate: the stage list is fixed and each stage is judged where the tool judges it', () => {
  const reg = register();
  reg.stages[0].judge = 'hand';
  const r = evaluate(inputs({ register: reg }), null, { waivers: [] });
  assert.deepEqual(r.issues, ['stage data: judge "hand", the tool computes it as "table"']);
  assert.equal(STAGE_IDS.length, 14);
});

test('evaluate: a spawner path that resolves nothing is path rot', () => {
  const reg = register({ spawners: [{ id: 'p', path: 'waves[].groups[].archetype', table: 'gauntlet' }] });
  assert.deepEqual(evaluate(inputs({ register: reg }), null, { waivers: [] }).issues, ['spawner p: gauntlet waves[].groups[].archetype resolves no kinds']);
});

test('cell: a decided stage (wk03 CB-08) holds a computed fail only with a dated decision line', () => {
  const ok = cell('k', 'deployed', { decision: '[2026-11-30] DECISION foes: siege off', state: 'decided', stage: 'behaviour' }, got('fail'));
  assert.equal(ok.effective, 'decided');
  assert.equal(ok.issue, undefined);
  const line = cell('k', 'deployed', { decision: 'docs/decisions.md:1866', state: 'decided', stage: 'behaviour' }, got('fail'));
  assert.equal(line.issue, undefined);
  const bare = cell('k', 'deployed', { decision: 'the owner said so', state: 'decided', stage: 'behaviour' }, got('fail'));
  assert.match(bare.issue, /decided without a dated decision line/);
  const stale = cell('k', 'deployed', { decision: 'docs/decisions.md:1', state: 'decided', stage: 'behaviour' }, got('pass'));
  assert.match(stale.stale, /decided stage no longer needed/);
});

test('evaluate: a decided stage is not a waiver', () => {
  const inp = inputs();
  const k = inp.register.kinds[0];
  k.stages.data = { decision: '[2026-12-02] DECISION x', state: 'decided' };
  const r = evaluate(inp);
  const id = 'data';
  assert.ok(!r.waived.includes(`${k.id}/${id}`));
  assert.ok(r.decided.includes(`${k.id}/${id}`));
});
