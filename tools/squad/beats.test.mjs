import assert from 'node:assert/strict';
import { test } from 'node:test';
import { apart, arrivals, measure, onHim, quantile, unanswerable } from './beats.mjs';

const blow = (tick, deg, over = {}) => {
  const row = ['baton', 1, tick - 33, tick, tick, 1, 1, deg, 1, 1];
  for (const [i, v] of Object.entries(over)) row[i] = v;
  return row;
};
const log = (over) => ({ attacks: [], rounds: [], parries: [], blocks: [], hits: [], fight: [[1, 600]], ...over });

test('two blows a guard cannot both take are unanswerable, one arc in one window is not', () => {
  const at = (tick, deg) => ({ tick, deg });
  assert.equal(unanswerable(at(100, 0), at(104, 180)), true);
  assert.equal(unanswerable(at(100, 0), at(104, 30)), false);
  assert.equal(unanswerable(at(100, 0), at(112, 30)), true);
  assert.equal(unanswerable(at(100, 0), at(139, 180)), false);
  assert.equal(apart(170, -170), 20);
});

test('only attacks that arrived where Rivet stood count, heavy rounds with them', () => {
  const list = arrivals(log({ attacks: [blow(100, 0), blow(120, 0, { 5: 0 }), blow(140, 0, { 6: 0 })], rounds: [[90, 'rocket', 5, 1], [95, 'pistol', 5, 0]] }));
  assert.deepEqual(list.map((a) => a.tick), [90, 100]);
});

test('the gap after a parry is measured to the next arrival', () => {
  const m = measure([log({ attacks: [blow(100, 0), blow(260, 0)], parries: [100] })]);
  assert.deepEqual(m.after_parry_p25_p50, [160, 160]);
  assert.equal(m.overlaps, 0);
  assert.equal(quantile([], 0.5), null);
});

test('a body over his counts by its own size, and one winding up is not idle', () => {
  const trace = [[2, 1, 'robot_thug', 1.05, 0, 4, 0, 0], [4, 2, 'riot_cop', 1.05, 0, 4, 0, 0], [6, 1, 'robot_thug', 0, 1, 2, 30, 0]];
  assert.deepEqual(onHim({ trace }), { all: 3, any: 2, idle: 1 });
  assert.equal(measure([log({})]).on_him, null);
});
