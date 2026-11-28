#!/usr/bin/env node
// n33 fight 01b: one 1080p60 Movie Maker take of the gauntlet (--pick-view, bot, wheel controls), cut to a window.
//   node tools/fight_n33/gauntlet_take.mjs --seed=1 --frames=2100 --from=1600 [--game-flags=--pick-hold=0]
//     [--ppm=32] [--out=<mp4>] [--label=base] [--bot=average] [--mjpeg-quality=<0..1>]
// --mjpeg-quality sets editor/movie_writer/mjpeg_quality in the STAGED project copy only (a long take must keep the AVI
// under 2 GB; 03u-b: the setting did NOT shrink the AVI in 4.7.2, 0.35 gave 449 KB/frame as 0.75 did). An AVI over 1.9 GB
// is cut as a bare MJPEG stream (select by frame number) because its index cannot be trusted.
// --frames = --quit-after (movie frames from tick 0); --from = first tick kept (the movie cannot start late).
// --target-wave=N uses the default hold until that wave, so both arms enter the filmed fight on the same tick.
// --scratch=<dir> keeps the staged project, Movie Maker intermediates and log together.
import { appendFileSync, mkdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { stageProject } from './stage_project.mjs';

export const SCENE = 'res://dev/fight_n33/gauntlet_take.tscn';

export function parseArgs(argv) {
  const get = (k, d) => argv.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? d;
  const o = {
    seed: get('seed', '1'), frames: Number(get('frames', '2100')), from: Number(get('from', '0')),
    bot: get('bot', 'average'), ppm: get('ppm', '32'), label: get('label', 'take'), out: get('out'),
    targetWave: Number(get('target-wave', '1')), scratch: get('scratch'),
    bladePrimary: argv.includes('--blade-primary'),
    mjpegQuality: get('mjpeg-quality') === undefined ? undefined : Number(get('mjpeg-quality')),
    gameFlags: get('game-flags', '').split(',').map((f) => f.trim()).filter(Boolean),
  };
  if (!o.out) throw new Error('--out=<mp4> is required');
  if (!Number.isSafeInteger(o.targetWave) || o.targetWave < 1) throw new Error('--target-wave must be a positive integer');
  if (!Number.isInteger(o.frames) || o.frames < 1) throw new Error('--frames must be a positive integer');
  if (!Number.isInteger(o.from) || o.from < 0 || o.from >= o.frames) throw new Error('--from must be in [0, frames)');
  if (o.mjpegQuality !== undefined && !(o.mjpegQuality > 0 && o.mjpegQuality <= 1)) throw new Error('--mjpeg-quality must be in (0, 1]');
  return o;
}

export const AVI_LIMIT_BYTES = 1.9 * 1024 ** 3;

/** The staged project.godot tail that sets the Movie Maker JPEG quality (never written to project/). */
export function mjpegConfig(q) {
  return `
[editor]
movie_writer/mjpeg_quality=${q}
`;
}

export function aviTooBig(bytes) { return bytes > AVI_LIMIT_BYTES; }

export function godotArgs(o, avi) {
  return ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '1920x1080', '--fixed-fps', '60',
    '--audio-driver', 'Dummy', '--write-movie', avi, '--quit-after', String(o.frames), SCENE, '--', `--seed=${o.seed}`, `--bot=${o.bot}`,
    '--pick-view', ...o.gameFlags];
}

/** `big`: an AVI over the 2 GB index limit is read as a bare MJPEG stream (the AVI index is not trusted). */
export function cutArgs(o, avi, big = false) {
  if (big) {
    return ['-hide_banner', '-loglevel', 'error', '-y', '-f', 'mjpeg', '-framerate', '60', '-i', avi,
      '-vf', `select=gte(n\,${o.from}),setpts=N/60/TB`, '-r', '60',
      '-c:v', 'libx264', '-crf', '18', '-pix_fmt', 'yuv420p', '-an', o.out];
  }
  return ['-hide_banner', '-loglevel', 'error', '-y', '-ss', (o.from / 60).toFixed(3), '-i', avi, '-r', '60',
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
  const scratch = o.scratch ?? join(ROOT, 'build/n33/01b');
  mkdirSync(scratch, { recursive: true });
  mkdirSync(dirname(o.out), { recursive: true });
  const stage = stageProject(ROOT, join(scratch, 'stage'));
  if (o.mjpegQuality !== undefined) appendFileSync(join(stage, 'project', 'project.godot'), mjpegConfig(o.mjpegQuality));
  const avi = join(scratch, `${o.label}_s${o.seed}.avi`);
  rmSync(avi, { force: true });
  process.env.GTAI_TAKE_PPM = o.ppm;
  process.env.GTAI_TAKE_WAVE = String(o.targetWave);
  process.env.GTAI_TAKE_BLADE_PRIMARY = o.bladePrimary ? '1' : '0';
  const lock = o.scratch ? join(scratch, 'godot.lock') : join(ROOT, 'build/n31/godot.lock');
  takeLock(lock);
  try {
    const r = await runGodot(godotArgs(o, avi), { headless: false, cwd: stage, ensure: false, timeoutMs: 90 * 60_000, stopOn: SCRIPT_ERROR, name: 'gauntlet-take' });
    const log = join(scratch, `${o.label}_s${o.seed}.log`);
    writeFileSync(log, r.out);
    if (r.status !== 0 || SCRIPT_ERROR.test(r.out)) throw new Error(`take failed (status ${r.status}); see ${log}`);
  } finally { rmSync(lock, { force: true }); }
  const bytes = statSync(avi).size;
  console.log(`avi ${avi}: ${(bytes / 1024 ** 3).toFixed(2)} GB`);
  const big = aviTooBig(bytes);
  if (big) console.log('the AVI is over 1.9 GB: cutting it as a bare MJPEG stream');
  execFileSync('ffmpeg', cutArgs(o, avi, big), { stdio: 'inherit' });
  console.log(`take ${o.label}: ${o.out}`);
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) await main();
