#!/usr/bin/env node
// What a street fight's frame costs, and whether two builds or two flag sets draw the same picture
// (n45 frame-cost). A bot's gauntlet on one seed (project/dev/bench/street_frames.tscn): the same
// ticks, the same bodies, the same street in every run.
//   node tools/perf/street_ab.mjs run --out=<dir> --arm=<name> [--seeds=7,1,3] [--waves=2]
//        [--shots=<every n ticks>] [--headless] [--play] [--bare] [--series] [-- <game flags>]
//   ... run --scene=city|chase [--secs=60]: a drive through free roam instead (n45 city-cost;
//        project/dev/bench/city_frames.tscn), with the state hash of every second and the sim's
//        systems timed one by one; `compare` lays the hashes over one another too.
//   node tools/perf/street_ab.mjs compare --out=<dir> <armA> <armB>
//   node tools/perf/street_ab.mjs waves --out=<dir> <arm>...
// `run` times every node (NodeSpans) or, with --shots, keeps stills instead (they cost time, so one
// or the other). --play leaves the pick cards out, as the play-pass does; --bare leaves NodeSpans
// out, for frame times; --series keeps every row of every frame. `waves` lays the waves of a run
// beside one another, the first four seconds of each apart: that is where the slow frames are.
// Headless needs no window but leaves the graphics card's side out: polygons look three to six
// times cheaper than they are. On a busy machine run the arms in turn, a seed at a
// time, and trust the counts and the named rows before the milliseconds. For two builds, run it in
// each tree with the same --out. `compare` exits 0, or 1 when a still differs.
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { differing } from './pixel_ab.mjs';

const SCENE = 'res://dev/bench/street_frames.tscn';
const DRIVE = 'res://dev/bench/city_frames.tscn';
const SCENES = ['street', 'city', 'chase'];
/** The opening of wave 2: everybody arrives and the street runs indoors. */
const RUSH_TICKS = 240;
const SLOW_MS = 25;

export function parse(argv) {
  const cut = argv.indexOf('--');
  const own = cut < 0 ? argv : argv.slice(0, cut);
  const o = { cmd: own[0], out: '', arm: '', seeds: '7', waves: '2', shots: '', headless: false,
    play: false, bare: false, series: false, scene: 'street', secs: '60', arms: [], flags: cut < 0 ? [] : argv.slice(cut + 1) };
  for (const a of own.slice(1)) {
    const [k, ...rest] = a.replace(/^--/, '').split('=');
    if (!a.startsWith('--')) o.arms.push(a);
    else if (['headless', 'play', 'bare', 'series'].includes(k)) o[k] = true;
    else if (['out', 'arm', 'seeds', 'waves', 'shots', 'scene', 'secs'].includes(k)) o[k] = rest.join('=');
    else throw new Error(`street_ab: unknown argument ${a}`);
  }
  if (!['run', 'compare', 'waves'].includes(o.cmd)) throw new Error('street_ab: run, compare or waves');
  if (!SCENES.includes(o.scene)) throw new Error(`street_ab: --scene is one of ${SCENES}`);
  if (!o.out) throw new Error('street_ab: --out=<dir> is missing');
  if (o.cmd === 'run' && !o.arm) throw new Error('street_ab: --arm=<name> is missing');
  if (o.cmd === 'waves' && !o.arms.length) throw new Error('street_ab: waves takes an arm or more');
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

/** Each wave's opening and its rest: frames, those over 25 ms, and the middle frame. `opens` = ticks. */
export function byWave(frames, opens) {
  const part = (from, to) => {
    const ix = frames.tick.map((_, i) => i).filter((i) => i > 60 && frames.tick[i] > frames.tick[i - 1]
      && frames.tick[i] >= from && frames.tick[i] < to);
    const mid = (k) => median(ix.map((i) => frames[k][i]));
    return { frames: ix.length, slow: ix.filter((i) => frames.wall_ms[i] > SLOW_MS).length,
      wall: mid('wall_ms'), flush: mid('flush_ms'), calls: mid('draw_calls') };
  };
  return opens.map((at, n) => ({ wave: n + 1, opening: part(at, at + RUSH_TICKS), rest: part(at + RUSH_TICKS, opens[n + 1] ?? Infinity) }));
}

/** The first tick whose state hash two drives do not share; null when all are equal. */
export function unlikeHash(a, b) {
  const [x, y] = [a, b].map((t) => t.trim().split('\n'));
  const i = x.findIndex((line, n) => line !== y[n]);
  if (i < 0) return x.length === y.length ? null : Number(y[x.length].split(' ')[0]);
  return Number(x[i].split(' ')[0]);
}

function waves(o) {
  const dir = resolve(o.out);
  console.log('run | wave | opening: frames, over 25 ms, middle ms, redraw ms, draw calls | rest: the same');
  for (const arm of o.arms) {
    for (const log of readdirSync(dir).filter((n) => n.startsWith(`${arm}-`) && n.endsWith('.log'))) {
      const at = join(dir, log.slice(0, -4));
      const opens = [...readFileSync(`${at}.log`, 'utf8').matchAll(/wave \d+ tick (\d+)/g)].map((m) => Number(m[1]));
      const show = (p) => `${p.frames}, ${p.slow}, ${p.wall?.toFixed(1)}, ${p.flush?.toFixed(1)}, ${p.calls}`;
      for (const w of byWave(JSON.parse(readFileSync(`${at}.json`, 'utf8')), opens)) {
        console.log(`${log.slice(0, -4)} | ${w.wave} | ${show(w.opening)} | ${show(w.rest)}`);
      }
    }
  }
  return 0;
}

async function run(o) {
  const dir = resolve(o.out);
  mkdirSync(dir, { recursive: true });
  for (const seed of o.seeds.split(',')) {
    const at = join(dir, `${o.arm}-${seed}`).replace(/\\/g, '/');
    const probe = o.shots ? [`--shots=${at}`, `--shots-every=${o.shots}`]
      : [`--frames=${at}.json`, ...(o.bare ? [] : [`--spans=${at}.spans.json`]), ...(o.series ? ['--series'] : [])];
    const cards = o.play ? [] : ['--pick=greedy', '--pick-view'];
    const engine = ['--position', '0,1440', '--rendering-driver', 'd3d12', '--disable-vsync', '--resolution', o.shots ? '1280x720' : '1920x1080'];
    const game = o.scene === 'street' ? [SCENE, '--', '--bot=average', ...cards, `--waves=${o.waves}`] : [DRIVE, '--', `--drive=${o.scene}`,
      `--drive-seconds=${o.secs}`, `--hashes=${at}.hash`, ...(o.shots || o.bare ? [] : [`--systems=${at}.sys.json`])];
    const res = await runGodot([...(o.headless ? [] : engine), '--fixed-fps', '60', '--quit-after', '12000', ...game, `--seed=${seed}`, ...probe, ...o.flags],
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

export function compare(o) {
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
    if (existsSync(`${sa}.hash`) && existsSync(`${sb}.hash`)) {
      const at = unlikeHash(...[sa, sb].map((x) => readFileSync(`${x}.hash`, 'utf8')));
      unlike += at === null ? 0 : 1; // two drives may part at tick 0
      console.log(`seed ${seed}: state hashes ${at === null ? 'equal every second' : `part at tick ${at}`}`);
    }
    if (!existsSync(`${sa}.spans.json`) || !existsSync(`${sb}.spans.json`)) continue;
    const [ra, rb] = [read(dir, a, seed), read(dir, b, seed)];
    for (const [title, k] of [['whole run', 'all'], ['wave 2 opens', 'rush']]) {
      if (Number.isNaN(ra[k].wall)) continue;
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
    process.exitCode = o.cmd === 'run' ? await run(o) : o.cmd === 'waves' ? waves(o) : compare(o);
  } catch (e) {
    console.error(e.message);
    process.exitCode = 2;
  }
}
