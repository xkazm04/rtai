// n33 02e: blade_volume judges the hit side on facing 0, or the first facing asked for without it.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { judgedFacing } from './blade_volume.mjs';

test('facing 0 is judged when it was rendered', () => {
  assert.equal(judgedFacing({ facings: { 135: {}, 0: {}, 225: {} } }), '0');
});

test('without facing 0 the first facing asked for is judged (no crash on --facings=135,225)', () => {
  assert.equal(judgedFacing({ facings: { 135: {}, 225: {} } }), '135');
});

test('no facing rendered is a clear error', () => {
  assert.throws(() => judgedFacing({ facings: {} }), /no facing rendered/);
});
