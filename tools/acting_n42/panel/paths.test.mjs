import assert from 'node:assert/strict';
import test from 'node:test';
import { moves, regular, splitEncounters } from './paths.mjs';

function set() {
  const role = 'patrol_cop';
  const waves = Array.from({ length: 6 }, (_, index) => ({ n: index + 1, enemies: { [role]: 1 } }));
  const foes = waves.map(wave => ({ uid: wave.n * 2, kind: role, spawn: wave.n * 1000 }));
  const tracks = { schema: 'gtai.foes-tracks/1', tick_hz: 60, step: 6, seed: 1, foes };
  return [tracks, { seed: 1, waves }];
}

test('a normal actor cannot enter the pool on a boss wave', () => {
  const [tracks, result] = set();
  const after = regular(tracks, result);
  assert.deepEqual(after.foes.map(f => f.wave), [1, 2, 3, 4, 6]);
  assert(!after.foes.some(f => f.uid === 10));
  assert.equal(tracks.foes.length, 6);
});

test('reject a mixed trajectory and result, including unexpected adds', () => {
  const [tracks, result] = set();
  result.seed++;
  assert.throws(() => regular(tracks, result));
  result.seed--;
  result.waves[2].enemies.contractor = 1;
  assert.throws(() => regular(tracks, result), /roster/);
});

function sample(seed, t0 = 0) {
  return { tracks: { seed }, t0 };
}

test('distribute overlapping encounters without changing the paired samples', () => {
  const eight = [sample(1), sample(2), sample(1, 479), sample(3),
    sample(4), sample(5), sample(6), sample(7)];
  const order = splitEncounters(eight);
  assert.notEqual(order.indexOf(eight[0]) % 2, order.indexOf(eight[2]) % 2);
  for (let i = 0; i < order.length; i += 2) {
    assert.deepEqual(new Set(order.slice(i, i + 2)), new Set(eight.slice(i, i + 2)));
  }
  eight[2].t0 = 480;
  assert.deepEqual(splitEncounters(eight), eight);
});

test('three actors from one encounter need more recordings for two decks', () => {
  const eight = [sample(1), sample(2), sample(1, 120), sample(3),
    sample(1, 240), sample(5), sample(6), sample(7)];
  assert.throws(() => splitEncounters(eight), /overlapping/);
});

test('a moving player and repeated flashes do not turn a static mark into a path', () => {
  const s = Array.from({ length: 81 }, (_, i) => [120 + i * 6, 0, 0, 'back', i % 2]);
  const tracks = { rivet: s.map(([t]) => [t, t / 60, 0]) };
  const path = { t0: 120, tracks, foe: { s } };
  s[80][1] = 4;
  assert.equal(moves(path), false);
  s[79][1] = 0.02;
  assert.equal(moves(path), false);
  s[79][1] = 1 / 32;
  assert.equal(moves(path), true);
});
