import test from 'node:test';
import assert from 'node:assert/strict';
import { PAIR, pairs, parseArgs, summarize } from './beat.mjs';

// [source, row, told, lands, opens, parryable, touched]
const blow = (id, lands, touched = 1) => [id, id ? 'swipe' : 'press_jab', lands - 40, lands, lands, 1, touched];

test('a pair is two sources inside the window, never one source twice', () => {
  assert.equal(pairs([blow(0, 100), blow(2, 100 + PAIR)]), 1);
  assert.equal(pairs([blow(0, 100), blow(2, 101 + PAIR)]), 0);
  assert.equal(pairs([blow(0, 100), blow(0, 110)]), 0);
  assert.equal(pairs([blow(2, 110), blow(0, 100)]), 1, 'the log is by the end of a blow, not by its landing');
});

test('a blow that never came near him is no half of a pair; felt asks both to touch him', () => {
  assert.equal(pairs([blow(0, 100), [1, 'swipe', 60, -1, 105, 1, 0]]), 0);
  assert.equal(pairs([blow(0, 100), blow(1, 105, 0)]), 1);
  assert.equal(pairs([blow(0, 100), blow(1, 105, 0)], PAIR, true), 0);
});

test('pairs are told apart by whether the boss is in them', () => {
  const b = [blow(0, 100), blow(1, 110), blow(2, 120)];
  assert.equal(pairs(b, PAIR, false, 'boss'), 1);
  assert.equal(pairs(b, PAIR, false, 'helpers'), 1);
});

test('helper rates are over the time a helper stood, the boss over the whole fight', () => {
  const f = { ticks: 7200, together: 3600, blows: [blow(0, 100), blow(0, 900), blow(1, 500)], adds: [3, 1, 1], taken: 9, deaths: 0, won: true };
  const s = summarize([f]);
  assert.equal(s.boss_min, 1);
  assert.equal(s.helper_min, 1);
  assert.equal(s.pairs, 0);
});

test('seeds read as a range or a list, an unknown bot is refused', () => {
  assert.deepEqual(parseArgs(['--seeds=3-5']).seeds, [3, 4, 5]);
  assert.deepEqual(parseArgs(['--seeds=7']).seeds, [7]);
  assert.throws(() => parseArgs(['--bots=nobody']));
});
