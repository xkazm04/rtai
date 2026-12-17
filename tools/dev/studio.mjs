#!/usr/bin/env node
// Freeze a local comparison without ever changing the original field reports.
import { copyFileSync, existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join, relative, dirname } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { firstBoard as jobs } from './field.mjs';
import { mission, peakSeries } from './field_page.mjs';
import { shots, order, firstPass } from './studio_notes.mjs';

const build = join(ROOT, 'build');
const root = join(build, 'studio');
const board = join(build, 'field');
const bosses = join(build, 'boss3d');
const history = join(board, 'history', '03');
const slash = file => file.replaceAll('\\', '/');
const url = file => slash(relative(root, file));
const get = file => existsSync(file) && readJson(file);
const mtime = file => statSync(file, { throwIfNoEntry: false })?.mtimeMs ?? 0;

export function nearest(values, t) {
  if (!values.length) throw Error('Review has no stills');
  return values.reduce((a, b) => Math.abs(a - t) <= Math.abs(b - t) ? a : b);
}

function field(id, strict) {
  const job = jobs.find(row => row[0] === id);
  const result = mission(board, job, 3);
  const { name, genre, controls, frames, info, time, stats, film } = result;
  const note = shots[id];
  const folder = join(board, id);
  const before = join(history, id, note.compare[1] + '.png');
  const ticks = frames.map(row => row.tick);
  if (!ticks.length) throw Error('Missing stills for ' + id);
  if (strict && (!stats || !film || !result.ready || !note.engine)) {
    throw Error('Review, matching live run, film and notes required for ' + id);
  }
  const image = t => join(folder, t + '.png');
  const selection = [...new Set(note.marks.map(t => nearest(ticks, t)))];
  return { id, name, genre, controls, info, stats, time, slug: job[1],
    repeats: result.repeats.filter(r => (r.label === 'First pass' && ['01', '05'].includes(id)) ||
      (r.label === 'Board start' && ['01', '05', '09'].includes(id))), peaks: result.peaks,
    before: existsSync(before) ? url(before) : null,
    now: image(nearest(ticks, note.compare[0])),
    concept: existsSync(join(board, result.art)) ? url(join(board, result.art)) : null,
    film: film ? join(board, film) : null,
    frames: selection.map(tick => ({ tick, file: image(tick) })),
  };
}

function boss(id, strict) {
  const report = join(bosses, 'review', 'runs.json');
  const run = get(report)?.runs?.find(r => r.boss === id && r.art === 'express');
  if (!run) throw Error('Capture the boss workshop in Express Blue');
  const key = id + '-express';
  const statsFile = join(bosses, 'pacing.json');
  const live = get(statsFile)?.[key];
  const intervals = get(join(bosses, 'intervals.json'));
  const ticks = intervals?.ticks?.[key];
  const stats = live && ticks === run.finish ? live : null;
  if (strict && !stats) throw Error('Run a matching boss benchmark for ' + id);
  const film = join(bosses, key + '.mp4');
  const pose = join('review', id, 'express', shots[id].marks[0] + '.png');
  const before = [join(history, 'boss3d', pose), join(root, 'before', pose)].find(existsSync);
  const image = mark => join(bosses, 'review', id, 'express', mark + '.png');
  const training = get(join(bosses, 'training', 'runs.json'))?.runs?.find(r => r.boss === id && r.art === 'express');
  const frames = shots[id].marks.map(mark => ({
    tick: run.frames[mark], file: image(mark), action: mark.replaceAll('_', ' '),
    aid: training?.frames?.[mark] === run.frames[mark] ? join(bosses, 'training', id, 'express', mark + '.png') : null,
  }));
  if (strict && (!mtime(film) || frames.some(f => !Number.isInteger(f.tick) || !mtime(f.file)))) {
    throw Error('Incomplete boss review for ' + id);
  }
  return { id, name: id === 'servo' ? 'Servo' : 'Kiln', genre: 'Boss workshop', slug: 'boss',
    controls: 'Use Esc or Start for the workshop. Pick an attack to rehearse it. Switch on impact areas and timing hints separately.',
    info: { health: run.hp, returns: run.returns }, stats,
    peaks: stats ? peakSeries(intervals.usec[key]) : [], repeats: [], time: run.finish / 60,
    before: before ? url(before) : null, now: frames[0].file, concept: null,
    frames, film: existsSync(film) ? film : null };
}

export function embed(data) {
  return JSON.stringify(data).replaceAll('<', '\\u003c');
}

function snapshot(row, phase) {
  const dest = join(root, 'cuts', phase, row.id);
  const save = (path, prefix = '') => {
    if (!path) return null;
    if (!existsSync(path)) throw Error('Missing ' + path);
    if (phase === 'preview') return url(path);
    const target = join(dest, prefix + path.split(/[\\/]/).at(-1));
    mkdirSync(dirname(target), { recursive: true });
    if (mtime(target) < mtime(path) || statSync(target).size !== statSync(path).size) {
      copyFileSync(path, target);
    }
    return url(target);
  };
  const { title, body, engine, start } = shots[row.id];
  const altDir = join(root, 'alternate', row.id);
  const tests = get(join(altDir, 'index.json')) || [];
  const alternate = tests.map(({ tick, file, action }) => {
    if (!/^device-\d+\.png$/.test(file) || !Number.isInteger(tick)) throw Error('Bad controller still');
    return { tick, action, file: save(join(altDir, file)) };
  });
  // The archived five-turn tape reached its last lock later than the hex route.
  const legacyVault = row.id === '09' && alternate.some(f => f.tick === 2504);
  const alternateStart = legacyVault ? 35.8 : shots[row.id].alternateStart;
  const other = join(altDir, 'alternate.mp4');
  const alternateFilm = existsSync(other) && mtime(other) >= mtime(join(altDir, 'index.json'))
    ? save(other) : null;
  const alternateCut = join(dest, 'alternate-select.mp4');
  const alternateClip = alternateFilm && mtime(alternateCut) >= mtime(other) ? url(alternateCut) : null;
  const clip = join(dest, 'select.mp4');
  return { ...row, title, body, engine, start, alternate, alternateFilm, alternateStart, alternateClip,
    clip: row.film && existsSync(clip) && mtime(clip) >= mtime(row.film) ? url(clip) : null,
    film: save(row.film), now: save(row.now),
    frames: row.frames.map(f => ({ ...f, file: save(f.file), aid: save(f.aid, 'guide-') })) };
}

export function publish(phase) {
  if (!['01', '02', 'preview'].includes(phase)) throw Error('Choose preview, 01 or 02');
  const strict = phase !== 'preview';
  const rows = [];
  for (const id of phase === '01' ? firstPass : order) {
    const row = ['servo', 'kiln'].includes(id) ? boss(id, strict) : field(id, strict);
    rows.push(snapshot(row, phase));
  }
  const reel = 'cuts/' + phase + '/showreel.mp4';
  const sheet = 'edits-' + phase + '.csv';
  const edited = mtime(join(root, reel));
  const ready = edited && rows.every(r => r.film && mtime(join(root, r.film)) <= edited);
  const meta = { phase, rows, reel: ready ? reel : null,
    sheet: ready && mtime(join(root, sheet)) >= edited ? sheet : null,
    previous: existsSync(join(root, 'hour-01.html')),
    combat: existsSync(join(root, 'workshop.mp4')) ? 'workshop.mp4' : null,
    workshop: existsSync(join(bosses, 'index.html')),
    baseline: existsSync(join(board, 'hour-03.html')) };
  const source = readFileSync(new URL('./studio.html', import.meta.url), 'utf8');
  const html = source.replace('/* STUDIO_DATA */', () => embed(meta));
  mkdirSync(root, { recursive: true });
  const slug = strict ? 'hour-' + phase : phase;
  writeFileSync(join(root, slug + '.json'), JSON.stringify(meta, null, 2) + '\n');
  writeFileSync(join(root, slug + '.html'), html);
  if (strict) writeFileSync(join(root, 'index.html'), html);
  return join(root, slug + '.html');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  console.log(publish(process.argv[2] || 'preview'));
}
