#!/usr/bin/env node
// Compare native gameplay against the prior review. Each pass has its own files.
// The page runs directly from disk. It never needs a local server or remote fonts.
import { openSync, readSync, closeSync, readFileSync, writeFileSync, renameSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { isDeepStrictEqual } from 'node:util';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { valid, jobs, directions } from './field.mjs';
import { controls } from './field_page.mjs';
import { verifyRun } from './after_play.mjs';
import { setups, timeline, evidence } from './pick.mjs';
import { probe, render } from './studio_reel.mjs';

const wide = [1920, 1080];
const home = join(ROOT, 'build/light');
const base = 'previous';
const size = '(1280.0, 800.0)';
export const lights = [
  { id: '01', color: '#ffc093',
    notes: 'Follow Rivet from the Don’s lanterns to the lock clinic and back. Watch the waterline when the camera drops to eye level.',
    shots: [[30,'The offer'], [540,'Floor of the den'], [1050,'Lock clinic'], [1800,'Gold scales'],
      [2940,'Wire room'], [4150,'An ultimatum'], [4353,'Detonation'], [4620,'Ma Fuse'], [4777,'Freedom']],
    clips: [[0, 4], [7, 4], [16, 3], [68, 6], [78, 3]] },
  { id: '10', color: '#8ddaff',
    notes: 'Keep an eye on the lead interceptor as the expressway bends. Look for its wing lights against the storm, then the ace over the city.',
    shots: [[1,'First contact'], [188,'Pursuit'], [780,'Suspension bridge'], [1450,'Flameout'],
      [1800,'The hotel'], [2160,'Storm front'], [2580,'Dock cranes'], [2940,'Head-on'], [3700,'The ace']],
    clips: [[0, 4], [11, 3], [22.5, 3], [37.5, 3], [47, 3], [-5, 4]] },
  { id: '04', color: '#ffacb9',
    notes: 'Track the silhouettes of the two rivals through the glow. Watch the road surface and the parade crowd on the approach to each corner.',
    shots: [[1,'On the grid'], [53,'The parade'], [343,'Chasing the lead'], [482,'Contact'], [1456,'Run-over'],
      [1880,'The waterfront'], [2490,'Banking left'], [2773,'The horn'], [3920,'Final sprint']],
    clips: [[0, 5], [6, 4], [22.5, 4], [45, 3], [-4, 4]] },
];

export function pair(first, second, ticks = []) {
  if (!valid(first) || first.px !== size || !first.mission || !valid(second) ||
      first.ticks !== second.ticks || second.px !== size || !isDeepStrictEqual(first.mission, second.mission)) {
    throw Error('Gameplay mismatch between art passes');
  }
  for (const tick of ticks) {
    if (!Number.isInteger(tick) || tick < 1 || tick > first.ticks ||
        !first.frames?.includes(tick) || !second.frames?.includes(tick)) throw Error('Unpaired tick ' + tick);
  }
  return second;
}

function asset(path) {
  if (!statSync(join(home, path), { throwIfNoEntry: false })?.size) throw Error('Missing capture ' + path);
  return path;
}

function read(path) { return readJson(join(home, asset(path))); }

export function checkFrame(bytes, [w, h]) {
  if (bytes.length < 24 || bytes.toString('hex', 0, 8) !== '89504e470d0a1a0a' ||
      bytes.toString('ascii', 12, 16) !== 'IHDR' ||
      bytes.readUInt32BE(16) !== w || bytes.readUInt32BE(20) !== h) {
    throw Error('Expected ' + w + ' × ' + h + ' gameplay PNG');
  }
}

function frame(path, pixels = [1280, 800]) {
  const descriptor = openSync(join(home, asset(path)), 'r');
  try {
    const header = Buffer.alloc(24);
    readSync(descriptor, header, 0, header.length, 0);
    checkFrame(header, pixels);
    return path;
  } catch (error) {
    throw Error(path + ' · ' + error.message);
  } finally {
    closeSync(descriptor);
  }
}

function take(prefix, ref, ticks, movie, measured) {
  const review = prefix + '/review.json';
  const log = pair(ref, read(review), ticks);
  const pictures = ticks.map(t => frame(prefix + '/' + t + '.png'));
  const mp4 = movie ? asset(prefix + '/play.mp4') : null;
  let pace = null;
  if (mp4) {
    const film = pair(log, read(prefix + '/film.json'));
    if (Number(probe(join(home, mp4)).nb_frames) !== log.ticks + 91) throw Error('Unexpected tail ' + mp4);
    if (measured) pace = verifyRun(log, film, read(prefix + '/bench.json'));
  }
  return { review, pictures, mp4, pace, bench: pace ? prefix + '/bench.json' : null };
}

export function matchWide(ref, plate, marks = []) {
  if (plate?.clean !== true || plate.px !== '(1920.0, 1080.0)' || plate.pixels !== '(1920, 1080)') {
    throw Error('Expected HUD-free, native 1920 × 1080');
  }
  pair(ref, { ...plate, px: size }, marks);
}

export function matchPrint(ref, plate, marks) {
  if (plate?.clean !== true || plate.px !== '(3840.0, 2160.0)' || plate.pixels !== '(3840, 2160)') {
    throw Error('Expected HUD-free, native 3840 × 2160');
  }
  pair(ref, { ...plate, px: size }, marks);
}

function prints(pick, ref, ticks) {
  const dir = 'uhd/' + pick + '/';
  if (!statSync(join(home, 'uhd'), { throwIfNoEntry: false })) return null;
  matchPrint(ref, read(dir + 'review.json'), ticks);
  return ticks.map(t => frame(dir + t + '.png', [3840, 2160]));
}

// The bonus shots are exclusive to this pass. Verify the same run and a
// captured UHD tick, without requiring that the old build photographed it.
export function bonusTick(ref, review, tick) {
  matchPrint(ref, review, []);
  if (!Number.isInteger(tick) || tick < 1 || tick > review.ticks) throw Error('Invalid bonus tick');
  return review.frames.includes(tick);
}

function extras(pick, ref) {
  const best = {
    M09: [[4820, 'Released']],
    A02: [[1650, 'The hotel signs'], [2320, 'Sunset over the cranes'], [3733, 'Close pass']],
    L05: [[1278, 'Running first'], [4103, 'Silver mask']],
  };
  const dir = 'uhd/' + pick + '/';
  const review = read(dir + 'review.json');
  return best[pick].filter(([tick]) => bonusTick(ref, review, tick)).map(([tick, title]) => {
    return [title, frame(dir + tick + '.png', [3840, 2160])];
  });
}

function plates(pick, ref, ticks) {
  const dir = 'clean/' + pick + '/';
  matchWide(ref, read(dir + 'review.json'), ticks);
  matchWide(ref, read(dir + 'film.json'));
  const mp4 = asset(dir + 'play.mp4');
  if (Number(probe(join(home, mp4), wide).nb_frames) !== ref.ticks + 91) throw Error('Short HD film ' + mp4);
  const stills = prints(pick, ref, ticks);
  return { mp4, prints: stills, extras: stills ? extras(pick, ref) : [],
    pictures: ticks.map(t => frame(dir + t + '.png', wide)) };
}

function inspect(spec, phase, movie, writeLaunch) {
  const { id, shots } = spec;
  const pick = directions[id];
  const [, , name, genre] = jobs.find(line => line[0] === id);
  const previous = base + '/' + pick;
  const ref = read(previous + '/review.json');
  const ticks = shots.map(s => s[0]);
  const prior = take(previous, ref, ticks, true, true);
  const first = phase === 'final' ? take('first/' + pick, ref, ticks, true, false) : null;
  const now = take(phase + '/' + pick, ref, ticks, movie, phase === 'final');
  const clean = phase === 'final' ? plates(pick, ref, ticks) : null;
  const { lead, choice } = setups.find(row => row.id === id);
  const command = 'node tools/dev/field.mjs play ' + id;
  const launch = 'Play ' + pick + '.cmd';
  if (writeLaunch) writeFileSync(join(home, launch), '@echo off\r\ncd /d "%~dp0..\\.." || exit /b 1\r\n' + command + '\r\nif errorlevel 1 pause\r\n');
  return { ...spec, pick, name, genre, lead, choice, prior, first, now, clean, ticks: ref.ticks,
    score: evidence(pick, ref.mission), controls: controls[id], movie: now.mp4,
    concept: asset(previous + '/concept.png'), command, launch };
}

function publish(mode) {
  if (!['--stills', '--first', '--final', '--check'].includes(mode)) throw Error('Use --stills, --first, --final or --check');
  const stage = ['--final','--check'].includes(mode) ? 'final' : 'first';
  const rows = lights.map(spec => inspect(spec, stage, mode !== '--stills', ['--first','--final'].includes(mode)));
  const parts = mode === '--stills' ? [] : timeline(rows);
  const reel = parts.length ? stage + '/reel.mp4' : null;
  if (reel) {
    if (mode !== '--check') render(parts, join(home, reel), home);
    if (Number(probe(join(home, reel)).nb_frames) !== 3600) throw Error('Unexpected reel time');
  }
  const hd = stage === 'final' ? 'clean/reel.mp4' : null;
  if (hd) {
    const wideParts = timeline(rows.map(row => ({ ...row, movie: row.clean.mp4 })));
    if (mode !== '--check') render(wideParts, join(home, hd), home, wide);
    if (Number(probe(join(home, hd), wide).nb_frames) !== 3600) throw Error('Unexpected HD reel time');
  }
  const model = JSON.stringify({ stage, rows, parts, reel, hd });
  const src = file => readFileSync(new URL('./' + file, import.meta.url), 'utf8');
  const html = src('lighting.html').replace('/* REVIEW */', () => model.replaceAll('<', '\\u003c'));
  if (mode === '--check') {
    if (model !== readFileSync(join(home, 'index.json'), 'utf8').trim()) throw Error('Stale page manifest');
    if (html !== readFileSync(join(home, 'index.html'), 'utf8')) throw Error('Stale review page');
    return console.log('Verified full passes, original runs and first hour.');
  }
  writeFileSync(join(home, 'index.json'), model + '\n');
  writeFileSync(join(home, 'index.next'), html);
  renameSync(join(home, 'index.next'), join(home, 'index.html'));
  if (mode === '--first') writeFileSync(join(home, 'hour-one.html'), html);
  console.log(join(home, 'index.html'), mode);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) publish(process.argv[2]);
