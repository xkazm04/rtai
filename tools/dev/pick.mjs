#!/usr/bin/env node
// Regenerate the four-way review from the captured stills, movies and timing logs.
// Each take owns its art, reference frame and three independent simulation receipts.
import { readFileSync, writeFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { directions, jobs, valid } from './field.mjs';
import { focus, controls } from './field_page.mjs';
import { verifyRun } from './after_play.mjs';
import { probe, render } from './studio_reel.mjs';

const root = join(ROOT, 'build/pick');
export const setups = [
  { id: '01', title: 'The Sump', color: '#f6b3e8',
    lead: 'Don Brine offers Rivet a job. The price is a name to put on a slave sale.',
    choice: 'A signature can put a friend in a collar. Spend the advance with Ma Fuse to free four servers, or run a station solo without an error to steal the key.',
    moments: [[30, 'The offer'], [1050, 'The collar'], [1800, 'The scales'], [2940, 'The wiretap'], [4150, 'The choice'], [4353, 'Detonation'], [4620, 'Ma Fuse'], [4900, 'Four freed']],
    clips: [[0, 4], [16, 3], [69, 5], [78, 3]] },
  { id: '07', title: 'The Witness', color: '#ffa563',
    lead: 'Someone signed out a detonator in Rivet’s name. The factory crew can prove he was framed.',
    choice: 'Watch the last welder take the service lift. Save that worker and the final press goes quiet. Miss the rescue and the press stays live.',
    moments: [[36, 'The blast'], [64, 'The welder'], [590, 'Train rescue'], [1400, 'Hot press'], [1800, 'Foundry'], [3805, 'Power cut'], [3910, 'Last swing'], [-1, 'Survivors']],
    clips: [[0, 5], [7, 5], [61.6, 5]] },
  { id: '10', title: 'Blackout Overpass', color: '#7be1fb',
    lead: 'A squadron has orders to put Rivet through the expressway. Survive long enough to make their ace come down.',
    choice: 'Move off the painted attack line while keeping the cannon on target. Roll as the tracer comes in. Save the missile for a confirmed lock.',
    moments: [[1, 'First contact'], [29, 'Hit'], [188, 'Overpass'], [540, 'Pursuit'], [1450, 'Flameout'], [2940, 'Head-on'], [3700, 'Ace'], [-1, 'Clear']],
    clips: [[0, 4], [22, 5], [-6, 6]] },
  { id: '04', title: 'Afterparty', color: '#eeed74',
    lead: 'Rivet drives a battered coupe through a midnight parade. Two rivals want the purse. The judges want their cut.',
    choice: 'Running down a skater can throw the car sideways. Sound the horn to clear a lane, or risk the impact to hold a shorter line.',
    moments: [[1, 'Grid'], [53, 'Parade'], [343, 'Rivals'], [482, 'Contact'], [1456, 'Run-over'], [2773, 'Horn'], [3920, 'Last sprint'], [-1, 'Finish']],
    clips: [[0, 4], [22.5, 4], [45, 3], [-4, 4]] },
];

// Match the four excerpts to about -21 LUFS, preserving the original headroom
// of the band. These trims only apply to this edit. Full takes stay untouched.
const trims = { M09: 5.5, F10: 1.2, A02: -4.9, L05: -3.1 };

export function timeline(rows) {
  const parts = rows.flatMap(row => row.clips.map(([start, length]) => {
    const from = Math.round(start * 60) + (start < 0 ? row.ticks : 0);
    if (!Number.isInteger(from) || from < 0 || !Number.isInteger(length) || length < 1 ||
        from + length * 60 > row.ticks) throw Error('Clip outside ' + row.pick);
    return { id: row.pick, film: row.movie, db: trims[row.pick], at: from / 60, length };
  }));
  if (parts.reduce((sum, p) => sum + p.length, 0) !== 60) throw Error('Expected 60 seconds');
  return parts;
}

function asset(path) {
  if (!statSync(join(root, path), { throwIfNoEntry: false })?.size) throw Error('Missing ' + path);
  return path;
}

export function evidence(pick, m) {
  const values = {
    M09: ['records', 'witness', 'trials'], F10: ['rescues', 'swings', 'hearts'],
    A02: ['kills', 'dodged', 'attacks'], L05: ['crowns', 'place', 'crowd_hits'],
  }[pick];
  if (!values || values.some(key => !Number.isInteger(m?.[key]))) throw Error('Wrong mission for ' + pick);
  switch (pick) {
    case 'M09': return m.records + ' traces  ·  ' + (m.broadcast ? 'Tape released' : 'Tape withheld');
    case 'F10': return m.rescues + '/6 saved  ·  ' + m.hearts + ' hearts';
    case 'A02': return m.kills + ' kills  ·  ' + m.dodged + '/' + m.attacks + ' dodged';
    case 'L05': return 'Place ' + m.place + '  ·  ' + m.crowns + ' crowns  ·  ' + m.crowd_hits + ' hits';
  }
}

function inspect(spec, draft, previews) {
  const id = spec.id;
  const pick = directions[id];
  const [, , name, genre] = jobs.find(job => job[0] === id);
  const dir = 'takes/' + pick + '/';
  const file = base => asset(dir + base);
  const log = mode => readJson(join(root, file(mode + '.json')));
  const r = log('review');
  if (!valid(r) || r.px !== '(1280.0, 800.0)') throw Error('Invalid capture ' + pick);
  const score = evidence(pick, r.mission);
  const frames = spec.moments.map(([key, label]) => {
    const tick = key === -1 ? r.ticks : key;
    if (!r.frames.includes(tick)) throw Error('Missing tick ' + tick + ' in ' + pick);
    return { tick, label, file: file(tick + '.png') };
  });
  const movie = draft && !previews ? null : file('play.mp4');
  if (movie) {
    const count = Number(probe(join(root, movie)).nb_frames);
    if (count < r.ticks || count > r.ticks + 240) throw Error('Check film length for ' + pick);
  }
  const pace = draft ? null : verifyRun(r, log('film'), log('bench'));
  const early = [];
  if (!draft && pick === 'L05') {
    for (const key of ['initial', 'repeat']) {
      if (statSync(join(root, dir + key + '.json'), { throwIfNoEntry: false })) {
        const stats = verifyRun(r, log('film'), log(key));
        early.push({ stats, path: file(key + '.json') });
      }
    }
  }
  const launch = 'Play ' + pick + '.cmd';
  const command = 'node tools/dev/field.mjs play ' + id;
  writeFileSync(join(root, launch), '@echo off\r\ncd /d "' + ROOT.replaceAll('%', '%%') + '" || exit /b 1\r\n' + command + '\r\nif errorlevel 1 pause\r\n');
  return { ...spec, pick, name, genre, ticks: r.ticks, command, launch, frames, score, movie, pace, early,
    controls: controls[id], focus: focus[id], concept: file('concept.png'), previous: file('previous.png') };
}

export function publish(mode = '') {
  if (!['', '--draft', '--preview', '--reel'].includes(mode)) throw Error('Expected --draft, --preview or --reel');
  const draft = ['--draft', '--preview', '--reel'].includes(mode);
  const rows = setups.map(s => inspect(s, draft, mode !== '--draft'));
  const parts = timeline(rows);
  const dest = join(root, 'index.html');
  if (mode === '--reel') render(parts, join(root, 'reel.mp4'), root);
  const reel = mode === '--draft' ? null : asset('reel.mp4');
  if (reel && Number(probe(join(root, reel)).nb_frames) !== 3600) throw Error('Unexpected reel length');
  const model = JSON.stringify({ draft, rows, reel, parts });
  const html = readFileSync(new URL('./pick.html', import.meta.url), 'utf8');
  writeFileSync(join(root, 'index.json'), model + '\n');
  writeFileSync(dest, html.replace('/* CAPTURES */', () => model.replaceAll('<', '\\u003c')));
  console.log(dest, draft ? 'draft' : 'verified');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) publish(process.argv[2]);
