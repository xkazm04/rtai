import test from 'node:test';
import assert from 'node:assert/strict';
import { stats } from './attention.mjs';

test('standing shares are weighted by eligible time and separate a punish from idle', () => {
  const s = stats([{ idle: 5, idle_still: 1 }, { recovery: 15, recovery_still: 12 }]);
  assert.equal(s.still_pct, 65);
  assert.equal(s.idle_still_pct, 20);
  assert.equal(s.recovery_still_pct, 80);
  assert.equal(s.return_pct, null);
});

test('censored departures cost coverage, never zero-latency returns', () => {
  const s = stats([{ departures: 4, answered: 3, answer_ticks: 27, prompt: 2, returns: 1, return_ticks: 90 }]);
  assert.equal(s.prompt_pct, 50);
  assert.equal(s.answer_ticks, 9);
  assert.equal(s.return_pct, 25);
  assert.equal(s.return_ticks, 90);
});
