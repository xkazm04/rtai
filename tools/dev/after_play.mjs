#!/usr/bin/env node
// Make the review reproducible from the archived lane receipts. A video and
// an uncaptured realtime benchmark are independent runs with the same result.
import { readFileSync, writeFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { ROOT, readJson } from '../lib/repo.mjs';
import { live, valid } from './field.mjs';

const root = join(ROOT, 'build/after');
export const kits = ['pistol', 'machine_gun', 'sword'];
const field = [
  { id: 'relay', code: '02', name: 'Relay Run', title: 'From trigger to target',
    desc: 'Watch the trigger hand squeeze, the forks kick apart and the bolt travel. The tag counter changes on contact. When the coil runs dry, Rivet rolls a fresh charge through his fingers.',
    controls: 'Aim with the mouse. Hold left click to fire. Let the reel empty, then press E inside the mint band. On a controller use RT and A.',
    old: '31', hero: 27,
    marks: [[14, 'Grip'], [24, 'Ignition'], [25, 'In flight'], [26, 'Impact'], [27, 'Breakaway'],
      [31, 'Recoil'], [527, 'Shield'], [4096, 'Retrieval']],
    loops: [['First shot', 0, 54], ['First run', 0, 360], ['Two hits', 504, 550], ['Core catch', 4067, 4125]],
  },
  { id: 'cloud', code: '03', name: 'Cloudbreak', title: 'Four turns on the carrier',
    desc: 'Torque strikes first. Daystar dives at Rivet. Halo brings his health back up, then Rivet shoulders the heavy rifle. Watch the change in angle as he tracks the mask.',
    controls: 'Use W or S to choose a move and Enter to commit. Confirm again when the timing rings meet. Confirm the highlighted move at each of the first three menus for this opening.',
    old: '30', hero: 520,
    marks: [[30, 'Lineup'], [105, 'Torque'], [213, 'Daystar'], [370, 'Halo'], [497, 'Brace'],
      [520, 'Rifle'], [527, 'Follow-up'], [1257, 'Phase burst']],
    loops: [['Opening', 50, 564], ['Dive and heal', 165, 406], ['Rifle burst', 467, 560], ['Phase burst', 1190, 1314]],
  },
];

export function verifyRun(review, film, bench) {
  if (!valid(review) || !review.px || !review.mission) throw Error('Invalid review');
  for (const log of [film, bench]) {
    if (!valid(log) || review.ticks !== log.ticks || review.px !== log.px ||
        !isDeepStrictEqual(review.mission, log.mission)) throw Error('Mismatched playthrough');
  }
  if (!bench.intervals?.length || !bench.intervals.every(us => Number.isFinite(us) && us > 0)) {
    throw Error('Missing frame times');
  }
  return live(bench);
}

export function checkGear(index, strict) {
  if (index?.schema !== 'gtai.servo_gear_review/1' || index.fps !== 60 ||
      index.boss !== 'servo' || index.style !== 'express' || (strict && index.draft) ||
      !isDeepStrictEqual(index.runs.map(r => r.id), kits)) throw Error('Invalid kit roster');
  for (const r of index.runs) {
    if (r.outcome !== 'win' || !Number.isInteger(r.ticks) || r.ticks < 1 ||
        r.marks.length < 3 || r.marks.some(m => !Number.isInteger(m.frame) || m.frame < 0 || m.step !== m.frame + 1 ||
          m.frame >= r.ticks || m.png !== r.id + '/' + m.step + '.png') ||
        r.movie !== r.id + '/play.mp4') throw Error('Invalid kit take ' + r.id);
    for (const [a, b] of [r.clip_frames, r.slow_frames]) {
      if (!Number.isInteger(a) || !Number.isInteger(b) || a < 0 || a >= b || b > r.ticks) throw Error('Bad cut');
    }
  }
}

function file(path, optional = false) {
  const full = join(root, path);
  if (statSync(full, { throwIfNoEntry: false })?.size) return path;
  if (!optional) throw Error('Missing review asset ' + path);
  return null;
}

function timing(stats) {
  if (!stats?.frames || ![stats.mean_fps, stats.ms_99, stats.ms_peak, stats.over_25].every(Number.isFinite)) {
    throw Error('Invalid frame-time report');
  }
  return stats;
}

function mission(spec, draft) {
  const { id, code, name, old } = spec;
  const dir = 'takes/' + id + '/';
  const data = key => readJson(join(root, dir + key + '.json'));
  const r = data('review');
  const stats = draft ? null : timing(verifyRun(r, data('film'), data('bench')));
  const frames = spec.marks.map(([tick, label]) => ({ tick, label, file: file(dir + tick + '.png'),
    previous: id === 'relay' ? file(dir + 'old-' + tick + '.png', true) : null }));
  const bonus = [];
  if (id === 'relay') {
    for (const [label, key, tick, count] of [['Rewind', 'rewind', 153, 143], ['Power shot', 'gold', 485, 75]]) {
      const movie = file(dir + key + '.mp4', draft);
      if (movie) bonus.push({ label, movie, count, still: file(dir + 'pad-' + tick + '.png'),
        note: 'Controller input replay · ' + (key === 'rewind' ? 'missed timing, full cartridge cycle' : 'timed return and shield split') });
    }
  } else {
    const movie = file(dir + 'alternate.mp4', draft);
    if (movie) {
      const alt = data('receipt');
      if (alt.id !== code || alt.outcome !== 'win' || !alt.mission.flare || alt.mission.retuned) throw Error('Wrong alternate');
      bonus.push({ label: 'Salvage', movie, count: alt.ticks, still: file(dir + 'device-743.png'),
        note: 'Alternate victory · the team takes the panels apart. Torque finishes the fight after Rivet falls.' });
    }
  }
  const score = id === 'relay' ? r.mission.tags + ' tags  /  ' + r.mission.chain + ' chain'
    : r.mission.turns + ' turns  /  ' + r.mission.perfect + ' perfect';
  return { ...spec, frames, score, stats, ticks: r.ticks, bonus,
    movie: file(dir + 'play.mp4', draft), prior: file('../studio/cuts/02/' + code + '/' + old + '.png', true),
    cmd: 'node tools/dev/field.mjs play ' + code, launch: file('../field/' + code + ' ' + name + '.cmd', true) };
}

function bosses(draft) {
  const dir = 'takes/servo/';
  const index = readJson(join(root, dir, 'index.json'));
  checkGear(index, !draft);
  const stats = draft ? null : readJson(join(root, dir, 'pacing.json'));
  return index.runs.map((r, i) => {
    const frames = r.marks.map(m => ({ tick: m.step, label: m.label, file: file(dir + m.png) }));
    return { id: r.id, code: 'B' + (i + 1), name: 'Servo · ' + r.label, ticks: r.ticks,
      desc: r.description, title: ['The return shot', 'Under the rotor guard', 'Inside the pincers'][i],
      controls: 'On Servo’s Kit row, use left or right to choose ' + r.label + '. Left click attacks. Right click counters. Use Shift to dodge and Space to jump.',
      prior: file('../studio/cuts/02/servo/tell.png', true), menu: file(dir + 'workshop.png'),
      hero: frames[2].tick, frames, stats: stats ? timing(stats[r.id]) : null,
      score: r.landed + ' hits  /  ' + r.blocked + ' blocked  /  ' + r.returns + ' counters',
      movie: file(dir + r.movie, draft), loops: [['Exchange', ...r.clip_frames], ['Reply', ...r.slow_frames]],
      cmd: 'node tools/dev/boss3d.mjs play', launch: file('../field/B Boss workshop.cmd', true), bonus: [] };
  });
}

export function publish(mode = '') {
  if (!['', '--draft'].includes(mode)) throw Error('Use --draft for partial captures');
  const draft = mode === '--draft';
  const rows = [...field.map(s => mission(s, draft)), ...bosses(draft)];
  const data = JSON.stringify({ draft, rows, reel: file('reel.mp4', true) });
  const source = readFileSync(new URL('./after_play.html', import.meta.url), 'utf8');
  const out = join(root, 'play.html');
  writeFileSync(join(root, 'play.json'), data + '\n');
  writeFileSync(out, source.replace('/* TAKES */', () => data.replaceAll('<', '\\u003c')));
  console.log(out, rows.length, draft ? 'draft' : 'verified');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) publish(process.argv[2]);
