#!/usr/bin/env node
// One workshop pilot, three live loadouts. Movie frames start at zero and include a results hold.
import { mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { runGodot } from '../lib/godot.mjs';
import { ROOT, readJson } from '../lib/repo.mjs';
import { kits } from './after_play.mjs';
import { pacing } from './boss3d.mjs';
import { encode } from './boss3d_movie.mjs';
import { probe } from './studio_reel.mjs';

const root = join(ROOT, 'build/round/servo');
const usage = 'node tools/dev/servo_take.mjs (bench | check | review | film) [pistol | machine_gun | sword]';
const failure = /^(?:SCRIPT |SHADER )?ERROR:/m;

export function plan([mode, id, ...extra], marks = '') {
  if (extra.length || (id !== undefined && (!kits.includes(id) || mode === 'bench')) ||
      !['check', 'review', 'film', 'bench'].includes(mode)) throw Error(usage);
  const ticks = mode === 'review' && marks ? marks.split(',').map(Number) : [];
  if (ticks.some(n => !Number.isInteger(n) || n < 1 || n > 10800) || new Set(ticks).size !== ticks.length) {
    throw Error('RTAI_DUEL_TICKS must list unique one-based pilot steps');
  }
  return { mode, ids: id ? [id] : kits, ticks: ticks.sort((a, b) => a - b) };
}

// A verdict needs each measured release in order. A truncated receipt must
// never look like a win just because a missing counter is falsy.
function ordered(rows, end) {
  return Array.isArray(rows) && rows.every(([tick], i) =>
    Number.isInteger(tick) && tick > (i ? rows[i - 1][0] : 0) && tick <= end);
}

export function inspect(log, kit, ticks) {
  const { mission, contacts, traces } = log;
  if (log.schema !== 'gtai.servo_take/1' || log.style !== 'express' || log.kit !== kit || !kits.includes(kit) ||
      log.outcome !== 'win' || !Number.isInteger(log.ticks) || log.ticks < 1 || !mission ||
      !Number.isInteger(mission.hull) || mission.hull > 0 || !Number.isInteger(mission.shots) ||
      !Number.isInteger(mission.impacts) || mission.impacts < 1 || mission.impacts > mission.shots ||
      log.clamp_drift !== 0 || !Number.isFinite(log.edge_min) || log.edge_min < 0 ||
      log.hand_offscreen !== 0 || log.helmet_offscreen !== 0) throw Error('Check Servo take for ' + kit);
  if (kit === 'sword' && (!ordered(contacts, log.ticks) || contacts.length !== mission.shots ||
      contacts.some(([, name]) => typeof name !== 'string' || !name.trim()))) {
    throw Error('A sword strike missed the animated mesh');
  }
  if (kit !== 'sword' && (!ordered(traces, log.ticks) || traces.length !== mission.shots ||
      traces.some(([, angle, distance]) => !Number.isFinite(angle) || angle < 0 || angle > .1 ||
        !Number.isFinite(distance) || distance <= 0))) {
    throw Error('A projectile missed its release axis');
  }
  if (!Array.isArray(log.frames) || (ticks.length && JSON.stringify(log.frames) !== JSON.stringify(ticks))) {
    throw Error('Missing frames for ' + kit);
  }
  return mission;
}

function fresh(file, since) {
  const stat = statSync(file);
  if (!stat.size || stat.mtimeMs < since - 1000) throw Error('Stale output ' + file);
  return file;
}

// Match the field timing pass. A live run must use the real physics clock.
export function passFlags(mode) {
  const clock = mode === 'bench' ? ['--max-fps', '60', '--windowed', '--disable-vsync'] : ['--fixed-fps', '60'];
  return [...clock, 'res://dev/boss3d/duel_gear_3d.tscn'];
}

async function launch(flags, { mode, ids, ticks }) {
  const start = Date.now();
  const env = { ...process.env, RTAI_DUEL_MODE: mode, RTAI_DUEL_BOSS: 'servo', RTAI_DUEL_STYLE: 'express',
    RTAI_DUEL_WEAPON: ids.join(','), RTAI_DUEL_TICKS: ticks.join(',') };
  const result = await runGodot(flags, { name: 'servo-' + mode, headless: mode === 'check',
    env, timeoutMs: 900000, stopOn: failure });
  if (result.status !== 0 || failure.test(result.out)) throw Error('Servo ' + mode + ' failed\n' + result.out.slice(0, 1700) + '\n' + result.out.slice(-400));
  return file => fresh(join(root, file), start);
}

async function film(id) {
  const name = id + '/play.avi';
  const flags = ['--fixed-fps', '60', '--write-movie', join(root, name), 'res://dev/boss3d/duel_take_3d.tscn'];
  const output = await launch(flags, { mode: 'film', ids: [id], ticks: [] });
  encode(output(name), true);
  const video = probe(output(id + '/play.mp4'));
  const info = { schema: 'gtai.servo_movie/1', style: 'express', kit: id, fps: 60,
    width: video.width, height: video.height, frames: Number(video.nb_frames), seconds: Number(video.duration) };
  writeFileSync(join(root, id, 'film.json'), JSON.stringify(info, null, 2) + '\n');
  console.log(info);
}

async function main(args) {
  const request = plan(args, process.env.RTAI_DUEL_TICKS);
  const { mode, ids, ticks } = request;
  for (const id of ids) mkdirSync(join(root, id), { recursive: true });
  if (mode === 'film') {
    for (const id of ids) await film(id);
    return;
  }
  const output = await launch(passFlags(mode), request);
  if (mode === 'bench') {
    const result = pacing(readJson(output('bench.json')), [{ id: 'servo' }], kits);
    console.table(result);
    writeFileSync(join(root, 'pacing.json'), JSON.stringify(result, null, 2) + '\n');
    return;
  }
  for (const id of ids) {
    const log = readJson(output(id + '/' + mode + '.json'));
    console.log(id, log.outcome, log.ticks, 'steps', inspect(log, id, ticks));
    for (const frame of log.frames) output(id + '/' + frame + '.png');
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch(error => { console.error(error.message); process.exitCode = 1; });
}
