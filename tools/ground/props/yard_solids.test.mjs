import { test } from 'node:test';
import assert from 'node:assert/strict';
import { drawnIn, drawnShare, solidRects, solidRows } from './yard_solids.mjs';

// 100 x 100 px art stretched into a 10 x 10 m box at (5, 5): 10 px/m. Opaque square from 2 m to 6 m.
function png() {
  const data = new Uint8Array(100 * 100 * 4);
  for (let y = 20; y < 60; y++) for (let x = 20; x < 60; x++) data[(y * 100 + x) * 4 + 3] = 255;
  return { width: 100, height: 100, channels: 4, data };
}
const BOX = { x0: 0, y0: 0, x1: 10, y1: 10 };
const REGION = { x: 0, y: 0, w: 100, h: 100 };

test('solidRects: the whole box without `solid`, the NW-relative rects with it', () => {
  assert.deepEqual(solidRects({ at: [5, 5], size_m: [10, 10] }), [BOX]);
  assert.deepEqual(solidRects({ at: [5, 5], size_m: [10, 10], solid: [[2, 2, 4, 4]] }), [{ x0: 2, y0: 2, x1: 6, y1: 6 }]);
});

test('drawnIn walks each side in to the first drawn line; a solid on the drawing has no empty floor', () => {
  const d = drawnIn(png(), REGION, BOX, BOX);
  for (const [k, v] of Object.entries({ x0: 2, x1: 6, y0: 2, y1: 6 })) assert.ok(Math.abs(d[k] - v) < 0.03, `${k} ${d[k]}`);
  const rows = solidRows({ id: 'p', art: 'res://a.png', at: [5, 5], size_m: [10, 10], solid: [[2, 2, 4, 4]] }, png(), REGION, BOX);
  assert.equal(rows[0].id, 'p#0');
  assert.equal(rows[0].verdict, 'ok');
  assert.equal(rows[0].opaque_fraction, 1);
  const whole = solidRows({ id: 'p', art: 'res://a.png', at: [5, 5], size_m: [10, 10] }, png(), REGION, BOX)[0];
  assert.equal(whole.verdict, 'invisible wall');
  assert.ok(Math.abs(whole.mismatch_m.east - 4) < 0.03);
  assert.ok(Math.abs(drawnShare(png(), REGION, BOX, BOX) - 0.16) < 0.01);
});

test('a solid over no drawing is an invisible wall', () => {
  const rows = solidRows({ id: 'p', art: 'res://a.png', at: [5, 5], size_m: [10, 10], solid: [[7, 7, 2, 2]] }, png(), REGION, BOX);
  assert.equal(rows[0].verdict, 'invisible wall');
});
