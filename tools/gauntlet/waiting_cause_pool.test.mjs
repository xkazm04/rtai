import { test } from 'node:test';
import assert from 'node:assert/strict';
import { baselineMarkdown, damageStats, poolCause } from './waiting_cause_pool.mjs';

const doc = (seed, damage, tc) => ({ schema: 'gtai.foes-waiting/1', profile: 'average', seed, death_wave: 0, travel_cause: tc,
  waves: damage.map((d, i) => ({ n: i + 1, damage_taken: d, died: false, archetypes: {}, firing_per_s: [], ranged_alive_mean: 0, seconds: 1 })) });
const A = doc(1, [10, 20], { 1: { cover: 6, cover_short: 2, urgent_panic: 2, fight: 10 }, 2: { cover: 2, escort_short: 3, fight: 5 }, 6: { cover: 99 } });
const B = doc(2, [30, 40], { 1: { cover: 4, hold: 1, fight: 5 } });

test('poolCause sums waves 1-4 over seeds and folds escort_short into escort', () => {
  const p = poolCause([A, B]);
  assert.equal(p.ticks.cover, 12);
  assert.equal(p.ticks.escort, 3);
  assert.equal(p.travel, 12 + 2 + 2 + 3 + 1);
  assert.equal(p.fight, 20);
  assert.equal(p.cover_walk_share, 14 / 20);
  assert.equal(p.long_walk_share, 12 / 14);
  assert.equal(p.travel_share_of_clear_in_range, 20 / 40);
});

test('poolCause ignores waves outside the list and handles no data', () => {
  assert.equal(poolCause([A], [6]).ticks.cover, 99);
  const e = poolCause([]);
  assert.equal(e.cover_walk_share, null);
  assert.equal(e.travel_share_of_clear_in_range, null);
});

test('damageStats: mean, sample sd and t interval', () => {
  const d = damageStats([A, B]); // per seed 30 and 70
  assert.equal(d.mean, 50);
  assert.ok(Math.abs(d.sd - 28.284) < 0.01);
  assert.ok(Math.abs(d.hi - (50 + (12.706 * d.sd) / Math.SQRT2)) < 1e-9);
  assert.equal(damageStats([A]).sd, null);
});

test('baselineMarkdown names the headline rows', () => {
  const md = baselineMarkdown([A, B]);
  assert.match(md, /cover-walk share of TRAVEL/);
  assert.match(md, /\| damage w1-4 \(mean per seed\) \| 50 \|/);
});
