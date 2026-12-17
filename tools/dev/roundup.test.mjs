import assert from 'node:assert/strict';
import test from 'node:test';
import { firstBoard as jobs } from './field.mjs';
import { launcher, montage } from './roundup.mjs';
import { topics } from './roundup_notes.mjs';

const games = [...jobs.map(([id]) => id), 'servo', 'kiln'];
const fixtures = () => [
  ...games.map(id => ({ id, runs: [{ video: id + '.mp4', ticks: 6000 }] })),
  { id: '08', runs: [] },
];

test('roundup covers every mission and both bosses, with one held concept', () => {
  assert.deepEqual(Object.keys(topics).sort(), [...games, '08'].sort());
  for (const topic of Object.values(topics)) {
    assert.ok(topic.premise && topic.genre && topic.question && topic.reuse);
  }
  const cuts = montage(fixtures());
  const frames = new Map();
  let time = 0;
  for (const { id, film, offset, length } of cuts) {
    assert.equal(film, id + '.mp4');
    assert.equal(offset, time / 60);
    const count = Math.round(length * 60);
    frames.set(id, (frames.get(id) || 0) + count);
    time += count;
  }
  assert.equal(time, 3600);
  assert.deepEqual([...frames.keys()], games);
  for (const [id] of jobs) assert.equal(frames.get(id), 360);
  assert.equal(frames.get('servo'), 180);
  assert.equal(frames.get('kiln'), 180);
});

test('roundup rejects missing or duplicate footage, new uncut runs and shots in the result tail', () => {
  const rows = fixtures();
  assert.throws(() => montage(rows.slice(1)), /playable entry/);
  assert.throws(() => montage([...rows, rows[0]]), /Expected one/);
  assert.throws(() => montage([...rows, { ...rows[0], id: '11' }]), /Incomplete/);
  rows[0].runs[0].ticks = 400;
  assert.throws(() => montage(rows), /outside gameplay/);
});

test('local launcher resolves the checkout from the review folder', () => {
  const command = 'node tools/dev/field.mjs play 01';
  assert.deepEqual(launcher(command).split('\r\n'), [
    '@echo off', 'cd /d "%~dp0..\\.." || exit /b 1', command, 'if errorlevel 1 pause', '',
  ]);
});
