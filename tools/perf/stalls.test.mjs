import assert from 'node:assert/strict';
import { test } from 'node:test';
import { armOf, census, stallsOf } from './stalls.mjs';

const DOC = {
  schema: 'gtai.fight-frames/1',
  engine_ms_at_first: 3000,
  wall_ms: [300, 16, 600, 16],
  tick: [0, 1, 26, 27],
  pump_ms: [0, 0, 590, 0],
};

test('a stall after the first frame carries its tick, engine time and phases', () => {
  const s = stallsOf(DOC);
  assert.equal(s.length, 1, 'the first frame is the load, never a stall');
  assert.deepEqual([s[0].frame, s[0].tick, s[0].engine_ms, s[0].pump], [2, 26, 3916, 590]);
});

test('runs per arm, and runs with a stall', () => {
  assert.deepEqual(armOf('x/city-sdl~aa-3.json'), { scene: 'city', arm: 'sdl~aa' });
  const rows = census([{ file: 'city-base-0.json', doc: DOC }, { file: 'city-base-1.json', doc: { ...DOC, wall_ms: [300, 16, 16, 16] } }]);
  assert.deepEqual([rows[0].key, rows[0].runs, rows[0].withStall], ['city/base', 2, 1]);
});
