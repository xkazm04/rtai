#!/usr/bin/env node
// n39 foes: one filmed take of res://dev/n39_foes/foe_lab.tscn (the new street kinds against a scripted Rivet).
//   node tools/film/foe_lab_take.mjs --out=<abs dir> --name=<stem> [--seconds=20] [--ppm=64] [--keep-frames] [--audio] -- <lab flags>
//   e.g. -- --lab=pouncer --answer=dodge --fire=punish --seed=3 --bot=average --start-loadout=pistol
// Runs Godot windowed on the second screen through runGodot (one at a time, under the governor), writes
// <out>/<name>.mp4 (1280x720, 60 fps, crf 26), deletes the raw frames in the same step, and prints the
// lab's tally line (`foe-lab: {...}`). Exit 0 when the take wrote every frame, 1 otherwise.
// --audio (round 4): the engine also writes a movie (--write-movie, the Dummy audio driver mixes the game's sound),
// and the mp4 is encoded from it, picture and sound together; the .avi is deleted in the same step.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, rmSync } from 'node:fs';
import { isAbsolute, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const SCENE = 'res://dev/n39_foes/foe_lab.tscn';
const TALLY = /\[INFO\] foe-lab: (\{.*\})/;

/** {out, name, seconds, ppm, keep, lab} or throws. */
export function parse(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const lab = dash >= 0 ? argv.slice(dash + 1) : [];
  const v = { seconds: '20', ppm: '64' };
  for (const a of own) {
    const m = /^--(out|name|seconds|ppm)=(.+)$/.exec(a);
    if (m) v[m[1]] = m[2];
    else if (a === '--keep-frames') v.keep = true;
    else if (a === '--audio') v.audio = true;
    else throw new Error(`foe_lab_take: bad argument ${a}`);
  }
  if (!v.out || !isAbsolute(v.out)) throw new Error('foe_lab_take: --out=<absolute dir> is required');
  if (!/^[a-z0-9_]+$/.test(v.name ?? '')) throw new Error('foe_lab_take: --name=<stem> is required (a-z 0-9 _)');
  const seconds = Number(v.seconds);
  if (!(seconds >= 2 && seconds <= 40)) throw new Error('foe_lab_take: --seconds must be 2..40');
  if (!['32', '48', '64'].includes(v.ppm)) throw new Error('foe_lab_take: --ppm must be 32, 48 or 64');
  if (lab.some((f) => /^--(frames-out|lab-s|zoom-ppm|pick-view)\b/.test(f))) throw new Error('foe_lab_take: the take sets --frames-out, --lab-s, --zoom-ppm and --pick-view itself');
  return { out: v.out, name: v.name, seconds, ppm: v.ppm, keep: v.keep === true, audio: v.audio === true, lab };
}

/** The windowed Godot argv for one take. */
export function takeArgs(a, framesDir) {
  const movie = a.audio ? ['--audio-driver', 'Dummy', '--write-movie', join(framesDir, 'take.avi')] : [];
  return ['--rendering-driver', 'd3d12', '--position', '0,1440', '--resolution', '1920x1080', '--fixed-fps', '60', '--disable-vsync',
    ...movie, '--quit-after', String(a.seconds * 60 + 900), SCENE, '--', ...a.lab, '--pick-view', '--lab-s=' + a.seconds,
    '--zoom-ppm=' + a.ppm, '--frames-out=' + framesDir.replaceAll('\\', '/')];
}

export function encodeArgs(a, framesDir) {
  if (a.audio) {
    return ['-hide_banner', '-loglevel', 'error', '-y', '-i', join(framesDir, 'take.avi'), '-vf', 'scale=1280:720', '-c:v', 'libx264',
      '-crf', '26', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '60', '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart',
      join(a.out, a.name + '.mp4')];
  }
  return ['-hide_banner', '-loglevel', 'error', '-y', '-framerate', '60', '-start_number', '1', '-i', join(framesDir, '%04d.jpg'),
    '-vf', 'scale=1280:720', '-c:v', 'libx264', '-crf', '26', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '60',
    '-movflags', '+faststart', join(a.out, a.name + '.mp4')];
}

async function main(argv) {
  let a;
  try { a = parse(argv); } catch (e) { console.error(e.message); return 2; }
  const frames = join(ROOT, 'build', 'n39', 'takes', a.name);
  rmSync(frames, { recursive: true, force: true });
  mkdirSync(frames, { recursive: true });
  mkdirSync(a.out, { recursive: true });
  const r = await runGodot(takeArgs(a, frames), { headless: false, name: 'foe_lab_take ' + a.name, stopOn: SCRIPT_ERROR,
    timeoutMs: (a.seconds * 12 + 240) * 1000 });
  const tally = TALLY.exec(r.out);
  const written = existsSync(frames) ? readdirSync(frames).filter((f) => f.endsWith('.jpg')).length : 0;
  let ok = written >= a.seconds * 60 - 2 && !SCRIPT_ERROR.test(r.out);
  if (written > 0) {
    try { execFileSync('ffmpeg', encodeArgs(a, frames), { stdio: 'inherit' }); } catch { ok = false; }
  }
  if (!a.keep) rmSync(frames, { recursive: true, force: true });
  console.log(`foe_lab_take ${a.name}: ${written} frames, ${ok ? 'ok' : 'FAILED'}${tally ? ' ' + tally[1] : ''}`);
  if (!ok) console.error(r.out.split('\n').slice(-12).join('\n'));
  return ok ? 0 : 1;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(await main(process.argv.slice(2)));
