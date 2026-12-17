#!/usr/bin/env node
// Offline cut and playable review of the eight revised prototypes.
import { closeSync, openSync, readFileSync, readSync, statSync, writeFileSync, renameSync } from 'node:fs';
import { join, relative, resolve } from 'node:path';
import { isDeepStrictEqual } from 'node:util';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { launcher } from './roundup.mjs';
import { pairedMovie } from './round_pairs.mjs';
import { probe, render } from './studio_reel.mjs';
import { weaponCues, clips, excerpt, missions, partNames, sameKit, sameRoute, selected, verifyAlternate, verifyLength, weapons } from './round_evidence.mjs';

const home = join(ROOT, 'build/round');
const load = path => readJson(join(home, path + '.json'));
const json = v => JSON.stringify(v, null, 2) + '\n';
const earlier = '../review/index.html';
const edition = {
  title: 'Minigame review', storage: 'rtai.revisions.2026-12-17.v1',
  date: '17 DEC 2026', line: '7 revised side missions  /  Servo with 3 weapons',
  scope: 'Ten tests cover seven missions and three Servo weapons. The Servo frame samples start after the entrance. Shift Change, Last Exit and Blackout use extra 3D sampling for film. Select any still in those missions to compare play and film settings. The last four games come from the earlier review.',
};
// Trims apply only to the 60 s review and the 18 s weapon comparison.
const gain = { opening: 9, '01': 5.5, '02': 2, rewind: .5, '04': -1, '06': 3,
  '08': -8, '09': 7, '10': -8, sword: -2, pistol: -5, machine_gun: -6 };
const questions = {
  '01': 'While the crew is moving, can you pick the next stop without losing sight of Rivet?',
  '02': 'Watch the trigger hand and the open palm in the controller replay. Does the catch feel like it powers the next shot?',
  '04': 'Can you see where the cars touch, and does the first hit on a runner match the bumper?',
  '06': 'Can you read a patrol’s next move and decide whether to hide, shoot or risk overwatch?',
  '08': 'When the first mortar fires, is it clear how taking a pump helps?',
  '09': 'Would you spend the last step on a gold hex or set up a shove at the rim?',
  '10': 'Which stretch makes the strongest 20-second clip while keeping the fighters easy to track?',
  servo: 'Does the blade carry through contact? Can you see the guard change under gunfire?',
};
const reuse = {
  '06': 'A two-point turn, cover checks, lure, overwatch and a projected patrol response give the next stealth map its rules.',
  '08': 'A bounded navigation grid, selection groups, build queue, lane pressure, capture meters and timed volleys can support another small battle.',
  '09': 'Hex distance, legal moves, power cells and collision at the edge now affect a card’s outcome. The preview can show the resulting position.',
};

function asset(path) {
  const full = resolve(home, path);
  const local = relative(join(ROOT, 'build'), full);
  const item = statSync(full, { throwIfNoEntry: false });
  if (local.startsWith('..') || !item?.isFile() || !item.size) throw Error('Missing local asset ' + path);
  return path;
}

// Verify the actual PNG dimensions before offering a player a 4K download.
// Only the signature and IHDR are needed, even for the full gallery.
function still(path, width = 1280, height = 800) {
  const fd = openSync(join(home, asset(path)), 'r');
  const header = Buffer.alloc(24);
  try {
    const n = readSync(fd, header, 0, header.length, 0);
    if (n !== header.length || header.toString('hex', 0, 8) !== '89504e470d0a1a0a' ||
        header.toString('ascii', 12, 16) !== 'IHDR' ||
        header.readUInt32BE(16) !== width || header.readUInt32BE(20) !== height) {
      throw Error('Wrong still size or format ' + path);
    }
    return path;
  } finally { closeSync(fd); }
}

function frames(video) {
  const stream = probe(join(home, asset(video)));
  if (stream.codec_name !== 'h264') throw Error('Check codec ' + video);
  return Number(stream.nb_frames);
}

function source(name) {
  const boss = weapons.includes(name);
  const path = boss ? 'servo/' + name : name;
  const stats = boss ? 'servo' : name;
  const read = part => load(path + '/' + part);
  const logs = { check: read('check'), review: read('review'), film: read('film'),
    bench: load(stats + '/bench'), pace: load(stats + '/pacing') };
  if (boss) logs.battle = read('bench');
  const proof = boss ? sameKit(name, logs) : sameRoute(name, logs);
  if (boss) proof.cues = weaponCues(name, logs.check, logs.review);
  const notes = read('notes');
  const shots = selected(logs.review.frames, notes, path);
  for (const shot of shots.frames) still(shot.image);
  if (['01','02','04','06','10'].includes(name)) {
    const prints = read('prints/review');
    if (!prints.clean || prints.pixels !== '(3840, 2160)' || prints.ticks !== proof.ticks ||
        !isDeepStrictEqual(prints.mission, proof.mission)) throw Error('Wrong 4K route ' + name);
    for (const shot of shots.frames) {
      if (!prints.frames.includes(shot.tick)) throw Error('Missing 4K frame ' + name + '/' + shot.tick);
      shot.large = still(path + '/prints/' + shot.tick + '.png', 3840, 2160);
    }
  }
  if (['01', '04', '10'].includes(name)) {
    const actual = read('live/review');
    if (!isDeepStrictEqual(actual.mission, proof.mission) || actual.ticks !== proof.ticks ||
        actual.clean || actual.scale_3d !== logs.bench.scale_3d || actual.msaa_3d !== logs.bench.msaa_3d ||
        actual.px !== logs.bench.px) throw Error('Check play settings ' + name);
    for (const shot of shots.frames) {
      if (!actual.frames.includes(shot.tick)) throw Error('Missing live shot ' + name + '/' + shot.tick);
      shot.live = still(path + '/live/' + shot.tick + '.png');
    }
    shots.scale = actual.scale_3d;
  }
  const video = path + '/play.mp4';
  const n = frames(video);
  verifyLength(name, n, proof.ticks, logs.film);
  return { label: partNames[name] || 'Full run', date: '17 Dec', ...shots, ...proof, video,
    changes: notes.changes, limits: notes.limits, description: notes.description };
}

function alternate(id, key, label, note) {
  const video = id + '/' + key + '.mp4', poster = asset(id + '/' + key + '.png');
  const ticks = frames(video), log = load(id + '/' + key);
  verifyAlternate(key, log, ticks);
  const stills = key === 'flank' ? log.frames.map((tick, i) => ({
    tick, image: asset(id + '/flank-' + tick + '.png'),
    label: ['Gunners', 'Rally', 'Four orders', 'Advance', 'EMP', 'Mortars offline', 'Last cover', 'Radio hit'][i],
  })) : [];
  return { label, note, video, ticks, poster, frames: stills, date: '17 Dec' };
}

function compare(id, run, archive, kit) {
  const index = ['sword', 'pistol', 'machine_gun'].indexOf(kit);
  const prev = archive.runs[Math.max(0, index)]?.frames || [];
  const aim = { '01': 30, '02': 27, '04': 343, '06': 26, '08': 1, '09': 30,
    '10': 1, pistol: 182, sword: 220, machine_gun: 186 }[kit || id];
  const before = prev.find(f => f.tick === aim) || prev[0] || { image: archive.concept };
  const after = run.frames.find(f => f.tick === aim) || run.frames.find(f => f.image === run.poster);
  asset(before.image);
  return { before, after, split: ['06', '08', '09'].includes(id) };
}

function duel(runs, kitShots) {
  const start = kitShots[0].offset;
  const shots = [];
  for (const cut of kitShots) {
    const run = runs[cut.source], first = Math.round(cut.at * 60);
    const visible = run.frames.filter(f => f.tick > first && f.tick <= first + 360);
    if (!visible.length) throw Error('No duel still during ' + cut.source);
    const picks = [visible[0], ...(visible.length > 1 ? [visible.at(-1)] : [])];
    for (const f of picks) shots.push({ ...f, tick: Math.round((cut.offset - start) * 60) + f.tick - first,
      label: run.label + ' · ' + f.label });
  }
  return { label: 'Three weapons · 18s', ticks: 1080, frames: shots, poster: runs.pistol.poster,
    video: 'servo/weapons.mp4', changes: weapons.map(k => runs[k].description),
    limits: ['This is an edit of three separate duels. Each weapon tab has its complete recording.'],
    note: 'Sword 0:00   /   Pistol 0:06   /   Machine gun 0:12' };
}

// The optional 16:9 pass covers the opening of the flight. Its 4K stills
// share the camera and pilot with the clean take, unlike the 16:10 film.
function addCityPass(list, strip) {
  const video = '10/city-clean.mp4';
  if (!statSync(join(home, video), { throwIfNoEntry: false })) return;
  const stream = probe(join(home, asset(video)), [1920, 1080]);
  if (strip.first !== 0 || stream.codec_name !== 'h264' || Number(stream.nb_frames) !== strip.ticks) {
    throw Error('Expected the first 20 seconds of the HUD-free flight');
  }
  const shots = strip.frames.map(({ tick, label, large }) => ({ tick, label, image: large }));
  list.push({ label: 'HUD-free · 20s', video, ticks: strip.ticks, date: '17 Dec',
    poster: shots[0].image, frames: shots,
    note: 'Opening flight at 1920 × 1080 with instruments hidden. Select a frame to open the corresponding 4K still.' });
}

function edits(parts, film, first, renderNow) {
  const kits = parts.filter(s => s.id === 'servo');
  const cuts = { 'reel.mp4': parts, 'servo/weapons.mp4': kits, '10/highlight.mp4': [
    { film: film.video, at: first / 60, length: 20, id: '10' },
  ] };
  for (const [file, shots] of Object.entries(cuts)) {
    const output = join(home, file);
    const stamp = json(shots.map(s => ({ ...s, modified: statSync(join(home, s.film)).mtimeMs })));
    if (renderNow) {
      render(shots, output, home);
      writeFileSync(output + '.json', stamp);
    }
    const count = shots.reduce((n, shot) => n + Math.round(shot.length * 60), 0);
    if (readFileSync(output + '.json', 'utf8') !== stamp || frames(file) !== count) {
      throw Error('Refresh ' + file + ' with --render');
    }
  }
}

// Editing can start as soon as the source recordings finish. Publish the
// viewer only after the independent live timing checks have also run.
function prepare() {
  const runs = {};
  for (const id of [...missions, ...weapons]) {
    const path = weapons.includes(id) ? 'servo/' + id : id;
    const { ticks } = load(path + '/check');
    const video = path + '/play.mp4';
    verifyLength(id, frames(video), ticks, load(path + '/film'));
    runs[id] = { start: load(path + '/notes').start, ticks, video };
  }
  runs.rewind = alternate('02', 'rewind');
  const first = Math.round((load('10/notes').highlight ?? 0) * 60);
  if (!Number.isInteger(first) || first < 0 || first + 1200 > runs['10'].ticks) throw Error('Bad highlight');
  edits(clips(runs, gain), runs['10'], first, true);
}

function publish(mode) {
  if (mode === '--prepare') return prepare();
  if (mode && !['--check', '--render'].includes(mode)) throw Error('Use --prepare, --render or --check');
  const previous = load('../review/index').entries;
  const old = id => previous.find(e => e.id === id);
  const runs = Object.fromEntries([...missions, ...weapons].map(id => [id, source(id)]));
  runs.rewind = alternate('02', 'rewind', 'Catch · 9s',
    'Controller replay. The first attempt misses the timing. At 0:08 the catch charges the next shot.');
  const vault = alternate('09', 'vault', 'Vault route', 'A second way to win. Open three locks and leave the dealer alive.');
  const flank = alternate('08', 'flank', 'Flank · 16s',
    'Controller test. Select the gunners at 0:01, queue four orders up north, then jam the radio at 0:10.');
  const parts = clips(runs, gain);
  const kits = parts.filter(s => s.id === 'servo');
  const film = runs['10'], window = load('10/notes').highlight ?? 0;
  const strip = excerpt(film, window, 20);
  edits(parts, film, strip.first, mode === '--render');
  const entries = missions.map(id => {
    const row = old(id), run = runs[id];
    run.compare = compare(id, run, row);
    const list = [run];
    if (id === '02') list.push(runs.rewind);
    if (id === '08') list.push(flank);
    if (id === '09') list.push(vault);
    if (id === '10') list.unshift({ ...strip, label: 'City pass · 20s', video: '10/highlight.mp4',
      compare: run.compare, limits: run.limits, changes: run.changes, scale: run.scale });
    if (row.runs[0]) list.push({ ...row.runs[0], label: 'Previous', stats: null });
    if (id === '10') addCityPass(list, strip);
    const details = id === '08' ? { slug: 'dock', guide: '../../docs/bosses/engines/dock.md',
      launcher: 'Play 08.cmd', command: 'node tools/dev/field.mjs play 08' } : {};
    if (id === '01') {
      const test = load('01/casetest');
      if (!test.open || test.first || !test.reopen || test.routed !== 2 || test.second !== 2 ||
          test.count !== 2 || !test.final) throw Error('Casebook control check failed');
      run.pages = ['casewalk', 'casefirst', 'casefile'].map((name, i) => ({
        image: still('01/' + name + '.png'), title: ['Open the casebook', 'Pick a lead', 'Review the testimony'][i],
      }));
    }
    if (id === '08') {
      const trial = load('08/rally'), shots = [134, 180, 328, 590];
      if (trial.errors || trial.flag !== '(590.0, 518.0)' || trial.mission.deployed !== 2 ||
          trial.events.at(-1)[3] !== 6 || !shots.every(t => trial.frames.includes(t))) throw Error('Rally test failed');
      run.pages = shots.map((t, i) => ({
        image: still('08/rally-' + t + '.png'),
        title: ['Select the forge', 'Set a rally point', 'Select six gunners', 'Fight on two fronts'][i],
      }));
      run.guideTab = 'Forge rally';
    }
    const genre = { '06': 'Turn-based tactics', '08': 'Combat RTS', '09': 'Tactical deck-builder' }[id] || row.genre;
    return { ...row, ...details, updated: true, genre, controls: run.controls, extra: [],
      question: questions[id], reuse: reuse[id] || row.reuse, premise: run.description,
      source: earlier + '#' + id, runs: list, cover: list[0].poster };
  });
  const servo = old('servo');
  for (const k of weapons) runs[k].compare = compare('servo', runs[k], servo, k);
  const montage = duel(runs, kits);
  const duelRuns = [montage, ...weapons.map(k => runs[k])];
  entries.push({ ...servo, updated: true, runs: duelRuns, cover: montage.poster, question: questions.servo,
    controls: 'Pick Servo in the workshop. Left and right change the kit. Use the three weapon tabs here for controls. Pause in game for training or impact guides.',
    premise: 'Watch Rivet draw, cut and recover. Switch to a ranged kit to see Servo brace for fire across the apron.',
    source: earlier + '#servo' });
  for (const part of parts) {
    if (part.id === 'servo') part.tab = weapons.indexOf(part.source) + 1;
    if (part.source === 'rewind') part.tab = 1;
  }
  const rest = previous.filter(e => !entries.some(done => done.id === e.id));
  if (rest.map(e => e.id).join() !== '03,05,07,kiln') throw Error('Check prior coverage');
  entries.push({ ...rest[0], group: 'Unchanged from the earlier review' }, ...rest.slice(1));
  const data = { edition: { ...edition, pairs: pairedMovie(entries) }, entries, parts };
  const page = name => readFileSync(join(ROOT, 'tools/dev/round' + name), 'utf8');
  const html = page('up.html').replace('/* STYLE */', () => page('up.css') + page('.css'))
    .replace('/* UI */', () => page('up_ui.mjs') + '\n' + page('_compare.mjs'))
    .replace('/* DATA */', () => JSON.stringify(data).replaceAll('<', '\\u003c'));
  const outputs = { 'index.json': json(data), 'index.html': html,
    'Play board.cmd': launcher('node tools/dev/field.mjs play') };
  for (const row of entries) {
    if (!statSync(join(home, row.guide)).isFile()) throw Error('Missing guide ' + row.id);
    outputs[row.launcher] = launcher(row.command);
  }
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
