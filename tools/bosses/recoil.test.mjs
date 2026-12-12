import { test } from 'node:test';
import assert from 'node:assert/strict';
import { recoil, WINDOW } from './recoil.mjs';

const row = (tick, x, hp) => ({ tick, pos: [x, 0], rivet: [-2, 0], hp });

test('a hit that slides the boss away from Rivet counts its metres, his own walk does not', () => {
  const rows = [row(0, 0, 100), row(1, 0, 99)];  // the hit
  for (let t = 2; t < 2 + WINDOW; t++) rows.push(row(t, rows.at(-1).pos[0] + 0.05, 99));  // slides 0.05 m a tick
  for (let t = rows.length; t < 40; t++) rows.push(row(t, rows.at(-1).pos[0] + 0.1, 99));  // then walks off
  const r = recoil(rows);
  assert.equal(r.hits, 1);
  assert.equal(r.pushed_m, +(0.05 * (WINDOW - 1)).toFixed(2), 'the window starts on the hit tick');
  assert.ok(r.pushed_share > 0 && r.pushed_share < 0.5);
});

test('a planted boss takes hits and moves nowhere', () => {
  const rows = [];
  for (let t = 0; t < 30; t++) rows.push(row(t, 0, 100 - Math.floor(t / 5)));
  const r = recoil(rows);
  assert.equal(r.hits, 5);
  assert.equal(r.pushed_m, 0);
  assert.equal(r.per_hit_m, 0);
});

test('a gap in the ticks is not a hit', () => {
  const r = recoil([row(0, 0, 100), row(5, 1, 90)]);
  assert.equal(r.hits, 0);
});
