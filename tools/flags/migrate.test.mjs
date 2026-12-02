import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { withoutGitEnv } from '../lint/lint.mjs';
import { blockEntries, docStart, entryValues, findBlock, laneOf, migrate, pruneBlock, toConst } from './migrate.mjs';
import { TABLE_REL, isKnown, readRegistry } from './registry.mjs';

const LAUNCH = `extends Node
## User args after \`--\`.

const KNOWN_FLAGS: PackedStringArray = [
\t"--seed",
\t"--gore",
\t# n7-melee: --pullback=off cocks every timed strike back (the before)
\t"--pullback",
\t"--riot-tell",  # n35 coverage V1: =off hands the swing to the cut parts (before)
\t"--vault",  # lane move n19: force low-obstacle vaults on
]
var _values: Dictionary[String, String] = {}
`;
const REPLAY = `class_name ReplayLog
extends RefCounted
## A recorded run.

const SCHEMA: String = "gtai.replay/1"
## Optional flags field.
const SIM_FLAGS: PackedStringArray = [
\t"--vault",
]
var x: int = 0
`;
const GAUNTLET = `extends Node

const KNOWN_FLAGS: PackedStringArray = [
\t"--seed",
\t"--waves",
\t"--riot-tell",  # n35 coverage V1
]
const HOLD: int = -1
## flags that take exactly off|on.
const ON_OFF: PackedStringArray = [
\t"--riot-tell",
]


static func invalid_flag() -> void:
\tmatch flag:
\t\t"--gore":
\t\t\tvalid = s in ["full", "reduced"]
\t\t"--bot":
\t\t\tvalid = s in ["novice"]
`;
const USER = 'func a() -> void:\n\tfor f: String in LaunchArgs.KNOWN_FLAGS:\n\t\tprint(ReplayLog.SIM_FLAGS.has(f))\n';

function tree(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-flags-migrate-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const put = (p, s) => {
    mkdirSync(dirname(join(root, p)), { recursive: true });
    writeFileSync(join(root, p), s, 'utf8');
  };
  put('project/boot/launch_args.gd', LAUNCH);
  put('project/core/replay/replay_log.gd', REPLAY);
  put('project/dev/gauntlet/gauntlet.gd', GAUNTLET);
  put('project/dev/survival/survival.gd', 'const KNOWN_FLAGS: PackedStringArray = ["--seed", "--pick", "--gore"]\n');
  put('project/boot/prologue/prologue_game.gd', 'class_name PrologueGame\n\nconst KNOWN_FLAGS: PackedStringArray = [\n\t"--seed",\n]\n');
  put('project/tests/unit/test_x.gd', USER);
  const git = (...a) => execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', env: withoutGitEnv() });
  git('init', '-q');
  git('-c', 'user.email=t@t', '-c', 'user.name=t', 'add', '.');
  git('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'before');
  return { root, put, git, read: (p) => readFileSync(join(root, p), 'utf8') };
}

test('block parsing: entries with their comments, lane tags, entry values, doc lines', () => {
  const b = findBlock(LAUNCH, 'KNOWN_FLAGS');
  const e = blockEntries(b.body);
  assert.deepEqual(e.map((x) => x.flag), ['--seed', '--gore', '--pullback', '--riot-tell', '--vault']);
  assert.equal(e[2].note, 'n7-melee: --pullback=off cocks every timed strike back (the before)');
  assert.deepEqual([laneOf(e[2].note), laneOf(e[3].note), laneOf(e[4].note), laneOf('view lab: x')], ['n7-melee', 'n35-coverage', 'n19-move', null]);
  assert.deepEqual(entryValues(GAUNTLET), { '--riot-tell': ['off', 'on'], '--gore': ['full', 'reduced'] }, '--bot stays the entry\'s');
  assert.equal(docStart(LAUNCH, b.start), b.start, 'the script doc under extends stays');
  assert.ok(!pruneBlock(GAUNTLET, 'ON_OFF', () => true, true).includes('off|on'), 'a const doc line goes with its block');
  assert.equal(pruneBlock('const K: PackedStringArray = ["--a", "--b"]\n', 'K', (f) => f === '--a'), 'const K: PackedStringArray = ["--b"]\n');
});

test('migrate: rows, sim and values, lists gone, call sites rewritten, entry copies dropped; idempotent', (t) => {
  const { root, read } = tree(t);
  const first = migrate({ root, today: '2026-12-02' });
  assert.deepEqual(first.added, ['--seed', '--gore', '--pullback', '--riot-tell', '--vault']);
  const reg = readRegistry(join(root, 'project'));
  assert.equal(reg.error, undefined);
  assert.deepEqual(reg.rows.vault, { added: '2026-12-02', area: 'unclassified', flag: '--vault', kind: 'unclassified', lane: 'n19-move', note: 'lane move n19: force low-obstacle vaults on', sim: true, status: 'live' });
  assert.deepEqual(reg.rows.riot_tell.values, ['off', 'on']);
  assert.deepEqual(reg.rows.gore.values, ['full', 'reduced']);
  assert.equal(findBlock(read('project/boot/launch_args.gd'), 'KNOWN_FLAGS'), null);
  assert.match(read('project/boot/launch_args.gd'), /^extends Node\n## User args/);
  assert.equal(findBlock(read('project/core/replay/replay_log.gd'), 'SIM_FLAGS'), null);
  assert.ok(!read('project/core/replay/replay_log.gd').includes('Optional flags field'));
  assert.ok(!read('project/dev/gauntlet/gauntlet.gd').includes('ON_OFF'));
  assert.deepEqual(blockEntries(findBlock(read('project/dev/gauntlet/gauntlet.gd'), 'KNOWN_FLAGS').body).map((e) => e.flag), ['--seed', '--waves'], "--seed takes the entry's values");
  assert.match(read('project/dev/survival/survival.gd'), /^const KNOWN_FLAGS: PackedStringArray = \["--seed", "--pick"\]$/m);
  assert.equal(findBlock(read('project/boot/prologue/prologue_game.gd'), 'KNOWN_FLAGS').body, '\n\t"--seed",\n', 'the entry-valued --seed stays');
  assert.equal(read('project/tests/unit/test_x.gd'), 'func a() -> void:\n\tfor f: String in LaunchArgs.known():\n\t\tprint(FlagRegistry.shared().sim_flags().has(f))\n');
  const table = read(TABLE_REL);
  assert.deepEqual(migrate({ root, today: '2026-12-09' }).changed, [], 'a second run changes nothing');
  assert.equal(read(TABLE_REL), table);
  assert.deepEqual(migrate({ root, dry: true }).changed, []);
});

test('--adopt: a flag a lane added to the old list becomes a row although the merge kept the new file', (t) => {
  const { root, put, git } = tree(t);
  git('checkout', '-q', '-b', 'lane');
  put('project/boot/launch_args.gd', LAUNCH.replace('\t"--seed",\n', '\t"--seed",\n\t"--car-combat",  # n40 cars: =off no car fights (before)\n'));
  put('project/core/replay/replay_log.gd', REPLAY.replace('\t"--vault",\n', '\t"--car-combat",\n\t"--vault",\n'));
  git('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-qam', 'lane adds a flag');
  git('checkout', '-q', '-');
  migrate({ root, today: '2026-12-02' });
  const plain = migrate({ root, dry: true });
  assert.deepEqual(plain.added, [], 'without --adopt the lane ref is not read');
  const adopted = migrate({ root, refs: ['lane'], today: '2026-12-03' });
  assert.deepEqual(adopted.added, ['--car-combat']);
  const row = readRegistry(join(root, 'project')).rows.car_combat;
  assert.equal(row.sim, true);
  assert.equal(row.lane, 'n40-cars');
  assert.deepEqual(migrate({ root, refs: ['lane'] }).changed, [], '--adopt is idempotent too');
});

test('a leftover KNOWN_FLAGS line in a merged tree is moved into a row and the const removed again', (t) => {
  const { root, put, read } = tree(t);
  migrate({ root, today: '2026-12-02' });
  put('project/boot/launch_args.gd', `extends Node\n\nconst KNOWN_FLAGS: PackedStringArray = [\n\t"--foe-close",  # n40 ai\n]\n${read('project/boot/launch_args.gd').slice('extends Node\n'.length)}`);
  const r = migrate({ root, today: '2026-12-03' });
  assert.deepEqual(r.added, ['--foe-close']);
  assert.equal(findBlock(read('project/boot/launch_args.gd'), 'KNOWN_FLAGS'), null);
});

test('--to-const regenerates a sorted list of the live rows; the registry reader knows families', () => {
  const table = { flags: { b: { flag: '--b', status: 'live' }, a: { flag: '--a', status: 'live' }, c: { flag: '--c', status: 'retired' }, art: { flag: '--art-', family: true, status: 'live' } } };
  assert.equal(toConst(table), 'const KNOWN_FLAGS: PackedStringArray = [\n\t"--a",\n\t"--b",\n]\n');
  const reg = { live: new Set(['--a']), families: ['--art-'] };
  assert.deepEqual(['--a', '--art-rain', '--art-', '--c'].map((f) => isKnown(reg, f)), [true, true, false, false]);
  assert.match(readRegistry(join(tmpdir(), 'gtai-no-project')).error, /missing/);
});

test('call sites are rewritten in code, never inside a comment', async () => {
  const { rewriteCalls } = await import('./migrate.mjs');
  assert.equal(rewriteCalls('for f in LaunchArgs.KNOWN_FLAGS:  # LaunchArgs.KNOWN_FLAGS\n## ReplayLog.SIM_FLAGS (24)\n'),
    'for f in LaunchArgs.known():  # LaunchArgs.KNOWN_FLAGS\n## ReplayLog.SIM_FLAGS (24)\n');
});
