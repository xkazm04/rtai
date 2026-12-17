import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { cleanCapture, firstBoard, jobs, live, valid } from './field.mjs';
import { clipPlan } from './field_reel.mjs';
import { cuts } from './field_cues.mjs';
import { compare } from './field_tells.mjs';
import { mission, peakSeries, publish, studioExamples } from './field_page.mjs';
import { PROJECT } from '../lib/repo.mjs';

const log = { schema: 'gtai.field_run/1', ticks: 3600, outcome: 'win', frames: [30], mission: { clues: 5 } };

function sandbox(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-field-'));
  t.after(() => rmSync(root, { force: true, recursive: true }));
  mkdirSync(join(root, '05'));
  return root;
}

test('field: every side mission has one folder and two localised labels', () => {
  const roster = readFileSync(join(PROJECT, 'dev/field/roster.gd'), 'utf8');
  const locale = readFileSync(join(PROJECT, 'data/loc/en.po'), 'utf8');
  assert.deepEqual(jobs.map(x => x[0]), ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10']);
  for (const [id, folder, name, genre] of jobs) {
    assert.ok(roster.includes('"' + id + '": "' + folder + '"'));
    for (const [key, text] of [['NAME', name], ['GENRE', genre]]) {
      const row = 'msgid "FIELD__' + key + '_' + id + '"\nmsgstr "' + text + '"';
      assert.ok(locale.replaceAll('\r', '').includes(row), row);
    }
  }
});

test('field: only a complete win can qualify and timing is based on actual frame intervals', () => {
  for (const patch of [{ outcome: 'loss' }, { ticks: 3599 }, { ticks: 10801 }, { schema: 'other' }]) {
    assert.equal(valid({ ...log, ...patch }), false);
  }
  assert.equal(valid(log), true);
  assert.throws(() => live({ intervals: [] }));
  const pace = live({ intervals: [15000, 10000, 25000] });
  assert.equal(pace.mean_fps, 60);
  assert.equal(pace.over_25, 1);
  assert.equal(pace.ms_95, 25);
});

test('field: chart seconds use elapsed frame time and preserve isolated stalls', () => {
  const times = [...Array(48).fill(20000), 40000, 20200, 12500];
  assert.deepEqual(peakSeries(times), [40, 20.2]);
  assert.deepEqual(peakSeries([16500, 2050000, 14999]), [2050, 0, 14.999]);
});

test('field: only a matching live result gets a timing badge, snapshots stay frozen', t => {
  const root = sandbox(t);
  const write = (key, data) => writeFileSync(join(root, '05', key), JSON.stringify(data));
  const inspect = () => mission(root, jobs[4], 1);
  assert.equal(inspect().ready, false);
  write('review.json', log);
  assert.equal(inspect().ready, false);
  write('30.png', '');
  assert.equal(inspect().ready, true);
  assert.equal(inspect().stats, null);
  write('bench.json', { ...log, ticks: 4000, intervals: [18000] });
  assert.equal(inspect().stats, null);
  write('bench.json', { ...log, mission: { clues: 4 }, intervals: [18000] });
  assert.equal(inspect().stats, null);
  write('bench.json', { ...log, px: '(960, 600)', intervals: [18000] });
  assert.equal(inspect().stats, null);
  write('bench.json', { ...log, intervals: [18000, 18000] });
  assert.equal(inspect().stats.frames, 2);
  write('repeat.json', { ...log, intervals: [15200, 94100] });
  write('adaptive.json', { ...log, ticks: 4100, intervals: [44000] });
  assert.equal(inspect().repeats.length, 1);
  assert.equal(inspect().repeats[0].stats.ms_peak, 94.1);
  assert.equal(inspect().film, null);
  publish(root, '1');
  const frozen = () => readFileSync(join(root, 'hour-01.html'), 'utf8');
  const first = frozen();
  assert.ok(!first.includes('/*PAYLOAD*/'));
  assert.ok(!first.includes('<!--PAIR-->'));
  assert.ok(first.includes('Slide to compare'));
  assert.ok(!first.includes('08_dockstrike'));
  write('review.json', { ...log, ticks: 4000 });
  publish(root, '1');
  assert.equal(frozen(), first);
  assert.throws(() => publish(root, '../'));
});

test('field: guides cannot change boss contact timing or pilot health', () => {
  const boss = { boss: 'servo', art: 'express', finish: 2111, returns: 3, hp: 84, frames: { drop: 2 } };
  compare(boss, structuredClone(boss));
  assert.throws(() => compare(boss, { ...boss, hp: 100 }));
  assert.throws(() => compare(boss, { ...boss, frames: { drop: 4 } }));
});

test('field: each question ends at lock even if a browser plays the entire clip', () => {
  for (const tick of [356, 388, 721, 2050]) {
    const [question, answer] = cuts(tick);
    assert.equal(question.start + question.frames - 1, tick - 1);
    assert.ok(answer.start < tick && answer.start + answer.frames > tick + 80);
  }
  assert.throws(() => cuts(-1));
});

test('field: report board launches separately and reject different pilot outcomes', t => {
  const root = sandbox(t);
  const write = (target, data) => writeFileSync(join(root, target), JSON.stringify(data));
  write('05/review.json', log);
  write('05/30.png', '');
  write('05/bench.json', { ...log, intervals: [90000] });
  mkdirSync(join(root, 'warm/05'), { recursive: true });
  const inspect = () => mission(root, jobs[4], 1);
  write('warm/05/bench.json', { ...log, ticks: 4100, intervals: [18000] });
  assert.equal(inspect().repeats.length, 0);
  write('warm/05/board.json', [100000, 15000]);
  write('warm/05/bench.json', { ...log, intervals: [16000, 17500] });
  const { stats, repeats } = inspect();
  assert.equal(stats.ms_peak, 90);
  assert.equal(repeats.length, 1);
  assert.equal(repeats[0].label, 'Board start');
  assert.equal(repeats[0].stats.ms_peak, 17.5);
  mkdirSync(join(root, 'fast/05'), { recursive: true });
  write('fast/05/bench.json', { ...log, intervals: [8000, 9000] });
  const fast = inspect();
  assert.equal(fast.repeats.length, 2);
  assert.equal(fast.repeats[1].label, '120 fps cap');
  assert.equal(fast.repeats[1].stats.ms_peak, 9);
  assert.equal(fast.stats.ms_peak, 90);
  write('05/initial.json', { ...log, intervals: [90000] });
  assert.equal(inspect().repeats.length, 2);
  write('05/initial.json', { ...log, intervals: [100000] });
  assert.equal(inspect().repeats[0].label, 'First pass');
  assert.equal(inspect().repeats[0].stats.ms_peak, 100);
});

test('field: optional examples stay separate from the pilot and freeze with the review', t => {
  const root = sandbox(t);
  const write = (target, data) => writeFileSync(join(root, target), data);
  const inspect = () => mission(root, jobs[4], 1);
  write('05/review.json', JSON.stringify(log));
  write('05/30.png', 'pilot');
  mkdirSync(join(root, 'tips/05'), { recursive: true });
  for (const n of [1, 2, 4]) write('tips/05/' + n + '.png', 'step ' + n);
  assert.deepEqual(inspect().tips, []);
  write('tips/05/3.png', 'step 3');
  const current = inspect();
  assert.equal(current.tips.length, 4);
  assert.deepEqual(current.frames.map(f => f.tick), [30]);
  publish(root, '3');
  write('tips/05/3.png', 'changed');
  const page = readFileSync(join(root, 'hour-03.html'), 'utf8');
  assert.ok(page.includes('history/03/tips/05/3.png'));
  assert.equal(readFileSync(join(root, 'history/03/tips/05/3.png'), 'utf8'), 'step 3');
});

test('field: the highlights use two original-speed clips per mission and stay in bounds', () => {
  const sources = firstBoard.map(([id, , title, genre]) => ({ id, title, genre, ticks: 3600, source: id + '.mp4' }));
  const plan = clipPlan(sources);
  assert.equal(plan.frames, 60 * 60);
  assert.equal(plan.inputs.filter(item => item === '-i').length, firstBoard.length * 2);
  assert.match(plan.graph, /concat=n=18:v=1:a=1/);
  assert.doesNotMatch(plan.graph, /Dockstrike/);
  assert.throws(() => clipPlan([{ ...sources[0], ticks: 240 }]), /Review cuts/);
  assert.throws(() => clipPlan([{ ...sources[0], id: '08' }]), /Review cuts/);
});

test('field: latest mapped inputs must match the whole run before replacing tips', t => {
  const base = sandbox(t);
  const dir = join(base, 'field');
  const studio = join(base, 'studio');
  mkdirSync(dir);
  const file = 'cuts/02/05/device-1.png';
  mkdirSync(join(studio, 'cuts/02/05'), { recursive: true });
  writeFileSync(join(studio, file), 'image');
  const row = { id: '05', time: 61, repeats: [], info: { n: 9 }, alternate: [{ tick: 61, action: 'Look', file }] };
  writeFileSync(join(studio, 'hour-02.json'), JSON.stringify({ phase: '02', rows: [row] }));
  const job = { id: '05', ready: true, time: 61, info: { n: 8 }, tips: [] };
  studioExamples(dir, [job]);
  assert.deepEqual(job.tips, []);
  job.info.n++;
  studioExamples(dir, [job]);
  assert.equal(job.tips[0].url, '../studio/' + file);
  assert.equal(job.tips[0].text, 'Look');
});

test('field: restrict clean recordings to games with an explicit HUD hook', () => {
  for (const id of ['01', '02', '04', '06', '10']) {
    const [, folder] = jobs.find(job => job[0] === id);
    const script = readFileSync(join(PROJECT, 'dev/field', folder, 'game.gd'), 'utf8');
    assert.match(script, /^func hide_capture_hud\(\) -> void:/m);
    assert.ok(cleanCapture('clean-4k', id));
    assert.ok(cleanCapture('clean-film', id));
    assert.ok(cleanCapture('clean-review', id));
    for (const mode of ['bench', 'film', 'review', 'play']) assert.ok(!cleanCapture(mode, id));
  }
  assert.throws(() => cleanCapture('clean-4k', '07'), /No HUD/);
  assert.throws(() => cleanCapture('clean-film', '07'), /No HUD/);
  assert.throws(() => cleanCapture('clean-review', '../01'), /No HUD/);
});
