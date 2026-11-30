import assert from 'node:assert/strict';
import { test } from 'node:test';
import { BATCH_SCHEMA, RUN_SCHEMA } from './contract.mjs';
import { deathChange, deathProfiles } from './death_cycle.mjs';
import { confirmChange, pairNullRuns, pairRuns } from './tune_confirm.mjs';
import { floorsFor } from './tune_floor.mjs';

// Eight experts per batch, each alive at the wave limit unless `deaths` names its seed.
function expertBatch(salt, deaths = {}) {
  const results = Array.from({ length: 8 }, (_, j) => {
    const seed = j + 1, wave = deaths[seed];
    return { schema: RUN_SCHEMA, profile: 'expert', seed, controls: 'wheel', waves: [], picks: [], mods: {},
      wave_reached: wave ?? 40, ...(wave ? { death: { wave, by: 'turret_gun' } } : { capped: true }) };
  });
  return { schema: BATCH_SCHEMA, args: { runner: 'gauntlet', seeds: 8, seed0: 1, waves: 40, profile: 'expert',
    controls: 'wheel', pick: 'greedy', salt }, git: {}, tables: {}, weapon_refs: {}, enemy_weapons: {},
  survival_tuning: {}, results, runs: results.map(({ seed, profile }) => ({ seed, profile, ok: true })) };
}

const metric = { type: 'death', profile: 'expert', target: 20 };

test('a bracket whose every pair is censored cannot be judged: no floor of 0 and no noise verdict', () => {
  const before = expertBatch(0), neutral = expertBatch(1);
  const rows = pairRuns(before, before);
  const result = confirmChange(rows, { metric }, { beforeRows: rows, nullRows: pairNullRuns(before, neutral) });
  assert.equal(result.aa_pairs, 8);
  assert.ok(Number.isNaN(result.floor), 'floor ' + result.floor);
  assert.deepEqual(result.verdicts, { point: 'all censored', strict: 'all censored' });
  assert.equal(result.verdict, 'all censored');
  const cross = floorsFor(rows, null, metric)['cross-seed'];
  assert.ok(Number.isNaN(cross.floor) && cross.all_censored);
});

test('one pair with a death on both sides keeps the bracket judgeable', () => {
  const before = expertBatch(0, { 3: 31 }), neutral = expertBatch(1, { 3: 33 });
  const rows = pairRuns(before, before);
  const result = confirmChange(rows, { metric }, { beforeRows: rows, nullRows: pairNullRuns(before, neutral) });
  assert.ok(Number.isFinite(result.floor) && result.floor > 0, 'floor ' + result.floor);
  assert.notEqual(result.verdict, 'all censored');
});

test('a death cycle serving only an all-censored profile reads all censored, not noise', () => {
  const before = expertBatch(0), neutral = expertBatch(1);
  const settings = { beforeRows: pairRuns(before, before), nullRows: pairNullRuns(before, neutral) };
  const profiles = deathProfiles(pairRuns(before, before), 'expert', settings);
  const change = { metric: { type: 'death', profile: 'expert', target: 20 }, profiles: ['expert'] };
  assert.equal(deathChange(change, profiles, 'point').verdict, 'all censored');
});
