#!/usr/bin/env node
// What a street fight's frame costs, and whether two builds or two flag sets draw the same picture
// (n45 frame-cost). A bot's gauntlet on one seed (project/dev/bench/street_frames.tscn): the same
// ticks, the same bodies, the same street in every run.
//   node tools/perf/street_ab.mjs run --out=<dir> --arm=<name> [--seeds=7,1,3] [--waves=2]
//        [--shots=<every n ticks>] [--headless] [-- <game flags>]
//   node tools/perf/street_ab.mjs compare --out=<dir> <armA> <armB>
// `run` times every node (NodeSpans) or, with --shots, keeps stills instead (they cost time, so one
// or the other). Headless needs no window but leaves the graphics card's side out: polygons look
// three to six times cheaper than they are. On a busy machine run the arms in turn, a seed at a
// time, and trust the counts and the named rows before the milliseconds. For two builds, run it in
// each tree with the same --out. `compare` exits 0, or 1 when a still differs.
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { differing } from './pixel_ab.mjs';

const SCENE = 'res://dev/bench/street_frames.tscn';
/** The opening of wave 2: everybody arrives and the street runs indoors. */
const RUSH_TICKS = 240;
const SLOW_MS = 25;

export function parse(argv) {
  const cut = argv.indexOf('--');
  const own = cut < 0 ? argv : argv.slice(0, cut);
  const o = { cmd: own[0], out: '', arm: '', seeds: '7', waves: '2', shots: '', headless: false,
    arms: [], flags: cut < 0 ? [] : argv.slice(cut + 1) };
  for (const a of own.slice(1)) {
    const [k, ...rest] = a.replace(/^--/, '').split('=');
    if (!a.startsWith('--')) o.arms.push(a);
    else if (k === 'headless') o.headless = true;
    else if (['out', 'arm', 'seeds', 'waves', 'shots'].includes(k)) o[k] = rest.join('=');
    else throw new Error(`street_ab: unknown argument ${a}`);
  }
  if (!['run', 'compare'].includes(o.cmd)) throw new Error('street_ab: run or compare');
  if (!o.out) throw new Error('street_ab: --out=<dir> is missing');
  if (o.cmd === 'run' && !o.arm) throw new Error('street_ab: --arm=<name> is missing');
  if (o.cmd === 'compare' && o.arms.length !== 2) throw new Error('street_ab: compare takes two arms');
  return o;
}

export const median = (a) => [...a].sort((x, y) => x - y)[a.length >> 1] ?? NaN;

/** One run: medians over the frames that carried a tick, whole and in the rush of wave 2. */
export function summary(frames, spans, rushAt) {
  const played = frames.tick.map((_, i) => i).filter((i) => i > 60 && frames.tick[i] > frames.tick[i - 1]);
  const rush = played.filter((i) => frames.tick[i] >= rushAt && frames.tick[i] < rushAt + RUSH_TICKS);
  const part = (ix) => ({ wall: median(ix.map((i) => frames.wall_ms[i])), flush: median(ix.map((i) => frames.flush_ms[i])),
    calls: median(ix.map((i) => frames.draw_calls[i])), slow: ix.filter((i) => frames.wall_ms[i] > SLOW_MS).length });
  return { all: part(played), rush: part(rush), rows: Object.fromEntries(spans.rows.map((r) => [r.label, r.mean_ms])) };
}

async function run(o) {
  const dir = resolve(o.out);
  mkdirSync(dir, { recursive: true });
  for (const seed of o.seeds.split(',')) {
    const at = join(dir, `${o.arm}-${seed}`).replace(/\\/g, '/');
    const probe = o.shots ? [`--shots=${at}`, `--shots-every=${o.shots}`] : [`--frames=${at}.json`, `--spans=${at}.spans.json`];
    const engine = ['--position', '0,1440', '--rendering-driver', 'd3d12', '--disable-vsync', '--resolution', o.shots ? '1280x720' : '1920x1080'];
    const res = await runGodot([...(o.headless ? [] : engine), '--fixed-fps', '60', '--quit-after', '12000', SCENE, '--', '--bot=average',
      `--seed=${seed}`, '--pick=greedy', '--pick-view', `--waves=${o.waves}`, ...probe, ...o.flags],
    { headless: o.headless, timeoutMs: 5 * 60 * 1000, name: 'street-ab' });
    writeFileSync(`${at}.log`, res.out);
    console.log(`street_ab: ${o.arm} seed ${seed}: ${describe(res)}`);
    if (res.status !== 0) return 1;
  }
  return 0;
}

function read(dir, arm, seed) {
  const at = join(dir, `${arm}-${seed}`);
  const wave2 = readFileSync(`${at}.log`, 'utf8').match(/wave 2 tick (\d+)/);
  return summary(JSON.parse(readFileSync(`${at}.json`, 'utf8')), JSON.parse(readFileSync(`${at}.spans.json`, 'utf8')), Number(wave2?.[1] ?? Infinity));
}

function compare(o) {
  const dir = resolve(o.out);
  const [a, b] = o.arms;
  const seeds = readdirSync(dir).map((n) => n.match(/^(.+)-(\d+)\.log$/)).filter((m) => m?.[1] === a).map((m) => m[2]);
  let unlike = 0;
  let pairs = 0;
  for (const seed of seeds.filter((s) => existsSync(join(dir, `${b}-${s}.log`)))) {
    pairs += 1;
    const [sa, sb] = [a, b].map((arm) => join(dir, `${arm}-${seed}`));
    if (existsSync(sa) && existsSync(sb)) {
      const diff = differing(sa, sb);
      unlike += diff.length;
      console.log(`seed ${seed}: ${readdirSync(sa).length} stills, ${diff.length} differ ${diff.slice(0, 20).join(',')}`);
    }
    if (!existsSync(`${sa}.spans.json`) || !existsSync(`${sb}.spans.json`)) continue;
    const [ra, rb] = [read(dir, a, seed), read(dir, b, seed)];
    for (const [title, k] of [['whole run', 'all'], ['wave 2 opens', 'rush']]) {
      console.log(`seed ${seed} ${title}: ${['wall', 'flush', 'calls', 'slow'].map((m) => `${m} ${+ra[k][m].toFixed(2)} -> ${+rb[k][m].toFixed(2)}`).join(', ')}`);
    }
    const labels = [...new Set([...Object.keys(ra.rows), ...Object.keys(rb.rows)])];
    const top = (l) => Math.max(ra.rows[l] ?? 0, rb.rows[l] ?? 0);
    for (const l of labels.sort((x, y) => top(y) - top(x)).slice(0, 14)) {
      console.log(`  ${(ra.rows[l] ?? 0).toFixed(3)} -> ${(rb.rows[l] ?? 0).toFixed(3)} ms  ${l}`);
    }
  }
  if (!pairs) throw new Error(`street_ab: no seed was run for both ${a} and ${b} in ${dir}`);
  return unlike ? 1 : 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try {
    const o = parse(process.argv.slice(2));
    process.exitCode = o.cmd === 'run' ? await run(o) : compare(o);
  } catch (e) {
    console.error(e.message);
    process.exitCode = 2;
  }
}
