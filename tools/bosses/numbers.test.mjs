import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseArgs, arenaArgs, runRow, summarize, duel, brainLines } from './numbers.mjs';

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
    '--quit-on-down=120', '--bot-human', '--x=1']);
  const full = arenaArgs({ boss: 'king', quit: 100, gameFlags: [], full: true }, 3, 'human', 'C:/t.json');
  assert.ok(!full.includes('--quit-on-down=120'), '--full-length plays on to --quit-after');
  assert.equal(parseArgs(['--boss=king', '--full-length']).full, true);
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

test('duel: the breaks and parries; nothing with the flag off', () => {
  assert.deepEqual(duel([{ taken: 90, stance: null }]), {});
  const on = duel([
    { taken: 60, stance: { breaks: 2, parries: 0 } },
    { taken: 80, stance: { breaks: 4, parries: 1 } },
  ]);
  assert.deepEqual(on.stance.breaks, [2, 4]);
  assert.equal(on.stance.parries_mean, 0.5);
});

test('--styles runs the boss bot styles alone, or beside --bots, and a new boss id is accepted', () => {
  assert.deepEqual(parseArgs(['--boss=king', '--styles=kite,duel']).bots, ['kite', 'duel']);
  assert.deepEqual(parseArgs(['--boss=torque', '--bots=dodge', '--styles=hug']).bots, ['dodge', 'hug']);
  assert.equal(parseArgs(['--boss=torque']).quit, 14400);
  assert.throws(() => parseArgs(['--boss=king', '--styles=nap']), /unknown style/);
  const a = arenaArgs({ boss: 'king', quit: 100, gameFlags: ['--boss-brain=on'] }, 1, 'kite', 't.json');
  assert.deepEqual(a.slice(-2), ['--bot-style=kite', '--boss-brain=on']);
});

test('the brain block: dealt, taken, length, far share, idle gap, habit peaks and picks by habit', () => {
  const run = (seed, idle, picks) => {
    const t = tel(6000, 0, 2);
    t.boss_fight.hp_frac = 0.25;
    t.boss_fight.brain = { on: true, ticks: 6000, far_share: 0.5, idle_share: 0.2, idle_longest: idle, chains: 2, dashes: 3,
      habit_peaks: { kite: 1, hug: 0.5 }, picks_by_habit: picks };
    return runRow(seed, t, '');
  };
  const s = summarize({ kite: [run(1, 120, { kite: 4, none: 2 }), run(2, 240, { kite: 2 })] }).kite.brain;
  assert.equal(s.dealt_mean, 75);
  assert.equal(s.taken_mean, 40);
  assert.equal(s.length_mean_s, 100);
  assert.equal(s.far_share_mean, 0.5);
  assert.equal(s.idle_longest_mean_s, 3);
  assert.equal(s.idle_longest_max_s, 4);
  assert.deepEqual(s.picks_by_habit, { kite: 6, none: 2 });
  assert.deepEqual(s.habit_peaks_mean, { kite: 1, hug: 0.5 });
  assert.equal(s.chains, 4);
  assert.match(brainLines({ kite: { brain: s } })[0], /kite +brain on .*longest idle 3s/);
  assert.equal(summarize({ dodge: [runRow(1, tel(6000, 0, 2), '')] }).dodge.brain, undefined);
});
