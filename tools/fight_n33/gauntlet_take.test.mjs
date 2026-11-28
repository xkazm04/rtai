import test from 'node:test';
import assert from 'node:assert/strict';
import { isAbsolute } from 'node:path';
import { parseArgs, godotArgs, cutArgs, absolutePaths } from './gauntlet_take.mjs';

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
test('parseArgs reads --gun', () => {
  assert.equal(parseArgs(['--out=a.mp4', '--gun=pistol']).gun, 'pistol');
  assert.equal(parseArgs(['--out=a.mp4']).gun, '');
});
test('absolutePaths makes scratch and out absolute (Godot runs in the stage dir)', () => {
  const o = parseArgs(['--out=rel/a.mp4', '--scratch=rel/s']);
  const scratch = absolutePaths(o, process.cwd());
  assert.ok(isAbsolute(scratch));
  assert.ok(isAbsolute(o.out));
});
