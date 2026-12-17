import assert from 'node:assert/strict';
import { test } from 'node:test';
import { checkGear, kits, verifyRun } from './after_play.mjs';
import { cuts } from './after_reel.mjs';
import { filters } from './studio_reel.mjs';

const review = { schema: 'gtai.field_run/1', ticks: 4100, px: '(1280.0, 800.0)',
  outcome: 'win', mission: { tags: 10, hp: [100, 50] } };
const bench = { ...review, intervals: Array(4100).fill(16667) };

test('Bench and capture agree on the route, result, length and resolution', () => {
  assert.equal(verifyRun(review, review, bench).frames, bench.intervals.length);
  for (const patch of [{ outcome: 'lose' }, { ticks: 4099 }, { mission: { tags: 10 } }, { px: null }]) {
    assert.throws(() => verifyRun(review, { ...review, ...patch }, bench), /Mismatched/);
    assert.throws(() => verifyRun(review, review, { ...bench, ...patch }), /Mismatched/);
  }
  assert.throws(() => verifyRun(review, review, { ...bench, intervals: [] }), /frame times/);
});

function set() {
  const runs = kits.map(id => ({ id, ticks: 1340, outcome: 'win', movie: id + '/play.mp4',
    clip_frames: [132, 492], slow_frames: [320, 420],
    marks: [170, 190, 350].map(step => ({ step, frame: step - 1, png: id + '/' + step + '.png' })) }));
  return { schema: 'gtai.servo_gear_review/1', boss: 'servo', style: 'express', fps: 60, runs };
}

test('All three Servo kits use one-based simulation steps and zero-based movie frames', () => {
  checkGear(set(), true);
  assert.throws(() => checkGear({ ...set(), draft: true }, true), /roster/);
  for (const change of [r => r.pop(), r => r.reverse(), r => r[1].marks[0].frame++,
    r => r[2].clip_frames[1] = 1400, r => r[0].movie = r[1].movie]) {
    const data = set();
    change(data.runs);
    assert.throws(() => checkGear(data, true));
  }
});

test('The review montage uses every encounter, preserving 30 seconds at 60 Hz with stereo audio', () => {
  const ticks = [27, 527, 213, 182, 186, 349];
  const rows = ['relay', 'cloud', ...kits].map(id => ({
    id, frames: ticks.map(tick => ({ tick })), ticks: 2000, movie: id + '/play.mp4',
  }));
  const plan = cuts(rows);
  assert.deepEqual(new Set(plan.map(p => p.id)), new Set(rows.map(r => r.id)));
  const graph = filters(plan);
  assert.equal([...graph.matchAll(/end_sample=(\d+)/g)].reduce((a, m) => a + Number(m[1]), 0), 30 * 48000);
  assert.equal([...graph.matchAll(/end_frame=(\d+)/g)].reduce((a, m) => a + Number(m[1]), 0), 1800);
  assert.throws(() => cuts(rows.slice(1)), /Missing/);
  assert.throws(() => filters([{ ...plan[0], db: Infinity }]), /Invalid/);
  rows[0].frames = [{ tick: 27 }];
  assert.throws(() => cuts(rows), /Missing/);
});
