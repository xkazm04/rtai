// What the launcher keeps of an engine that fell over (n45 crash-trace). Run: node --test tools/lib/crash_log.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { crashCode, crashDir, engineCrash, keepCrash, readCrashes, TAIL_LINES } from './crash_log.mjs';

const ARGS = ['--fixed-fps', '60', 'res://dev/n40_roam/card_probe.tscn', '--', '--seed=5', '--roam-take=chase'];
const OUT = ['[roam] kill: cop killed by claw at (3, 4), tick 640', '[card] card: now true tick 655, foe', 'CrashHandlerException: Program crashed with signal 11',
  ...Array.from({ length: 70 }, (_, i) => `[${i}] 7ff6e5fa803e (main+3e1803e) - no debug info in PE/COFF executable`), '-- END OF C++ BACKTRACE --', '================',
  'GDScript backtrace (most recent call first):', '    [0] put (res://features/vehicles/vehicle_cards.gd:117)', '    [1] draw (res://a.gd:3)', '-- END OF GDSCRIPT BACKTRACE --', ''].join('\n');
const inTemp = (fn) => { const dir = mkdtempSync(join(tmpdir(), 'gtai-test-crash-')); try { fn({ GTAI_CRASH_DIR: dir }, dir); } finally { rmSync(dir, { recursive: true, force: true }); } };

test('crashCode: an NTSTATUS or a signal is a crash, signed or not; an ordinary end, a run that never began and Ctrl-C are not', () => {
  assert.deepEqual(crashCode(3221225477), { code: '0xC0000005', kind: 'access violation' });
  assert.deepEqual(crashCode(-1073741819), { code: '0xC0000005', kind: 'access violation' });
  assert.deepEqual(crashCode(3221226505), { code: '0xC0000409', kind: 'stack buffer overrun' });
  assert.deepEqual(crashCode(139), { code: 'signal 11', kind: 'signal' });
  for (const s of [0, 1, 2, 3, -1, null, undefined, 127, 3221225786]) assert.equal(crashCode(s), null, String(s));
});

test('engineCrash: what we killed ourselves is no crash; the handler\'s words are one with any exit code', () => {
  assert.equal(engineCrash({ status: -1, timedOut: true, out: OUT }), null);
  assert.equal(engineCrash({ status: -1, stopped: 'SCRIPT ERROR', out: '' }), null);
  assert.equal(engineCrash({ status: 1, out: '1 failing' }), null);
  assert.equal(engineCrash({ status: 1, out: OUT }).kind, 'crash handler');
});

test('keepCrash: exit, scene, seed, tick, script line and the last lines in one place, the whole log beside it, one line said', () => inTemp((env) => {
  const said = [];
  const e = keepCrash({ status: 3221225477, out: OUT, durationMs: 18800 }, { env, args: ARGS, cwd: tmpdir(), headless: true, say: (l) => said.push(l) });
  const [kept] = readCrashes(env);
  assert.deepEqual(kept, JSON.parse(JSON.stringify(e)));
  assert.deepEqual([kept.exit, kept.scene, kept.seed, kept.tick, kept.sec, kept.headless], [3221225477, ARGS[2], 5, 655, 18.8, true]);
  assert.equal(kept.script, 'put (res://features/vehicles/vehicle_cards.gd:117)');
  assert.ok(kept.tail.length <= TAIL_LINES && kept.tail[0].startsWith('[roam] kill'), 'the addresses do not push the game\'s own lines out');
  assert.equal(readFileSync(kept.log, 'utf8'), OUT);
  assert.equal(said.length, 1);
  assert.match(said[0], /THE ENGINE CRASHED: 0xC0000005 access violation, res:\/\/dev\/n40_roam\/card_probe\.tscn, seed 5, tick 655, 18\.8 s, headless, in put/);
}));

test('keepCrash: a run that ended well leaves nothing; two crashes are two lines; a torn line hides no other', () => inTemp((env, dir) => {
  const quiet = { env, args: ['-s', 'res://a.gd'], cwd: tmpdir(), say: () => {} };
  assert.equal(keepCrash({ status: 0, out: 'ok' }, quiet), null);
  assert.equal(existsSync(join(dir, 'crashes.jsonl')), false);
  keepCrash({ status: 3221225477, out: '' }, quiet);
  writeFileSync(join(dir, 'crashes.jsonl'), '{"schema":"gtai.eng\n', { flag: 'a' });
  keepCrash({ status: 139, out: '' }, quiet);
  assert.deepEqual(readCrashes(env).map((e) => [e.scene, e.seed, e.tick]), [['res://a.gd', null, null], ['res://a.gd', null, null]]);
}));

test('keepCrash: a folder that cannot be made is said, not thrown; the default lies beside the run ledger', () => inTemp((env, dir) => {
  writeFileSync(join(dir, 'file'), '');
  const said = [];
  assert.equal(keepCrash({ status: 3221225477, out: '' }, { env: { GTAI_CRASH_DIR: join(dir, 'file', 'x') }, cwd: tmpdir(), say: (l) => said.push(l) }), null);
  assert.match(said[0], /exit 3221225477\) and its trace could not be kept/);
  assert.equal(crashDir({ GTAI_RUNS_DIR: join('a', 'runs') }), join('a', 'crashes'));
}));
