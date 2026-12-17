#!/usr/bin/env node
// Assemble one offline review without copying or replacing the full recordings.
import { execFileSync } from 'node:child_process';
import { readFileSync, renameSync, writeFileSync, mkdirSync, statSync } from 'node:fs';
import { join, relative, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { firstBoard as jobs } from './field.mjs';
import { probe, render } from './studio_reel.mjs';
import { edit, topics } from './roundup_notes.mjs';

const build = join(ROOT, 'build');
const home = join(build, 'review');
const load = name => readJson(join(build, name + '.json'));
const pages = { light: 'light/index.html', pick: 'pick/index.html', after: 'after/play.html',
  studio: 'studio/hour-02.html', genres: 'genres/index.html' };

function asset(path) {
  const full = resolve(build, path);
  const local = relative(build, full);
  const entry = statSync(full, { throwIfNoEntry: false });
  if (local.startsWith('..') || !entry?.isFile() || !entry.size) throw Error('Missing local asset ' + path);
  return '../' + local.split(sep).join('/');
}

function one(list, id) {
  const found = list.filter(x => x.id === id);
  if (found.length !== 1) throw Error('Expected one ' + id);
  return found[0];
}

function run(label, root, source, states, score, hero) {
  const frames = states.map(({ tick, label, file, large }) =>
    ({ tick, label, image: asset(root + file), large: large && asset(root + large) }));
  const poster = frames.find(f => f.tick === hero)?.image;
  if (!poster) throw Error('Missing poster ' + root + hero);
  const video = asset(root + (source.movie || source.film));
  const stats = source.stats || source.pace;
  return { label, poster, video, frames, score, stats, ticks: source.ticks ?? Math.round(source.time * 60),
    date: root === 'studio/' ? '16 Dec' : '17 Dec' };
}

function night(row, source) {
  const shots = (layer, clean) => source.shots.map(([tick, label], i) => ({
    tick, label, file: layer.pictures[i], large: clean ? layer.prints[i] : null,
  }));
  const normal = run('Gameplay', 'light/', { ...source, pace: source.now.pace },
    shots(source.now, false), source.score, row.poster);
  const wide = run('HUD-free HD', 'light/', { movie: source.clean.mp4, ticks: source.ticks },
    shots(source.clean, true), null, row.poster);
  return { ...row, runs: [normal, wide], controls: source.controls, version: source.pick,
    concept: asset('light/' + source.concept), source: asset(pages.light) + '#' + source.pick,
    extra: source.clean.extras.map(([name, path]) => ({ name, url: asset('light/' + path) })) };
}

function after(source, title) {
  return run(title, 'after/', source, source.frames, source.score, source.hero);
}

function studio(row, source) {
  const labels = row.labels || [];
  const score = {
    '05': source.info.inspections + ' inspections · ' + source.info.hints + ' hints',
    '06': source.info.records + ' records · ' + source.info.reports + ' reports',
    '09': source.info.turns + ' turns · ' + source.info.hp + ' HP left',
  }[row.id] || source.info.health + ' HP · ' + source.info.returns + ' returns';
  const frames = source.frames.map((f, i) => ({ ...f, label: labels[i] || f.action }));
  const main = run(row.boss ? 'Fists' : 'Gameplay', 'studio/', source, frames,
    score, row.boss ? (row.id === 'servo' ? 435 : 535) : row.poster);
  const runs = [main];
  if (row.id === '09') runs.push({ label: 'Vault route', video: asset('studio/' + source.alternateFilm),
    poster: asset('studio/' + source.alternate[0].file), frames: source.alternate.map(f =>
      ({ label: f.action, tick: f.tick, image: asset('studio/' + f.file) })) });
  return { ...row, runs, controls: source.controls, source: asset(pages.studio) + '#' + row.id };
}

function boss(id, older, gear) {
  const row = studio({ ...topics[id], id, name: older.name, badge: id === 'servo' ? 'B1' : 'B2',
    boss: true, command: 'node tools/dev/boss3d.mjs play', slug: 'boss' }, older);
  if (id === 'servo') {
    row.runs.unshift(...['sword', 'pistol', 'machine_gun'].map(k => {
      const entry = one(gear, k);
      return { ...after(entry, entry.name.split(' · ')[1]), controls: entry.controls, note: entry.desc };
    }));
    row.source = asset(pages.after) + '#sword';
  }
  row.controls = 'Pick ' + row.name + ' in the workshop. Left click strikes, right click counters, Shift dodges and Space jumps. Pause to practise an attack or switch on impact areas and timing hints.';
  const themes = { express: 'Express Blue', carbon: 'Carbon Sunset', night: 'Night Dispatch', edition: 'Last Edition' };
  const still = id === 'servo' ? 'sort' : 'clamp';
  row.styles = Object.entries(themes).map(([key, name]) => ({ name,
    image: asset('boss3d/review/' + id + '/' + key + '/' + still + '.png'),
    video: asset('boss3d/' + id + '-' + key + '.mp4') }));
  return row;
}

export function assemble() {
  const light = load('light/index'), gear = load('after/play'), picks = load('pick/index');
  const earlier = load('studio/hour-02');
  if (light.stage !== 'final' || gear.draft || picks.draft) throw Error('Require final passes');
  const ideas = readJson(join(ROOT, 'art_src/campaign_modes.manifest.json'));
  const entries = ideas.concepts.map(({ number: id, file, name }) => {
    const concept = asset('genres/' + file);
    const base = { ...topics[id], id, badge: id, concept, name };
    if (id === '08') return { ...base, runs: [], source: asset(pages.genres) + '#' + id };
    const [, slug, current] = jobs.find(j => j[0] === id);
    const row = { ...base, slug, name: current, command: 'node tools/dev/field.mjs play ' + id };
    if (['01','04','10'].includes(id)) return night(row, one(light.rows, id));
    if (['02','03'].includes(id)) {
      const src = one(gear.rows, slug);
      const extras = src.bonus.map(x => ({ label: x.label, video: asset('after/' + x.movie),
        poster: asset('after/' + x.still), note: x.note, silent: slug === 'relay', frames: [] }));
      return { ...row, runs: [after(src, 'Gameplay'), ...extras],
        source: asset(pages.after) + '#' + slug, controls: src.controls };
    }
    if (id === '07') {
      const src = one(picks.rows, id);
      return { ...row, runs: [run('Gameplay', 'pick/', src, src.frames, src.score, row.poster)],
        controls: src.controls, concept: asset('pick/' + src.concept), version: src.pick,
        source: asset(pages.pick) + '#' + src.pick };
    }
    return studio(row, one(earlier.rows, id));
  });
  for (const id of ['servo', 'kiln']) entries.push(boss(id, one(earlier.rows, id), gear.rows));
  const order = [...jobs.map(j => j[0]), '08', 'servo', 'kiln'];
  if (order.length !== entries.length) throw Error('Check mission board coverage');
  for (const id of order) one(entries, id);
  for (const e of entries) {
    e.cover = e.runs[0]?.poster || e.concept;
    const guide = e.slug ? 'engines/' + e.slug : 'campaign_modes';
    e.guide = '../../docs/bosses/' + guide + '.md';
    if (!statSync(join(home, e.guide)).isFile()) throw Error(e.guide);
    if (e.command && !e.runs[0]?.stats) throw Error('Missing live results for ' + e.id);
    if (e.command) e.launcher = 'Play ' + e.badge + '.cmd';
  }
  return entries;
}

export function montage(entries) {
  const todo = new Set(entries.filter(row => row.runs.length).map(row => row.id));
  const parts = [];
  let cursor = 0;
  for (const [id, db, ...shots] of edit) {
    if (!todo.delete(id)) throw Error('No unique playable entry for ' + id);
    const run = one(entries, id).runs[0];
    for (const [at, length] of shots) {
      const first = Math.round(at * 60), n = Math.round(length * 60);
      if (!Number.isInteger(run.ticks) || first < 0 || !n || first + n > run.ticks) {
        throw Error('Shot outside gameplay for ' + id);
      }
      parts.push({ id, film: run.video, at, length, db, offset: cursor / 60 });
      cursor += n;
    }
  }
  if (cursor !== 3600 || todo.size) throw Error('Incomplete one-minute edit');
  return parts;
}

function checkFilms(entries) {
  for (const row of entries) {
    for (const run of [...row.runs, ...(row.styles || [])]) {
      if (run.silent) {
        const streams = JSON.parse(execFileSync('ffprobe', ['-v', 'error', '-show_streams',
          '-of', 'json', join(home, run.video)], { windowsHide: true })).streams;
        const [clip] = streams;
        if (streams.length !== 1 || clip.codec_name !== 'h264' || clip.r_frame_rate !== '60/1' ||
            !(Number(clip.nb_frames) > 0)) throw Error('Check silent clip ' + run.video);
        continue;
      }
      const wide = run.label === 'HUD-free HD';
      const video = probe(join(home, run.video), wide ? [1920, 1080] : undefined);
      if (video.codec_name !== 'h264') throw Error('Expected H.264 in ' + run.video);
      if (run.ticks && Number(video.nb_frames) < run.ticks) throw Error('Short recording ' + run.video);
      if (run.frames?.some(f => !f.label || !f.tick || f.tick > Number(video.nb_frames))) {
        throw Error('Check stills for ' + run.video);
      }
    }
  }
}

export function launcher(command) {
  return ['@echo off', 'cd /d "%~dp0..\\.." || exit /b 1', command, 'if errorlevel 1 pause', ''].join('\r\n');
}

const json = value => JSON.stringify(value, null, 2) + '\n';

function publish(mode) {
  if (!['--check', '--render', undefined].includes(mode)) throw Error('Use --render or --check');
  mkdirSync(home, { recursive: true });
  const entries = assemble(), parts = montage(entries);
  const reel = join(home, 'reel.mp4');
  const cut = join(home, 'edit.json');
  const stamp = json(parts.map(part => ({ ...part, modified: statSync(join(home, part.film)).mtimeMs })));
  checkFilms(entries);
  if (mode === '--render') {
    render(parts, reel, home);
    writeFileSync(cut, stamp);
  }
  if (readFileSync(cut, 'utf8') !== stamp || Number(probe(reel).nb_frames) !== 3600) {
    throw Error('Refresh the reel with --render');
  }
  const data = { entries, parts };
  const page = name => readFileSync(join(ROOT, 'tools/dev/roundup' + name), 'utf8');
  const html = page('.html').replace('/* STYLE */', () => page('.css'))
    .replace('/* UI */', () => page('_ui.mjs'))
    .replace('/* DATA */', () => JSON.stringify(data).replaceAll('<', '\\u003c'));
  const outputs = { 'index.json': json(data), 'index.html': html };
  for (const row of entries) if (row.command) outputs[row.launcher] = launcher(row.command);
  for (const [name, content] of Object.entries(outputs)) {
    const path = join(home, name);
    if (mode === '--check') {
      if (readFileSync(path, 'utf8') !== content) throw Error('Stale ' + name);
    } else {
      writeFileSync(path + '.partial', content);
      renameSync(path + '.partial', path);
    }
  }
  console.log(entries.length, 'entries ·', parts.length, 'shots ·', join(home, 'index.html'));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) publish(process.argv[2]);
