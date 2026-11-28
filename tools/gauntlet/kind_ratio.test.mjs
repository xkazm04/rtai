import assert from 'node:assert/strict';
import test from 'node:test';
import { kindRatios } from './kind_ratio.mjs';

const run = (seed, damage, spawns, ticks, profile = 'average') => ({
  schema: 'gtai.foes-kinds/1', seed, profile, tick_hz: 60,
  kinds: { swat: { damage_to_rivet: damage, alive_ticks: ticks, n: spawns } },
});

test('paired seeds with unequal exposure recover known ratios on both denominators', () => {
  const base = [run(1, 2, 1, 900), run(2, 18, 3, 2700)];
  const final = [run(2, 36, 12, 2700), run(1, 4, 4, 900)];
  const [row] = kindRatios(base, final);
  assert.deepEqual(row.livingMinutes,
    { base: 20, final: 40, ratio: 2, lo: 2, hi: 2, flag: 'real', undefinedDraws: 0 });
  assert.deepEqual(row.spawns,
    { base: 5, final: 2.5, ratio: 0.5, lo: 0.5, hi: 0.5, flag: 'real', undefinedDraws: 0 });
});

test('the fixed random seed reproduces interior percentile endpoints', () => {
  const doc = (damage, i) => run(i + 1, damage, 1, 3600);
  const base = [2, 1, 6, 10, 13, 2, 25, 3, 12].map(doc);
  const final = [2, 5, 11, 9, 10, 8, 4, 8, 7].map(doc);
  const [row] = kindRatios(base, final);
  assert.deepEqual([row.spawns.lo, row.spawns.hi].map((x) => x.toFixed(6)), ['0.464286', '1.806452']);
  assert.deepEqual(kindRatios(base, [...final].reverse()), [row]);
});

test('a noisy point shift is deterministic across input order and keeps both profiles together', () => {
  const base = [run(1, 10, 1, 3600), run(2, 10, 1, 3600)];
  const final = [run(1, 5, 1, 3600), run(2, 20, 1, 3600)];
  const [row] = kindRatios(base, final);
  assert.deepEqual(row.spawns,
    { base: 10, final: 12.5, ratio: 1.25, lo: 0.5, hi: 2, flag: 'noise', undefinedDraws: 0 });
  const novice = (r) => ({ ...r, profile: 'novice' });
  assert.deepEqual(kindRatios([...base].reverse(), final), [row]);
  assert.deepEqual(kindRatios([...base, ...base.map(novice)], [...final, ...final.map(novice)]), [row]);
  assert.throws(() => kindRatios(base, [final[0]]), /Unpaired/);
});

test('a seed without the kind retains its place and bounds an unidentified bootstrap draw', () => {
  const absent = { ...run(2, 0, 0, 0), kinds: {} };
  const [row] = kindRatios([run(1, 5, 1, 3600), absent], [run(1, 10, 1, 3600), absent]);
  assert.equal(row.livingMinutes.ratio, 2);
  assert.equal(row.livingMinutes.lo, 0);
  assert.equal(row.livingMinutes.hi, Infinity);
  assert.equal(row.livingMinutes.flag, 'noise');
  assert.ok(row.livingMinutes.undefinedDraws > 0);
  const [zero] = kindRatios([run(1, 0, 1, 3600)], [run(1, 0, 1, 3600)]);
  assert.equal(zero.spawns.ratio, null);
  assert.equal(zero.spawns.flag, 'undefined');
  const [oneSided] = kindRatios([run(1, 0, 1, 3600)], [run(1, 1, 1, 3600)]);
  assert.equal(oneSided.spawns.ratio, Infinity);
  assert.equal(oneSided.spawns.lo, Infinity);
  assert.equal(oneSided.spawns.undefinedDraws, 0);
});
