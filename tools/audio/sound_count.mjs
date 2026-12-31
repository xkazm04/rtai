#!/usr/bin/env node
// n45 sound-gaps: what is seen beside what is heard. Plays modes unseen (dev/sound_count/sound_count.tscn) and counts.
//   node tools/audio/sound_count.mjs run --out=<dir> [--only=<ids>] [--tag=<name>] [--seconds=60] [-- <more game flags>]
//   node tools/audio/sound_count.mjs table <run.json>...
//   node tools/audio/sound_count.mjs take --only=<id> --out=<dir> [--tag=<name>] [--from=3] [--seconds=10] [-- <flags>]
//                                                    a clip with the engine's own mix (Movie Maker), as .mp4 and .wav
//   node tools/audio/sound_count.mjs levels          each sound file's own level (ffmpeg)
// A run needs a window (a headless game mounts no audio); the Dummy audio driver mixes, nothing is played aloud.
import { spawnSync } from 'node:child_process';
import { mkdirSync, readFileSync, readdirSync, rmSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const WRAPPER = 'res://dev/sound_count/sound_count.tscn';
const BOSS = ['--boss-brain=on', '--duel-kit=on', '--stance=on', '--bot=boss'];
export const CASES = {
  street: { scene: 'res://dev/gauntlet/gauntlet.tscn', flags: ['--bot=average', '--seed=7'] },
  kronk: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=kronk', '--seed=7', ...BOSS] },
  king: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=king', '--seed=7', ...BOSS] },
  torque: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=torque', '--seed=7', ...BOSS] },
  krump: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=krump', '--seed=7', ...BOSS] },
  servo: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=servo', '--seed=7', ...BOSS] },
  chase: { scene: 'res://dev/n39_vehicles/chase_probe.tscn', flags: ['--seed=3'] },
  roam: { scene: 'res://dev/n40_roam/roam_probe.tscn', flags: ['--roam-take=chase'] },
};
/** 50 ms at 60 frames a second. */
export const NEAR = 3;
/** The same cue so many frames apart is one moment to the ear (60 ms). */
const HEAP = 4;

/** One row a kind of event: how many, how many had a cue asked for, started, and heard above -60 dB, within 50 ms. */
export function perEvent(run) {
  const by = new Map();
  for (const e of run.events) {
    const near = run.sounds.filter((s) => Math.abs(s.f - e.f) <= NEAR && !BACKGROUND.has(s.id));
    const key = `${e.k}${e.w ? ':' + e.w : ''}${e.mine ? ' (his)' : ''}`;
    const r = by.get(key) ?? { n: 0, asked: 0, started: 0, heard: 0, cues: {} };
    r.n++;
    r.asked += near.length > 0;
    r.started += near.some((s) => !s.why);
    r.heard += near.some((s) => !s.why && s.db > -60);
    for (const id of new Set(near.map((s) => s.id))) r.cues[id] = (r.cues[id] ?? 0) + 1;
    by.set(key, r);
  }
  return by;
}
/** Cues that sound on their own beat and so answer no event. */
const BACKGROUND = new Set(['footstep', 'servo', 'horn', 'crowd_panic']);

/** One row a cue: asked, started, why not, level, same file twice running, the most of it inside 60 ms. */
export function perCue(run) {
  const by = new Map();
  for (const s of run.sounds) {
    const r = by.get(s.id) ?? { asked: 0, started: 0, why: {}, db: [], far: [], again: 0, thrice: 0, heap: 0, cut: 0, files: new Set(), last: ['', ''], at: [] };
    r.asked++;
    if (s.why) r.why[s.why] = (r.why[s.why] ?? 0) + 1;
    else {
      r.started++;
      r.db.push(s.db);
      r.far.push(s.ear_off_m ?? 0);
      r.files.add(s.file);
      r.again += r.last[1] === s.file;
      r.thrice += r.last[1] === s.file && r.last[0] === s.file;
      r.last = [r.last[1], s.file];
      r.at = r.at.filter((f) => s.f - f < HEAP).concat(s.f);
      r.heap = Math.max(r.heap, r.at.length);
    }
    by.set(s.id, r);
    if (s.cut) { const c = by.get(s.cut); if (c) c.cut++; }
  }
  return by;
}

const mid = (a) => (a.length ? [...a].sort((x, y) => x - y)[Math.floor(a.length / 2)] : null);

export function report(run, name) {
  const out = [`## ${name}: ${run.frames} frames, ${run.late_frames} late, ${run.events.length} events, ${run.sounds.length} cues asked, hash ${run.hash}`, `services: ${run.services.join(', ')}`, `beds (most at once): ${Object.entries(run.beds ?? {}).map(([f, [n]]) => `${f} ${n}`).join(', ')}`, '',
    '| event | n | asked | started | heard | cues within 50 ms |', '|---|---|---|---|---|---|'];
  for (const [k, r] of [...perEvent(run)].sort((a, b) => a[0].localeCompare(b[0]))) {
    const cues = Object.entries(r.cues).sort((a, b) => b[1] - a[1]).slice(0, 5).map(([c, n]) => `${c} ${n}`).join(', ');
    out.push(`| ${k} | ${r.n} | ${r.asked} | ${r.started} | ${r.heard} | ${cues || '-'} |`);
  }
  out.push('', '| cue | asked | started | not started | dB mid | dB max | files | same file twice / thrice | most in 60 ms | cut off | ear off Rivet m |', '|---|---|---|---|---|---|---|---|---|---|---|');
  for (const [k, r] of [...perCue(run)].sort((a, b) => (mid(b[1].db) ?? -99) - (mid(a[1].db) ?? -99))) {
    out.push(`| ${k} | ${r.asked} | ${r.started} | ${Object.entries(r.why).map(([w, n]) => `${w} ${n}`).join(', ') || '-'} | ${mid(r.db) ?? '-'} | ${r.db.length ? Math.max(...r.db) : '-'} | ${r.files.size} | ${r.again} / ${r.thrice} | ${r.heap} | ${r.cut} | ${mid(r.far) ?? '-'} |`);
  }
  return out.join('\n');
}

function levels() {
  const dir = 'project/assets/audio/sfx';
  for (const f of readdirSync(dir).filter((n) => /\.(wav|ogg)$/.test(n))) {
    const e = spawnSync('ffmpeg', ['-hide_banner', '-i', join(dir, f), '-af', 'volumedetect', '-f', 'null', '-'], { encoding: 'utf8' }).stderr;
    const g = (x) => (x.exec(e) ?? [])[1];
    console.log(`${f} ${g(/Duration: 00:00:([\d.]+)/)} s mean ${g(/mean_volume: (\S+)/)} peak ${g(/max_volume: (\S+)/)}`);
  }
}

async function run(own, game) {
  const o = Object.fromEntries(own.map((a) => /^--([a-z]+)=(.+)$/.exec(a)?.slice(1)).filter(Boolean));
  if (!o.out) { console.error('sound_count: --out=<dir> is required'); return 2; }
  mkdirSync(o.out, { recursive: true });
  for (const id of (o.only ?? Object.keys(CASES).join(',')).split(',')) {
    const c = CASES[id];
    if (!c) { console.error(`sound_count: no case ${id}`); return 2; }
    const file = resolve(o.out, `${id}${o.tag ? '-' + o.tag : ''}.json`);
    const seconds = Number(o.seconds ?? 60);
    const r = await runGodot(['--resolution', '640x360', '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy', WRAPPER, '--', ...c.flags, ...game], {
      headless: false, name: 'sound_count ' + id, stopOn: SCRIPT_ERROR, timeoutMs: (seconds * 3 + 90) * 1000,
      env: { ...process.env, GTAI_SOUND_SCENE: c.scene, GTAI_SOUND_OUT: file.replaceAll('\\', '/'), GTAI_SOUND_FRAMES: String(seconds * 60) },
    });
    const line = /sound_count: (.*)/.exec(r.out)?.[1] ?? 'wrote nothing';
    console.log(`${id}: ${line}`);
    if (SCRIPT_ERROR.test(r.out) || r.timedOut || line === 'wrote nothing') {
      const lines = r.out.split('\n');
      const first = lines.findIndex((l) => SCRIPT_ERROR.test(l));
      console.error((first < 0 ? lines.slice(-20) : lines.slice(first, first + 8)).join('\n'));
      return 1; // the next case would stop at the same line
    }
  }
  return 0;
}

/** Picture and sound of `seconds` from second `from`; the raw .avi goes in the same step. */
async function take(own, game) {
  const o = Object.fromEntries(own.map((a) => /^--([a-z]+)=(.+)$/.exec(a)?.slice(1)).filter(Boolean));
  const c = CASES[o.only];
  if (!c || !o.out) { console.error('sound_count: take needs --only=<id> and --out=<dir>'); return 2; }
  const [from, seconds] = [Number(o.from ?? 3), Number(o.seconds ?? 10)];
  mkdirSync(o.out, { recursive: true });
  const stem = resolve(o.out, `${o.only}${o.tag ? '_' + o.tag : ''}`);
  const avi = `${stem}.avi`;
  try {
    const r = await runGodot(['--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy', '--write-movie', avi, '--quit-after', String((from + seconds) * 60 + 30), c.scene, '--', ...c.flags, ...game],
      { headless: false, name: 'sound_take ' + o.only, stopOn: SCRIPT_ERROR, timeoutMs: 230000 });
    if (SCRIPT_ERROR.test(r.out) || r.timedOut) { console.error(r.out.split('\n').slice(-12).join('\n')); return 1; }
    const cut = ['-hide_banner', '-loglevel', 'error', '-y', '-ss', String(from), '-t', String(seconds), '-i', avi];
    const mp4 = spawnSync('ffmpeg', [...cut, '-vf', 'scale=1152:720', '-c:v', 'libx264', '-crf', '24', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart', stem + '.mp4'], { stdio: 'inherit' });
    const wav = spawnSync('ffmpeg', [...cut, '-vn', '-c:a', 'pcm_s16le', stem + '.wav'], { stdio: 'inherit' });
    console.log(`take ${stem}: ${mp4.status === 0 && wav.status === 0 ? 'ok' : 'FAILED'}`);
    return mp4.status || wav.status ? 1 : 0;
  } finally {
    rmSync(avi, { force: true });
  }
}

async function main([verb, ...rest]) {
  const dash = rest.indexOf('--');
  const own = dash >= 0 ? rest.slice(0, dash) : rest;
  if (verb === 'levels') { levels(); return 0; }
  if (verb === 'run') return run(own, dash >= 0 ? rest.slice(dash + 1) : []);
  if (verb === 'take') return take(own, dash >= 0 ? rest.slice(dash + 1) : []);
  if (verb === 'table' && own.length) { for (const f of own) console.log(report(JSON.parse(readFileSync(f, 'utf8')), f.replace(/.*[\\/]|\.json$/g, '')) + '\n'); return 0; }
  console.error('usage: node tools/audio/sound_count.mjs run --out=<dir> [--only=..] [--tag=..] [--seconds=60] [-- flags] | table <run.json>... | levels');
  return 2;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(await main(process.argv.slice(2)));
