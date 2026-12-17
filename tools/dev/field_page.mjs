import { copyFileSync, existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { isDeepStrictEqual } from 'node:util';
import { examples } from './field_tips.mjs';
import { tellFrames } from './field_tells.mjs';
import { directions, firstBoard as jobs, live, valid } from './field.mjs';
import { readJson } from '../lib/repo.mjs';

const shifts = [['02', '04', '05'], ['01', '03', '10'], ['06', '07', '09']];
export const controls = {
  '01': "Click a name to walk there, or use WASD. Tab changes leader. Press E to talk, time the lock or hold the winch. Tune the wiretap with A/D. On a pad, use the left stick, A to confirm, B to back out and the bumpers to change leaders.",
  '02': 'W/S changes speed, A/D sidesteps. Aim and hold left click to tag cargo. Jump with Space. Right click lowers tall arrow gates for three cells. E rewinds an empty spool in the mint band. R recentres. On a pad, use both sticks, RT, B, LT, A and right-stick click.',
  '03': "Point and click or use W/S or arrows and E or Enter. Confirm again when the timing rings meet, even on the enemy turn. On a pad, use the D-pad to select and A to confirm or time a move.",
  '04': "W accelerates and S brakes. A/D steers. Hold Space to drift, then release for boost. Press 1 to sound the horn. On a pad, steer with the left stick, RT/A for gas, LT/X to brake, B to drift and Y for the horn.",
  '05': 'Point and click to inspect objects. Move the lens with the stick or arrows and confirm with A or Enter. Use Page Up/Down or the bumpers to cycle targets. Hint highlights the next clue.',
  '06': "Click to move or operate, or use WASD and E. F throws a chime, right click aims it. Space dashes. Hold Tab to survey. At the pier relay, hold Dash through completion to scrap one porter. Release early to spare it. On a pad, use the left stick to move, A to operate, X for a chime, B to dash and hold RB to survey.",
  '07': "Move with A/D or arrows. Hold F or either mouse button to catch a hook. Jump with Space, E or Up. Release jump and hold S to dive. On a pad, use the stick or D-pad, A/B to jump and RT, LT or X to hook.",
  '09': "Select with A/D, arrows or the mouse. Click or press E, Enter or Space to play, then time a second tap. Up shows the deck and the Red-eye option before the first play. Down selects End Turn. During a draft it toggles the optional trade. On a pad, use the D-pad to select, A to play or time a move, Up to inspect the deck, Down to select End Turn.",
  '10': "Fly with WASD or arrows. Aim with the mouse. Left click or E fires the cannon, F or right click launches a missile, Space or Ctrl rolls, and R toggles instruments. On a pad, use both sticks, RT/A, X, B and right stick click.",
};
export const focus = {
  '01': "Earn a place in Brine’s book with two traces. A trusted crewmate can sign as collateral. Bring a witness and all three traces to turn the families against Brine.",
  '02': 'Tag 18 carriers. Red takes two hits. Mint restores charge and repairs Rivet. Keep the final relay in view to pull it free.',
  '03': "Defeat Daystar or complete three Links with each ally to free the manta. Stripping a collector ends the rescue attempt. For a tougher fight, pick Flare with left or right before the first move.",
  '04': "Cross first or take 24 crowns to the line. Pedestrians may step into the racing line. Use the horn to clear a path. A collision can spin the car or cost the driver a lead.",
  '05': 'Pip stamped a departure five minutes before check-in. Inspect the office, question Pip and test your explanation against two independent clocks. Trace the wrist serial and work order to name the porter.',
  '06': "Infiltrate three harbour decks and escape with both records. Break sight behind cargo, distract the guards, and choose the lift or the vent.",
  '07': "Save the welder with the first hook. Each of five train crews can be freed by landing on a spring or jumping off a gold cable with the detonator. An assisted swing clears the gap and leaves the worker behind.",
  '09': "Beat the dealer in a café duel. Watch the next attack to decide whether to defend or strike. For an alternate win, draft the Vault Key and reflect attacks to open three locks.",
  '10': "Shoot down 16 interceptors and stay alive for a minute to draw out the squadron leader. Destroy the ace before the 100-second clock runs out.",
};
const heroes = { '01': 30, '02': 1, '03': 30, '04': 1, '05': 30, '06': 26, '07': 36, '09': 30, '10': 1 };
const file = (base, path) => existsSync(join(base, path));
const load = (base, path) => file(base, path) ? readJson(join(base, path)) : null;
const latest = (base, path) => statSync(join(base, path), { throwIfNoEntry: false })?.mtimeMs ?? 0;
const cmd = (name, args, folder) => writeFileSync(join(folder, name + '.cmd'),
  '@echo off\r\ncd /d "%~dp0..\\.."\r\nnode tools/dev/' + args + '\r\nif errorlevel 1 pause\r\n');

// Group by elapsed time, not nominal ticks. A hitch must stay visible even if the
// next few frames are short. Classify each interval by when it began.
export function peakSeries(us) {
  const values = [];
  let elapsed = 0;
  for (const delay of us) {
    const second = Math.floor(elapsed / 1e6);
    while (values.length <= second) values.push(0);
    values[second] = Math.max(values[second], delay / 1000);
    elapsed += delay;
  }
  return values;
}

export function mission(dir, row, phase) {
  const [id, , name, genre, slug, brief] = row;
  const prefix = id + '/';
  const review = load(dir, prefix + 'review.json');
  const ready = valid(review) && Array.isArray(review.frames) && review.frames.length > 0 &&
    review.frames.every(t => Number.isInteger(t) && file(dir, prefix + t + '.png'));
  const run = ready ? review : load(dir, 'early/' + id + '/check.json');
  const source = ready ? prefix : 'early/' + prefix;
  const frames = (ready ? run.frames : load(dir, source + 'frames.json') || [])
    .filter(t => Number.isInteger(t) && file(dir, source + t + '.png'))
    .map(t => ({ tick: t, label: ((t - 1) / 60).toFixed(1) + ' s', url: source + t + '.png' }));
  const proof = valid(run);
  const bench = ready && load(dir, prefix + 'bench.json');
  const match = other => valid(other) && other.ticks === run.ticks && other.px === run.px &&
    isDeepStrictEqual(other.mission, run.mission);
  const stats = ready && match(bench) ? live(bench) : null;
  const repeats = [];
  if (stats) {
    for (const [label, path] of [['First pass', prefix + 'initial.json'], ['Repeat', prefix + 'repeat.json'], ['Game VSync', prefix + 'adaptive.json'],
      ['Board start', 'warm/' + prefix + 'bench.json'], ['120 fps cap', 'fast/' + prefix + 'bench.json']]) {
      const sample = load(dir, path);
      if (match(sample) && !isDeepStrictEqual(bench.intervals, sample.intervals)) repeats.push({ label, stats: live(sample) });
    }
  }
  const movie = prefix + 'play.mp4';
  const film = ready && match(load(dir, prefix + 'film.json')) &&
    latest(dir, movie) > latest(dir, prefix + 'film.json') ? movie : null;
  const hour = shifts.findIndex(ids => ids.includes(id)) + 1;
  const state = ready ? 'Playable' : frames.length || proof ? 'Preview' : hour <= phase ? 'In progress' : 'Planned';
  const art = directions[id] ? '../after/art/' + directions[id] + '.png' : '../genres/' + id + '_' + slug + '.png';
  return { id, name, genre, brief, focus: focus[id], controls: controls[id],
    hour, state, repeats, tips: ready ? examples(dir, id) : [], peaks: stats ? peakSeries(bench.intervals) : [], art: file(dir, art) ? art : '', frames, ready, film, stats,
    hero: Math.max(0, frames.findIndex(f => f.url === source + heroes[id] + '.png')),
    time: proof ? run.ticks / 60 : null, info: proof ? run.mission : null };
}

function bosses(dir) {
  const report = tellFrames(dir) ?? load(dir, 'boss/tells.json');
  if (!report) return null;
  const workshop = ['../boss3d/index.html', '../boss3d/review/index.html'].find(path => file(dir, path));
  return { ...report, workshop, tips: examples(dir, 'B'), id: 'B', name: 'Boss workshop', genre: 'Action RPG',
    hour: 1, hero: 0, info: null, controls: 'Press Esc, P or Start. Choose Practice an attack to repeat a move. Impact areas and timing hints are independent.',
    focus: 'Follow the shoulder, track the held pose and react to the release. Look for an honest opening after each committed attack.',
    brief: 'Servo and Kiln  /  Read the wind-up', state: report.ready ? 'Playable' : 'Preview' };
}

function archive(dir, payload) {
  const local = structuredClone(payload);
  const copies = new Map();
  function save(path) {
    if (!path) return path;
    if (copies.has(path)) return copies.get(path);
    if (!/^(?:\.\.\/boss3d\/)?[a-z0-9_/-]+\.(?:png|mp4)$/i.test(path)) throw Error('Bad capture path');
    const url = 'history/' + local.label + '/' + path.replace(/^\.\.\//, '');
    mkdirSync(dirname(join(dir, url)), { recursive: true });
    copyFileSync(join(dir, path), join(dir, url));
    copies.set(path, url);
    return url;
  }
  for (const job of local.data) {
    for (const f of job.frames) {
      f.url = save(f.url);
      f.before = save(f.before);
      f.guide = save(f.guide);
      f.film = save(f.film);
      f.ask = save(f.ask);
      f.show = save(f.show);
    }
    for (const f of job.tips ?? []) f.url = save(f.url);
    job.film = save(job.film);
    if (job.id === 'B') job.art = save(job.art);
  }
  if (local.reel) local.reel = save(local.reel);
  return local;
}

// The studio stores alternate inputs separately. Only pair them with a board
// whose timed runs still match the captures, and leave historical pages alone.
export function studioExamples(dir, data) {
  const studio = load(dir, '../studio/hour-02.json');
  if (studio?.phase !== '02' || !Array.isArray(studio.rows)) return '';
  const rows = new Map(studio.rows.map(row => [row.id, row]));
  const jobs = data.filter(job => job.id !== 'B');
  if (!jobs.every(job => job.ready && rows.get(job.id)?.time === job.time &&
    isDeepStrictEqual(job.info, rows.get(job.id).info))) return '';
  for (const job of jobs) {
    const source = rows.get(job.id);
    job.repeats = source.repeats;
    const steps = source.alternate ?? [];
    job.tips = steps.every(a => /^cuts\/02\/\d\d\/device-\d+\.png$/.test(a.file) &&
      file(dir, '../studio/' + a.file)) ? steps.map((a, i) => ({
      url: '../studio/' + a.file, label: 'Step ' + (i + 1),
      text: a.action, note: 'Alternate input sequence at ' + ((a.tick - 1) / 60).toFixed(1) + ' seconds.',
    })) : [];
  }
  if (studio.reel === 'cuts/02/showreel.mp4' && file(dir, '../studio/' + studio.reel) &&
      jobs.every(job => job.film && latest(dir, job.film) <= latest(dir, '../studio/' + studio.reel))) {
    return '../studio/' + studio.reel;
  }
  return '';
}

export function publish(dir, hour = '') {
  if (hour && !/^[1-3]$/.test(hour)) throw Error('Expected hour 1, 2 or 3');
  mkdirSync(dir, { recursive: true });
  const phase = Number(hour || (file(dir, 'hour-02.html') ? 3 : file(dir, 'hour-01.html') ? 2 : 1));
  const data = shifts.flat().map(id => mission(dir, jobs.find(row => row[0] === id), phase));
  const boss = bosses(dir);
  if (boss) data.splice(3, 0, boss);
  for (const { id, name, ready } of data) {
    if (ready) cmd(id + ' ' + name, id === 'B' ? 'boss3d.mjs play' : 'field.mjs play ' + id, dir);
  }
  cmd('Play Side Missions', 'field.mjs play', dir);
  const label = String(phase).padStart(2, '0');
  const history = ['01', '02', '03'].filter(key => file(dir, 'hour-' + key + '.html'));
  const clips = data.filter(d => d.id !== 'B' && d.film);
  const reel = clips.length === jobs.length && clips.every(d => latest(dir, 'reel.mp4') > latest(dir, d.film))
    ? 'reel.mp4' : '';
  const fresh = hour ? '' : studioExamples(dir, data);
  const meta = { label, built: new Date().toISOString(), data, history, reel: fresh || reel };
  const drill = readFileSync(new URL('./field_drill.html', import.meta.url), 'utf8');
  const pairs = readFileSync(new URL('./field_compare.html', import.meta.url), 'utf8');
  const render = value => readFileSync(new URL('./field_view.html', import.meta.url), 'utf8')
    .replace('<!--PAIR-->', () => pairs)
    .replace('</html>', () => drill + '</html>')
    .replace('/*PAYLOAD*/', () => JSON.stringify(value).replaceAll('<', '\\u003c'));
  const dest = join(dir, 'index.html');
  writeFileSync(dest, render(meta));
  if (hour) {
    const target = 'hour-' + label + '.html';
    if (!file(dir, target)) writeFileSync(join(dir, target), render(archive(dir, meta)));
  }
  return dest;
}
