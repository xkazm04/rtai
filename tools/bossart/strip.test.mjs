import test from 'node:test';
import assert from 'node:assert/strict';
import { blows, cells, parseArgs, segments } from './strip.mjs';

const row = (tick, attack, state) => ({ tick, frame: tick + 10, attack, state });
const take = [
  ...[1, 2, 3].map((t) => row(t, '', 0)),
  ...Array.from({ length: 20 }, (_, i) => row(4 + i, 'jab', 1)),
  ...Array.from({ length: 4 }, (_, i) => row(24 + i, 'jab', 2)),
  ...Array.from({ length: 10 }, (_, i) => row(28 + i, 'jab', 3)),
  row(38, '', 0),
  ...Array.from({ length: 5 }, (_, i) => row(39 + i, 'jab', 1)),
  row(44, '', 7),
];

test('segments are runs of one attack in one state', () => {
  const segs = segments(take);
  assert.deepEqual(segs.map((s) => `${s.attack}:${s.state}x${s.n}`), [':idlex3', 'jab:windupx20', 'jab:activex4', 'jab:recoverx10', ':idlex1', 'jab:windupx5', ':checkx1']);
  assert.equal(segs[1].tick, 4);
  assert.equal(segs[1].frame, 14);
});

test('the nth blow of an attack carries its strike and recovery, a dropped blow carries neither', () => {
  const segs = segments(take);
  const [first] = blows(segs, 1);
  assert.equal(first.attack, 'jab');
  assert.equal(first.active.n, 4);
  assert.equal(first.recover.n, 10);
  const [second] = blows(segs, 2);
  assert.equal(second.active, null);
  assert.equal(second.recover, null);
});

test('a blow gives four cells: tick 9, the lock, mid strike, mid recovery', () => {
  const [first] = blows(segments(take), 1);
  assert.deepEqual(cells(first), [14 + 9, 14 + 19, 34 + 2, 38 + 5]);
  const [second] = blows(segments(take), 2);
  assert.deepEqual(cells(second), [49 + 4, 49 + 4, null, null], 'a short wind-up is sampled at its last tick');
});

test('the arguments need a take dir and an output', () => {
  assert.throws(() => parseArgs(['--out=x.png']), /take dir/);
  assert.throws(() => parseArgs(['dir']), /--out/);
  const o = parseArgs(['dir', '--out=x.png', '--clip=jab', '--nth=2']);
  assert.equal(o.clip, 'jab');
  assert.equal(o.nth, 2);
  assert.equal(o.crop, '440x400');
});
