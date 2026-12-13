import assert from 'node:assert/strict';
import test from 'node:test';
import { encodeArgs, parse, takeArgs } from './foe_lab_take.mjs';

const OUT = process.platform === 'win32' ? 'C:/masters/n39' : '/masters/n39';

test('parse: the take options before --, the lab flags after it', () => {
  const a = parse(['--out=' + OUT, '--name=pouncer_dodge', '--seconds=12', '--', '--lab=pouncer', '--answer=dodge']);
  assert.deepEqual([a.name, a.seconds, a.ppm, a.keep], ['pouncer_dodge', 12, '64', false]);
  assert.deepEqual(a.lab, ['--lab=pouncer', '--answer=dodge']);
});

test('parse refuses a relative out, a bad name, a long take and the flags the take owns', () => {
  assert.throws(() => parse(['--out=masters', '--name=a']));
  assert.throws(() => parse(['--out=' + OUT, '--name=Bad Name']));
  assert.throws(() => parse(['--out=' + OUT, '--name=a', '--seconds=90']));
  assert.throws(() => parse(['--out=' + OUT, '--name=a', '--ppm=40']));
  assert.throws(() => parse(['--out=' + OUT, '--name=a', '--', '--frames-out=x']));
  assert.throws(() => parse(['--out=' + OUT, '--name=a', '--', '--lab-s=3']));
});

test('takeArgs: the second screen, a fixed 60 Hz step, engine flags before the scene and lab flags after --', () => {
  const a = parse(['--out=' + OUT, '--name=a', '--seconds=10', '--ppm=48', '--', '--lab=winch']);
  const args = takeArgs(a, 'C:\\tmp\\frames');
  const dash = args.indexOf('--');
  assert.equal(args[dash - 1], 'res://dev/n39_foes/foe_lab.tscn');
  assert.deepEqual(args.slice(args.indexOf('--position'), args.indexOf('--position') + 2), ['--position', '0,1440']);
  assert.deepEqual(args.slice(args.indexOf('--quit-after'), args.indexOf('--quit-after') + 2), ['--quit-after', '1500']);
  assert.deepEqual(args.slice(dash + 1), ['--lab=winch', '--pick-view', '--lab-s=10', '--zoom-ppm=48', '--frames-out=C:/tmp/frames']);
});

test('encodeArgs: 720p, 60 fps, into <out>/<name>.mp4', () => {
  const a = parse(['--out=' + OUT, '--name=mixed', '--', '--lab=mixed']);
  const args = encodeArgs(a, 'frames');
  assert.ok(args.includes('scale=1280:720'));
  assert.match(args.at(-1), /mixed\.mp4$/);
});

test('--audio: the engine writes a movie with the Dummy driver, and the mp4 is cut from it with its sound', () => {
  const a = parse(['--out=' + OUT, '--name=tells', '--audio', '--', '--lab=snapper']);
  assert.equal(a.audio, true);
  const args = takeArgs(a, 'frames');
  assert.deepEqual(args.slice(args.indexOf('--audio-driver'), args.indexOf('--audio-driver') + 2), ['--audio-driver', 'Dummy']);
  assert.ok(args.indexOf('--write-movie') < args.indexOf('--'), 'an engine flag');
  const enc = encodeArgs(a, 'frames');
  assert.match(enc[enc.indexOf('-i') + 1], /take\.avi$/);
  assert.deepEqual(enc.slice(enc.indexOf('-c:a'), enc.indexOf('-c:a') + 2), ['-c:a', 'aac']);
  assert.equal(parse(['--out=' + OUT, '--name=a']).audio, false);
});
