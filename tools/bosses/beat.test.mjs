import test from 'node:test';
import assert from 'node:assert/strict';
import { apart, PAIR, pairs, parseArgs, room, seen, summarize } from './beat.mjs';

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

test('the room watch reads as shares, each of its own whole, and is absent without a log', () => {
  const log = (heap, pair, cocked, hid) => ({ room: { stand: 200, pair, heap, cocked, cocked_hid: hid } });
  const s = room([log(10, 100, 40, 10), log(0, 100, 0, 0)]);
  assert.equal(s.heap, 5);
  assert.equal(s.cocked_hid, 25);
  assert.equal(s.in_wall, 0);
  assert.equal(room([{ ticks: 1 }]), null);
});

test('a flag for both arms and the short fight are passed on', () => {
  const o = parseArgs(['--alone', '--game-flag=--boss-beat-n45=on']);
  assert.equal(o.alone, true);
  assert.deepEqual(o.game, ['--boss-beat-n45=on']);
  assert.equal(parseArgs([]).alone, false);
});

test('a covered wind-up is one the boss hides for most of its ticks; a tell that came to no blow is left out', () => {
  // [helper, ticks, covered, covered of the last 22, came, began, ready before it, rivet hidden, places]
  const rows = [[1, 54, 54, 22, 1, 10, 0, 0, []], [2, 54, 27, 5, 1, 90, 3, 0, []], [1, 60, 12, 12, 1, 300, 42, 0, []], [2, 30, 30, 22, 0, 400, 0, 0, []]];
  assert.deepEqual(seen([{ seen: rows }]), { windups: 3, covered: 1, cue_covered: 2, ticks: 168, covered_ticks: 93, ready_wait: 15, ready_most: 42, longest: 102 });
  assert.equal(seen([{}]), null);
});

test('helpers in one another: ticks of the time two stood, the stretches and the longest', () => {
  const f = { apart: { pair: 200, in_one: 30, in_one_strike: 10, stand: 400, before: 40, before_strike: 5 }, in_one: [[5, 20, 10], [90, 10, 0]] };
  const a = apart([f, { apart: { pair: 100, in_one: 0, in_one_strike: 0, stand: 100, before: 10, before_strike: 0 }, in_one: [] }]);
  assert.equal(a.in_one_pct, 10);
  assert.equal(a.before_pct, 10);
  assert.deepEqual([a.stretches, a.long, a.longest, a.fights_with], [2, 1, 20, 1]);
  assert.equal(apart([{}]), null, 'a log from before the watch');
});
