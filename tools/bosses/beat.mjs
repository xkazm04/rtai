#!/usr/bin/env node
// n45 boss-beat: do a boss and his helpers strike together? The boss bot (dev/boss_beat/blow_lab.gd), headless, many
// seeds in one process, the flag off against on.
// node tools/bosses/beat.mjs --boss=king|kronk [--phase=2] [--seeds=1-20] [--s=60] [--bots=human,humanduel]
//   [--arms=off,on] [--flag=--boss-beat-n45] [--game-flag=<flag for both arms>] [--alone] [--out=<dir>] [--reuse]
// human = the average player's reads, humanduel = the same player who parries. Prints per bot and arm: pairs of blows
// from two sources that reach Rivet within PAIR ticks (told: he was in or beside both; felt: both touched him), blows
// that reached him a minute from the boss and from the helpers (over the ticks a helper stood), and what he lost.
// n45 guard-room: `room` = how the helpers stand as drawn, in % (dev/boss_beat/room_watch.gd says of what); --alone ends a
// fight when the helpers are down, so every rate is over the time they stood.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { BOTS } from './numbers.mjs';

export const PAIR = 21; // 0.35 s
const ID = 0; const LANDS = 3; const TOUCHED = 6;

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const seeds = one('seeds', '1-20');
  const [a, b] = seeds.split('-').map(Number);
  const bots = one('bots', 'human,humanduel').split(',');
  for (const bot of bots) if (!(bot in BOTS)) throw Error(`unknown bot ${bot}`);
  return {
    boss: one('boss', 'king'), phase: one('phase', ''), bots, arms: one('arms', 'off,on').split(','), s: Number(one('s', '60')),
    seeds: seeds.includes('-') ? Array.from({ length: b - a + 1 }, (_, i) => a + i) : seeds.split(',').map(Number),
    flag: one('flag', '--boss-beat-n45'), out: resolve(one('out', join('build', 'boss-beat', one('boss', 'king')))), reuse: argv.includes('--reuse'),
    alone: argv.includes('--alone'), game: argv.filter((x) => x.startsWith('--game-flag=')).map((x) => x.slice('--game-flag='.length)),
  };
}

/** Pairs of neighbouring blows from two sources, closer than `within` ticks. `who`: 'boss' (the boss is one), 'helpers', or any. */
export function pairs(blows, within = PAIR, touched = false, who = 'any') {
  const b = blows.filter((x) => x[LANDS] >= 0 && (!touched || x[TOUCHED])).sort((x, y) => x[LANDS] - y[LANDS]);
  let n = 0;
  for (let i = 1; i < b.length; i++) {
    const boss = b[i][ID] === 0 || b[i - 1][ID] === 0;
    if (b[i][ID] !== b[i - 1][ID] && b[i][LANDS] - b[i - 1][LANDS] <= within && (who === 'any' || boss === (who === 'boss'))) n++;
  }
  return n;
}

const sum = (xs) => xs.reduce((a, c) => a + c, 0);
const r1 = (x) => +x.toFixed(1);

/** Each count of the room watch over what it is a share of. */
const OF = { heap: 'pair', near_heap: 'near', cocked_hid: 'cocked', cocked_king: 'cocked', sides: 'near', idle_reach: 'stand', on_king: 'stand', in_wall: 'stand', jump: 'stand' };

/** How the helpers stood, % (null without the log). */
export function room(fights) {
  const total = (k) => sum(fights.map((f) => f.room?.[k] ?? 0));
  return total('stand') ? Object.fromEntries(Object.entries(OF).map(([k, of]) => [k, +(100 * total(k) / Math.max(total(of), 1)).toFixed(2)])) : null;
}

/** n45 seen-helper: the helpers' wind-ups that came to a blow (dev/boss_beat/seen_watch.gd): how many the boss covered for more
 * than half of their ticks, for more than half of the last 22, and the share of all their ticks (null without the log). */
export function seen(fights) {
  const w = fights.flatMap((f) => f.seen ?? []).filter((x) => x[4]);
  if (!w.length) return null;
  return {
    windups: w.length, covered: w.filter((x) => 2 * x[2] > x[1]).length, cue_covered: w.filter((x) => 2 * x[3] > Math.min(x[1], 22)).length,
    ticks: sum(w.map((x) => x[1])), covered_ticks: sum(w.map((x) => x[2])), ready_wait: r1(sum(w.map((x) => x[6])) / w.length), ready_most: Math.max(...w.map((x) => x[6])),
    longest: Math.max(...w.map((x) => x[1] + x[6])),
  };
}

/** n45 cult-apart: helpers drawn in one another by more than a third (dev/boss_beat/apart_watch.gd), ticks and stretches, and helpers
 * who stand before the boss's drawing, in % of their ticks (null without the log). */
export function apart(fights) {
  const total = (k) => sum(fights.map((f) => f.apart?.[k] ?? 0));
  if (!total('stand')) return null;
  const runs = fights.flatMap((f) => f.in_one ?? []);
  const pct = (a, b) => +(100 * total(a) / Math.max(total(b), 1)).toFixed(2);
  return {
    pair: total('pair'), in_one: total('in_one'), in_one_pct: pct('in_one', 'pair'), in_one_strike: total('in_one_strike'), fights_with: fights.filter((f) => f.in_one?.length).length,
    stretches: runs.length, long: runs.filter((x) => x[1] >= 15).length, longest: Math.max(0, ...runs.map((x) => x[1])), before_pct: pct('before', 'stand'), before: total('before'), before_strike: total('before_strike'),
  };
}

/** One arm's fights as one row. */
export function summarize(fights) {
  const per = (f) => fights.map(f);
  const min = sum(per((f) => f.together)) / 3600;
  const rate = (pick) => r1(sum(per((f) => f.blows.filter(pick).length)) / Math.max(min, 1e-9));
  const reached = (x) => x[LANDS] >= 0;
  return {
    fights: fights.length, minutes: r1(sum(per((f) => f.ticks)) / 3600), with_helpers: r1(min),
    pairs: sum(per((f) => pairs(f.blows))), boss_pairs: sum(per((f) => pairs(f.blows, PAIR, false, 'boss'))),
    helper_pairs: sum(per((f) => pairs(f.blows, PAIR, false, 'helpers'))), felt: sum(per((f) => pairs(f.blows, PAIR, true))),
    boss_min: r1(sum(per((f) => f.blows.filter((x) => x[ID] === 0 && reached(x)).length)) / (sum(per((f) => f.ticks)) / 3600)),
    boss_tells_min: r1(sum(per((f) => f.blows.filter((x) => x[ID] === 0).length)) / (sum(per((f) => f.ticks)) / 3600)),
    helper_min: rate((x) => x[ID] > 0 && reached(x)), helper_tells_min: rate((x) => x[ID] > 0),
    adds: per((f) => f.adds).reduce((a, c) => a.map((v, i) => v + c[i]), [0, 0, 0]), taken: Math.round(sum(per((f) => f.taken))),
    deaths: sum(per((f) => f.deaths)), won: per((f) => f.won).filter(Boolean).length,
    lost_min: r1(sum(per((f) => f.room?.lost ?? 0)) / Math.max(sum(per((f) => f.ticks)) / 3600, 1e-9)), room: room(fights), seen: seen(fights), apart: apart(fights),
  };
}

async function run(opt, bot, arm) {
  const out = join(opt.out, `${bot}-${arm}.json`).replaceAll('\\', '/');
  if (opt.reuse && existsSync(out)) return JSON.parse(readFileSync(out, 'utf8'));
  const args = ['res://dev/boss_beat/blow_lab.tscn', '--', `--boss=${opt.boss}`, '--boss-brain=on', '--duel-kit=on', '--stance=on',
    `${opt.flag}=${arm}`, ...opt.game, ...BOTS[bot], ...(opt.phase ? [`--phase=${opt.phase}`] : [])];
  const env = { ...process.env, GTAI_BLOW_LAB: JSON.stringify({ seeds: opt.seeds, s: opt.s, out, alone: opt.alone }) };
  const res = await runGodot(args, { env, name: 'boss-beat', timeoutMs: 1500000, stopOn: SCRIPT_ERROR });
  writeFileSync(join(opt.out, `${bot}-${arm}.log`), res.out);
  if (res.status || res.timedOut || SCRIPT_ERROR.test(res.out)) throw Error(`${describe(res)}\n${res.out.slice(-2500)}`);
  return JSON.parse(readFileSync(out, 'utf8'));
}

async function main(argv) {
  const opt = parseArgs(argv);
  mkdirSync(opt.out, { recursive: true });
  for (const bot of opt.bots) for (const arm of opt.arms) console.log(opt.boss, bot, arm, JSON.stringify(summarize(await run(opt, bot, arm))));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2)).catch((e) => { console.error(e.message); process.exit(1); });
