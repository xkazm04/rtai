// The cheap standard take (n39 round 2): arguments, the launch line and its environment, the encode line, and
// the command with an injected Godot and ffmpeg (what it keeps, what it deletes, what it refuses).
// Run: node --test tools/film/take.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { encodeArgs, launch, main, parseArgv } from './take.mjs';

const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

test('parseArgv: the scene, the window in frames or seconds, the unit, and the game flags after --', () => {
  const p = parseArgv(['gauntlet', '--out=a.mp4', '--unit=tick', '--from=4909', '--seconds=25', '--res=960x540', '--', '--bot=average', '--waves=8']);
  assert.deepEqual([p.entry, p.o.unit, p.o.from, p.o.frames, p.o.res, p.game], ['gauntlet', 'tick', 4909, 1500, '960x540', ['--bot=average', '--waves=8']]);
  assert.equal(parseArgv(['gauntlet', '--out=a.mp4']).o.frames, 1200, '20 s when nothing is said');
  assert.equal(parseArgv(['gauntlet', '--out=a.mp4', '--frames=90']).o.frames, 90);
  for (const bad of [['--out=a.mp4'], ['gauntlet'], ['gauntlet', '--out=a.avi'], ['gauntlet', '--out=a.mp4', '--unit=wave'], ['gauntlet', '--out=a.mp4', '--res=720p'],
    ['gauntlet', '--out=a.mp4', '--seconds=2', '--frames=9'], ['gauntlet', '--out=a.mp4', '--frames=0'], ['gauntlet', '--out=a.mp4', '--from=x'], ['gauntlet', '--out=a.mp4', '--movie']]) {
    assert.ok(parseArgv(bad).error, bad.join(' '));
  }
});

test('launch: the wrapper scene, no Movie Maker, vsync off, the window in the environment; the game flags pass through', () => {
  const { o } = parseArgv(['gauntlet', '--out=a.mp4', '--unit=tick', '--from=300', '--frames=120', '--settle=10']);
  const l = launch('res://dev/gauntlet/gauntlet.tscn', o, ['--bot=average'], 'C:\\t\\frames');
  assert.deepEqual(l.args, ['--position', '0,1440', '--resolution', '1280x720', '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy', 'res://dev/frames/take.tscn', '--', '--bot=average']);
  assert.equal(l.args.includes('--write-movie'), false);
  assert.deepEqual(l.env, { GTAI_TAKE_SCENE: 'res://dev/gauntlet/gauntlet.tscn', GTAI_TAKE_OUT: 'C:/t/frames', GTAI_TAKE_FROM: '300', GTAI_TAKE_COUNT: '120', GTAI_TAKE_UNIT: 'tick', GTAI_TAKE_SETTLE: '10' });
  assert.equal(launch('res://a.tscn', o, [], 'f').args.at(-1), 'res://dev/frames/take.tscn', 'no flags: no --');
  const e = encodeArgs('C:/t/frames', 'out.mp4', 18);
  assert.deepEqual([e[e.indexOf('-framerate') + 1], e[e.indexOf('-crf') + 1], e.at(-1)], ['60', '18', 'out.mp4']);
  assert.ok(e[e.indexOf('-i') + 1].endsWith('f%06d.jpg'));
});

/** A Godot that keeps `kept` frames into GTAI_TAKE_OUT and writes take.json, like dev/frames/take.gd. */
function fakeGodot(kept, { out = 'Godot Engine\n', status = 0, seen = [] } = {}) {
  return async (args, opts) => {
    seen.push({ args, opts });
    const dir = opts.env.GTAI_TAKE_OUT;
    mkdirSync(dir, { recursive: true });
    for (let i = 0; i < kept; i++) writeFileSync(join(dir, `f${String(i).padStart(6, '0')}.jpg`), 'j');
    writeFileSync(join(dir, 'take.json'), JSON.stringify({ frames: kept, unit: opts.env.GTAI_TAKE_UNIT, first: 300, last: 300 + kept - 1, run_frames: 300 + kept, width: 1280, height: 720, preroll_ms: 2400, total_ms: 9000 }));
    return { status, out, timedOut: false, stopped: null, durationMs: 9000 };
  };
}

test('the command: one windowed Godot on the wrapper, ffmpeg over the kept frames, the frames gone, one verdict line', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-take-'));
  t.after(() => { rmSync(dir, { recursive: true, force: true }); rmSync(join(ROOT, 'build', 'film', 'take-424242'), { recursive: true, force: true }); });
  const seen = [];
  const encoded = [];
  const log = say();
  const file = join(dir, 'clip.mp4');
  const code = await main(['gauntlet', `--out=${file}`, '--from=300', '--frames=5', '--', '--bot=average', '--waves=2'],
    { ...log, runner: fakeGodot(5, { seen }), encode: (args) => { encoded.push(args); writeFileSync(args.at(-1), 'mp4'); }, pid: 424242 });
  assert.equal(code, 0, log.lines.join('\n'));
  assert.equal(seen.length, 1);
  assert.deepEqual([seen[0].opts.headless, seen[0].opts.cwd, seen[0].opts.env.GTAI_TAKE_SCENE, seen[0].opts.env.GTAI_TAKE_COUNT], [false, ROOT, 'res://dev/gauntlet/gauntlet.tscn', '5']);
  assert.deepEqual(seen[0].args.slice(-3), ['--', '--bot=average', '--waves=2']);
  assert.equal(encoded.length, 1);
  assert.equal(existsSync(join(ROOT, 'build', 'film', 'take-424242')), false, 'the frames are deleted in the same step');
  assert.match(log.lines.at(-1), /^take: OK: 5 frame\(s\), frame 300 to 304, 1280x720, in \d+\.\d s \(pre-roll 2\.4 s, the run 9\.0 s, encode \d+\.\d s\); .*clip\.mp4 0\.0 MB$/);
});

test('the command: a scene that ends early is a shorter take and says so; no frame at all, or a script error, is a FAIL', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-take-'));
  t.after(() => { rmSync(dir, { recursive: true, force: true }); rmSync(join(ROOT, 'build', 'film', 'take-424243'), { recursive: true, force: true }); });
  const encode = (args) => writeFileSync(args.at(-1), 'mp4');
  const short = say();
  assert.equal(await main(['gauntlet', `--out=${join(dir, 'a.mp4')}`, '--frames=50'], { ...short, runner: fakeGodot(7), encode, pid: 424243 }), 0);
  assert.match(short.lines.at(-1), /^take: OK: 7 frame\(s\) \(asked for 50: the scene ended first\), /);
  const none = say();
  assert.equal(await main(['gauntlet', `--out=${join(dir, 'b.mp4')}`, '--unit=tick', '--from=99999'], { ...none, runner: fakeGodot(0), encode, pid: 424243 }), 1);
  assert.match(none.lines.at(-1), /^take: FAIL: no frame was kept \(exit 0, 9\.0 s; the run drew 300 frame\(s\)\): the scene ended before tick 99999, or never reached it within --timeout=900$/);
  assert.equal(existsSync(join(dir, 'b.mp4')), false);
  const broken = say();
  assert.equal(await main(['gauntlet', `--out=${join(dir, 'c.mp4')}`], { ...broken, runner: fakeGodot(3, { out: 'SCRIPT ERROR: Invalid call. Nonexistent function \'x\'.\n   at: f (res://a.gd:1)\n' }), encode, pid: 424243 }), 1);
  assert.match(broken.lines.at(-1), /^take: FAIL: 1 script error line\(s\): SCRIPT ERROR: Invalid call/);
  assert.equal(existsSync(join(ROOT, 'build', 'film', 'take-424243')), false, 'a failed take leaves no frames either');
});

test('the command: a flag the scene does not take, an -s script, an unknown entry and a dry run launch nothing', async () => {
  const none = async () => { throw new Error('launched'); };
  const typo = say();
  assert.equal(await main(['gauntlet', '--out=a.mp4', '--', '--bott=average'], { ...typo, runner: none }), 2);
  assert.match(typo.lines[0], /^take: res:\/\/dev\/gauntlet\/gauntlet\.tscn does not take --bott=average \(did you mean --bot\?\)$/);
  assert.equal(await main(['res://dev/frames/quest1_clip.gd', '--out=a.mp4'], { ...say(), runner: none }), 2);
  assert.equal(await main(['no_such_entry_xyz', '--out=a.mp4'], { ...say(), runner: none }), 2);
  assert.equal(await main(['gauntlet'], { ...say(), runner: none }), 2);
  const dry = say();
  assert.equal(await main(['gauntlet', '--out=a.mp4', '--dry-run', '--unit=tick', '--from=4909', '--seconds=25'], { ...dry, runner: none }), 0);
  assert.match(dry.lines[1], /^take: 1500 frame\(s\) from tick 4909 of res:\/\/dev\/gauntlet\/gauntlet\.tscn at 1280x720; /);
  assert.equal(dry.lines.at(-1), 'take: dry run, nothing launched');
});
