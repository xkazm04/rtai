import assert from 'node:assert/strict';
import { test } from 'node:test';
import { select, steps } from './window_plan.mjs';
import { parseArgs } from './fight_gate.mjs';

test('the plan names every owed step once, each short enough for one 60 min reservation', () => {
  const all = steps('out');
  assert.deepEqual(all.map((s) => s.id), ['pf01-arena', 'pf01-street', 'bench', 'boot', 'pf06-ab', 'pf06-films', 'pf08-census', 'pf07-repro', 'pf07-bisect']);
  for (const s of all) assert.ok(s.minutes <= 60, s.id);
});

test('every fight_gate step parses as fight_gate arguments', () => {
  for (const s of steps('out')) {
    if (!s.cmd[1]?.endsWith('fight_gate.mjs')) continue;
    const o = parseArgs(s.cmd.slice(2));
    assert.ok(o.quiet > 0, `${s.id} waits for a quiet machine`);
    assert.ok(o.arms.some((a) => a.twin), `${s.id} has its A/A twin`);
  }
});

test('only and skip pick steps; an unknown step is refused', () => {
  const all = steps('out');
  assert.deepEqual(select(all, ['bench']).map((s) => s.id), ['bench']);
  assert.equal(select(all, [], ['pf06-films']).length, all.length - 1);
  assert.throws(() => select(all, ['nope']), /unknown step/);
});
