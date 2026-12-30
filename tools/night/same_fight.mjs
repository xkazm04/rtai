#!/usr/bin/env node
// Is it the same fight? One bot's gauntlet on one seed, started several ways, its state written down
// as each tick begins (project/dev/play_watch/same_fight.tscn); names the first tick at which a way parts
// from the first one, and what differs on it.
//   node tools/night/same_fight.mjs [--seeds=7,1,3] [--waves=2] [--ways=bare,play,cut,film,film20]
//        [--size=1280x720] [--out=build/same-fight] [-- <game flags>]
// Ways: bare = the sim alone (what counts and tests run); play = the street's whole view, no cards;
// cut = with the pick cards at once (--pick-hold=0): the picture of a film, the fight of the counts;
// film = with the pick cards, as films and the owner see it. A number = frames a second (30: two ticks a
// frame): whatever counts frames shows itself without a window. w- in front = in a window (take the
// capture slot first), -real behind = the machine's own frame rate.
// Runs with cards and runs without are two fights by design: the world plays on under a wave's last
// death before its cards come, and Rivet walks on in that time. So film ways are compared with the
// first film way, the others with the first other.
// --size = the picture, with or without a window. With --walk-in-n45 it is part of the fight: a film window
// (one pixel is one pixel) wider than 1440 shows more street, and the waves walk in from farther out.
// Exit 0 when every way plays its group's fight, 1 when one parts, 2 a run failed.
import { mkdirSync, rmSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { firstDifference, load, say } from './same_fight_diff.mjs';

const SCENE = 'res://dev/play_watch/same_fight.tscn';
const WAY = /^(w-)?(bare|play|film|cut)(\d+)?(-real)?$/;

export function parse(argv) {
  const cut = argv.indexOf('--');
  const o = { seeds: '7,1,3', waves: '2', ways: 'bare,play,cut,film,film20', size: '1280x720', out: 'build/same-fight', keep: false,
    flags: cut < 0 ? [] : argv.slice(cut + 1) };
  for (const a of cut < 0 ? argv : argv.slice(0, cut)) {
    const [k, v] = a.replace(/^--/, '').split('=');
    if (k === 'keep') o.keep = true;
    else if (a.startsWith('--') && ['seeds', 'waves', 'ways', 'size', 'out'].includes(k) && v) o[k] = v;
    else throw new Error(`same_fight: unknown argument ${a}`);
  }
  o.ways = o.ways.split(',').map(way);
  o.seeds = o.seeds.split(',');
  return o;
}

/** What a way's name says. */
export function way(name) {
  const m = WAY.exec(name);
  if (!m || (m[1] && m[2] === 'bare')) throw new Error(`same_fight: no way called ${name}`);
  return { name, windowed: !!m[1], open: m[2], cards: m[2] === 'film', atOnce: m[2] === 'cut', fps: m[4] ? 0 : Number(m[3] ?? 60) };
}

/** The engine's arguments for one run. */
export function command(w, seed, trace, o) {
  const window = ['--position', '0,1440', '--rendering-driver', 'd3d12', '--disable-vsync', '--resolution', o.size];
  return [...(w.windowed ? window : []), ...(w.fps ? ['--fixed-fps', `${w.fps}`] : []), '--quit-after', '40000', SCENE, '--',
    '--bot=average', `--seed=${seed}`, `--waves=${o.waves}`, `--trace=${trace}`, ...(w.windowed ? [] : [`--open-as=${{ bare: 'none', cut: 'film' }[w.open] ?? w.open}`, `--screen=${o.size}`]),
    ...(w.cards || w.atOnce ? ['--pick-view'] : []), ...(w.atOnce ? ['--pick-hold=0'] : []), ...o.flags];
}

/** Runs every way of one seed in turn; [{name, line, parts}]. */
async function seedRuns(seed, o, dir) {
  const first = {};
  const out = [];
  for (const w of o.ways) {
    const trace = join(dir, `${seed}-${w.name}.jsonl`).replace(/\\/g, '/');
    const res = await runGodot(command(w, seed, trace, o), { headless: !w.windowed, timeoutMs: 230000, name: 'same-fight' });
    if (res.status !== 0) throw new Error(`same_fight: seed ${seed} ${w.name}: ${describe(res)}\n${res.out.slice(-1500)}`);
    const rows = load(trace);
    const group = w.cards ? 'cards' : 'none';
    const base = first[group];
    if (!base) first[group] = { name: w.name, rows };
    const d = base ? firstDifference(base.rows, rows) : null;
    const line = d ? `against ${base.name}: ${say(d)}` : `${rows.length} ticks (the others are held to it)`;
    out.push({ name: w.name, parts: !!d && (d.tick !== null || d.ticks[0] !== d.ticks[1]) });
    console.log(`seed ${seed} ${w.name}: ${line}`);
    if (!o.keep) rmSync(trace);
  }
  return out;
}

export async function main(argv) {
  const o = parse(argv);
  const dir = resolve(o.out);
  mkdirSync(dir, { recursive: true });
  let parted = 0;
  for (const seed of o.seeds) parted += (await seedRuns(seed, o, dir)).filter((r) => r.parts).length;
  console.log(parted ? `same_fight: ${parted} run(s) played another fight` : 'same_fight: the same fight every way');
  return parted ? 1 : 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try {
    process.exitCode = await main(process.argv.slice(2));
  } catch (e) {
    console.error(e.message);
    process.exitCode = 2;
  }
}
