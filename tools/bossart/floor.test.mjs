import test from 'node:test';
import assert from 'node:assert/strict';
import { check, counted, readFloors, SCHEMA } from './floor.mjs';

const floors = { schema: SCHEMA, under: 0.25, bosses: { king: { floor: 0.15, pairs_under: 1, same: [['shot', 'shot_b']] } } };
const rep = (pairs, on = true) => ({ boss: 'king', poses_on: on, pairs });

test('a report whose least pair is over the floor holds', () => {
  assert.deepEqual(check(rep([{ a: 'jab', b: 'slam', mean: 0.3, best: 0.4 }, { a: 'toss', b: 'decree', mean: 0.1, best: 0.2 }]), floors), []);
});

test('a pair under the floor is named with its number', () => {
  const broken = check(rep([{ a: 'jab', b: 'slam', mean: 0.05, best: 0.1 }]), floors);
  assert.equal(broken.length, 1);
  assert.match(broken[0], /king: jab \/ slam is 0\.1, under the floor 0\.15/);
});

test('more pairs under 0.25 than allowed fails even when the floor holds', () => {
  const broken = check(rep([{ a: 'a', b: 'b', mean: 0.2, best: 0.2 }, { a: 'c', b: 'd', mean: 0.2, best: 0.21 }]), floors);
  assert.equal(broken.length, 1);
  assert.match(broken[0], /2 pairs under 0\.25 \(allowed 1\)/);
});

test('a pair that is one shape on purpose is left out, in either order', () => {
  const pairs = [{ a: 'shot_b', b: 'shot', mean: 0, best: 0 }, { a: 'jab', b: 'slam', mean: 0.3, best: 0.3 }];
  assert.equal(counted(rep(pairs), floors.bosses.king).length, 1);
  assert.deepEqual(check(rep(pairs), floors), []);
});

test('a round-1 report (one tick, no best) is judged by its tick-9 mean', () => {
  assert.deepEqual(check(rep([{ a: 'jab', b: 'slam', mean: 0.3 }]), floors), []);
  assert.equal(check(rep([{ a: 'jab', b: 'slam', mean: 0.1 }]), floors).length, 1);
});

test('a report with the poses off, or of a boss with no row, is refused', () => {
  assert.match(check(rep([{ a: 'jab', b: 'slam', mean: 0.3, best: 0.3 }], false), floors)[0], /poses off/);
  assert.match(check({ boss: 'nobody', poses_on: true, pairs: [] }, floors)[0], /no floor row/);
});

test('the shipped floors name the five bosses', () => {
  const doc = readFloors();
  assert.deepEqual(Object.keys(doc.bosses).sort(), ['king', 'kronk', 'krump', 'servo', 'torque']);
  for (const row of Object.values(doc.bosses)) assert.ok(row.floor >= 0 && row.pairs_under >= 0);
});
