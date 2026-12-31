// The release-look tool's pure parts (n45 release-look). Run: node --test tools/export/look.test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import { featuresOf, override, parseArgv, summary } from './look.mjs';

test('one build and a folder are asked for; keys, pictures, the drive and the take are read', () => {
  const { o, game } = parseArgv(['--exe=a.exe', '--out=x', '--keys=2000:5,9000:S:800', '--shots=10,20', '--drive=5-9', '--maxfps=60', '--', '--seed=3']);
  assert.deepEqual([o.keys, o.shots, o.drive, o.maxfps, game], [[[2000, '5', 120], [9000, 'S', 800]], [10, 20], [5, 9], 60, ['--seed=3']]);
  assert.deepEqual(parseArgv(['--editor', '--out=x', '--scene=res://a.tscn', '--take=600+60']).o.take, [600, 60]);
  for (const bad of [['--out=x'], ['--exe=a', '--editor', '--out=x'], ['--editor'], ['--editor', '--out=x', '--take=1+1'], ['--editor', '--out=x', '--keys=abc'], ['--editor', '--out=x', '--sceen=a']]) {
    assert.match(parseArgv(bad).error, /^look: /, bad.join(' '));
  }
});

test('the override names the scene for every feature with a main scene of its own, and the probe', () => {
  assert.deepEqual(featuresOf('run/main_scene="res://a"\nrun/main_scene.test="res://b"\nrun/main_scene.slice="res://c"\n'), ['test', 'slice']);
  const text = override('res://x.tscn', ['test'], 'C:/p.gd');
  assert.match(text, /\[application\][\s\S]*run\/main_scene="res:\/\/x\.tscn"\nrun\/main_scene\.test="res:\/\/x\.tscn"[\s\S]*\[autoload\][\s\S]*LookProbe="\*C:\/p\.gd"/);
  assert.doesNotMatch(override('', ['test'], 'C:/p.gd'), /main_scene/, 'no scene asked: the build opens its own');
});

test('the summary: seconds from the start of the process, the slow frames, each fault once with its count', () => {
  const s = summary({ marks: [{ what: 'first frame drawn', unix: 101.5 }], frames_ms: [16, 17, 16, 40], steps: [-1, 1, 0, 2] }, 'hello\nERROR: x\nERROR: x\n[WARN] y\n', 100000);
  assert.deepEqual(s, { marks: [{ what: 'first frame drawn', s: 1.5 }], frames: 4, p50: 17, p99: 40, worst: 40, over25: 1, again: 1, leftOut: 1, faults: ['2 x ERROR: x', '1 x [WARN] y'] });
  assert.equal(summary(null, '', 0).frames, 0, 'a run that wrote nothing');
});
