import assert from 'node:assert/strict';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { byWave, compare, median, parse, summary, unlikeHash } from './street_ab.mjs';

test('the game flags stand after the bare --, the arms are bare words', () => {
  const o = parse(['run', '--out=x', '--arm=on', '--seeds=1,3', '--headless', '--', '--bystander-steps-n45=on']);
  assert.deepEqual([o.arm, o.seeds, o.headless, o.flags], ['on', '1,3', true, ['--bystander-steps-n45=on']]);
  assert.deepEqual(parse(['compare', '--out=x', 'off', 'on']).arms, ['off', 'on']);
  const p = parse(['run', '--out=x', '--arm=on', '--play', '--series']);
  assert.deepEqual([p.play, p.bare, p.series], [true, false, true]);
});

test('what is missing or misspelt is refused', () => {
  for (const bad of [[], ['run', '--out=x'], ['run', '--arm=a'], ['compare', '--out=x', 'a'], ['waves', '--out=x'], ['run', '--out=x', '--arm=a', '--sede=1']]) {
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

test('a wave is cut into its opening four seconds and the rest', () => {
  const tick = Array.from({ length: 1000 }, (_, i) => i);
  const slow = (i) => i >= 500 && i < 550; // fifty slow frames as wave 2 opens
  const frames = { tick, wall_ms: tick.map((i) => (slow(i) ? 30 : 10)), flush_ms: tick.map(() => 2), draw_calls: tick.map(() => 5) };
  const [one, two] = byWave(frames, [100, 500]);
  assert.deepEqual([one.opening.frames, one.opening.slow, one.rest.frames, one.rest.slow], [240, 0, 160, 0]);
  assert.deepEqual([two.opening.frames, two.opening.slow, two.rest.frames, two.rest.slow], [240, 50, 260, 0]);
  assert.equal(two.rest.wall, 10);
});

test('a drive is a scene of its own, and its hashes are compared tick by tick', () => {
  assert.deepEqual([parse(['run', '--out=x', '--arm=a', '--scene=chase', '--secs=30']).scene, parse(['run', '--out=x', '--arm=a']).scene], ['chase', 'street']);
  assert.throws(() => parse(['run', '--out=x', '--arm=a', '--scene=moon']), /--scene/);
  assert.equal(unlikeHash('0 a\n60 b\n', '0 a\n60 b\n'), null);
  assert.equal(unlikeHash('0 a\n60 b\n', '0 a\n60 c\n'), 60);
  assert.equal(unlikeHash('0 a\n', '0 a\n60 c\n'), 60);
});

test('two drives that part at the very first tick are not called equal', (t) => {
  const out = mkdtempSync(join(tmpdir(), 'street-ab-'));
  t.after(() => rmSync(out, { recursive: true, force: true }));
  const put = (arm, hash) => { writeFileSync(join(out, `${arm}-1.log`), ''); writeFileSync(join(out, `${arm}-1.hash`), hash); };
  put('off', '0 a\n60 b\n');
  put('twin', '0 a\n60 b\n');
  put('on', '0 x\n60 y\n');
  assert.equal(compare({ out, arms: ['off', 'twin'] }), 0);
  assert.equal(compare({ out, arms: ['off', 'on'] }), 1);
});
