#!/usr/bin/env node
// n36 soften S4: one survival take (res://dev/survival/light_gun_take.tscn: the average bot, Rivet holding a light
// gun from tick 2) opening on wave <wave> at 1920x1080, 60 fps, <ppm> px/m, Movie Maker -> mp4 (the raw .avi is
// deleted after encoding). The hp log (one line a second per armoured robot) lands next to the mp4 as <out>.log.
// node evidence/n36/soften/take.mjs <out.mp4> --seed=3 --wave=5 --gun=pistol --frames=1800 --ppm=32 [-- <game flags>]
import { execFileSync } from 'node:child_process';
import { rmSync, writeFileSync, mkdirSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { runGodot } from '../../../tools/lib/godot.mjs';

const argv = process.argv.slice(2);
const cut = argv.indexOf('--');
const own = cut < 0 ? argv : argv.slice(0, cut);
const game = cut < 0 ? [] : argv.slice(cut + 1);
const out = resolve(own[0]);
const get = (k, d) => own.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? d;
const frames = get('frames', '1800');
mkdirSync(dirname(out), { recursive: true });
mkdirSync(resolve('build/n36/takes'), { recursive: true });
const avi = join(resolve('build/n36/takes'), basename(out).replace(/\.mp4$/, '.avi'));
const env = { ...process.env, GTAI_TAKE_WAVE: get('wave', '5'), GTAI_TAKE_PPM: get('ppm', '32'), GTAI_TAKE_GUN: get('gun', 'pistol') };
const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '1920x1080', '--fixed-fps', '60',
  '--audio-driver', 'Dummy', '--write-movie', avi, '--quit-after', frames, 'res://dev/survival/light_gun_take.tscn', '--',
  `--seed=${get('seed', '3')}`, '--bot=average', '--pick=greedy', '--controls=wheel', '--pick-view', ...game];
const r = await runGodot(args, { headless: false, timeoutMs: 40 * 60_000, name: 'soften-take', env });
writeFileSync(out.replace(/\.mp4$/, '.log'), r.out);
if (/SCRIPT ERROR:/.test(r.out)) throw Error(`take failed (status ${r.status}); see the .log`);
// The entry quits early when Rivet dies (the run is over): the movie up to there is still the take.
if (r.status !== 0) console.log(`godot status ${r.status} (the run ended before --frames)`);
execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', '-i', avi, '-c:v', 'libx264', '-preset', 'veryfast',
  '-crf', '20', '-pix_fmt', 'yuv420p', '-an', out], { stdio: 'inherit' });
rmSync(avi, { force: true });
console.log(`take ${out}`);
