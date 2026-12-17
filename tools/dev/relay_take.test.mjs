import assert from 'node:assert/strict';
import { test } from 'node:test';
import { validPadTake } from './relay_take.mjs';

const take = { schema: 'gtai.relay_pad_take/1', id: '02', ticks: 540, button_errors: 0,
  stick: true, mission: { rewinds: 1 }, early: 127, rewind: 485, shield: 504, impact: 506 };

test('Relay pad take has one early attempt and one successful rewind before the shield break', () => {
  assert.ok(validPadTake(take));
  for (const change of [{ ticks: 30 }, { button_errors: 1 }, { stick: false }, { mission: {} },
    { early: 0 }, { rewind: 505 }, { shield: 0 }, { impact: 541 }, { impact: 505.1 }]) {
    assert.equal(validPadTake({ ...take, ...change }), false);
  }
  assert.equal(validPadTake(null), false);
});
