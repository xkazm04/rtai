// The native DLL stamp, the build front door and the worktree sync (n39).
// Run: node --test tools/native/native.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { BIN, STAMP, dllName, freshLine, freshness, readStamp, staleNote, writeStamp } from './stamp.mjs';
import { CHECK_EXIT, main as build, parseArgs, waitForRoom } from './build.mjs';
import { main as sync, planOne } from './sync.mjs';

const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
const dlls = (root, text = 'dll') => { for (const t of ['template_debug', 'template_release']) write(root, `${BIN}/${dllName(t)}`, `${text}-${t}`); };

/** A real repo with native/, project/ and one commit; DLLs are git-ignored as in the game. */
function repo(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-test-native-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  git(root, 'init', '-q', '-b', 'main');
  git(root, 'config', 'user.email', 't@t'); git(root, 'config', 'user.name', 't'); git(root, 'config', 'commit.gpgsign', 'false');
  write(root, 'native/SConstruct', '# scons');
  write(root, 'native/godot-cpp/SConstruct', '# cpp');
  write(root, 'native/sim_core/src/flow.cpp', 'int a;');
  write(root, 'project/project.godot', '');
  write(root, '.gitignore', 'project/native/bin/\n');
  git(root, 'add', '.'); git(root, 'commit', '-q', '-m', 'base');
  return root;
}
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

test('freshness: missing, then stale by date without a stamp, then fresh after a stamped build', (t) => {
  const root = repo(t);
  assert.equal(freshness(root).state, 'missing');
  dlls(root);
  const old = new Date(Date.now() - 86400000 * 30);
  for (const x of ['template_debug', 'template_release']) utimesSync(join(root, BIN, dllName(x)), old, old);
  const stale = freshness(root);
  assert.equal(stale.state, 'stale');
  assert.match(stale.why, /no build stamp, and the DLL \(\d{4}-\d\d-\d\d\) is older than the last native\/ commit/);
  assert.match(freshLine(root, stale), /^native: STALE in .*; rebuild: node tools\/native\/build\.mjs$/);
  dlls(root, 'rebuilt');
  assert.equal(freshness(root).state, 'unstamped', 'a newer DLL with no stamp proves nothing either way');
  writeStamp(root);
  assert.equal(freshness(root).state, 'fresh');
  assert.equal(readStamp(root).targets.template_debug.bytes, 'rebuilt-template_debug'.length);
});

test('freshness: a native/ commit after the build, a swapped DLL and a dirty build are each stale', (t) => {
  const root = repo(t);
  dlls(root); writeStamp(root);
  write(root, 'native/sim_core/src/flow.cpp', 'int a; int b;');
  git(root, 'add', 'native'); git(root, 'commit', '-q', '-m', 'flow_stats grows');
  assert.match(freshness(root).why, /built from native\/ [0-9a-f]{8}, this tree's is [0-9a-f]{8}/);
  writeStamp(root);
  assert.equal(freshness(root).state, 'fresh');
  write(root, `${BIN}/${dllName('template_release')}`, 'copied from somewhere');
  assert.match(freshness(root).why, /template_release.*is not the file the stamp describes/);
  write(root, 'native/sim_core/src/flow.cpp', 'int uncommitted;');
  writeStamp(root);
  assert.match(freshness(root).why, /uncommitted changes/);
});

test('build --check maps each state to its exit code and prints one line', (t) => {
  const root = repo(t);
  const a = say();
  assert.equal(build(['--check', `--tree=${root}`], a), CHECK_EXIT.missing);
  assert.match(a.lines[0], /^native: MISSING in /);
  dlls(root); writeStamp(root);
  const b = say();
  assert.equal(build(['--check', `--tree=${root}`], b), 0);
  assert.equal(b.lines.length, 1);
  assert.equal(parseArgs(['--jobs=0']).error, 'native: bad argument --jobs=0');
  assert.equal(parseArgs(['--targets=template_debug,nope']).error, 'native: bad argument --targets=template_debug,nope');
});

test('build: fresh builds nothing; stale runs scons per target, stamps, and ends BUILT; --dry-run runs nothing', (t) => {
  const root = repo(t);
  const ran = [];
  const scons = (tree, target, jobs) => { ran.push(`${target} -j${jobs}`); write(tree, `${BIN}/${dllName(target)}`, `built-${target}`); return { status: 0, tail: '' }; };
  const room = () => ({ waitedS: 0, gaveUp: false });
  const dry = say();
  assert.equal(build([`--tree=${root}`, '--dry-run'], { ...dry, scons, room }), 0);
  assert.deepEqual(ran, []);
  assert.match(dry.lines.at(-1), /DRY RUN, nothing built/);
  assert.equal(existsSync(join(root, STAMP)), false);
  const log = say();
  assert.equal(build([`--tree=${root}`, '--jobs=3'], { ...log, scons, room }), 0);
  assert.deepEqual(ran, ['template_debug -j3', 'template_release -j3']);
  assert.match(log.lines.at(-1), /^native: BUILT template_debug, template_release from native\/ [0-9a-f]{8} in \d+ s; stamp /);
  const again = say();
  assert.equal(build([`--tree=${root}`], { ...again, scons, room }), 0);
  assert.equal(ran.length, 2, 'a fresh tree is not rebuilt');
  assert.match(again.lines[0], /FRESH.*nothing to build/);
});

test('build: a failed scons, a linker that cannot open the DLL, and a busy machine each end FAIL with exit 1 and no stamp', (t) => {
  const root = repo(t);
  const room = () => ({ waitedS: 0, gaveUp: false });
  const a = say();
  assert.equal(build([`--tree=${root}`], { ...a, room, scons: () => ({ status: 2, tail: 'LINK : fatal error LNK1104: cannot open file x.dll' }) }), 1);
  assert.match(a.lines.at(-1), /FAIL scons target=template_debug exit 2 \(a running Godot may hold the DLL/);
  const b = say();
  assert.equal(build([`--tree=${root}`, '--wait=1'], { ...b, room: () => ({ waitedS: 60, gaveUp: true }), scons: () => assert.fail('must not build') }), 1);
  assert.match(b.lines.at(-1), /FAIL the machine stayed over 70 %/);
  assert.equal(existsSync(join(root, STAMP)), false);
});

test('waitForRoom: goes at once with no status file, waits while cpu or ram is at the line, gives up at the limit', () => {
  assert.deepEqual(waitForRoom({ waitMin: 1, read: () => null, sleep: () => assert.fail('no wait') }), { waitedS: 0, gaveUp: false });
  const loads = [{ cpu: 80, ram: 40 }, { cpu: 50, ram: 71 }, { cpu: 50, ram: 40 }];
  let slept = 0;
  assert.deepEqual(waitForRoom({ waitMin: 5, read: () => loads.shift(), sleep: () => { slept++; }, pollMs: 1000 }), { waitedS: 2, gaveUp: false });
  assert.equal(slept, 2);
  assert.equal(waitForRoom({ waitMin: 1, read: () => ({ cpu: 99, ram: 10 }), sleep: () => {}, pollMs: 30000 }).gaveUp, true);
});

test('sync: copies DLLs and stamp into a worktree on the same native/, skips one on other code, and a second run is all ok', (t) => {
  const root = repo(t);
  const [same, other] = [`${root}-same`, `${root}-other`];
  t.after(() => { for (const d of [same, other]) rmSync(d, { recursive: true, force: true }); });
  git(root, 'worktree', 'add', '-q', '-b', 'lane-same', same);
  git(root, 'worktree', 'add', '-q', '-b', 'lane-other', other);
  write(other, 'native/sim_core/src/flow.cpp', 'int other;');
  git(other, 'add', 'native'); git(other, 'commit', '-q', '-m', 'other native');
  dlls(same, 'stale'); dlls(other, 'theirs');
  dlls(root, 'fresh'); writeStamp(root);
  const dry = say();
  assert.equal(sync([`--from=${root}`, '--dry-run'], dry), 0);
  assert.ok(dry.lines.some((l) => /would copy .*-same: its DLLs are other bytes/.test(l)), dry.lines.join('\n'));
  assert.equal(readFileSync(join(same, BIN, dllName('template_debug')), 'utf8'), 'stale-template_debug', 'a dry run writes nothing');
  const log = say();
  assert.equal(sync([`--from=${root}`], log), 0);
  assert.equal(readFileSync(join(same, BIN, dllName('template_debug')), 'utf8'), 'fresh-template_debug');
  assert.equal(freshness(same).state, 'fresh');
  assert.equal(readFileSync(join(other, BIN, dllName('template_debug')), 'utf8'), 'theirs-template_debug');
  assert.ok(log.lines.some((l) => /skip .*-other: its native\/ is other code/.test(l)));
  assert.match(log.lines.at(-1), /^sync: OK: 2 worktree\(s\): 1 copied, 0 already fresh, 1 skipped, 0 in use; native\//);
  const again = say();
  assert.equal(sync([`--from=${root}`], again), 0);
  assert.match(again.lines.at(-1), /0 copied, 1 already fresh/);
  assert.equal(planOne(root, same, readStamp(root)).action, 'ok');
});

test('sync: refuses a source that is not fresh; a target that cannot be written is IN USE, exit 1, and keeps its old stamp state', (t) => {
  const root = repo(t);
  const lane = `${root}-lane`;
  t.after(() => rmSync(lane, { recursive: true, force: true }));
  git(root, 'worktree', 'add', '-q', '-b', 'lane', lane);
  dlls(root);
  const no = say();
  assert.equal(sync([`--from=${root}`], no), 3);
  assert.match(no.lines[0], /refused: the source is not fresh/);
  writeStamp(root);
  dlls(lane, 'held');
  const busy = say();
  const copy = () => { throw Object.assign(new Error('busy'), { code: 'EBUSY' }); };
  assert.equal(sync([`--from=${root}`], { ...busy, copy }), 1);
  assert.ok(busy.lines.some((l) => /IN USE .*EBUSY/.test(l)));
  assert.match(busy.lines.at(-1), /^sync: FAIL: .* 1 in use/);
  assert.equal(readFileSync(join(lane, BIN, dllName('template_debug')), 'utf8'), 'held-template_debug');
  assert.equal(existsSync(join(lane, STAMP)), false);
  assert.equal(sync(['--nope'], say()), 2);
});

test('staleNote: null for fresh and unstamped DLLs, one line naming the rebuild for stale or missing ones', (t) => {
  const root = repo(t);
  assert.match(staleNote(root), /^the native DLLs are MISSING .*node tools\/native\/build\.mjs/);
  dlls(root);
  assert.equal(staleNote(root), null, 'unstamped and not older than native/: nothing is proven, nothing is said');
  writeStamp(root);
  assert.equal(staleNote(root), null);
  write(root, `${BIN}/${dllName('template_debug')}`, 'swapped');
  assert.match(staleNote(root), /^the native DLLs are STALE /);
});

test('a one-target build stamps that target only: the other DLL does not become fresh by being on disk, and keeps its record when it was', (t) => {
  const root = repo(t);
  dlls(root, 'old');
  const s1 = writeStamp(root, { targets: ['template_debug'] });
  assert.deepEqual(Object.keys(s1.targets), ['template_debug'], 'the release DLL on disk was not built now and has no earlier record');
  assert.equal(freshness(root, { targets: ['template_debug'] }).state, 'fresh');
  assert.match(freshness(root).why, /template_release.*is not the file the stamp describes/);
  writeStamp(root);
  write(root, `${BIN}/${dllName('template_debug')}`, 'rebuilt debug');
  const s2 = writeStamp(root, { targets: ['template_debug'] });
  assert.deepEqual(Object.keys(s2.targets).sort(), ['template_debug', 'template_release'], 'the release record of the same native/ is carried over');
  assert.equal(freshness(root).state, 'fresh');
  write(root, 'native/sim_core/src/flow.cpp', 'int changed;');
  git(root, 'add', 'native'); git(root, 'commit', '-q', '-m', 'native moves');
  const s3 = writeStamp(root, { targets: ['template_debug'] });
  assert.deepEqual(Object.keys(s3.targets), ['template_debug'], 'a record for another native/ is not carried over');
});
