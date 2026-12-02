import assert from 'node:assert/strict';
import { test } from 'node:test';
import { histMedian, judge, summarise } from './styles.mjs';

const wave = (n, style) => ({ n, damage_taken: 10 * n, style });

test('the histogram median walks whole-metre buckets in order', () => {
  assert.equal(histMedian({}), null);
  assert.equal(histMedian({ 3: 1, 9: 2, 12: 1 }), 9);
  assert.equal(histMedian({ 10: 5, 2: 1 }), 10);
});

test('a style row sums its waves and judges its own signature', () => {
  const s = { id: 'rush', ticks: 10, dist_m: { 1: 8, 6: 2 }, near_cover_ticks: 0, kills: 4, melee_kills: 3 };
  const runs = [
    { wave_reached: 2, waves: [wave(1, s), wave(2, s)] },
    { wave_reached: 1, death: { wave: 1 }, waves: [wave(1, s)] },
  ];
  const row = summarise('rush', runs);
  assert.equal(row.wave1_cleared, 1);
  assert.equal(row.melee_kill_pct, 75);
  assert.equal(row.median_target_m, 1);
  assert.deepEqual(row.waves_reached, { 1: 2, 2: 1 });
  assert.deepEqual(row.hp_lost_mean_by_wave, { 1: 10, 2: 20 });
  assert.deepEqual(judge(row), { wave1: false, signature: true });
  assert.deepEqual(judge({ ...summarise('brawl', [runs[0]]) }), { wave1: true });
});
