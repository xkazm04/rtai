import assert from 'node:assert/strict';
import { after, test } from 'node:test';
import { mkdtempSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { differing, parseArgs, verdict } from './pixel_ab.mjs';

const root = mkdtempSync(join(tmpdir(), 'pixel-ab-'));
after(() => rmSync(root, { recursive: true, force: true }));

test('only frames that differ A/B and not A/A break identity', () => {
  assert.deepEqual(verdict([3, 7], [3, 7]), { identical: true, abOnly: [], aaFrames: 2, abFrames: 2 });
  assert.deepEqual(verdict([3], [3, 9]).abOnly, [9]);
});

test('byte-identical frames are equal without decoding; a missing frame differs', () => {
  const a = join(root, 'a');
  const b = join(root, 'b');
  mkdirSync(a);
  mkdirSync(b);
  writeFileSync(join(a, 'f0.png'), 'same');
  writeFileSync(join(b, 'f0.png'), 'same');
  writeFileSync(join(a, 'f1.png'), 'x');
  writeFileSync(join(b, 'f1.png'), 'y');
  writeFileSync(join(a, 'f2.png'), 'z');
  const decode = (f) => ({ width: 1, height: 1, channels: 3, data: f.endsWith('f1.png') && f.includes(`${join(root, 'a')}`) ? [0, 0, 0] : [9, 9, 9] });
  assert.deepEqual(differing(a, b, undefined, decode), [1, 2]);
});

test('arguments', () => {
  assert.equal(parseArgs(['--scene=street', '--a=--warm-kills=off', '--b=--warm-kills=on']).frames, 1200);
  assert.throws(() => parseArgs(['--scene=moon', '--b=x']), /unknown scene/);
  assert.throws(() => parseArgs(['--a=x', '--b=x']), /same arm/);
});
