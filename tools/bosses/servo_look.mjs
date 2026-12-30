#!/usr/bin/env node
// n45 servo-duel: what a player sees of Servo, counted from what his rig drew each tick (dev/servo_look, no window).
// node tools/bosses/servo_look.mjs [--arms=off,on] [--seeds=1-10] [--s=60] [--bot=boss|human|humanduel] [--phase=2]
//   [--flag=--servo-look-n45] [--game-flag=<flag for both arms>]... [--out=build/servo-look] [--reuse]
// Per arm: jumps of the whole of him, of a pad, the body and its facing in one tick (by blow and moment), seconds he stands still with Rivet
// in reach, hits that no drawn part was near, seconds inside a box, blows a minute, fight length, the state hashes.
// Two engines at most, the second after the first is up.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { sideBySide } from '../tests/engines.mjs';
import { BOTS } from './numbers.mjs';

const TPS = 60;
export const STATES = ['idle', 'windup', 'active', 'recover', 'transition', 'defeated', 'down', 'check'];
// Row: tick, state, blow, t, phase, body xy, Rivet xy, drawn body xy, facing, left pad xy, right pad xy,
// left foot xy t, right foot xy t, lift, hurt, dealt, boxed, scale
const [TICK, STATE, BLOW, , , BX, BY, RX, RY, OX, OY, FACE, PLX, PLY, PRX, PRY] = Array.from({ length: 16 }, (_, i) => i);
const [LFX, LFT, RFX, RFT, DEALT, BOXED] = [16, 18, 19, 21, 24, 25];
export const PAD_M = 1.4; // a pad's own width: a step longer than that leaves a gap between two pictures of it
export const BODY_M = 0.3;
export const LEAP_M = 0.6; // the whole of him, as drawn, in one tick: 36 m/s, his dash is 22
export const FACE_DEG = 25;
export const NEAR_M = 1.6; // a pad's 0.7 m, Rivet's 0.4 and half a metre of grace
export const REACH_M = 4.5;

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const seeds = one('seeds', '1-10');
  const [a, b] = seeds.split('-').map(Number);
  const bot = one('bot', 'boss');
  if (bot !== 'boss' && !(bot in BOTS)) throw Error(`unknown bot ${bot}`);
  return {
    seeds: seeds.includes('-') ? Array.from({ length: b - a + 1 }, (_, i) => a + i) : seeds.split(',').map(Number),
    arms: one('arms', 'off,on').split(','), s: Number(one('s', '60')), bot, phase: one('phase', ''), flag: one('flag', '--servo-look-n45'),
    game: argv.filter((x) => x.startsWith('--game-flag=')).map((x) => x.slice(12)), out: resolve(one('out', join('build', 'servo-look'))), reuse: argv.includes('--reuse'),
  };
}

const turn = (a, b) => Math.abs(((b - a + 540) % 360) - 180);
/** How far `p` is from an arm: the drawn body's middle to its pad. */
export function toArm(p, from, to) {
  const d = [to[0] - from[0], to[1] - from[1]];
  const u = Math.min(Math.max(((p[0] - from[0]) * d[0] + (p[1] - from[1]) * d[1]) / Math.max(d[0] ** 2 + d[1] ** 2, 1e-9), 0), 1);
  return Math.hypot(p[0] - from[0] - d[0] * u, p[1] - from[1] - d[1] * u);
}
const bump = (o, k, n = 1) => { o[k] = (o[k] ?? 0) + n; };

/** One fight's rows -> what was seen. */
export function look(rows) {
  const out = { leap: {}, pad: {}, body: {}, face: {}, far_hits: {}, hits: 0, slide_m: 0, still: 0, still_long: 0, boxed: 0, blows: {}, worst: [] };
  let still = 0; // the first row is the drawing before he took his place
  for (let i = 2; i < rows.length; i++) {
    const a = rows[i - 1]; const b = rows[i];
    if (b[TICK] !== a[TICK] + 1) continue;
    const at = a[STATE] === b[STATE] ? STATES[b[STATE]] : `${STATES[a[STATE]]}>${STATES[b[STATE]]}`;
    const key = `${b[STATE] ? b[BLOW] : a[BLOW]} ${at}`;
    const note = (kind, size) => { bump(out[kind], key); out.worst.push([kind, +size.toFixed(2), b[TICK], key]); };
    const pads = [[PLX, PLY], [PRX, PRY]].map(([x, y]) => Math.hypot((b[x] - b[OX]) - (a[x] - a[OX]), (b[y] - b[OY]) - (a[y] - a[OY])));
    if (Math.max(...pads) > PAD_M) note('pad', Math.max(...pads));
    const body = Math.hypot((b[OX] - b[BX]) - (a[OX] - a[BX]), (b[OY] - b[BY]) - (a[OY] - a[BY]));
    const leap = Math.hypot(b[OX] - a[OX], b[OY] - a[OY]);
    const own = Math.hypot(b[BX] - a[BX], b[BY] - a[BY]);
    if (leap > LEAP_M) note('leap', leap);
    else if (body > BODY_M && own < LEAP_M) note('body', body); // a push he is slid out of is no lurch
    if (turn(a[FACE], b[FACE]) > FACE_DEG) note('face', turn(a[FACE], b[FACE]));
    for (const [x, t] of [[LFX, LFT], [RFX, RFT]]) if (a[t] === -1 && b[t] === -1) out.slide_m += Math.hypot(b[x] - a[x], b[x + 1] - a[x + 1]);
    if (a[STATE] !== 1 && b[STATE] === 1) bump(out.blows, b[BLOW]);
    if (b[DEALT] > a[DEALT] && b[STATE] === 2) {
      out.hits++;
      const near = Math.min(...[[PLX, PLY], [PRX, PRY]].map(([x, y]) => toArm([b[RX], b[RY]], [b[OX], b[OY]], [b[x], b[y]])));
      if (near > NEAR_M) bump(out.far_hits, b[BLOW]);
    }
    const quiet = b[STATE] === 0 && Math.hypot(b[RX] - b[BX], b[RY] - b[BY]) <= REACH_M && Math.hypot(b[BX] - a[BX], b[BY] - a[BY]) * TPS < 0.3;
    still = quiet ? still + 1 : 0;
    out.still += quiet ? 1 : 0;
    out.still_long = Math.max(out.still_long, still);
    out.boxed += b[BOXED];
  }
  return out;
}

const add = (into, o) => { for (const [k, n] of Object.entries(o)) bump(into, k, n); return into; };
const total = (o) => Object.values(o).reduce((a, c) => a + c, 0);
const sorted = (o) => Object.fromEntries(Object.entries(o).sort((a, b) => b[1] - a[1]));

/** An arm's fights as one row; `sums` holds the parts. */
export function summarize(runs) {
  const seen = runs.map((r) => look(r.rows));
  const min = runs.reduce((a, r) => a + r.ticks, 0) / (60 * TPS);
  const sums = Object.fromEntries(['leap', 'pad', 'body', 'face', 'far_hits', 'blows'].map((k) => [k, sorted(seen.reduce((a, s) => add(a, s[k]), {}))]));
  const n = (k) => seen.reduce((a, s) => a + s[k], 0);
  return {
    row: {
      fights: runs.length, minutes: +min.toFixed(1), won: runs.filter((r) => r.won).length, deaths: runs.reduce((a, r) => a + r.deaths, 0), taken: Math.round(runs.reduce((a, r) => a + r.told.dealt, 0)),
      blows_min: +(total(sums.blows) / min).toFixed(1), leaps: total(sums.leap), pad_jumps: total(sums.pad), body_jumps: total(sums.body), face_jumps: total(sums.face), hits: n('hits'), far_hits: total(sums.far_hits),
      still_s_min: +(n('still') / TPS / min).toFixed(2), still_long_s: +(Math.max(...seen.map((s) => s.still_long)) / TPS).toFixed(2), slide_m_min: +(n('slide_m') / min).toFixed(2), boxed_pct: +(100 * n('boxed') / (min * 3600)).toFixed(1),
    },
    sums, worst: seen.flatMap((s, i) => s.worst.map((w) => [runs[i].seed, ...w])).sort((a, b) => b[2] - a[2]).slice(0, 400),
  };
}

async function run(opt, arm, started) {
  const out = join(opt.out, `${opt.bot}${opt.phase}-${arm}.json`).replaceAll('\\', '/');
  if (!opt.reuse || !existsSync(out)) {
    const args = ['--fixed-fps', '60', 'res://dev/servo_look/servo_look.tscn', '--', '--boss=servo', '--bot=boss', '--boss-brain=on', '--duel-kit=on', '--stance=on', `${opt.flag}=${arm}`,
      ...opt.game, ...(BOTS[opt.bot] ?? []), ...(opt.phase ? [`--phase=${opt.phase}`] : []), `--look-out=${out}`, `--look-seeds=${opt.seeds}`, `--look-seconds=${opt.s}`];
    const res = await runGodot(args, { name: 'servo-look', timeoutMs: 900000, stopOn: SCRIPT_ERROR, onLine: () => started() });
    if (res.status || res.timedOut || SCRIPT_ERROR.test(res.out)) throw Error(`${describe(res)}\n${res.out.slice(-2500)}`);
  }
  return JSON.parse(readFileSync(out, 'utf8')).runs;
}

export async function main(argv) {
  const opt = parseArgs(argv);
  mkdirSync(opt.out, { recursive: true });
  const arms = await sideBySide(opt.arms.map((arm) => (started) => run(opt, arm, started)));
  const told = Object.fromEntries(opt.arms.map((arm, i) => [arm, summarize(arms[i])]));
  console.table(Object.fromEntries(Object.keys(told[opt.arms[0]].row).map((k) => [k, Object.fromEntries(opt.arms.map((a) => [a, told[a].row[k]]))])));
  for (const arm of opt.arms) for (const k of ['leap', 'pad', 'body', 'face', 'far_hits']) console.log(arm, k, JSON.stringify(told[arm].sums[k]));
  if (arms.length === 2) {
    const same = arms[0].filter((r, i) => JSON.stringify(r.course) === JSON.stringify(arms[1][i].course)).length;
    console.log(`state hashes equal, second by second: ${same} of ${arms[0].length} fights`);
  }
  writeFileSync(join(opt.out, `${opt.bot}${opt.phase}-look.json`), JSON.stringify(told, null, 1));
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) process.exit(await main(process.argv.slice(2)));
