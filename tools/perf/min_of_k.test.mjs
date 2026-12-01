import assert from 'node:assert/strict';
import { test } from 'node:test';
import { keyed, minSeries, minStats, parseArm, spikes, voidOf } from './min_of_k.mjs';

const clean = { wall: [5, 5, 6, 5, 20, 5], ticks: [1, 2, 2, 3, 4, 5] };

test('frames key by tick and index within the tick', () => {
  assert.deepEqual([...keyed(clean.wall, clean.ticks).keys()], ['1:0', '2:0', '2:1', '3:0', '4:0', '5:0']);
});

test('injected spikes in one run leave the min-series equal to the clean run', () => {
  const noisy = { wall: [50, 5, 60, 5, 20, 45], ticks: clean.ticks };
  const { series, aligned } = minSeries([noisy, clean, noisy]);
  assert.equal(aligned, 1);
  assert.deepEqual(series.map((f) => f.min), clean.wall);
  assert.deepEqual(spikes(series), [{ tick: 4, k: 0, min_ms: 20 }], 'only the frame slow in every run is a spike');
  assert.equal(minStats(series).max, 20);
});

test('a frame missing from one run drops out and lowers the alignment rate', () => {
  const short = { wall: [5, 5, 5, 20, 5], ticks: [1, 2, 3, 4, 5] };
  const { series, aligned } = minSeries([clean, short]);
  assert.equal(series.length, 5);
  assert.ok(aligned < 1);
});

test('VOID: a wide floor or a loaded machine', () => {
  assert.equal(voidOf(0.2, 1.0), null);
  assert.match(voidOf(0.5, 1.0), /floor half-width 0.500 ms > 0.3/);
  assert.match(voidOf(0.2, 3.1), /others' cores median 3.10 > 2/);
  assert.match(voidOf(NaN, 0), /floor/);
});

test('arms: plain, from another export, with env', () => {
  assert.deepEqual(parseArm('base:'), { name: 'base', dir: '', user: [], env: {} });
  assert.deepEqual(parseArm('old@build/export/x:--warm-kills=off'), { name: 'old', dir: 'build/export/x', user: ['--warm-kills=off'], env: {} });
  assert.deepEqual(parseArm('sdl:--a --b^SDL_JOYSTICK_WGI=0^SDL_XINPUT_ENABLED=0'),
    { name: 'sdl', dir: '', user: ['--a', '--b'], env: { SDL_JOYSTICK_WGI: '0', SDL_XINPUT_ENABLED: '0' } });
  assert.throws(() => parseArm('nocolon'), /an arm is/);
  assert.throws(() => parseArm('x:^BAD'), /\^NAME=VALUE/);
});
