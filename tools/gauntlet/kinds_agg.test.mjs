import test from 'node:test';
import assert from 'node:assert/strict';
import { aggregate, histPct, markdown, pct, sd } from './kinds_agg.mjs';

const kind = (over = {}) => ({
  n: 2, alive_ticks: 600, stun_ticks: 0, side_ticks: 60,
  counts: { flee: 0, tell: 60, fire: 120, cover: 0, flank: 0, close: 300, back: 60, hold: 60 },
  dist_bin_m: 0.5, dist_hist: [0, 0, 0, 0, 100, 400, 100], first_release_s: [1.5, 2.5], never_released: 0,
  releases: 30, damage_to_rivet: 4, life_s: [5], survived: 1, removed: 0, death_causes: { pistol: 1 }, death_m: [3], ...over,
});
const run = (seed, kinds, over = {}) => ({ schema: 'gtai.foes-kinds/1', seed, profile: 'average', wave_reached: 3,
  alive: true, death_wave: -1, ticks: 1000, tick_hz: 60, unattributed_damage: 0.5, kinds, ...over });

test('percentiles and sd', () => {
  assert.equal(pct([3, 1, 2], 0.5), 2);
  assert.equal(pct([], 0.5), null);
  assert.equal(histPct([0, 2, 2], 0.5, 0.5), 0.75);
  assert.ok(Math.abs(sd([0.2, 0.4]) - Math.sqrt(0.02)) < 1e-12);
});

test('pools kinds across seeds with a per-seed sd', () => {
  const sum = aggregate([
    run(1, { swat: kind() }),
    run(2, { swat: kind({ counts: { flee: 0, tell: 0, fire: 0, cover: 0, flank: 0, close: 600, back: 0, hold: 0 } }),
      riot_cop: kind({ death_causes: { ghost: 1 } }) }, { wave_reached: 5, alive: false, death_wave: 5 }),
  ]);
  const swat = sum.kinds.find((k) => k.kind === 'swat');
  assert.equal(swat.n, 4);
  assert.equal(swat.alive_s, 20);
  assert.equal(swat.shares.close, 0.75);
  assert.equal(swat.share_sd.close, Math.round(sd([0.5, 1]) * 1e4) / 1e4);
  assert.deepEqual(swat.dist_m, { p10: 2.25, p50: 2.75, p90: 3.25 });
  assert.equal(swat.releases_per_s, 3);
  assert.equal(swat.damage_per_min, 24);
  assert.equal(swat.first_release_p50_s, 1.5);
  assert.deepEqual(swat.death_causes, { pistol: 2 });
  assert.deepEqual(sum.waves.reached, { 1: 2, 2: 2, 3: 2, 4: 1, 5: 1 });
  assert.equal(sum.unattributed_damage, 1);
  assert.deepEqual(sum.kinds.find((k) => k.kind === 'riot_cop').death_causes, { ghost: 1 });
});

test('markdown has a row per kind and the method paragraph', () => {
  const md = markdown(aggregate([run(1, { swat: kind(), riot_cop: kind() })]), { method: 'Method: here.' });
  assert.match(md, /Method: here\./);
  assert.match(md, /\| swat \| 2 \| 10 \| 0 ±0 \| 10 ±0 \| 20 ±0 /);
  assert.match(md, /\| riot_cop \|/);
  assert.match(md, /Waves reached \(seeds reaching wave n\): 1: 1, 2: 1, 3: 1\./);
});
