import { test } from 'node:test';
import assert from 'node:assert/strict';
import { command, parse, way } from './same_fight.mjs';
import { firstDifference, rows, say } from './same_fight_diff.mjs';

const row = (tick, hp, extra = {}) => ({ tick, input: '7', fighters: { rivet: [1, 2, hp], ...extra } });

test('the first tick that differs is named with every value that differs on it', () => {
  const d = firstDifference([row(0, 100), row(1, 94), row(2, 90)], [row(0, 100), row(1, 93), row(2, 80)]);
  assert.equal(d.tick, 1);
  assert.deepEqual(d.values, [{ path: 'fighters.rivet.2', a: 94, b: 93 }]);
  assert.match(say(d), /^parts at tick 1 of 3 \/ 3: fighters\.rivet\.2 94 \/ 93$/);
});

test('a man who stands in one run only is a difference; equal runs are the same fight', () => {
  assert.equal(firstDifference([row(0, 1)], [row(0, 1, { cop: [3] })]).values[0].path, 'fighters.cop');
  assert.equal(say(firstDifference([row(0, 1)], [row(0, 1)])), 'the same fight, 1 ticks');
  assert.match(say(firstDifference([row(0, 1)], [row(0, 1), row(1, 1)])), /then one goes on \(1 \/ 2\)/);
  assert.equal(rows('{"tick":0}\n{"tick":1}\n').length, 2);
});

test('a way says how the run is opened', () => {
  assert.deepEqual(way('w-film-real'), { name: 'w-film-real', windowed: true, open: 'film', cards: true, atOnce: false, fps: 0 });
  assert.equal(way('film20').fps, 20);
  assert.throws(() => way('w-bare'));
  assert.throws(() => parse(['--seed=7']));
  const o = parse(['--seeds=3', '--', '--n45=on']);
  const args = command(way('cut'), '3', 't.jsonl', o);
  for (const a of ['--seed=3', '--open-as=film', '--pick-view', '--pick-hold=0', '--n45=on']) assert.ok(args.includes(a), a);
  assert.ok(!command(way('film'), '3', 't.jsonl', o).includes('--pick-hold=0'));
  assert.ok(command(way('w-play'), '3', 't.jsonl', o).includes('--position'));
});
