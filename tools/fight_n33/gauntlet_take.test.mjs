import test from 'node:test';
import assert from 'node:assert/strict';
import { parseArgs, godotArgs, cutArgs, mjpegConfig, aviTooBig } from './gauntlet_take.mjs';

test('parseArgs defaults and flags', () => {
  const o = parseArgs(['--out=a.mp4', '--game-flags=--pick-hold=0,--x=1', '--from=100', '--frames=500']);
  assert.deepEqual(o.gameFlags, ['--pick-hold=0', '--x=1']);
  assert.equal(o.seed, '1');
  assert.equal(o.from, 100);
});
test('parseArgs rejects bad input', () => {
  assert.throws(() => parseArgs([]), /--out/);
  assert.throws(() => parseArgs(['--out=a', '--frames=100', '--from=100']), /--from/);
});
test('godotArgs: scene flags after --, size on command line', () => {
  const a = godotArgs(parseArgs(['--out=a.mp4', '--game-flags=--pick-hold=0']), 'x.avi');
  assert.ok(a.includes('1920x1080'));
  assert.ok(a.indexOf('--pick-view') > a.indexOf('--'));
  assert.equal(a.at(-1), '--pick-hold=0');
});
test('cutArgs seeks from tick / 60', () => {
  const a = cutArgs(parseArgs(['--out=a.mp4', '--from=90']), 'x.avi');
  assert.equal(a[a.indexOf('-ss') + 1], '1.500');
});
test('mjpeg quality: parsed, validated, staged only, size gate', () => {
  assert.equal(parseArgs(['--out=a.mp4', '--mjpeg-quality=0.4']).mjpegQuality, 0.4);
  assert.equal(parseArgs(['--out=a.mp4']).mjpegQuality, undefined);
  assert.throws(() => parseArgs(['--out=a.mp4', '--mjpeg-quality=2']), /mjpeg-quality/);
  assert.match(mjpegConfig(0.4), /\[editor\]\s+movie_writer\/mjpeg_quality=0.4/);
  assert.equal(aviTooBig(1.8 * 1024 ** 3), false);
  assert.equal(aviTooBig(3.4 * 1024 ** 3), true);
});
test('cutArgs: a big AVI is read as a bare MJPEG stream and cut by frame number', () => {
  const a = cutArgs(parseArgs(['--out=a.mp4', '--from=90']), 'x.avi', true);
  assert.equal(a[a.indexOf('-f') + 1], 'mjpeg');
  assert.ok(a.some((x) => x.startsWith('select=gte(n\,90)')));
  assert.ok(!a.includes('-ss'));
});
