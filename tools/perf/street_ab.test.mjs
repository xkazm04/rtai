import assert from 'node:assert/strict';
import { test } from 'node:test';
import { median, parse, summary } from './street_ab.mjs';

test('the game flags stand after the bare --, the arms are bare words', () => {
  const o = parse(['run', '--out=x', '--arm=on', '--seeds=1,3', '--headless', '--', '--bystander-steps-n45=on']);
  assert.deepEqual([o.arm, o.seeds, o.headless, o.flags], ['on', '1,3', true, ['--bystander-steps-n45=on']]);
  assert.deepEqual(parse(['compare', '--out=x', 'off', 'on']).arms, ['off', 'on']);
});

test('what is missing or misspelt is refused', () => {
  for (const bad of [[], ['run', '--out=x'], ['run', '--arm=a'], ['compare', '--out=x', 'a'], ['run', '--out=x', '--arm=a', '--sede=1']]) {
    assert.throws(() => parse(bad), /street_ab/);
  }
});

test('only frames that carried a tick count, and wave 2 by its own opening', () => {
  const n = 1000;
  const at = Array.from({ length: n }, (_, i) => i);
  const tick = at.map((i) => i >> 1); // every second frame has no tick of its own
  const frames = { tick, wall_ms: at.map((i) => (i % 2 ? 1 : tick[i] >= 300 ? 30 : 10)), flush_ms: at.map(() => 2), draw_calls: at.map(() => 5) };
  const s = summary(frames, { rows: [{ label: 'draw: a.gd', mean_ms: 0.5 }] }, 300);
  assert.equal(s.all.wall, 10);
  assert.equal(s.rush.wall, 30);
  assert.equal(s.rush.slow, 200);
  assert.equal(s.all.slow, 200);
  assert.deepEqual(s.rows, { 'draw: a.gd': 0.5 });
  assert.ok(Number.isNaN(median([])));
});
