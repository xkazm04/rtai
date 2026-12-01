#!/usr/bin/env node
// n35 types2: the staged robot take (tools/film/owner_take.tscn: thug, thug, gunner, shield robot,
// war machine, one approach each) WITH hit feel on, so TypeSparks draw (tools/film/owner_takes.mjs
// passes --feel=off). Native 1920x1080 frames -> mp4, frames kept in build/ for stills.
// node evidence/n35/types2/take.mjs <out.mp4> <ppm> <loadout> [extra flags...]
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { runGodot } from '../../../tools/lib/godot.mjs';

const [out, ppm, loadout, ...extra] = process.argv.slice(2);
if (!out || !ppm || !loadout) throw Error('usage: take.mjs <out.mp4> <ppm> <loadout> [flags...]');
const scratch = resolve('build/n35-types2/takes');
mkdirSync(scratch, { recursive: true });
const dir = mkdtempSync(join(scratch, loadout.replace(/,/g, '+') + '-' + ppm + '-'));
const args = ['--rendering-driver', 'd3d12', '--position', '0,1440', '--resolution', '1920x1080',
  '--fixed-fps', '60', '--quit-after', '1200', resolve(process.env.TAKE_SCENE ?? 'tools/film/owner_take.tscn'), '--',
  '--loadout=' + loadout, '--enemy-brain=squad', '--seed=20261109', '--view=tilt70', '--ppm=' + ppm,
  '--rigs', '--clean', '--silent', ...extra];
const env = { ...process.env, GTAI_MELEE_TAKE: dir, GTAI_MELEE_NATIVE: '1', GTAI_TAKE_HOP: '0', GTAI_MELEE_CLOSE: '0' };
const r = await runGodot(args, { headless: false, timeoutMs: 400000, name: 'types2-take', env });
writeFileSync(join(dir, 'film.log'), r.out);
if (r.status !== 0 || r.timedOut || /SCRIPT ERROR:/.test(r.out)) throw Error('see ' + dir);
const take = JSON.parse(readFileSync(join(dir, 'take.json'), 'utf8'));
execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', '-framerate', '60', '-start_number', '1',
  '-i', join(dir, '%04d.jpg'), '-c:v', 'libx264', '-threads', '4', '-preset', 'veryfast', '-crf', '18',
  '-pix_fmt', 'yuv420p', '-movflags', '+faststart', resolve(out)], { windowsHide: true });
console.log(JSON.stringify({ out: resolve(out), dir, frames: take.frames,
  opponents: take.opponents.map((o) => [o.victim, o.selected, o.hit_tick, o.kill_tick, o.initial_hp, o.final_hp]) }));
