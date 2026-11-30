import assert from 'node:assert/strict';
import test from 'node:test';
import { gauntletRoster, pick, spawnSets } from './spawn.mjs';

test('pick walks objects, arrays (b[]) and every value (*)', () => {
  const doc = { curves: { a: [{ groups: [{ arch: 'x' }, { arch: 'y' }] }], b: [{ groups: [{ arch: 'x' }] }] }, pit: { mix: ['z'] } };
  assert.deepEqual(pick(doc, 'curves.*[].groups[].arch'), ['x', 'y', 'x']);
  assert.deepEqual(pick(doc, 'pit.mix[]'), ['z']);
  assert.deepEqual(pick(doc, 'pit.none[]'), []);
  assert.deepEqual(pick(doc, 'nothing.at.all'), []);
  assert.deepEqual(pick({ a: 'xy' }, 'a.*'), [], 'a string is a leaf, not a node to walk');
});

test('gauntletRoster mirrors GauntletComposer: exclude, row tier before tier_map, 1..unlocks', () => {
  const rules = { roster_exclude: ['boss2'], tier_map: { late: 9, old: 2, zero: 1 }, tier_unlock_wave: [1, 3, 6] };
  const rows = [{ id: 'a', tier: 1 }, { id: 'old' }, { id: 'late' }, { id: 'boss2', tier: 1 }, { id: 'over', tier: 4 }, { id: 'zero', tier: 0 }];
  assert.deepEqual(gauntletRoster(rules, rows), ['a', 'old'], 'a row tier of 0 wins over tier_map');
});

test('spawnSets sorts and dedupes, and names a missing table', () => {
  const tables = { w: { g: ['b', 'a', 'b'] } };
  const sets = spawnSets([{ id: 'w', path: 'g[]', table: 'w' }, { id: 'm', path: 'g[]', table: 'gone' }], (n) => tables[n] ?? null, []);
  assert.deepEqual(sets.map((s) => [s.id, s.kinds, s.error]), [['w', ['a', 'b'], undefined], ['m', [], 'table gone missing']]);
});
