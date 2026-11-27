import { test } from 'node:test';
import assert from 'node:assert/strict';
import { audioEvents, blindPlan, burstStarts, clipStart, cropFilter, parseShots, roundBlobs, summarise } from './round_clips_lib.mjs';

test('the blind plan has the mix, repeats with its seed and numbers each shooter bursts', () => {
  const a = blindPlan(32);
  assert.deepEqual(a, blindPlan(32));
  assert.equal(a.length, 10);
  assert.equal(a.filter((c) => c.shooter === 'cop').length, 3);
  assert.equal(a.filter((c) => c.shooter === 'gunner').length, 4);
  assert.deepEqual(a.filter((c) => c.shooter === 'gunner').map((c) => c.burst), [0, 1, 2, 3]);
  assert.equal(a[0].nn, '01');
});

test('shots parse out of a log and group into bursts', () => {
  const out = 'x\n[INFO] round_probe: shot tick=92 size=small weapon=a\n[INFO] round_probe: shot tick=107 size=small weapon=a\n' +
    '[INFO] round_probe: shot tick=227 size=small weapon=a';
  const shots = parseShots(out);
  assert.equal(shots.length, 3);
  assert.deepEqual(burstStarts(shots), [92, 227]);
  assert.equal(clipStart(92), 92 / 60 - 0.3);
  assert.equal(clipStart(5), 0);
});

test('the crop box is around the frame centre', () => {
  assert.equal(cropFilter(64, 1280, 800), 'crop=470:160:730:320');
});

test('a painted bar measures its length, width and colours', () => {
  const [w, h] = [200, 120];
  const mk = (fn) => {
    const b = new Uint8Array(w * h * 3);
    for (let i = 0; i < w * h; i++) fn(i % w, Math.floor(i / w)).forEach((v, c) => { b[i * 3 + c] = v; });
    return b;
  };
  const ref = mk(() => [100, 100, 100]);
  const cur = mk((x, y) => (x >= 120 && x < 140 && y >= 58 && y < 63 ? (y === 60 ? [255, 250, 200] : [200, 60, 20]) : [100, 100, 100]));
  const blobs = roundBlobs(ref, cur, w, h, { x0: 10, x1: 90, y: 30 }, 28, 6);
  assert.equal(blobs.length, 1);
  assert.equal(blobs[0].length_px, 20);
  assert.equal(blobs[0].width_px, 5);
  assert.deepEqual(blobs[0].core, [255, 250, 200]);
  assert.equal(summarise(blobs).length_px, 20);
  assert.equal(summarise([]).blobs, 0);
});

test('audio events: a burst of a 1 kHz tone is one event with the right centroid', () => {
  const rate = 48000;
  const sig = new Float32Array(rate);
  for (let i = 0; i < 4800; i++) sig[rate / 4 + i] = 0.5 * Math.sin((2 * Math.PI * 1000 * i) / rate);
  const ev = audioEvents(sig, rate);
  assert.equal(ev.length, 1);
  assert.ok(Math.abs(ev[0].onset_s - 0.25) < 0.01);
  assert.ok(Math.abs(ev[0].duration_ms - 100) <= 10);
  assert.ok(Math.abs(ev[0].centroid_hz - 1000) < 150);
  assert.ok(Math.abs(ev[0].peak_db + 6) < 0.5);
});
