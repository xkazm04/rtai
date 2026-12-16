import { copyFileSync, existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { jobs, live, valid } from './field.mjs';
import { readJson } from '../lib/repo.mjs';

const shifts = [['02', '04', '05'], ['01', '03', '10'], ['06', '07', '09']];
const controls = {
  '01': 'Choose a party member and investigate the gate.',
  '02': 'W/S sets the pace. A/D sidesteps. Aim with the mouse, fire magnetic pulses with the left button and jump with Space.',
  '03': 'Choose party actions from the command menu.',
  '04': 'W accelerates, S brakes. A/D steers. Hold Space to drift and release for boost. On a pad, use the left stick, A for gas, X to brake and B to drift.',
  '05': 'Point and click to inspect objects. Move the lens with the stick or arrows and confirm with A or Enter. Hint gives a lead on the next clue.',
  '06': 'Read patrol paths and slip past the guards.',
  '07': 'Time the jumps between suspended platforms.',
  '09': 'Play cards to redirect the flying mail.',
  '10': 'Steer through the gates in the harbour.',
};
const focus = {
  '01': 'How many different routes can a single inspection support?',
  '02': 'A running jump gives you a different angle on the carriers. Build a chain, break the relay and reach the engine.',
  '03': 'How far ahead can you read the manta’s next move?',
  '04': 'Choose a line through the fork. Finish within 25 m of the truck or collect 24 parcels and cross the line. Left has boost ramps. Right has more parcels.',
  '05': 'Pip stamped a departure five minutes before check-in. Inspect the office, question Pip and test your explanation against two independent clocks.',
  '06': 'Can the sorting yard itself be used as cover?',
  '07': 'How fast can the crane route be crossed?',
  '09': 'Can an unlucky draw be turned into a combo?',
  '10': 'Can Rivet deliver the consignment without touching down?',
};
const heroes = { '02': 1, '04': 780, '05': 30 };
const file = (base, path) => existsSync(join(base, path));
const load = (base, path) => file(base, path) ? readJson(join(base, path)) : null;
const latest = (base, path) => statSync(join(base, path), { throwIfNoEntry: false })?.mtimeMs ?? 0;
const cmd = (name, args, folder) => writeFileSync(join(folder, name + '.cmd'),
  '@echo off\r\ncd /d "%~dp0..\\.."\r\nnode tools/dev/' + args + '\r\nif errorlevel 1 pause\r\n');

export function mission(dir, row, phase) {
  const [id, , name, genre, slug, brief] = row;
  const prefix = id + '/';
  const review = load(dir, prefix + 'review.json');
  const ready = valid(review) && review.frames?.length > 0;
  const run = ready ? review : load(dir, 'early/' + id + '/check.json');
  const source = ready ? prefix : 'early/' + prefix;
  const frames = (ready ? run.frames : load(dir, source + 'frames.json') || [])
    .filter(t => Number.isInteger(t) && file(dir, source + t + '.png'))
    .map(t => ({ label: (t / 60).toFixed(1) + ' s', url: source + t + '.png' }));
  const proof = valid(run);
  const bench = ready && load(dir, prefix + 'bench.json');
  const match = other => valid(other) && other.ticks === run.ticks;
  const stats = ready && match(bench) ? live(bench) : null;
  const movie = prefix + 'play.mp4';
  const film = ready && match(load(dir, prefix + 'film.json')) &&
    latest(dir, movie) > latest(dir, prefix + 'film.json') ? movie : null;
  const hour = shifts.findIndex(ids => ids.includes(id)) + 1;
  const state = ready ? 'Playable' : frames.length || proof ? 'Preview' : hour <= phase ? 'In progress' : 'Planned';
  const art = '../genres/' + id + '_' + slug + '.png';
  return { id, name, genre, brief, focus: focus[id], controls: controls[id],
    hour, state, art: file(dir, art) ? art : '', frames, ready, film, stats,
    hero: Math.max(0, frames.findIndex(f => f.url === source + heroes[id] + '.png')),
    time: proof ? run.ticks / 60 : null, info: proof ? run.mission : null };
}

function bosses(dir) {
  const report = load(dir, 'boss/tells.json');
  if (!report) return null;
  return { ...report, id: 'B', name: 'Boss workshop', genre: 'Action RPG',
    hour: 1, hero: 0, info: null, controls: 'Esc pauses the arena. Enable impact areas and timing hints independently for practice.',
    focus: 'Follow the shoulder, track the held pose and react to the release. Look for an honest opening after each committed attack.',
    brief: 'Servo and Kiln  /  Read the wind-up', state: report.ready ? 'Playable' : 'Preview' };
}

export function publish(dir, hour = '') {
  if (hour && !/^[1-3]$/.test(hour)) throw Error('Expected hour 1, 2 or 3');
  mkdirSync(dir, { recursive: true });
  const phase = Number(hour || 1);
  const data = shifts.flat().map(id => mission(dir, jobs.find(row => row[0] === id), phase));
  const boss = bosses(dir);
  if (boss) data.splice(3, 0, boss);
  for (const { id, name, ready } of data) {
    if (ready) cmd(id + ' ' + name, id === 'B' ? 'boss3d.mjs play' : 'field.mjs play ' + id, dir);
  }
  cmd('Play Side Missions', 'field.mjs play', dir);
  const label = String(phase).padStart(2, '0');
  const meta = { label, built: new Date().toISOString(), data };
  const page = readFileSync(new URL('./field_view.html', import.meta.url), 'utf8')
    .replace('/*PAYLOAD*/', () => JSON.stringify(meta).replaceAll('<', '\\u003c'));
  const dest = join(dir, 'index.html');
  writeFileSync(dest, page);
  if (hour) {
    const target = 'hour-' + label + '.html';
    if (!file(dir, target)) copyFileSync(dest, join(dir, target));
  }
  return dest;
}
