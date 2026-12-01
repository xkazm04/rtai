import assert from 'node:assert/strict';
import test from 'node:test';
import { decodePng } from '../film/png.mjs';
import { contactSheet, encodePng, isPartner, isSubject, pickWindows, positionAt, renderWindow, scoreAnswers, widenWindow } from './dot_clips.mjs';

const samples = (fn, length = 40) => Array.from({ length }, (_, i) => [6 * i, ...fn(i)]);
const actor = (uid, kind, extra = {}) => ({
  uid, kind, spawn: 0, death: null,
  s: samples(i => [4 + i / 8, 2, 'close', Number(i === 5)]), ...extra,
});
const track = (seed, foes) => ({
  schema: 'gtai.foes-tracks/1', seed, profile: 'average', tick_hz: 60, step: 6,
  props: [[-2, -2, 1, 2]], rivet: samples(() => [0, 0]), foes,
});
const summary = windows => windows.map(({ tracks, foe, t0 }) => [tracks.seed, foe.kind, foe.uid, t0]);
const rgb = (data, width, x, y) => [...data.subarray((y * width + x) * 3, (y * width + x) * 3 + 3)];
const yellow = [184, 192, 64], ground = [42, 42, 42];

test('half-open window requires all 240 ticks, both tracks, and an inclusive 14 m start distance', () => {
  const fixed = (uid, x, y, extra) => actor(uid, 'cop', { s: samples(() => [x, y, 'hold', 0]), ...extra });
  const recording = track(7, [
    fixed(1, 14, 0, { death: 240 }), fixed(2, 10, 10), fixed(3, 0, 0, { spawn: 1 }),
    fixed(4, 0, 0, { death: 239 }), actor(5, 'cop', { s: samples(() => [0, 0, 'hold', 0], 39) }),
  ]);
  assert.deepEqual(summary(pickWindows([recording], { perKind: 10 })), [[7, 'cop', 1, 0]]);
  assert.deepEqual(pickWindows([recording], { nearM: 13 }), []);
  recording.rivet.pop();
  assert.deepEqual(pickWindows([recording]), []);
});

test('seeded order is repeatable, mixes kinds, and spreads each kind over recording seeds and subjects', () => {
  const recordings = [1, 2, 3].map(seed => track(seed, ['cop', 'soldier', 'drone']
    .flatMap((kind, i) => [actor(i * 2, kind), actor(i * 2 + 1, kind)])));
  const options = { perKind: 4, seed: 48 };
  const chosen = summary(pickWindows(recordings, options));
  assert.deepEqual(chosen, summary(pickWindows(recordings, options)));
  assert.notDeepEqual(chosen, summary(pickWindows(recordings, { ...options, seed: 49 })));
  assert.equal(chosen.length, 12);
  for (let i = 1; i < chosen.length; i++) assert.notEqual(chosen[i][1], chosen[i - 1][1]);
  for (const kind of ['cop', 'soldier', 'drone']) {
    const group = chosen.filter(row => row[1] === kind);
    assert.equal(new Set(group.map(([seed]) => seed)).size, 3);
    assert.equal(new Set(group.map(([seed, , uid]) => `${seed}/${uid}`)).size, 4);
  }
  assert.deepEqual(pickWindows(recordings, { kinds: ['absent'] }), []);
});

test('interpolates each axis and bounds the first and final recorded steps', () => {
  const rows = [[6, -2, 4], [12, 6, -4]];
  assert.deepEqual(positionAt(rows, 9), [2, 0]);
  assert.deepEqual(positionAt(rows, 12), [6, -4]);
  assert.deepEqual(positionAt(rows, 17), [6, -4]);
  assert.equal(positionAt(rows, 5), null);
  assert.equal(positionAt(rows, 18), null);
});

test('a short recording can supply multiple distinct starts after exhausting distinct subjects', () => {
  const recording = track(2, [actor(9, 'cop', { s: samples(() => [0, 0, 'hold', 0], 41) })]);
  recording.rivet = samples(() => [0, 0], 41);
  const starts = pickWindows([recording], { perKind: 3 }).map(w => w.t0);
  assert.deepEqual(starts.sort((a, b) => a - b), [0, 6]);
});

test('fixed camera, dot mask, props, rings, trail, and flash follow the recorded motion', () => {
  const foe = actor(17, 'cop');
  const other = actor(31, 'drone', { s: samples(() => [-1, 1, 'fire', 1]), spawn: 6, death: 12 });
  const frames = renderWindow(track(3, [foe, other]), foe, 0);
  assert.equal(frames.length, 40);
  // Mean subject (6.4375, 2), mean Rivet (0, 0). The fixed camera is at (3.21875, 1).
  const pixel = (i, x, y) => rgb(frames[i], 640, x, y);
  assert.deepEqual(pixel(0, 345, 232), yellow);
  let unexpected = 0;
  for (let y = 0; y < 400; y++) {
    for (let x = 0; x < 640; x++) {
      const off = (640 * y + x) * 3;
      const isSubject = yellow.every((c, i) => frames[0][off + i] === c);
      if (isSubject !== ((x - 345) ** 2 + (y - 232) ** 2 <= (0.45 * 32) ** 2)) unexpected++;
    }
  }
  assert.equal(unexpected, 0);
  assert.deepEqual(pixel(39, 501, 232), yellow);
  assert.deepEqual(pixel(39, 217, 168), [255, 255, 255]);
  assert.deepEqual(pixel(0, 236, 168), [24, 24, 24]);
  assert.deepEqual(pixel(0, 153, 104), [90, 90, 90]);
  assert.deepEqual(pixel(1, 185, 200), ground);
  assert.deepEqual(pixel(1, 195, 200), [144, 144, 144]);
  assert.deepEqual(pixel(0, 195, 200), ground);
  assert.deepEqual(pixel(2, 195, 200), ground);
  assert.deepEqual(pixel(5, 347, 224), [240, 160, 48]);
  assert.notDeepEqual(pixel(6, 347, 224), [240, 160, 48]);
  assert.deepEqual(pixel(12, 345, 232), ground);
  assert.ok(pixel(12, 355, 232)[0] > ground[0]);
  assert.ok(pixel(12, 355, 232)[0] < pixel(12, 371, 232)[0]);
  // Sampled every 0.5 s. Distinguish panels by the moving subject's known centre.
  const sheet = decodePng(contactSheet(frames));
  assert.deepEqual([sheet.width, sheet.height, sheet.channels], [1292, 404, 3]);
  for (let p = 0; p < 8; p++) {
    const x = (p % 4) * 324, y = Math.floor(p / 4) * 204;
    assert.deepEqual(rgb(sheet.data, sheet.width, x + 173 + 10 * p, y + 116), yellow);
    assert.deepEqual(rgb(sheet.data, sheet.width, x + 183 + 10 * p, y + 116), ground);
  }
  assert.deepEqual(rgb(sheet.data, sheet.width, 322, 116), [0, 0, 0]);
});

test('RGB PNG round-trips byte for byte through the film decoder', () => {
  const data = Buffer.from([1, 2, 3, 250, 0, 128, 42, 42, 42, 184, 192, 64]);
  assert.deepEqual(decodePng(encodePng(2, 2, data)), { width: 2, height: 2, channels: 3, data });
});

test('scoring matches clip ids, counts missing answers in the denominator, and groups by true kind', () => {
  const key = ['cop', 'drone', 'cop', 'drone'].map((kind, clip) => ({ clip: `clip_0${clip + 1}`, kind }));
  const answers = [key[3], { clip: 'clip_03', kind: 'drone' }, key[0]];
  assert.deepEqual(scoreAnswers(key, answers), {
    byKind: { cop: { named: 1, total: 2 }, drone: { named: 1, total: 2 } }, overall: { named: 2, total: 4 },
  });
});

test('partners off by default; on, only same-kind enemies within 12 m are filled and the rest stay rings', () => {
  const foe = actor(1, 'cop', { s: samples(() => [0, 0, 'hold', 0]) });
  const near = actor(2, 'cop', { s: samples(() => [3, 0, 'hold', 0]) });
  const far = actor(3, 'cop', { s: samples(() => [0, 13, 'hold', 0]) });
  const other = actor(4, 'drone', { s: samples(() => [-3, 0, 'hold', 0]) });
  const recording = track(1, [foe, near, far, other]);
  const plain = renderWindow(recording, foe, 0);
  assert.ok(plain[0].equals(renderWindow(recording, foe, 0, { partners: false })[0]));
  const marked = renderWindow(recording, foe, 0, { partners: true })[0];
  // Camera sits on the midpoint of subject and Rivet (both at 0,0): world (x, y) -> (320 + 32x, 200 + 32y).
  assert.deepEqual(rgb(marked, 640, 416, 200), [150, 170, 200]);
  assert.deepEqual(rgb(plain[0], 640, 416, 200), ground);
  assert.deepEqual(rgb(marked, 640, 224 - 11, 200), [144, 144, 144]);
  assert.deepEqual(rgb(marked, 640, 320, 399), ground);
  assert.equal(isPartner(foe, near, [0, 0], [11.9, 0], 0), true);
  assert.equal(isPartner(foe, near, [0, 0], [12.1, 0], 0), false);
  assert.equal(isPartner(foe, other, [0, 0], [1, 0], 0), false);
  assert.equal(isPartner(foe, { ...near, death: 0 }, [0, 0], [1, 0], 0), false);
});

test('an 8 s window is centred on the 4 s one, falls back at the edges, and sheets 16 panels', () => {
  const foe = actor(1, 'cop', { s: samples(() => [0, 0, 'hold', 0], 100) });
  const recording = track(1, [foe]);
  recording.rivet = samples(() => [0, 0], 100);
  const win = (f, t0, ticks = 480) => Object.values(widenWindow(recording, f, t0, ticks));
  assert.deepEqual(win(foe, 200), [80, 480]);
  assert.deepEqual(win(foe, 200, 240), [200, 240]);
  assert.deepEqual(win(foe, 40), [0, 480]); // slides in from the start of the recording
  assert.deepEqual(win(foe, 480), [120, 480]); // and back from its end (600)
  assert.deepEqual(win({ ...foe, death: 300 }, 40), [0, 300]); // short life: the whole of it
  assert.deepEqual(win({ ...foe, spawn: 7 }, 40), [7, 480]);
  const frames = renderWindow(recording, foe, 0, { ticks: 480 });
  assert.equal(frames.length, 80);
  const sheet = decodePng(contactSheet(frames));
  assert.deepEqual([sheet.width, sheet.height], [1292, 812]);
});

test('trail and marks (n34): defaults unchanged; --marks puts a white tick every half second; a longer trail reaches further back', () => {
  // The subject walks +x at 4 m/s: 0.0667 m per sample step, so a tick 0.5 s back is 2 m = 64 px behind it.
  const foe = actor(1, 'cop', { s: samples(i => [i * 0.4, 0, 'close', 0], 100) });
  const recording = track(1, [foe]);
  recording.rivet = samples(() => [0, 0], 100);
  const at = (frames, x, y) => rgb(frames[0], 640, x, y);
  const plain = renderWindow(recording, foe, 240, { ticks: 240 });
  const same = renderWindow(recording, foe, 240, { ticks: 240, trail: 1, marks: false });
  assert.ok(plain[0].equals(same[0]));
  const marked = renderWindow(recording, foe, 240, { ticks: 240, trail: 4, marks: true });
  // Camera centre: midpoint of subject and Rivet over the window. Find a white tick pixel left of the subject dot.
  const row = [];
  for (let x = 0; x < 640; x++) if (at(marked, x, 200).join() === '255,255,255') row.push(x);
  const unmarked = renderWindow(recording, foe, 240, { ticks: 240, trail: 4 });
  let white = 0;
  for (let x = 0; x < 640; x++) if (at(unmarked, x, 200).join() === '255,255,255') white++;
  assert.ok(row.length > white, 'ticks add white pixels');
});

test('subjects (n35): a recording that names its subjects offers only those kinds; others stay rings', () => {
  const plain = track(1, [actor(1, 'cop'), actor(2, 'warden')]);
  const prologue = { ...track(2, [actor(3, 'cop'), actor(4, 'warden')]), subjects: ['warden'] };
  assert.equal(isSubject(plain, 'cop'), true);
  assert.equal(isSubject(prologue, 'cop'), false);
  const chosen = summary(pickWindows([plain, prologue], { perKind: 3, seed: 5 }));
  assert.deepEqual(chosen.filter(([seed]) => seed === 2).map(([, kind]) => kind), ['warden']);
  assert.equal(chosen.filter(([, kind]) => kind === 'cop').length, 1);
  assert.equal(chosen.filter(([, kind]) => kind === 'warden').length, 2);
});
