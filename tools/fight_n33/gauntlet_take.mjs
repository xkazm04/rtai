#!/usr/bin/env node
// n33 fight 01b: one 1080p60 Movie Maker take of the gauntlet (--pick-view, bot, wheel controls), cut to a window.
//   node tools/fight_n33/gauntlet_take.mjs --seed=1 --frames=2100 --from=1600 [--game-flags=--pick-hold=0]
//     [--lab-flags=--blast-ring=off,--chain-bite=off (game flags the gauntlet does not list)] [--ppm=32] [--out=<mp4>] [--label=base] [--bot=average]
// Long movies use Ogg Theora to avoid the AVI index limit. --from is a simulation tick; the
// post-draw track maps it to the first movie frame at or beyond that tick, including pick holds.
// --target-wave=N uses the default hold until that wave, so both arms enter the filmed fight on the same tick.
// --scratch=<dir> keeps the staged project, Movie Maker intermediates and log together.
import { mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { stageProject } from './stage_project.mjs';

export const SCENE = 'res://dev/fight_n33/gauntlet_take.tscn';

export function parseArgs(argv) {
  const get = (k, d) => argv.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? d;
  const o = {
    seed: get('seed', '1'), frames: Number(get('frames', '2100')), from: Number(get('from', '0')),
    bot: get('bot', 'average'), ppm: get('ppm', '32'), label: get('label', 'take'), out: get('out'),
    targetWave: Number(get('target-wave', '1')), scratch: get('scratch'),
    bladePrimary: argv.includes('--blade-primary'), gun: get('gun', ''), lab: get('lab-flags', ''),
    gameFlags: get('game-flags', '').split(',').map((f) => f.trim()).filter(Boolean),
  };
  if (!o.out) throw new Error('--out=<mp4> is required');
  if (!Number.isSafeInteger(o.targetWave) || o.targetWave < 1) throw new Error('--target-wave must be a positive integer');
  if (!Number.isInteger(o.frames) || o.frames < 1) throw new Error('--frames must be a positive integer');
  if (!Number.isInteger(o.from) || o.from < 0 || o.from >= o.frames) throw new Error('--from must be in [0, frames)');
  return o;
}

// Godot runs in the stage dir: a relative movie path would land there (and ffmpeg would not find it).
export function absolutePaths(o, root) {
  o.out = resolve(o.out);
  return resolve(o.scratch ?? join(root, 'build/n33/01b'));
}

export function movieFormat(frames) {
  return frames > 4000 ? 'ogv' : 'avi';
}

export function trackPath(stem, from, requested) {
  if (requested) return resolve(requested);
  return from > 0 ? `${stem}_track.csv` : null;
}

export function frameForTick(track, tick) {
  for (const line of track.trim().split(/\r?\n/)) {
    const match = /^(\d+),(\d+),/.exec(line);
    if (!match) throw new Error('invalid Movie Maker frame track');
    if (Number(match[2]) >= tick) return Number(match[1]);
  }
  throw new Error(`recording ended before simulation tick ${tick}`);
}

export function godotArgs(o, movie) {
  return ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '1920x1080', '--fixed-fps', '60',
    '--audio-driver', 'Dummy', '--write-movie', movie, '--quit-after', String(o.frames), SCENE, '--', `--seed=${o.seed}`, `--bot=${o.bot}`,
    '--pick-view', ...o.gameFlags];
}

export function cutArgs(o, movie, frame) {
  return ['-hide_banner', '-loglevel', 'error', '-y', '-ss', (frame / 60).toFixed(6), '-i', movie, '-r', '60',
    '-c:v', 'libx264', '-crf', '18', '-pix_fmt', 'yuv420p', '-an', o.out];
}

function takeLock(lock) {
  for (;;) {
    try { writeFileSync(lock, `01b ${process.pid} ${new Date().toTimeString().slice(0, 5)}\n`, { flag: 'wx' }); return; }
    catch {
      let age = 0;
      try { age = Date.now() - statSync(lock).mtimeMs; } catch { continue; }
      if (age > 60 * 60 * 1000) throw new Error('stale lane lock: not deleting one that is not ours');
      Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 10000);
    }
  }
}

async function main() {
  const { ROOT } = await import('../lib/repo.mjs');
  const { runGodot, SCRIPT_ERROR } = await import('../lib/godot.mjs');
  const o = parseArgs(process.argv.slice(2));
  const scratch = absolutePaths(o, ROOT);
  mkdirSync(scratch, { recursive: true });
  mkdirSync(dirname(o.out), { recursive: true });
  const stem = join(scratch, `${o.label}_s${o.seed}`);
  const movie = `${stem}.${movieFormat(o.frames)}`;
  const track = trackPath(stem, o.from, process.env.GTAI_TAKE_TRACK);
  if (track) process.env.GTAI_TAKE_TRACK = track;
  process.env.GTAI_TAKE_PPM = o.ppm;
  process.env.GTAI_TAKE_WAVE = String(o.targetWave);
  process.env.GTAI_TAKE_BLADE_PRIMARY = o.bladePrimary || o.gun ? '1' : '0';
  process.env.GTAI_TAKE_GUN = o.gun;
  process.env.GTAI_TAKE_LAB = o.lab;
  const lock = o.scratch ? join(scratch, 'godot.lock') : join(ROOT, 'build/n31/godot.lock');
  mkdirSync(dirname(lock), { recursive: true }); // n35: a missing lock dir spun takeLock forever
  takeLock(lock);
  try {
    const stage = stageProject(ROOT, join(scratch, 'stage'));
    rmSync(movie, { force: true });
    if (track) rmSync(track, { force: true });
    const r = await runGodot(godotArgs(o, movie), { headless: false, cwd: stage, ensure: false, timeoutMs: 90 * 60_000, stopOn: SCRIPT_ERROR, name: 'gauntlet-take' });
    const log = join(scratch, `${o.label}_s${o.seed}.log`);
    writeFileSync(log, r.out);
    if (r.status !== 0 || SCRIPT_ERROR.test(r.out)) throw new Error(`take failed (status ${r.status}); see ${log}`);
    const frame = o.from > 0 ? frameForTick(readFileSync(track, 'utf8'), o.from) : 0;
    console.log(`cut ${movie} at frame ${frame} for tick ${o.from}`);
    execFileSync('ffmpeg', cutArgs(o, movie, frame), { stdio: 'inherit' });
  } finally { rmSync(lock, { force: true }); }
  console.log(`take ${o.label}: ${o.out}`);
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) await main();
