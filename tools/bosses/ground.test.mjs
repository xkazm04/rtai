import { test } from 'node:test';
import assert from 'node:assert/strict';
import { ground, HOLD } from './ground.mjs';
import { parseArgs, godotArgs } from './take.mjs';

const row = (tick, x, card, extra = {}) => ({ tick, pos: [x, 0], card, moves: {}, attack: '', dash: false, ...extra });
const walk = (cell, sole) => ({ sheet: 'thug_walk.png', cell: [2, cell], flip: false, sole: [sole, 0] });

test('a planted sole and a stepping cycle read as grounded', () => {
  const rows = [];
  for (let t = 0; t < 17; t++) rows.push(row(t, t * 0.05, walk(Math.floor(t / 2), Math.floor(t / 8) * 0.4)));
  const g = ground(rows);
  assert.equal(g.moving, 16);
  assert.equal(g.no_step, 0);
  assert.equal(g.m_per_cycle, 0.8, '0.05 m a tick, a new drawing every 2 ticks, 8 drawings');
  assert.ok(g.slide_k < 0.01, `the sole holds inside a support phase (${g.slide_k})`);
});

test('a frozen cell that travels is a slide; a pose of his own is not', () => {
  const frozen = [];
  for (let t = 0; t < HOLD + 6; t++) frozen.push(row(t, t * 0.2, { sheet: 'thug_attack.png', cell: [0, 2], flip: false, sole: [] }, { attack: 'lunge' }));
  const g = ground(frozen);
  assert.equal(g.no_step_share, 1);
  assert.equal(g.by.lunge.no_step, g.moving);
  const posed = frozen.map((r) => ({ ...r, moves: { pose: 'lunge' } }));
  assert.equal(ground(posed).no_step, 0);
  assert.equal(ground(posed).posed, HOLD + 5);
});

test('a sole that travels with the body is slide 1', () => {
  const rows = [];
  for (let t = 0; t < 9; t++) rows.push(row(t, t * 0.05, walk(t % 4 === 3 ? 1 : 0, t * 0.05)));
  assert.ok(ground(rows).slide_k > 0.99);
});

test('standing still and tick gaps are not movement', () => {
  const g = ground([row(0, 0, walk(0, 0)), row(1, 0, walk(0, 0)), row(5, 3, walk(1, 0))]);
  assert.equal(g.moving, 0);
});

test('take args: the duel flags, the bot and the camera', () => {
  const o = parseArgs(['--boss=torque', '--out=build/take/x', '--bot=hug', '--ppm=64', '--follow=boss', '--movie', '--', '--phase=2']);
  const a = godotArgs(o);
  assert.ok(a.includes('--write-movie') && a.includes('--bot-style=hug') && a.includes('--boss=torque'));
  assert.ok(!a.includes('--boss-cam'), 'a followed camera is the take\'s own');
  assert.deepEqual(a.slice(a.indexOf('--position'), a.indexOf('--position') + 2), ['--position', '0,1440']);
  assert.equal(a.at(-1), '--phase=2');
  assert.throws(() => parseArgs(['--out=x']), /--boss/);
  assert.throws(() => parseArgs(['--boss=torque', '--out=x', '--bot=nope']), /unknown bot/);
});
