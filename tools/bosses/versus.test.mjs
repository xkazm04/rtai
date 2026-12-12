import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cell, collect, table } from './versus.mjs';

const summary = (downed, n, ttk, deaths, taken) => ({ downed, n, ttk_mean_s: ttk, deaths, taken_mean: taken, script_errors: 0 });

test('a cell keeps wins, time, deaths, hp taken and the boss hp left', () => {
  const c = cell(summary(1, 2, 45, 3, 120.5), [{ hp_left: 0 }, { hp_left: 0.5 }]);
  assert.deepEqual(c, { wins: '1/2', ttk: 45, deaths: 3, taken: 120.5, left: 25, errors: 0 });
});

test('collect groups by boss, bot and label, and the table puts label A beside label B', () => {
  const files = [
    { label: 'lane', json: { boss: 'king', summary: { duel: summary(2, 2, 56.8, 0, 22.2) }, runs: { duel: [{ hp_left: 0 }] } } },
    { label: 'uni', json: { boss: 'king', summary: { duel: summary(2, 2, 45, 0, 25.8), press: summary(0, 1, null, 9, 1047) },
      runs: { duel: [{ hp_left: 0 }], press: [{ hp_left: 0.85 }] } } },
  ];
  const all = collect(files);
  assert.equal(all.king.duel.lane.ttk, 56.8);
  const t = table('king', all.king, 'lane', 'uni').split('\n');
  assert.equal(t.length, 4);
  assert.equal(t[2], 'duel | 2/2 | 56.8 s | 0 | 22.2 | 2/2 | 45 s | 0 | 25.8');
  assert.equal(t[3], 'press | - | - | - | - | 0/1 | - (85 % left) | 9 | 1047');
});
