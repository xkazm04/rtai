#!/usr/bin/env node
// The long frames of a drive through the city, each with what ran in it (n45 chase-hitch).
//   node tools/perf/long_frames.mjs run --out=<dir> [--arm=<name>] [--seeds=2] [--rounds=3]
//        [--drive=chase] [--secs=31] [--headless] [-- <game flags>]
//   node tools/perf/long_frames.mjs list --out=<dir> [--arm=<name>] [--ms=100]
// `run` drives project/dev/bench/city_frames.tscn, one engine after the other, with the engine's own
// list of what it loads. `list` names, for every frame over --ms after the first second of play, its
// tick, the phase that took the time, the cause the game's hitch log gives, and the files read
// in it; then the ticks that come again (within 2) in two rounds of the same arm and seed. A long
// frame that does not come again is the machine's, not the game's: `outside` means that a second
// thread of the game, which only sleeps, woke late too.
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';

const DRIVE = 'res://dev/bench/city_frames.tscn';
const FROM_TICK = 62;
const NEAR = 2;

export function parse(argv) {
  const cut = argv.indexOf('--');
  const own = cut < 0 ? argv : argv.slice(0, cut);
  const o = { cmd: own[0], out: '', arm: '', seeds: '2', rounds: '3', drive: 'chase', secs: '31', ms: '100', headless: false,
    flags: cut < 0 ? [] : argv.slice(cut + 1) };
  for (const a of own.slice(1)) {
    const m = a.match(/^--(out|arm|seeds|rounds|drive|secs|ms)=(.+)$/);
    if (a === '--headless') o.headless = true;
    else if (m) o[m[1]] = m[2];
    else throw new Error(`long_frames: unknown argument ${a}`);
  }
  if (!['run', 'list'].includes(o.cmd)) throw new Error('long_frames: run or list');
  if (!o.out) throw new Error('long_frames: --out=<dir> is missing');
  return o;
}

async function run(o) {
  const dir = resolve(o.out);
  mkdirSync(dir, { recursive: true });
  const engine = ['--position', '0,1440', '--rendering-driver', 'd3d12', '--disable-vsync', '--resolution', '1920x1080'];
  for (let round = 1; round <= Number(o.rounds); round++) {
    for (const seed of o.seeds.split(',')) {
      const at = join(dir, `${o.arm || 'now'}-${seed}-${round}`).replace(/\\/g, '/');
      rmSync(`${at}.jsonl`, { force: true }); // the hitch log is written on at its end
      const res = await runGodot([...(o.headless ? [] : engine), '--verbose', '--fixed-fps', '60', '--quit-after', '12000', DRIVE, '--',
        `--drive=${o.drive}`, `--drive-seconds=${o.secs}`, '--say-ticks', `--seed=${seed}`, `--hashes=${at}.hash`,
        `--frames=${at}.json`, `--hitch-log=${at}.jsonl`, ...o.flags], { headless: o.headless, timeoutMs: 4 * 60 * 1000, name: 'long-frames' });
      writeFileSync(`${at}.log`, res.out);
      console.log(`long_frames: ${o.arm || 'now'} seed ${seed} round ${round}: ${describe(res)}`);
      if (res.status !== 0) return 1;
    }
  }
  return 0;
}

/** What the log says after each frame's line: {tick: {loads: [file], firsts: [what]}}. The line is written
 *  before the world steps, so the frame that ends on tick 8 is what follows the line "tick 7". */
export function byTick(log) {
  const rows = new Map();
  let row = null;
  for (const line of log.split(/\r?\n/)) {
    const tick = line.match(/bench: tick (\d+)$/);
    const load = line.match(/^Loading resource: (\S+)/);
    const first = line.match(/bench: first (.+), tick (\d+)$/);
    if (tick) rows.set(Number(tick[1]), row = { loads: [], firsts: [] });
    else if (load && row) row.loads.push(load[1].replace(/^res:\/\//, '').replace(/^\.godot\/imported\//, '').replace(/-[0-9a-f]{32}\..*$/, ''));
    else if (first && row) row.firsts.push(first[1]);
  }
  return rows;
}

const PHASES = ['process', 'flush', 'draw', 'pump', 'physics'];

/** The frames over `ms`: [{tick, wall, phase, phaseMs, cause, loads, firsts}]. `hitches`: tick -> cause. */
export function longFrames(frames, rows, hitches, ms) {
  const out = [];
  frames.wall_ms.forEach((wall, i) => {
    const tick = frames.tick[i];
    if (wall <= ms || tick < FROM_TICK) return;
    const at = (k) => { const v = frames[`${k}_ms`]?.[i] ?? 0; return v <= wall ? v : 0; }; // headless nothing is drawn, and what counts from the draw runs on
    const phase = PHASES.reduce((a, b) => (at(b) > at(a) ? b : a));
    const own = rows.get(tick - 1);
    // Nothing read by its scripts: then what the frame before left for its flush and draw.
    const near = [own?.loads.length ? null : rows.get(tick - 2), own].filter(Boolean);
    out.push({ tick, wall: +wall.toFixed(0), phase, phaseMs: +at(phase).toFixed(0), cause: hitches.get(tick) ?? hitches.get(tick + 1) ?? '?',
      loads: [...new Set(near.flatMap((r) => r.loads))], firsts: near.flatMap((r) => r.firsts), strips: missesAt(frames, tick) });
  });
  return out;
}

/** The ticks long in two rounds or more, `NEAR` ticks apart at most: [{tick, rounds, walls}]. */
export function again(runs) {
  const all = runs.flatMap((rows, round) => rows.map((r) => ({ ...r, round }))).sort((a, b) => a.tick - b.tick);
  const out = [];
  for (const r of all) {
    const g = out.at(-1);
    if (g && r.tick - g.tick <= NEAR) { g.rounds.add(r.round); g.walls.push(r.wall); } else out.push({ tick: r.tick, rounds: new Set([r.round]), walls: [r.wall] });
  }
  return out.filter((g) => g.rounds.size > 1).map((g) => ({ ...g, rounds: g.rounds.size }));
}

/** The strips decoded while a frame waited for them (FightFrames' own count): by tick. */
export const missesAt = (frames, tick) => (frames.strips?.misses ?? []).filter((m) => m.tick === tick)
  .map((m) => `${m.kind} ${m.path.split('/').pop()} ${m.ms} ms`);

function read(at, ms) {
  const hitches = new Map();
  for (const line of existsSync(`${at}.jsonl`) ? readFileSync(`${at}.jsonl`, 'utf8').split('\n') : []) {
    if (line.includes('"cause"')) { const r = JSON.parse(line); hitches.set(r.tick, r.cause); }
  }
  const rows = byTick(readFileSync(`${at}.log`, 'utf8'));
  return { rows, long: longFrames(JSON.parse(readFileSync(`${at}.json`, 'utf8')), rows, hitches, ms) };
}

function list(o) {
  const groups = new Map();
  for (const name of readdirSync(resolve(o.out)).filter((n) => n.endsWith('.log')).sort()) {
    const m = name.match(/^(.+)-(\d+)-(\d+)\.log$/);
    if (!m || (o.arm && m[1] !== o.arm) || !existsSync(join(o.out, name.replace(/log$/, 'json')))) continue;
    const { rows, long } = read(join(resolve(o.out), name.slice(0, -4)), Number(o.ms));
    const key = `${m[1]} seed ${m[2]}`;
    groups.set(key, [...(groups.get(key) ?? []), long]);
    const firsts = [...rows].flatMap(([tick, r]) => r.firsts.map((f) => `${f} ${tick}`));
    console.log(`${key} round ${m[3]}: ${long.length} frames over ${o.ms} ms; firsts: ${firsts.join(', ')}`);
    for (const f of long) {
      const loads = f.loads.length ? `read ${f.loads.length}: ${f.loads.slice(0, 6).join(', ')}` : 'nothing read';
      console.log(`  tick ${f.tick}: ${f.wall} ms, ${f.phase} ${f.phaseMs}, ${f.cause}; ${loads}${f.strips.length ? `; waited for ${f.strips.join(', ')}` : ''}${f.firsts.length ? `; first ${f.firsts.join(', ')}` : ''}`);
    }
  }
  for (const [key, runs] of groups) {
    const same = again(runs);
    console.log(`${key}: ${runs.length} rounds, ${same.length ? same.map((g) => `tick ${g.tick} in ${g.rounds} (${g.walls.join(', ')} ms)`).join('; ') : 'nothing comes again'}`);
  }
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try {
    const o = parse(process.argv.slice(2));
    process.exitCode = o.cmd === 'run' ? await run(o) : list(o);
  } catch (e) {
    console.error(e.message);
    process.exitCode = 2;
  }
}
