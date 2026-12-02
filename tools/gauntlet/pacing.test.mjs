import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { test } from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { batch, parseArgs } from './batch.mjs';
import { readTargets } from './compare.mjs';
import { RUN_SCHEMA } from './contract.mjs';
import { targets } from './death_score.mjs';
import { pacing, pairedDelta } from './pacing.mjs';
import { pacingRows, waveStatus } from './pacing_metrics.mjs';
import { SNAPSHOT_SKIP } from '../lib/checkout.mjs';

function workspace(t) {
  const base = join(ROOT, 'build', 'gauntlet', 'tests');
  mkdirSync(base, { recursive: true });
  const dir = mkdtempSync(join(base, 'pacing-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  return dir;
}

/** A run that dies in `death` (null = alive at the --waves limit), each wave costing `hp` and taking `s` seconds. */
function run(profile, seed, death, { reached = death, by = 'stomp', hp = 10, s = 15, extra = {} } = {}) {
  const waves = Array.from({ length: reached }, (_, i) => ({ n: i + 1, damage_taken: hp, seconds: s,
    hp: { start: 100, min: 50, end: 90, max: 100, repaired: 0 }, ...(extra[i + 1] ?? {}) }));
  return { schema: RUN_SCHEMA, seed, profile, controls: 'wheel', wave_reached: reached, waves, picks: [], mods: {},
    ticks: reached * 30 * 60, ...(death ? { death: { wave: death, by } } : {}) };
}

function manifest(results, waves = 10, extra = {}) {
  return { schema: 'gtai.gauntlet-batch/1', args: { profile: 'all', pick: 'greedy', waves, runner: 'gauntlet' },
    git: { sha: 'f'.repeat(40) }, runs: results.map((r) => ({ profile: r.profile, seed: r.seed, controls: r.controls,
      pick: 'greedy', ok: true })), results, ...extra };
}

const row = (doc, profile, id) => doc.profiles.find((p) => p.profile === profile).rows.find((r) => r.id === id);

test('wave status: a death fails its wave and every later one; the limit clears; a cap leaves it open', () => {
  assert.equal(waveStatus(run('average', 1, 5), 4, 10), 'clear');
  assert.equal(waveStatus(run('average', 1, 5), 5, 10), 'fail');
  assert.equal(waveStatus(run('average', 1, 5), 9, 10), 'fail');
  assert.equal(waveStatus(run('average', 1, null, { reached: 10 }), 10, 10), 'clear');
  assert.equal(waveStatus(run('average', 1, null, { reached: 10 }), 11, 10), 'unknown');
  assert.equal(waveStatus({ ...run('average', 1, null, { reached: 7 }), capped: true }, 7, 10), 'unknown');
  assert.equal(waveStatus(run('average', 1, 6, { by: 'timeout' }), 6, 10), 'unknown');
});

test('survive shares, boss rates, killers, damage rail and timing rows carry exact values and verdicts', () => {
  const boss = { 5: { damage_taken: 70, seconds: 27 } };
  const results = [
    run('average', 1, 5, { extra: boss }), run('average', 2, 5, { by: 'rocket', extra: boss }),
    run('average', 3, 8, { extra: boss }), run('average', 4, null, { reached: 10, extra: boss })];
  const doc = pacingRows(manifest(results), targets, 'gauntlet');
  assert.equal(row(doc, 'average', 'death_wave').value, 6.5);
  assert.equal(row(doc, 'average', 'death_wave').verdict, 'MISS');
  assert.deepEqual([row(doc, 'average', 's5').clear, row(doc, 'average', 's5').n], [2, 4]);
  assert.equal(row(doc, 'average', 's5').verdict, 'MISS');
  assert.equal(row(doc, 'average', 's10').display, '25% (1/4)');
  const s12 = row(doc, 'average', 's12');
  assert.deepEqual([s12.value, s12.upper, s12.verdict], [0, 0.25, 'MISS']);
  const b1 = row(doc, 'average', 'boss1_clear');
  assert.deepEqual([b1.entrants, b1.clear, b1.fail, b1.value], [4, 2, 2, 0.5]);
  assert.deepEqual(row(doc, 'average', 'boss1_killers').value, [['rocket', 1], ['stomp', 1]]);
  assert.equal(row(doc, 'average', 'boss1_hp').value, 70);
  assert.equal(row(doc, 'average', 'boss1_hp').verdict, 'MISS');
  assert.equal(row(doc, 'average', 'boss1_lethal').value, 0.5);
  assert.equal(row(doc, 'average', 'boss2_clear').display, '100% (1/1)');
  assert.equal(row(doc, 'average', 'hp_1_4').value, 40);
  assert.equal(row(doc, 'average', 'hp_1_4').verdict, 'PASS');
  assert.equal(row(doc, 'average', 'hp_6_9').verdict, 'MISS');
  assert.equal(row(doc, 'average', 'ordinary_s').value, 15);
  assert.equal(row(doc, 'average', 'boss_s').value, 27);
  assert.equal(row(doc, 'average', 'boss_s').verdict, 'PASS');
  assert.equal(row(doc, 'average', 'cycle_s').value, 30);
  assert.equal(row(doc, 'average', 'start_hp_p25').verdict, 'PASS');
  assert.equal(row(doc, 'average', 'run_min').value, 3.25);
  assert.equal(row(doc, 'average', 'run_min').verdict, 'MISS');
  assert.equal(row(doc, 'average', 'scrap_wave').verdict, '-');
});

test('survival reads its own mode block; scrap is judged against the reroll price; separation pairs profiles', () => {
  const results = [run('average', 1, 4, { s: 25, extra: { 1: { scrap: 15 }, 2: { scrap: 17 } } }),
    run('expert', 1, 9)];
  const doc = pacingRows(manifest(results), targets, 'survival', { economy: { prices: { reroll_cost: 12 } } });
  assert.equal(row(doc, 'average', 'ordinary_s').target, '20–30 s');
  assert.equal(row(doc, 'average', 'ordinary_s').verdict, 'PASS');
  assert.equal(row(doc, 'average', 'scrap_wave').value, 16);
  assert.equal(row(doc, 'average', 'scrap_wave').target, '12–18');
  assert.equal(row(doc, 'average', 'scrap_wave').verdict, 'PASS');
  assert.deepEqual(doc.separation.map((s) => [s.a, s.b, s.observedGap]), [['average', 'expert', 5]]);
});

test('a v2 targets copy moves the boss cadence; v1 files still load', (t) => {
  const dir = workspace(t);
  const seven = join(dir, 'seven.json');
  writeFileSync(seven, JSON.stringify({ ...targets, boss_every: 7,
    modes: { ...targets.modes, gauntlet: { ...targets.modes.gauntlet, boss_every: 7 } } }));
  const doc = pacingRows(manifest([run('average', 1, 9)]), readTargets(seven), 'gauntlet');
  assert.equal(doc.boss_every, 7);
  assert.equal(row(doc, 'average', 'boss1_clear').label, 'boss 1 (wave 7) clear rate of entrants');
  const v1 = join(dir, 'v1.json');
  const { boss_every, boss_wave_seconds, death_wave, separation, wave_seconds } = targets;
  writeFileSync(v1, JSON.stringify({ schema: 'gtai.gauntlet-targets/1', boss_every, boss_wave_seconds, death_wave,
    separation, wave_seconds }));
  assert.equal(row(pacingRows(manifest([run('average', 1, 9)]), readTargets(v1), 'gauntlet'), 'average', 's5').target, null);
  writeFileSync(v1, JSON.stringify({ schema: 'gtai.gauntlet-targets/3' }));
  assert.throws(() => readTargets(v1), /invalid gauntlet targets/);
});

test('paired: the death-wave delta, the boss-1 discordant sign test and the null floor', () => {
  const base = manifest(Array.from({ length: 8 }, (_, i) => run('average', i + 1, 5)));
  const arm = manifest(Array.from({ length: 8 }, (_, i) => run('average', i + 1, i < 7 ? 7 : 4)));
  const twin = manifest(Array.from({ length: 8 }, (_, i) => run('average', i + 1, i % 2 ? 6 : 5)));
  const p = pairedDelta(base, arm, 5, { floorBatch: twin }).average;
  assert.equal(p.pairs, 8);
  assert.equal(p.death_wave.median, 2);
  assert.equal(p.death_wave.call, 'HIGHER');
  assert.deepEqual([p.boss1.up, p.boss1.down, p.boss1.known], [7, 0, 8]);
  assert.equal(p.boss1.delta_points, 87.5);
  assert.equal(p.boss1.signP, 2 / 128);
  assert.equal(p.null_floor.pairs, 8);
  assert.ok(p.null_floor.floor >= 0 && p.null_floor.floor <= 1);
  assert.equal(p.death_wave.beyond_floor, true);
});

test('the CLI writes pacing.md and gtai.pacing/1 with the arm flags; --null needs a baseline', (t) => {
  const dir = workspace(t);
  const write = (name, doc) => { const f = join(dir, name); writeFileSync(f, JSON.stringify(doc)); return f; };
  const a = write('a.json', manifest([run('average', 1, 5), run('average', 2, 6)]));
  const b = write('b.json', manifest([run('average', 1, 6), run('average', 2, 6)], 10, { entry_flags: ['--x=on'] }));
  const { doc, markdown } = pacing(['--batch=' + b, '--baseline=' + a, '--out=' + join(dir, 'out')]);
  assert.equal(doc.schema, 'gtai.pacing/1');
  assert.deepEqual(doc.batch.entry_flags, ['--x=on']);
  assert.match(markdown, /flags `--x=on`/);
  assert.match(markdown, /\| average \| 2 \| 0\.5 \[0, 1\] \|/);
  assert.equal(JSON.parse(readFileSync(join(dir, 'out', 'pacing.json'), 'utf8')).mode, 'gauntlet');
  assert.match(readFileSync(join(dir, 'out', 'pacing.md'), 'utf8'), /^# Pacing: gauntlet/);
  assert.throws(() => pacing(['--batch=' + b, '--null=' + a]), /--null needs --baseline/);
});

test('the judge reproduces the n33 base: 20 runs, S(5) 0.55, wave-5 deaths 8 stomp + 1 rocket, 3 alive at the cap', { skip: SNAPSHOT_SKIP }, async (t) => {
  const out = workspace(t);
  await batch(parseArgs(['--from=' + join(ROOT, 'evidence/n33/foes/item1/base/runs'), '--profile=average',
    '--pick=greedy', '--waves=10', '--out=' + out]), { out() {}, err() {} });
  const { doc } = pacing(['--batch=' + out]);
  const average = doc.profiles.find((p) => p.profile === 'average');
  assert.deepEqual([average.runs, average.capped], [20, 3]);
  const s5 = average.rows.find((r) => r.id === 's5');
  assert.deepEqual([s5.clear, s5.n, s5.value], [11, 20, 0.55]);
  assert.deepEqual(average.rows.find((r) => r.id === 'boss1_killers').value, [['stomp', 8], ['rocket', 1]]);
});
