import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseArgs, arenaArgs, runRow, summarize, duel } from './numbers.mjs';

test('parseArgs reads ranges, caps jobs at 2 and keeps game flags verbatim', () => {
  const o = parseArgs(['--boss=servo', '--seeds=1-3', '--jobs=5', '--game-flag=--boss-tune=on', '--out=build/x']);
  assert.deepEqual(o.seeds, [1, 2, 3]);
  assert.equal(o.jobs, 2);
  assert.equal(o.quit, 14400);
  assert.deepEqual(o.gameFlags, ['--boss-tune=on']);
  assert.deepEqual(parseArgs(['--boss=king', '--seeds=4,7']).seeds, [4, 7]);
  assert.throws(() => parseArgs([]), /--boss/);
  assert.throws(() => parseArgs(['--boss=king', '--bots=sleep']), /unknown bot/);
});

test('arenaArgs puts engine flags before -- and the bot and game flags after', () => {
  const a = arenaArgs({ boss: 'king', quit: 100, gameFlags: ['--x=1'] }, 3, 'human', 'C:/t.json');
  const dash = a.indexOf('--');
  assert.ok(a.indexOf('--quit-after') < dash);
  assert.deepEqual(a.slice(dash + 1), ['--rigs', '--boss=king', '--bot=boss', '--seed=3', '--telemetry=C:/t.json',
    '--bot-human', '--x=1']);
});

const tel = (down, deaths, landed) => ({
  deaths, ticks: 9000,
  boss_fight: { defeated_tick: down, hp_frac: 0, phase: 3, dealt: 40, tries: { ram: 10 }, landed: { ram: landed },
    rolled: {}, adds_landed: 1, adds_tries: 4 },
});

test('summarize counts downs, deaths, fights with a death, hit rates and script errors', () => {
  const rows = { human: [runRow(1, tel(6000, 0, 2), ''), runRow(2, tel(-1, 2, 5), 'SCRIPT ERROR: x\nSCRIPT ERROR: y')] };
  const s = summarize(rows).human;
  assert.equal(s.downed, 1);
  assert.equal(s.ttk_mean_s, 100);
  assert.equal(s.deaths, 2);
  assert.equal(s.fights_with_death, 1);
  assert.equal(s.per_attack.ram.hit_rate, 0.35);
  assert.equal(s.script_errors, 2);
  assert.deepEqual(s.adds_landed_tries, [2, 8]);
});

test('summarize keeps late hits that land under the boss id (no tries) as their own row', () => {
  const t = tel(6000, 0, 1);
  t.boss_fight.landed.servo = 3;
  const s = summarize({ human: [runRow(1, t, '')] }).human;
  assert.equal(s.per_attack.servo.landed, 3);
  assert.equal(s.per_attack.servo.late, true);
  assert.equal(s.per_attack.ram.landed, 1);
});

test('duel: the pool share of the damage and the breaks; nothing with the flags off', () => {
  assert.deepEqual(duel([{ taken: 90, pools: null, stance: null }]), {});
  const on = duel([
    { taken: 60, pools: { hurt: 20, covered_max: 0.1, made: 4, shorts: 1 }, stance: { breaks: 2, parries: 0 } },
    { taken: 80, pools: { hurt: 40, covered_max: 0.2, made: 6, shorts: 3 }, stance: { breaks: 4, parries: 1 } },
  ]);
  assert.equal(on.pools.hurt_share, 0.3);
  assert.equal(on.pools.covered_max, 0.2);
  assert.deepEqual(on.stance.breaks, [2, 4]);
});
