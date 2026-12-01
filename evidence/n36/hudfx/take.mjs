#!/usr/bin/env node
// n36 hudfx: a survival take (res://dev/survival/survival_take.tscn: the real average bot, wheel
// controls, greedy picks, --pick-view, tilt 70) opening on wave N, filmed by Movie Maker at
// 1920x1080 60 fps, encoded to mp4 (the raw .avi is deleted). Extra flags go to the survival entry
// (e.g. --hud-fx=off for the before). Prints the log's hudfx probe lines.
//   node evidence/n36/hudfx/take.mjs <out.mp4> <wave> <seed> <ppm> <frames> [flags...]
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { runGodot } from '../../../tools/lib/godot.mjs';

const [out, wave, seed, ppm, frames, ...extra] = process.argv.slice(2);
if (!out || !wave || !seed || !ppm || !frames) {
  throw Error('usage: take.mjs <out.mp4> <wave> <seed> <ppm> <frames> [flags...]');
}
const scratch = resolve('build/n36-hudfx/takes');
mkdirSync(scratch, { recursive: true });
const stem = out.replace(/^.*[\\/]/, '').replace(/\.mp4$/, '');
const avi = join(scratch, stem + '.avi');
rmSync(avi, { force: true });
const args = ['--rendering-driver', 'd3d12', '--position', '0,1440', ...(process.env.TAKE_WINDOW ?? '--windowed').split(' '), '--resolution', '1920x1080',
  '--fixed-fps', '60', '--write-movie', avi, '--quit-after', String(frames),
  'res://dev/survival/survival_take.tscn', '--', '--seed=' + seed, '--bot=average', '--pick=greedy',
  '--controls=wheel', '--pick-view', ...extra];
const env = { ...process.env, GTAI_TAKE_WAVE: wave, GTAI_TAKE_PPM: ppm };
const r = await runGodot(args, { headless: false, timeoutMs: 900000, name: 'hudfx-take', env });
writeFileSync(join(scratch, stem + '.log'), r.out);
const errors = (r.out.match(/SCRIPT ERROR:/g) ?? []).length;
if (r.timedOut || r.status !== 0 || errors > 0 || !existsSync(avi)) {
  throw Error(`take failed (status ${r.status}, script errors ${errors}); see ${scratch}`);
}
mkdirSync(dirname(resolve(out)), { recursive: true });
execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', '-i', avi, '-c:v', 'libx264',
  '-threads', '4', '-preset', 'veryfast', '-crf', '20', '-pix_fmt', 'yuv420p', '-movflags',
  '+faststart', resolve(out)], { windowsHide: true });
rmSync(avi, { force: true });
console.log(JSON.stringify({ out: resolve(out), status: r.status, script_errors: errors }));
