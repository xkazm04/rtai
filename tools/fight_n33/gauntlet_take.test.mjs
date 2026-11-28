import test from 'node:test';
import assert from 'node:assert/strict';
import { isAbsolute, resolve } from 'node:path';
import { parseArgs, godotArgs, cutArgs, absolutePaths, frameForTick, movieFormat, trackPath } from './gauntlet_take.mjs';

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
test('long takes use Theora beyond the short AVI range', () => {
  assert.equal(movieFormat(4000), 'avi');
  assert.equal(movieFormat(4001), 'ogv');
  const args = godotArgs(parseArgs(['--out=x', '--frames=7700']), 'long.ogv');
  assert.equal(args[args.indexOf('--write-movie') + 1], 'long.ogv');
});

test('whole takes need no draw callback unless the caller requests a track', () => {
  assert.equal(trackPath('take', 0), null);
  assert.equal(trackPath('take', 0, 'clock.csv'), resolve('clock.csv'));
  assert.equal(trackPath('take', 2), 'take_track.csv');
});

test('cut starts on the first rendered frame at the requested simulation tick', () => {
  const track = '0,1,x,y,0\r\n1,1,x,y,0\r\n2,2,x,y,0\r\n3,2,x,y,0\n';
  assert.equal(frameForTick(track, 0), 0);
  assert.equal(frameForTick(track, 2), 2);
  assert.throws(() => frameForTick(track, 3), /ended before/);
  assert.throws(() => frameForTick('', 1), /invalid/);
  const args = cutArgs(parseArgs(['--out=a.mp4', '--from=2']), 'a.ogv', 2);
  assert.equal(args[args.indexOf('-ss') + 1], '0.033333');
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
