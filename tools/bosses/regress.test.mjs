import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cells, table, why, HEAD } from './regress.mjs';

const bot = {
  n: 2, downed: 1, ttk_mean_s: 58.84, taken_mean: 81.2, deaths: 1, script_errors: 0,
  feel: { picks_per_min: 31.1, entropy_bits: 1.498, react_mean_ticks: 7.4, dead_ge_2s_share: 0.028,
    idle_in_reach: 0.214, lost_target: 0.5, longest_lock_s: 1.25 },
};

test('a bot block becomes the row cells, old summaries without the n38 gaps show dashes', () => {
  assert.deepEqual(cells(bot), ['1/2', '58.8', '81', '1', '31.1', '1.50', '7.4', '3%', '21%', '50% of ?t', '1.25', '-']);
  const old = { ...bot, feel: { ...bot.feel, idle_in_reach: undefined, lost_target: undefined, longest_lock_s: undefined } };
  assert.deepEqual(cells(old).slice(8), ['-', '-', '-', '-']);
  assert.equal(cells(null).length, HEAD.length - 2);
});

test('the table has a row per boss and label, missing summaries as dashes', () => {
  const read = (label, boss) => (label === 'a' && boss === 'king' ? { bots: { humanduel: bot } } : null);
  const t = table('humanduel', ['king'], ['a', 'b'], read).split('\n');
  assert.equal(t.length, 4);
  assert.match(t[2], /^\| king \| a \| 1\/2 \| 58\.8 /);
  assert.match(t[3], /^\| king \| b \| - \| - /);
});

test('the idle causes print as shares in a fixed order', () => {
  assert.equal(why({ gap: 1, cooldown: 2, held: 0, free: 1 }), '25/50/0/25');
  assert.equal(why({ gap: 0, cooldown: 0, free: 0 }), '0t');
  assert.equal(why(null), '-');
});
