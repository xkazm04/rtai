#!/usr/bin/env node
// n32 melee 01a: the enemy-round kit. Films dev/melee_n32/round_probe.tscn (one cop / swat / gunner firing at a
// standing Rivet; real ShotDraw, real StageAudio) from a commit's own tree, then cuts, with ffmpeg:
//   <out>/<label>_64_<shooter>.mp4         a 7 s take per shooter at 64 px/m, with sound
//   build/n32/01-rounds/<label>/blind/     10 blind clips (rounds only, the shooter cropped out, with sound)
//                                          blind_<label>_NN.mp4 + .png (8-frame contact sheet) + .audio.json
//   build/n32/01-rounds/<label>/key.json   NN -> shooter (NOT in the blind dir)
//   build/n32/01-rounds/<label>/look.json  per shooter, at 32 and 64 px/m: the drawn round's length, width,
//                                          core and rim colours, measured on lossless frames against a
//                                          frame from before the first round
// Usage: node tools/melee/round_clips.mjs --rev=<commit> --label=before|after [--shooters=cop,swat,gunner]
//   [--out=C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds] [--seed=32] [--no-render (re-cut the last avis)]
// The film runs in a snapshot of --rev (tools/gauntlet/rev_tree.mjs) so the live tree can move meanwhile.
import { execFileSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from '../lib/repo.mjs';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { inRevTreeAsync, withLaneLockAsync } from '../gauntlet/rev_tree.mjs';
import {
  SHOOTERS, audioEvents, blindPlan, burstStarts, clipStart, cropFilter, parseShots, roundBlobs, LOOK_BOX, summarise,
} from './round_clips_lib.mjs';

const arg = (k, d) => process.argv.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? d;
const rev = arg('rev');
const label = arg('label');
if (!rev || !/^[a-z0-9_]+$/.test(label ?? '')) { console.error('usage: --rev=<commit> --label=before|after'); process.exit(2); }
const shooters = arg('shooters', SHOOTERS.join(',')).split(',');
const out = arg('out', 'C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds');
const seed = Number(arg('seed', '32'));
const base = join(ROOT, 'build/n32/01-rounds', label);
const raw = join(base, 'raw');
const blind = join(base, 'blind');
const W = 1920, H = 1080;
const FLAGS = ['--ppm', '--cam-lock=-24,26', '--clean', '--enemy-brain=squad'];
for (const d of [out, raw, blind]) mkdirSync(d, { recursive: true });

const ff = (args, opt = {}) => execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', ...args], { stdio: 'inherit', ...opt });

async function render(tree, shooter, ppm) {
  const done = join(raw, `${ppm}_${shooter}.log`);
  if (process.argv.includes('--keep') && existsSync(done) && readFileSync(done, 'utf8').includes('round_probe: done')) return;
  const avi = join(raw, `${ppm}_${shooter}.avi`);
  const stills = join(raw, `stills_${ppm}_${shooter}`);
  const movie = ppm === 64 ? ['--write-movie', avi] : [];
  const flags = [`--shooter=${shooter}`, `--ppm=${ppm}`, ...FLAGS.slice(1), `--stills=${stills}`];
  const r = await withLaneLockAsync('01a', () => runGodot(['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440',
    '--resolution', `${W}x${H}`, ...movie, '--fixed-fps', '60', 'res://dev/melee_n32/round_probe.tscn', '--', ...flags],
  { headless: false, cwd: tree, timeoutMs: 6 * 60_000, stopOn: SCRIPT_ERROR, name: 'round-clips',
    onLine: (l) => /round_probe: (setup|done)|SCRIPT ERROR/.test(l) && console.log(l) }));
  writeFileSync(join(raw, `${ppm}_${shooter}.log`), r.out);
  if (r.status !== 0 || SCRIPT_ERROR.test(r.out)) throw new Error(`round_probe ${shooter} ${ppm} failed (status ${r.status})`);
}

const rgb = (png) => execFileSync('ffmpeg', ['-v', 'error', '-i', png, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'],
  { maxBuffer: 1 << 28 });

function look(shooter, ppm) {
  const dir = join(raw, `stills_${ppm}_${shooter}`);
  const ref = rgb(join(dir, 'ref.png'));
  const blobs = [];
  const files = readdirSync(dir).filter((n) => /^r\d+\.png$/.test(n));
  for (const f of files) blobs.push(...roundBlobs(ref, rgb(join(dir, f)), W, H, LOOK_BOX[ppm]));
  return summarise(blobs);
}

function audioOf(mp4) {
  const buf = execFileSync('ffmpeg', ['-v', 'error', '-i', mp4, '-vn', '-ac', '1', '-ar', '48000', '-f', 'f32le', '-'], { maxBuffer: 1 << 28 });
  return audioEvents(new Float32Array(buf.buffer, buf.byteOffset, buf.length / 4), 48000);
}

function probe(mp4) {
  const j = JSON.parse(execFileSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration:stream=codec_type', '-of', 'json', mp4], { encoding: 'utf8' }));
  return { duration: Number(j.format.duration), audio: j.streams.some((s) => s.codec_type === 'audio') };
}

const avisize = (avi) => execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height', '-of', 'csv=p=0', avi],
  { encoding: 'utf8' }).trim().split(',').map(Number);

function cut() {
  const bursts = {};
  for (const s of shooters) {
    bursts[s] = burstStarts(parseShots(readFileSync(join(raw, `64_${s}.log`), 'utf8')));
    const mp4 = join(out, `${label}_64_${s}.mp4`);
    ff(['-ss', clipStart(bursts[s][0], 0.5).toFixed(3), '-t', '7', '-i', join(raw, `64_${s}.avi`), '-c:v', 'libx264', '-crf', '18',
      '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', mp4]);
    console.log(`take ${mp4}`, JSON.stringify(probe(mp4)));
  }
  const key = {};
  for (const c of blindPlan(seed).filter((p) => shooters.includes(p.shooter))) {
    const tick = bursts[c.shooter][c.burst];
    const name = `blind_${label}_${c.nn}`;
    const mp4 = join(blind, `${name}.mp4`);
    ff(['-ss', clipStart(tick).toFixed(3), '-t', '2', '-i', join(raw, `64_${c.shooter}.avi`), '-vf',
      `${cropFilter(64, ...avisize(join(raw, `64_${c.shooter}.avi`)))},scale=iw*2:ih*2:flags=neighbor`, '-c:v', 'libx264', '-crf', '16', '-pix_fmt', 'yuv420p',
      '-c:a', 'aac', '-b:a', '192k', mp4]);
    ff(['-i', mp4, '-vf', 'fps=4,scale=330:-1,tile=4x2', '-frames:v', '1', join(blind, `${name}.png`)]);
    writeFileSync(join(blind, `${name}.audio.json`), JSON.stringify({ clip: `${name}.mp4`, events: audioOf(mp4) }, null, 1));
    const p = probe(mp4);
    if (!p.audio || Math.abs(p.duration - 2) > 0.15) throw new Error(`${name}: ${JSON.stringify(p)}`);
    key[c.nn] = { shooter: c.shooter, burst_tick: tick };
    console.log(`blind ${name}`, JSON.stringify(p));
  }
  writeFileSync(join(base, 'key.json'), JSON.stringify(key, null, 1));
}

if (!process.argv.includes("--no-render") && !process.argv.includes("--look-only")) {
  await inRevTreeAsync(rev, async (tree, sha) => {
    cpSync(join(ROOT, 'project/dev/melee_n32'), join(tree, 'project/dev/melee_n32'), { recursive: true });
    console.log(`filming ${sha.slice(0, 9)} as ${label}`);
    for (const s of shooters) for (const ppm of [64, 32]) await render(tree, s, ppm);
  }, { prefix: 'gtai-rounds' });
}
if (!process.argv.includes("--look-only")) cut();
const numbers = { rev, label, rounds: {} };
for (const s of shooters) numbers.rounds[s] = { 32: look(s, 32), 64: look(s, 64) };
writeFileSync(join(base, 'look.json'), JSON.stringify(numbers, null, 1));
console.log(JSON.stringify(numbers.rounds));
