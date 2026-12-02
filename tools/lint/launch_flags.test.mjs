import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { flagReads, knownFlags, launchFlagsCheck, literalIssues, unknownReads } from '../style/launch_flags.mjs';
import { readRegistry } from '../flags/registry.mjs';

const ARGS = 'const KNOWN_FLAGS: PackedStringArray = [\n\t"--seed",\n\t# "--old" commented out\n\t"--feel",  # trailing "--note"\n]\n';

test('knownFlags reads the list literals and drops comments', () => {
  assert.deepEqual([...knownFlags(ARGS)].sort(), ['--feel', '--seed']);
  assert.equal(knownFlags('var x = 1\n'), null);
});

test('the real registry loads and holds the flags the game reads; launch_args.gd keeps no list', () => {
  const reg = readRegistry();
  assert.equal(reg.error, undefined);
  for (const f of ['--seed', '--replay', '--reduced-motion', '--save-cross']) assert.ok(reg.live.has(f), f);
  assert.equal(knownFlags(readFileSync(join(ROOT, 'project/boot/launch_args.gd'), 'utf8')), null);
});

test('flagReads: literals, a same-file const, both calls; comments and unresolved names skipped', () => {
  const src = [
    'const FLAG: String = "--impact-follow"',
    'var a: String = LaunchArgs.value("--seed")',
    'if LaunchArgs.has(FLAG):',
    '# LaunchArgs.value("--in-a-comment")',
    'var b: bool = LaunchArgs.has(OTHER)',
  ].join('\n');
  assert.deepEqual(flagReads(src), [
    { line: 2, call: 'value', flag: '--seed' },
    { line: 3, call: 'has', flag: '--impact-follow' },
  ]);
});

test('unknownReads names file:line of a read with no live row; tests are not judged', () => {
  const known = knownFlags(ARGS);
  const src = 'var on: bool = LaunchArgs.value("--impact-follow") != "off"\nvar s = LaunchArgs.value("--seed")\n';
  const issues = unknownReads([
    { path: 'project/features/combat/fx.gd', src },
    { path: 'project/tests/unit/test_x.gd', src },
  ], known);
  assert.equal(issues.length, 1);
  assert.match(issues[0], /^project\/features\/combat\/fx\.gd:1: LaunchArgs\.value\("--impact-follow"\) reads a flag with no live row in project\/data\/tables\/launch_flags\.json/);
});

test('launchFlagsCheck: red on a planted unknown read, green on the repo as it stands', () => {
  const planted = launchFlagsCheck(() => [{ path: 'project/dev/x.gd', src: 'LaunchArgs.has("--nope")' }]);
  assert.equal(planted.ok, false);
  assert.equal(planted.issues.length, 1);
  assert.deepEqual(launchFlagsCheck().issues, []);
});

test('launchFlagsCheck: a family row covers its members; an unreadable registry or a KNOWN_FLAGS const back in launch_args.gd fails', () => {
  const reg = { live: new Set(['--seed']), families: ['--art-'], rows: {}, retired: new Map() };
  const read = () => [{ path: 'project/features/a.gd', src: 'LaunchArgs.has("--art-rain")\nLaunchArgs.value("--seed")\nLaunchArgs.has("--art-")' }];
  assert.deepEqual([...new Set(launchFlagsCheck(read, reg).issues.map((i) => i.split(': ')[0]))], ['project/features/a.gd:3'], 'the bare prefix is no flag');
  const broken = launchFlagsCheck(read, { ...reg, error: 'project/data/tables/launch_flags.json: missing' });
  assert.deepEqual(broken.issues, ['project/data/tables/launch_flags.json: missing']);
});

test('literalIssues: a retired literal anywhere outside tests, a bad exact value in shipped code', () => {
  const reg = { rows: {
    pullback: { flag: '--pullback', status: 'retired', retired: '2026-12-01', before_commit: 'abc' },
    gore: { flag: '--gore', status: 'live', values: ['full', 'reduced'] },
  } };
  const issues = literalIssues([
    { path: 'project/features/a.gd', src: 'var x = args.has("--pullback=off")\nvar g = "--gore=redcued"\nvar ok = "--gore=full"  # "--gore=bad"\n' },
    { path: 'project/dev/b.gd', src: 'var y = "--pullback"\nvar g = "--gore=anything"\n' },
    { path: 'project/tests/unit/test_c.gd', src: 'LaunchArgs.parse(["--pullback=off", "--gore=x"])\n' },
  ], reg);
  assert.deepEqual(issues.map((i) => i.split(': ')[0]), ['project/features/a.gd:1', 'project/features/a.gd:2', 'project/dev/b.gd:1']);
  assert.match(issues[0], /retired 2026-12-01 \(before = abc\)/);
  assert.match(issues[1], /--gore takes full\|reduced/);
});

test('literalIssues: a flag literal in shipped code needs a row or a family; dev and tests are not judged', () => {
  const reg = { rows: { gore: { flag: '--gore', status: 'live' } }, live: new Set(['--gore']), families: ['--art-'], retired: new Map() };
  const issues = literalIssues([
    { path: 'project/features/a.gd', src: 'var a = "--gore"\nvar b = "--art-rain"\nvar c = "--nope=off"\n' },
    { path: 'project/dev/b.gd', src: 'var d = "--nope"\n' },
  ], reg);
  assert.deepEqual(issues.map((i) => i.split(': ')[0]), ['project/features/a.gd:3']);
});
