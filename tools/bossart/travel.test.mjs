// n43 weight: the travel lab's own sums (no Godot).
import test from 'node:test';
import assert from 'node:assert/strict';
import { changeAt, parseArgs, table } from './travel.mjs';

const STATES = { tell: 1, strike: 2, spent: 3, rest: 0 };
// t, state, t in state: a tell from 0, the strike at 4, the recovery at 6
const TICKS = [[0, 1, 0], [1, 1, 1], [2, 1, 2], [3, 1, 3], [4, 2, 0], [5, 2, 1], [6, 3, 0], [7, 3, 1]];

test('a tick belongs to the change it leads into or comes after', () => {
  assert.equal(changeAt(TICKS, 0, STATES, 3), null);
  assert.equal(changeAt(TICKS, 2, STATES, 3), 'strike');
  assert.equal(changeAt(TICKS, 5, STATES, 0), 'strike');
  assert.equal(changeAt(TICKS, 7, STATES, 0), 'spent');
});

test('the arguments are checked and the extra game flags pass through', () => {
  const o = parseArgs(['--boss=king', '--out=x', '--facings=0,2', '--', '--fx=off']);
  assert.deepEqual([o.boss, o.facings, o.arms, o.extra], ['king', '0,2', 'off,on', ['--fx=off']]);
  assert.throws(() => parseArgs(['--out=x']), /--boss/);
  assert.throws(() => parseArgs(['--boss=king']), /--out/);
});

test('the table gives each arm its mean and its worst', () => {
  const rows = [{ arm: 'off', name: 'a_0', peak: { strike: 0.6 } }, { arm: 'off', name: 'b_0', peak: { strike: 0.4 } }, { arm: 'on', name: 'a_0', peak: { strike: 0.2 } }];
  assert.match(table({ boss: 'king', rows }), /strike\s+off 0\.500 \/ 0\.600\s+on 0\.200 \/ 0\.200/);
});
