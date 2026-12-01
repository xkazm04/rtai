import assert from 'node:assert/strict';
import test from 'node:test';
import { inputs, register } from './view_fixture.test.mjs';
import { evaluate, STAGE_IDS } from './merge.mjs';
import { addKind, kindLines } from './scaffold.mjs';

test('addKind: a new kind starts in_pipeline with every stage fail, in enemies.json order', () => {
  const reg = addKind(register(), 'drone', 'drone_x', ['cop', 'drone', 'bot']);
  assert.deepEqual(reg.kinds.map((k) => k.id), ['cop', 'drone', 'bot']);
  const row = reg.kinds[1];
  assert.equal(row.status, 'in_pipeline');
  assert.equal(row.art, 'drone_x');
  assert.deepEqual(Object.keys(row.stages), STAGE_IDS);
  assert.ok(Object.values(row.stages).every((r) => r.state === 'fail'));
  assert.throws(() => addKind(register(), 'cop'), /already has a register row/);
  assert.throws(() => addKind(register(), 'Bad-Id'), /snake_case/);
});

test('a new in_pipeline kind blocks nothing until a wave table spawns it', () => {
  const inp = inputs({ tables: { gauntlet: { roster_exclude: ['drone'], tier_map: {}, tier_unlock_wave: [1, 3] } } });
  inp.enemies.push({ body: 'robot', doc: 'd', hit_fx: 'sparks', hp: 3, id: 'drone', speed_mps: 2, tier: 1, weapon: 'claw' });
  inp.register = addKind(inp.register, 'drone');
  assert.deepEqual(evaluate(inp, null, { waivers: [] }).issues, []);
  const spawned = inputs();
  spawned.enemies.push({ body: 'robot', doc: 'd', hit_fx: 'sparks', hp: 3, id: 'drone', speed_mps: 2, tier: 1, weapon: 'claw' });
  spawned.register = addKind(spawned.register, 'drone');
  assert.ok(evaluate(spawned, null, { waivers: [] }).issues.includes('spawner g spawns drone, which is in_pipeline: only deployed kinds may be spawned'));
});

test('kindLines: open stages show their how; an unknown kind says how to start it', () => {
  const inp = inputs();
  inp.register.kinds[0].stages.facings = { reason: 'n35 baseline: unassessed', state: 'waived' };
  const lines = kindLines(inp.register, evaluate(inp, null, { waivers: ['cop/facings'] }), 'cop');
  assert.equal(lines[0], 'cop (deployed): 13 of 14 stages pass');
  assert.ok(lines.includes('  waived facings: n35 baseline: unassessed'));
  assert.ok(lines.includes('         how: h'));
  assert.deepEqual(kindLines(inp.register, evaluate(inp, null, null), 'drone'), ['no register row for drone: node tools/enemy/register.mjs --new=drone']);
});
