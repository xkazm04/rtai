import test from 'node:test';
import assert from 'node:assert/strict';
import { difference, mask, parseArgs, table } from './poses.mjs';

test('difference is the share of the union that only one outline covers', () => {
  const a = Uint8Array.from([1, 1, 0, 0]);
  assert.equal(difference(a, a), 0, 'the same outline');
  assert.equal(difference(a, Uint8Array.from([0, 0, 1, 1])), 1, 'nothing shared');
  assert.equal(difference(a, Uint8Array.from([1, 0, 0, 0])), 0.5);
  assert.equal(difference(new Uint8Array(4), new Uint8Array(4)), 0, 'two empty cells do not divide by zero');
});

test('a mask is one cell of the sheet, alpha at least half', () => {
  const png = { width: 4, height: 2, channels: 4, data: Buffer.alloc(4 * 2 * 4) };
  const set = (x, y, alpha) => { png.data[(y * 4 + x) * 4 + 3] = alpha; };
  set(2, 0, 255); set(3, 0, 127); set(2, 1, 128); set(0, 0, 255);
  assert.deepEqual([...mask(png, 2, 0, 1)], [1, 0, 1, 0]);
  assert.deepEqual([...mask(png, 2, 0, 0)], [1, 0, 0, 0]);
});

test('the arguments name a boss and an output dir; a take dir means its probe', () => {
  assert.throws(() => parseArgs(['--out=x']), /--boss/);
  assert.throws(() => parseArgs(['--boss=king']), /--out/);
  assert.throws(() => parseArgs(['--boss=king', '--out=x', '--facings=0']), /facings/);
  const o = parseArgs(['--boss=king', '--out=x', '--probe=missing/probe.json', '--', '--boss-poses=on']);
  assert.deepEqual(o.extra, ['--boss-poses=on']);
  assert.match(o.probe, /probe\.json$/);
});

test('the table names the closest pairs first', () => {
  const rep = { boss: 'king', poses_on: true, facings: 8, pair_mean: 0.2, pair_min: 0.1, windup_idle_mean: 0.3, windup_idle_min: 0.2,
    blows: [{ id: 'jab', phase: 0, windup_idle: 0.2, strike_windup: 0.4, recover_idle: 0.1, recover_strike: 0.3 }],
    pairs: [{ a: 'jab', b: 'slam', mean: 0.1, min: 0.05 }] };
  const text = table(rep);
  assert.match(text, /king \(poses on, 8 facings\)/);
  assert.match(text, /jab \/ slam/);
});
