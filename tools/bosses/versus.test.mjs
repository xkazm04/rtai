import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cell, collect, table } from './versus.mjs';

const run = (down, deaths, taken, left = 0) => ({ down_s: down, deaths, taken, hp_left: left, script_errors: 0 });

test('a cell pools its runs: wins, mean time of the won fights, deaths summed, mean hp taken and boss hp left', () => {
  const c = cell([run(40, 1, 100), run(null, 2, 141, 0.5), run(50, 0, 20)]);
  assert.deepEqual(c, { wins: '2/3', clean: 1, ttk: 45, deaths: 3, taken: 87, life: 55.6, left: 17, back: 0, errors: 0 });
});

test('collect pools a label across folders and the table puts label A beside label B', () => {
  const files = [
    { label: 'lane', json: { boss: 'king', runs: { duel: [run(60.9, 0, 31.6), run(52.7, 0, 12.8)] } } },
    { label: 'lane', json: { boss: 'king', runs: { duel: [run(55, 1, 40)] } } },
    { label: 'uni', json: { boss: 'king', runs: { duel: [run(45, 0, 25.8)], press: [run(null, 9, 1047, 0.85)] } } },
  ];
  const all = collect(files);
  assert.equal(all.king.duel.lane.wins, '3/3');
  assert.equal(all.king.duel.lane.deaths, 1);
  const t = table('king', all.king, 'lane', 'uni').split('\n');
  assert.equal(t.length, 4);
  assert.equal(t[2], 'duel | 3/3 (2 clean) | 56.2 s | 1 | 28.1 | 1/1 | 45 s | 0 | 25.8');
  assert.equal(t[3], 'press | - | - | - | - | 0/1 | - (85 % left) | 9 | 1047');
});

test('a third label makes a third block of columns, and lives shows what one attempt is worth', async () => {
  const { table, lives } = await import('./versus.mjs');
  const rows = { press: { lane: { wins: '1/1', ttk: 52.6, deaths: 3, taken: 318, life: 25, left: 0, errors: 0 },
    uni: { wins: '0/1', ttk: null, deaths: 9, taken: 1034, life: 4.5, left: 55, errors: 0 },
    n39: { wins: '0/1', ttk: null, deaths: 8, taken: 900, life: 5, left: 55, errors: 0 } } };
  const t = table('king', rows, 'lane', 'uni', ['press'], 'n39').split('\n');
  assert.equal(t[0].split('|').length, 13);
  assert.equal(t[1].split('|').length, 13);
  assert.match(t[2], /^press \| 1\/1 \| 52.6 s \| 3 \| 318 \| 0\/1 \| - \(55 % left\) \| 9 \| 1034 \| 0\/1 \| - \(55 % left\) \| 8 \| 900$/);
  assert.equal(table('king', rows, 'lane', 'uni', ['press']).split('\n')[0].split('|').length, 9);
  assert.match(lives('king', rows, ['lane', 'uni', 'n39'], ['press']).split('\n')[2], /^press \| 25 \| 4.5 \| 5$/);
});

test('round 4: a death that gave the boss his phase back counts in a life, and a win with deaths is named', () => {
  const backed = { ...run(70, 2, 300), brain: { hp_given_back: 0.5 } };
  const c = cell([backed, run(50, 0, 20)]);
  assert.equal(c.clean, 1);
  assert.equal(c.back, 25);
  assert.equal(c.life, 75, 'the backed fight removed 150 % over three lives (50 each), the clean one 100');
  assert.match(table('king', { duel: { uni: c } }, 'uni', 'x').split('\n')[2], /^duel \| 2\/2 \(1 clean\) \| 60 s/);
});
