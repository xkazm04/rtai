#!/usr/bin/env node
// n43: does a boss read the player? Habit bots (dev/boss_mind/habit_bot.gd) against one boss, headless, judged from
// outside his model (dev/boss_mind/mind_watch.gd), the flag off, on, or on with the record only weighing the picks.
// node tools/bosses/mind.mjs --boss=king [--phase=3] [--plans="count;left;count>release@60;mixed"] [--seeds=1-3]
//   [--s=120] [--retries=0] [--arms=off,on,weights] [--soft] [--out=<dir>]
// Prints, per arm and plan, the share of blows that got through (hit or block) in the first six exchanges, later, and in
// windows of six after a change of habit; the bets and how many were right.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const TICK = 0; const BET = 2; const THROUGH = 5; const HIT = 6;
export const WINDOW = 6;

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const seeds = one('seeds', '1-3');
  const [a, b] = seeds.split('-').map(Number);
  return {
    boss: one('boss', 'king'), phase: one('phase', ''), plans: one('plans', 'count;left;mixed').split(';').filter(Boolean),
    seeds: seeds.includes('-') ? Array.from({ length: b - a + 1 }, (_, i) => a + i) : seeds.split(',').map(Number),
    s: Number(one('s', '120')), retries: Number(one('retries', '0')), arms: one('arms', 'off,on').split(','),
    soft: argv.includes('--soft'), out: resolve(one('out', join('build', 'mind', one('boss', 'king')))),
  };
}

const share = (rows, i) => (rows.length ? +(rows.filter((r) => r[i]).length / rows.length).toFixed(2) : null);

/** The tick each habit of a plan starts at ("a>b@60" = [0, 3600]). */
export const starts = (plan) => plan.split('>').map((p) => Math.round(Number(p.split('@')[1] ?? 0) * 60));

/** One plan's fights: through-rates early and late in each habit, and the bets. */
export function summarize(plan, runs) {
  const from = starts(plan);
  const parts = from.map((t, i) => {
    const cut = runs.map((r) => r.log.filter((l) => l[TICK] >= t && l[TICK] < (from[i + 1] ?? Infinity)));
    const early = cut.flatMap((l) => l.slice(0, WINDOW));
    const next = cut.flatMap((l) => l.slice(WINDOW, 2 * WINDOW));
    const late = cut.flatMap((l) => l.slice(2 * WINDOW));
    const all = cut.flat();
    const bets = all.filter((l) => l[BET]);
    return {
      habit: plan.split('>')[i].split('@')[0], n: all.length, early: share(early, THROUGH), next: share(next, THROUGH), late: share(late, THROUGH),
      hits: share(all, HIT), bet: +(bets.length / Math.max(all.length, 1)).toFixed(2), bet_through: share(bets, THROUGH),
      plain_through: share(all.filter((l) => !l[BET]), THROUGH), kinds: count(bets, BET),
    };
  });
  const deaths = runs.reduce((a, r) => a + r.deaths, 0);
  return { plan, runs: runs.length, deaths, hp_left: +(runs.reduce((a, r) => a + r.hp, 0) / runs.length).toFixed(2), parts };
}

const count = (rows, i) => rows.reduce((o, r) => ({ ...o, [r[i]]: (o[r[i]] || 0) + 1 }), {});

export const line = (arm, s) => s.parts.map((p) => `${arm.padEnd(7)} ${s.plan.padEnd(22)} ${p.habit.padEnd(8)} n ${String(p.n).padStart(4)}  through ${p.early} > ${p.next} > ${p.late}`
  + `  hit ${p.hits}  bets ${p.bet} ${JSON.stringify(p.kinds)} through ${p.bet_through} (plain ${p.plain_through})  deaths ${s.deaths} hp ${s.hp_left}`).join('\n');

async function run(opt, arm) {
  const out = join(opt.out, `${arm}.json`).replaceAll('\\', '/');
  const cfg = { plans: opt.plans, seeds: opt.seeds, s: opt.s, retries: opt.retries, soft: opt.soft, arm, out };
  const args = ['res://dev/boss_mind/mind_lab.tscn', '--', `--boss=${opt.boss}`, `--bossmind-n43=${arm === 'off' ? 'off' : 'on'}`];
  if (opt.phase) args.push(`--phase=${opt.phase}`);
  const res = await runGodot(args, { env: { ...process.env, GTAI_MIND_LAB: JSON.stringify(cfg) }, name: 'boss-mind', timeoutMs: 1500000, stopOn: SCRIPT_ERROR });
  writeFileSync(join(opt.out, `${arm}.log`), res.out);
  if (res.status || res.timedOut || SCRIPT_ERROR.test(res.out)) throw Error(`${describe(res)}\n${res.out.slice(-2500)}`);
  return JSON.parse(readFileSync(out, 'utf8'));
}

async function main(argv) {
  const opt = parseArgs(argv);
  mkdirSync(opt.out, { recursive: true });
  for (const arm of opt.arms) {
    const rows = await run(opt, arm);
    for (const plan of opt.plans) console.log(line(arm, summarize(plan, rows.filter((r) => r.plan === plan))));
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2)).catch((e) => { console.error(e.message); process.exit(1); });
