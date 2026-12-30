import test from 'node:test';
import assert from 'node:assert/strict';
import { count, inBand, parseArgv } from './bar.mjs';

const row = (over) => ({ windup: false, boss: 100, boss_under: 0, boss_rows: [0, 0, 0, 0], rivet: 0, rivet_under: 0, rivet_rows: [0, 0, 0, 0], ...over });

test('covered is more than a tenth of what is drawn of him, counted in ticks', () => {
  const doc = { every: 10, step: 4, rows: [row({ boss_under: 10 }), row({ boss_under: 11, windup: true }), row({ rivet: 20, rivet_under: 5 })] };
  assert.deepEqual(count(doc), { ticks: 30, windup: 10, boss: 10, bossWindup: 10, rivet: 10 });
});

test('a band is read from the top or from the foot', () => {
  assert.equal(inBand([1, 2, 3, 4], [0, 8], 4), 3);
  assert.equal(inBand([1, 2, 3, 4], [-4, -0], 4), 4);
});

test('game flags come after --, a wrong argument is refused', () => {
  assert.deepEqual(parseArgv(['shoot', 'king', '--seeds=1', '--', '--bar-clear-n45=on']).o.game, ['--bar-clear-n45=on']);
  assert.ok(parseArgv(['shoot', 'king', '--sed=1']).error);
  assert.ok(parseArgv(['shoot']).error);
});
