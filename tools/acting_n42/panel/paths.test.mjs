import assert from 'node:assert/strict';
import test from 'node:test';
import { regular } from './paths.mjs';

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
