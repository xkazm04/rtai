// The night commands (n39): setup, status, merge, clean, on real throwaway repos.
// Run: node --test tools/night/night.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { ago, defaultOrder, dirtyLanes, nightTrees, parseFlags, porcelainPath, reportOf, table, worktrees } from './lib.mjs';
import { main as night } from './night.mjs';
import { conflictsOf, sinceMs, main as status } from './status.mjs';
import { main as setup, plan } from './setup.mjs';
import { main as merge, warmLintCache } from './merge.mjs';
import { main as clean, rawCaptures } from './clean.mjs';
import { main as rehearse } from './rehearse.mjs';
import { main as collect, mastersOf } from './collect.mjs';

const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
const commit = (root, rel, text, msg) => { write(root, rel, text); git(root, 'add', rel); git(root, 'commit', '-q', '-m', msg); };
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

/** {dir, main}: a repo on `main` with one commit, inside a folder the test removes. Worktrees go beside it. */
function repo(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-night-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const main = join(dir, 'gtai');
  mkdirSync(main);
  git(main, 'init', '-q', '-b', 'main');
  git(main, 'config', 'user.email', 't@t'); git(main, 'config', 'user.name', 't'); git(main, 'config', 'commit.gpgsign', 'false');
  write(main, '.gitignore', '/build/\n');
  write(main, 'project/project.godot', '');
  write(main, 'native/SConstruct', '');
  git(main, 'add', '.'); git(main, 'commit', '-q', '-m', 'base');
  return { dir, main };
}
const lane = (r, night_, name, from = 'main') => { const path = join(r.dir, `${night_}-${name}`); git(r.main, 'worktree', 'add', '-q', '-b', `${night_}-${name}`, path, from); return path; };

test('lib: flags, table, ago, and a night\'s lanes and integration worktree by branch name', (t) => {
  const r = repo(t);
  const a = lane(r, 'n1', 'gfx');
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n1', join(r.dir, 'n1-int'));
  git(r.main, 'worktree', 'add', '-q', '-b', 'n1-squad', join(r.dir, 'old-krump'));
  assert.equal(worktrees(r.main)[0].main, true);
  const trees = nightTrees(r.main, 'n1');
  assert.deepEqual(trees.lanes.map((w) => w.lane), ['gfx', 'squad'], 'a re-pointed worktree is found by its branch, not its folder');
  assert.equal(trees.int.branch, 'int-n1');
  assert.equal(nightTrees(r.main, 'n2').lanes.length, 0);
  assert.deepEqual(parseFlags(['--night=n1', '--json'], { night: 'value', json: 'switch' }, 'x'), { flags: { night: 'n1', json: true } });
  assert.equal(parseFlags(['--json=1'], { json: 'switch' }, 'x').error, 'x: bad argument --json=1');
  assert.equal(parseFlags(['--night'], { night: 'value' }, 'x').error, 'x: bad argument --night');
  assert.deepEqual(table(['a', 'bb'], [['ccc', 'd']]), ['a    bb', 'ccc  d']);
  assert.deepEqual([ago(0), ago(89 * 60000), ago(150 * 60000), ago(3 * 86400000)], ['0 min', '89 min', '2.5 h', '3 d']);
  assert.equal(reportOf(a, 'n1-gfx'), null);
  write(a, 'docs/night/2026-12-12/n1-gfx/REPORT.md', 'r');
  assert.match(reportOf(a, 'n1-gfx'), /REPORT\.md$/);
});

test('lib: a worktree on a lane\'s side branch stands for the lane (its branch, not the side one); beside the lane\'s own tree it is nothing', (t) => {
  const r = repo(t);
  const impact = lane(r, 'n5', 'impact');
  lane(r, 'n5', 'gfx');
  commit(impact, 'i.gd', 'i', 'n5(impact): hit');
  git(impact, 'checkout', '-q', '-b', 'n5-impact-mergecheck');
  git(impact, 'merge', '-q', '--no-ff', '-m', 'scratch', 'n5-gfx');
  const trees = nightTrees(r.main, 'n5');
  assert.deepEqual(trees.lanes.map((w) => [w.lane, w.branch, w.side ?? null]), [['gfx', 'n5-gfx', null], ['impact', 'n5-impact', 'n5-impact-mergecheck']]);
  assert.deepEqual(defaultOrder(trees), ['n5-gfx', 'n5-impact'], 'the merge takes the lane\'s branch, never the scratch merge');
  const log = say();
  assert.equal(status(['--night=n5', '--json', '--since=00:00'], { ...log, here: r.main, runs: [], fresh: () => ({ state: 'fresh' }) }), 0);
  const row = JSON.parse(log.lines.join('\n')).lanes.find((l) => l.lane === 'impact');
  assert.deepEqual([row.side, row.ahead, row.subject, row.finished], ['n5-impact-mergecheck', 1, 'n5(impact): hit', false]);
  git(r.main, 'worktree', 'add', '-q', join(r.dir, 'n5-impact-2'), 'n5-impact');
  assert.deepEqual(nightTrees(r.main, 'n5').lanes.map((w) => [w.lane, w.path.endsWith('n5-impact-2') || w.lane === 'gfx']), [['gfx', true], ['impact', true]]);
});

test('status: one row per lane with commits ahead, dirty files and the report state; a merged lane reads 0 ahead', (t) => {
  const r = repo(t);
  const [gfx, foes] = [lane(r, 'n1', 'gfx'), lane(r, 'n1', 'foes')];
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n1', join(r.dir, 'n1-int'));
  commit(gfx, 'a.gd', 'a', 'n1(gfx): light');
  commit(gfx, 'docs/night/2026-12-12/n1-gfx/REPORT.md', 'done', 'n1(gfx): report');
  write(foes, 'b.gd', 'b');
  write(foes, 'docs/night/2026-12-12/n1-foes/REPORT.md', 'wip');
  const deps = { here: r.main, runs: [{ worktree: foes, pid: 1 }], fresh: () => ({ state: 'stale' }) };
  const log = say();
  assert.equal(status(['--night=n1', '--json'], { ...log, ...deps }), 0);
  const rows = Object.fromEntries(JSON.parse(log.lines.join('\n')).lanes.map((l) => [l.lane, l]));
  assert.deepEqual([rows.gfx.ahead, rows.gfx.dirty, rows.gfx.report, rows.gfx.subject], [2, 0, 'yes', 'n1(gfx): report']);
  assert.deepEqual([rows.foes.ahead, rows.foes.dirty > 0, rows.foes.report, rows.foes.runs], [0, true, 'uncommitted', 1]);
  assert.equal(rows['(int)'].branch, 'int-n1');
  git(join(r.dir, 'n1-int'), 'merge', '-q', '--no-ff', '-m', 'merge gfx', 'n1-gfx');
  const text = say();
  assert.equal(status(['--night=n1'], { ...text, ...deps }), 0);
  assert.match(text.lines[0], /^lane +branch +ahead +behind +last commit +dirty +report +native +runs +conflicts with +subject$/);
  assert.match(text.lines.find((l) => l.startsWith('gfx')), /^gfx +n1-gfx +0 +1 /, 'merged into int: nothing ahead of it');
  assert.match(text.lines.at(-1), /^status: n1: 2 lane\(s\), 0 with commits \(0 ahead of int-n1\), 1 dirty, 1 report\(s\) committed, 0 with fresh DLLs, 1 live Godot run\(s\), 0 lane\(s\) whose head conflicts with another's$/);
  assert.equal(status(['--night=n9'], { ...say(), ...deps }), 2);
  assert.equal(status([], { ...say(), ...deps }), 2);
});

test('status --since: a report committed before the round reads old, a clean lane with a fresh report is finished', (t) => {
  const r = repo(t);
  const [gfx, foes] = [lane(r, 'n4', 'gfx'), lane(r, 'n4', 'foes')];
  commit(gfx, 'docs/night/2026-12-12/n4-gfx/REPORT.md', 'r1', 'n4(gfx): report');
  commit(foes, 'docs/night/2026-12-12/n4-foes/REPORT.md', 'r1', 'n4(foes): report');
  const deps = { here: r.main, runs: [], fresh: () => ({ state: 'fresh' }) };
  const future = new Date(Date.now() + 3600000).toISOString();
  const before = say();
  assert.equal(status(['--night=n4', '--json', `--since=${future}`], { ...before, ...deps }), 0);
  const old = Object.fromEntries(JSON.parse(before.lines.join('\n')).lanes.map((l) => [l.lane, l]));
  assert.deepEqual([old.gfx.report, old.gfx.finished, old.foes.report], ['old', false, 'old']);
  const past = new Date(Date.now() - 3600000).toISOString();
  write(foes, 'c.gd', 'wip');
  const text = say();
  assert.equal(status(['--night=n4', `--since=${past}`], { ...text, ...deps }), 0);
  assert.ok(text.lines.at(-1).endsWith(`, 1 finished since ${past} (report committed since then, tree clean): not yet foes`), text.lines.at(-1));
  assert.equal(status(['--night=n4', '--since=25:00'], { ...say(), ...deps }), 2, 'not a time');
  const morning = new Date(2026, 11, 13, 9, 0).getTime();
  assert.equal(sinceMs('13:05', morning), new Date(2026, 11, 13, 13, 5).getTime());
  assert.ok(Number.isNaN(sinceMs('soon')));
});

test('setup plan: keep a lane that exists, re-point its folder or a --reuse worktree, add the rest; refuse main, dirt and a plain folder', () => {
  const trees = [{ path: '/k/gtai', branch: 'main', main: true }, { path: '/k/wt/n2-gfx', branch: 'n2-gfx' }, { path: '/k/wt/n2-foes', branch: 'n1-foes' },
    { path: '/k/wt/n1-old', branch: 'n1-old' }, { path: '/k/wt/dirty', branch: 'x' }];
  const rows = plan({ night: 'n2', lanes: ['gfx', 'foes', 'rivet', 'squad', 'cars'], root: '/k/wt', reuse: ['/k/wt/n1-old', '/k/wt/dirty'], withInt: true }, trees,
    { dirty: (p) => (p.endsWith('dirty') ? 3 : 0), exists: () => false });
  assert.deepEqual(rows.map((x) => [x.lane, x.branch, x.action]), [['gfx', 'n2-gfx', 'keep'], ['foes', 'n2-foes', 'repoint'], ['rivet', 'n2-rivet', 'repoint'],
    ['squad', 'n2-squad', 'refuse'], ['cars', 'n2-cars', 'add'], ['(int)', 'int-n2', 'add']]);
  assert.match(rows[3].why, /--reuse worktree has 3 uncommitted file\(s\)/);
  assert.match(rows[5].path, /n2-int$/);
  const no = plan({ night: 'n2', lanes: ['a', 'b', 'c'], root: '/k/wt', reuse: ['/k/gtai', '/k/nowhere'] }, trees, { exists: (p) => p.endsWith('n2-c') });
  assert.deepEqual(no.map((x) => x.action), ['refuse', 'refuse', 'refuse']);
  assert.match(no[0].why, /the main worktree/);
  assert.match(no[1].why, /not a worktree git lists/);
  assert.match(no[2].why, /the folder exists and is not a worktree/);
});

test('setup: --dry-run changes nothing; a real run adds lanes and int from the base, re-points a reused worktree, runs wt_init on each', (t) => {
  const r = repo(t);
  const old = lane(r, 'n1', 'krump');
  commit(r.main, 'base.txt', 'newer', 'main moves on');
  const inits = [];
  const deps = { here: r.main, init: (argv) => { inits.push(argv[0]); return 0; }, native: () => 'fresh' };
  const dry = say();
  assert.equal(setup(['--night=n2', '--lanes=gfx,squad', '--int', `--reuse=${old}`, '--dry-run'], { ...dry, ...deps }), 0);
  assert.match(dry.lines.at(-1), /^setup: DRY RUN: 3 worktree\(s\) from main: 2 add, 1 repoint, 0 keep; nothing was changed$/);
  assert.equal(worktrees(r.main).length, 2);
  assert.deepEqual(inits, []);
  const log = say();
  assert.equal(setup(['--night=n2', '--lanes=gfx,squad', '--int', `--reuse=${old}`], { ...log, ...deps }), 0);
  const now = Object.fromEntries(worktrees(r.main).map((w) => [w.branch, w]));
  assert.deepEqual(Object.keys(now).sort(), ['int-n2', 'main', 'n2-gfx', 'n2-squad']);
  assert.equal(now['n2-gfx'].path, old, 'the first lane took the reused worktree');
  assert.equal(now['n2-squad'].path, join(r.dir, 'n2-squad'), 'new worktrees sit beside the existing ones');
  for (const b of ['n2-gfx', 'n2-squad', 'int-n2']) assert.equal(now[b].head, git(r.main, 'rev-parse', 'main'), `${b} starts at the base`);
  assert.equal(inits.length, 3);
  assert.match(log.lines.at(-1), /^setup: OK: 3 of 3 worktree\(s\) ready on n2 from main; native DLLs fresh everywhere$/);
  assert.equal(git(r.main, 'rev-parse', 'n1-krump') !== '', true, 'the old branch still exists');
});

test('setup: a second run keeps lanes and fast-forwards only clean ones without commits; a failing wt_init is exit 1; bad input is exit 2', (t) => {
  const r = repo(t);
  const [a, b] = [lane(r, 'n2', 'a'), lane(r, 'n2', 'b')];
  commit(b, 'own.txt', 'x', 'n2(b): work');
  commit(r.main, 'base.txt', 'newer', 'main moves on');
  const log = say();
  assert.equal(setup(['--night=n2', '--lanes=a,b'], { ...log, here: r.main, init: () => 0, native: () => 'stale' }), 0);
  assert.equal(git(a, 'rev-parse', 'HEAD'), git(r.main, 'rev-parse', 'main'));
  assert.ok(log.lines.some((l) => /^a .*keep .*fast-forwarded 1 commit/.test(l)), log.lines.join('\n'));
  assert.ok(log.lines.some((l) => /^b .*keep .*1 behind main, not moved \(1 commit\(s\) of its own\)/.test(l)));
  assert.match(log.lines.at(-1), /2 without fresh native DLLs \(node tools\/native\/build\.mjs once, then node tools\/native\/sync\.mjs\)$/);
  const red = say();
  assert.equal(setup(['--night=n2', '--lanes=a'], { ...red, here: r.main, init: (argv, d) => { d.out('wt_init: UNVERIFIABLE: still not usable: baked city'); return 3; }, native: () => 'fresh' }), 1);
  assert.match(red.lines.at(-1), /^setup: FAIL: 0 of 1/);
  for (const argv of [[], ['--night=n2'], ['--night=n2', '--lanes=Bad Name'], ['--night=n2', '--lanes=a', '--base=nope'], ['--night=n2', '--lanes=a', '--nope']]) {
    assert.equal(setup(argv, { ...say(), here: r.main }), 2, argv.join(' '));
  }
  write(a, 'dirty.txt', 'x');
  git(a, 'switch', '-q', '-c', 'elsewhere');
  const refused = say();
  assert.equal(setup(['--night=n2', '--lanes=a'], { ...refused, here: r.main, init: () => 0 }), 2);
  assert.match(refused.lines.at(-1), /^setup: REFUSED: 1 lane\(s\) cannot be set up as asked; nothing was changed$/);
});

/** A night with an int worktree and lanes whose commits are given as {file: text}. */
function nightRepo(t, lanes) {
  const r = repo(t);
  const int = join(r.dir, 'n3-int');
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n3', int);
  for (const [name, files] of Object.entries(lanes)) {
    const path = lane(r, 'n3', name);
    for (const [f, text] of Object.entries(files)) commit(path, f, text, `n3(${name}): ${f}`);
  }
  return { ...r, int };
}
const runner = (script) => { const seen = []; const fn = (name, cmd, args) => { seen.push([name, ...args].join(' ')); return { status: 0, out: '', log: `${name}.log`, ...(script[name] ?? {}) }; }; fn.seen = seen; return fn; };

test('merge: lanes merge in order with a scoped lint after each, then DLLs, unit, scenarios and the debt check, and it says OK', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, foes: { 'project/b.gd': 'b', 'tools/x.mjs': 'x' } });
  const run = runner({ unit: { out: 'unit-tests: 9 passed, 0 failed, 0 skipped (GUT, headless)\n' }, scenarios: { out: 'scenario-tests: 2 passed (headless)\n' } });
  const log = say();
  const code = merge(['--night=n3', '--lanes=gfx,foes'], { ...log, here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' }, deps: { fresh: () => ({ state: 'fresh' }) } });
  assert.equal(code, 0, log.lines.join('\n'));
  assert.deepEqual(run.seen.map((s) => s.split(' ')[0]), ['lint-n3-gfx', 'lint-n3-foes', 'tool-tests', 'unit', 'scenarios', 'debt-check'], 'lint after each lane, every gate once');
  assert.match(run.seen[0], /tools\/lint\/lint\.mjs --no-tool-tests --scope=.*scope-n3-gfx\.txt$/);
  assert.equal(run.seen[2], 'tool-tests tools/tests/run_tools.mjs --all');
  assert.equal(readFileSync(join(r.int, 'build/merge/scope-n3-foes.txt'), 'utf8'), 'project/b.gd\ntools/x.mjs\n');
  assert.ok(existsSync(join(r.int, 'project/a.gd')) && existsSync(join(r.int, 'tools/x.mjs')));
  assert.ok(log.lines.includes('merge: unit-tests: 9 passed, 0 failed, 0 skipped (GUT, headless)'));
  assert.match(log.lines.at(-1), /^merge: OK: 2 lane\(s\) in int-n3 at [0-9a-f]+; steps merge, native, gates, debt green; nothing was pushed\. Next: node tools\/night\/night\.mjs clean --night=n3$/);
  assert.equal(git(r.main, 'rev-parse', 'main'), git(r.main, 'rev-parse', 'HEAD'), 'main is untouched');
});

test('merge: the first conflict stops with the files named; after the fix --resume goes on and does not merge a lane twice', (t) => {
  const r = nightRepo(t, { gfx: { 'project/same.gd': 'gfx side' }, foes: { 'project/same.gd': 'foes side' }, cars: { 'project/c.gd': 'c' } });
  const run = runner({});
  const log = say();
  const argv = ['--night=n3', '--lanes=gfx,foes,cars', '--lint=off', '--steps=merge'];
  assert.equal(merge(argv, { ...log, here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' } }), 1);
  assert.ok(log.lines.some((l) => /^STOPPED: merging n3-foes conflicted on 1 file\(s\):$/.test(l)), log.lines.join('\n'));
  assert.ok(log.lines.includes('  project/same.gd'));
  assert.match(log.lines.at(-1), /^merge: STOPPED at merge \(what to do is above\)\. Then: node tools\/night\/night\.mjs merge --night=n3 --lanes=gfx,foes,cars --lint=off --steps=merge --resume$/);
  assert.equal(existsSync(join(r.int, 'project/c.gd')), false, 'nothing after the conflict was merged');
  write(r.int, 'project/same.gd', 'both');
  git(r.int, 'add', 'project/same.gd'); git(r.int, 'commit', '-q', '--no-edit');
  const again = say();
  assert.equal(merge([...argv, '--resume'], { ...again, here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' } }), 0, again.lines.join('\n'));
  assert.ok(existsSync(join(r.int, 'project/c.gd')));
  assert.equal(git(r.int, 'log', '--merges', '--format=%s').split('\n').length, 3);
});

test('merge: a red lint after a lane names that lane and stops; --resume lints it again before the next lane; a red gate names the failures', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, foes: { 'project/b.gd': 'b' } });
  const script = { 'lint-n3-gfx': { status: 1, out: 'ok   layers\nFAIL gdlint\n  project/a.gd:1: Error: bad\n' } };
  const run = runner(script);
  const log = say();
  const base = { here: r.main, runner: run, env: {}, deps: { fresh: () => ({ state: 'fresh' }) } };
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--lint=full'], { ...log, ...base }), 1);
  assert.ok(log.lines.some((l) => /note: GTAI_CAP_STATUS is not set/.test(l)));
  assert.ok(log.lines.some((l) => /^STOPPED: lint is red after merging n3-gfx \(it was green before this lane\); log lint-n3-gfx\.log$/.test(l)), log.lines.join('\n'));
  assert.ok(log.lines.includes('  FAIL gdlint'));
  assert.equal(existsSync(join(r.int, 'project/b.gd')), false, 'the next lane waits');
  assert.equal(run.seen[0], 'lint-n3-gfx tools/lint/lint.mjs --no-tool-tests', '--lint=full passes no scope');
  delete script['lint-n3-gfx'];
  script.unit = { status: 1, out: 'unit-tests: 1 failing (8 passed, 1 failed, 0 skipped)\n  FAIL res://tests/unit/test_x.gd:3 test_it - no\n' };
  const again = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--lint=full', '--resume'], { ...again, ...base }), 1);
  assert.deepEqual(run.seen.slice(1).map((s) => s.split(' ')[0]), ['lint-n3-gfx', 'lint-n3-foes', 'tool-tests', 'unit']);
  assert.ok(again.lines.some((l) => /^STOPPED: the unit gate is red; log unit\.log$/.test(l)));
  assert.ok(again.lines.includes('  FAIL res://tests/unit/test_x.gd:3 test_it - no'));
  assert.match(again.lines.at(-1), /^merge: STOPPED at gates /);
});

test('merge: stale DLLs are synced from a worktree with fresh ones before the gates, and built only when none has them', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  const built = join(r.dir, 'n3-gfx');
  write(built, 'project/native/bin/gtai_sim.stamp.json', JSON.stringify({ schema: 'gtai.native-stamp/1', native_tree: 'want', targets: {} }));
  const copies = [];
  const fresh = (tree) => (tree === built ? { state: 'fresh', want: 'want' } : { state: 'stale', want: 'want' });
  const run = runner({});
  const log = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx', '--lint=off', '--steps=merge,native'], { ...log, here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' },
    deps: { fresh, copy: (from, to) => copies.push([from, to]) } }), 0, log.lines.join('\n'));
  assert.deepEqual(copies, [[built, r.int]]);
  assert.deepEqual(run.seen, [], 'no build ran');
  const none = say();
  const run2 = runner({ native: { status: 1 } });
  assert.equal(merge(['--night=n3', '--lanes=gfx', '--lint=off', '--steps=native'], { ...none, here: r.main, runner: run2, env: { GTAI_CAP_STATUS: 'x' }, deps: { fresh: () => ({ state: 'stale', want: 'w' }) } }), 1);
  assert.deepEqual(run2.seen, ['native tools/native/build.mjs --jobs=4']);
});

test('merge --dry-run prints the order and what each step would run, names the conflict a lane would stop on and changes nothing; bad input is exit 2', (t) => {
  const r = nightRepo(t, { gfx: { 'project/same.gd': 'gfx side' }, foes: { 'project/same.gd': 'foes side' } });
  const head = git(r.int, 'rev-parse', 'HEAD');
  const log = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--dry-run'], { ...log, here: r.main }), 1);
  assert.match(log.lines[0], /^merge: DRY RUN into int-n3 at .*: merge -> native -> gates -> debt; lint per merge: scoped$/);
  assert.deepEqual(log.lines.slice(1, 7), ['merge:    1. n3-gfx: 1 commit(s) to merge', 'merge:         git merge --no-ff n3-gfx', 'merge:         node tools/lint/lint.mjs --no-tool-tests --scope=build/merge/scope-n3-gfx.txt',
    'merge:    2. n3-foes: 1 commit(s) to merge', 'merge:         git merge --no-ff n3-foes', 'merge:         node tools/lint/lint.mjs --no-tool-tests --scope=build/merge/scope-n3-foes.txt']);
  for (const want of ['merge:   gates:      node tools/tests/run_tools.mjs --all', 'merge:               node tools/tests/run_unit.mjs', 'merge:               node tools/tests/run_scenarios.mjs',
    'merge:   debt:       node tools/debt/debt.mjs --check; every rise already accepted by its lane: node tools/debt/debt.mjs --update (tightens), then a commit of baseline.json',
    'merge:               a rise nobody accepted: it STOPS and asks for --debt-reason="<why>" (none given)']) assert.ok(log.lines.includes(want), `${want}\n${log.lines.join('\n')}`);
  assert.ok(log.lines.some((l) => /^merge: {3}native: {5}node tools\/native\/build\.mjs --check/.test(l)));
  assert.ok(log.lines.some((l) => /project\/same\.gd/.test(l)), log.lines.join('\n'));
  assert.match(log.lines.at(-1), /a lane would STOP on a conflict \(named above\); nothing was changed$/);
  assert.equal(git(r.int, 'rev-parse', 'HEAD'), head);
  assert.equal(git(r.int, 'status', '--porcelain'), '');
  const ok = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx', '--dry-run', '--debt-reason=ten lanes'], { ...ok, here: r.main }), 0);
  assert.ok(ok.lines.includes('merge:               a rise nobody accepted: node tools/debt/debt.mjs --update --accept-regression="ten lanes", then a commit of baseline.json + accepted.jsonl'));
  const gate = say();
  assert.equal(merge(['--night=n3', '--dry-run', '--steps=unit,debt'], { ...gate, here: r.main }), 0);
  assert.ok(gate.lines.includes('merge:   unit:       node tools/tests/run_unit.mjs') && !gate.lines.some((l) => /git merge/.test(l)), gate.lines.join('\n'));
  for (const argv of [[], ['--night=n3', '--lanes=nope'], ['--night=n3', '--lanes=gfx', '--lint=maybe'], ['--night=n3', '--lanes=gfx', '--steps=export'], ['--night=n7', '--lanes=n3-gfx'], ['--night=n7']]) {
    assert.equal(merge(argv, { ...say(), here: r.main }), 2, argv.join(' '));
  }
});

test('merge without --lanes takes every lane of the night, tooling first, each found by its branch whatever its folder is called', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, tooling: { 'tools/t.mjs': 't' } });
  git(r.main, 'worktree', 'add', '-q', '-b', 'n3-squad', join(r.dir, 'n2-krump'));
  commit(join(r.dir, 'n2-krump'), 'project/s.gd', 's', 'n3(squad): slots');
  const dry = say();
  assert.equal(merge(['--night=n3', '--dry-run'], { ...dry, here: r.int }), 0, dry.lines.join('\n'));
  assert.match(dry.lines[0], /; no --lanes: every lane, tooling first$/);
  assert.deepEqual(dry.lines.filter((l) => /^merge: +\d+\. /.test(l)).map((l) => l.replace(/^merge: +/, '')), ['1. n3-tooling: 1 commit(s) to merge', '2. n3-gfx: 1 commit(s) to merge', '3. n3-squad: 1 commit(s) to merge']);
  const run = runner({});
  const log = say();
  assert.equal(merge(['--night=n3', '--steps=merge', '--lint=off'], { ...log, here: r.int, runner: run, env: { GTAI_CAP_STATUS: 'x' } }), 0, log.lines.join('\n'));
  assert.ok(log.lines.includes('merge: no --lanes: every lane of n3, tooling first: n3-tooling -> n3-gfx -> n3-squad'));
  assert.ok(existsSync(join(r.int, 'project/s.gd')) && existsSync(join(r.int, 'tools/t.mjs')), 'run from the integration worktree itself, the squad lane in a folder of another name');
  const after = say();
  assert.equal(merge(['--night=n3', '--dry-run', '--resume'], { ...after, here: r.int }), 0);
  assert.ok(after.lines.includes('merge:         git merge --no-ff n3-squad [done]') && after.lines.includes('merge:    3. n3-squad: 0 commit(s) to merge (already in: a no-op)'), after.lines.join('\n'));
});

test('merge: the gates are resumable one by one: a red unit gate, --resume skips the green tool tests; one gate can be a step of its own', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  const script = { unit: { status: 1, out: 'unit-tests: 1 failing (8 passed, 1 failed, 0 skipped)\n' } };
  const run = runner(script);
  const base = { here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' }, deps: { fresh: () => ({ state: 'fresh' }) } };
  const argv = ['--night=n3', '--lanes=gfx', '--lint=off'];
  assert.equal(merge(argv, { ...say(), ...base }), 1);
  assert.deepEqual(run.seen.map((s) => s.split(' ')[0]), ['tool-tests', 'unit']);
  assert.deepEqual(JSON.parse(readFileSync(join(r.int, 'build/merge-state.json'), 'utf8')).done, ['merge:n3-gfx', 'merge', 'native', 'gate:tool-tests']);
  // the unit gate alone, still red, then green: the record keeps what was green before
  const alone = say();
  assert.equal(merge([...argv, '--steps=unit', '--resume'], { ...alone, ...base }), 1);
  assert.match(alone.lines.at(-1), /^merge: STOPPED at unit /);
  delete script.unit;
  assert.equal(merge([...argv, '--steps=unit', '--resume'], { ...say(), ...base }), 0);
  assert.deepEqual(run.seen.map((s) => s.split(' ')[0]), ['tool-tests', 'unit', 'unit', 'unit']);
  // the whole line again with --resume: only what is not green yet runs
  const rest = say();
  script['debt-check'] = { status: 1, out: 'debt-ratchet: FAIL files_past_soft_cap 114 -> 115\n' };
  assert.equal(merge([...argv, '--resume'], { ...rest, ...base }), 1);
  assert.deepEqual(run.seen.slice(4).map((s) => s.split(' ')[0]), ['scenarios', 'debt-check'], 'tool tests and unit are not run again');
  assert.ok(rest.lines.includes('merge: tool-tests: green earlier, skipped') && rest.lines.includes('merge: unit: green earlier, skipped'));
  assert.ok(rest.lines.some((l) => /run again with --debt-reason=/.test(l)), rest.lines.join('\n'));
  const fold = say();
  assert.equal(merge([...argv, '--resume', '--debt-reason=ten lanes'], { ...fold, ...base }), 0, fold.lines.join('\n'));
  assert.deepEqual(run.seen.slice(6).map((s) => s.split(' ')[0]), ['debt-check', 'debt-accept'], 'only the debt fold was left');
});

test('status names, for each lane, the lanes its head would conflict with and the files', (t) => {
  const r = nightRepo(t, { rivet: { 'project/features/squad/squad_parry.gd': 'the rivet hook\n', 'project/r.gd': 'r' }, squad: { 'project/features/squad/squad_parry.gd': 'the squad side\n' }, gfx: { 'project/g.gd': 'g' } });
  const log = say();
  assert.equal(status(['--night=n3', '--json'], { ...log, here: r.main, runs: [], fresh: () => ({ state: 'fresh' }) }), 0);
  const rows = Object.fromEntries(JSON.parse(log.lines[0]).lanes.map((l) => [l.lane, l.conflicts]));
  assert.deepEqual(rows, { gfx: [], rivet: ['squad: squad_parry.gd'], squad: ['rivet: squad_parry.gd'], '(int)': [] });
  const text = say();
  assert.equal(status(['--night=n3'], { ...text, here: r.main, runs: [], fresh: () => ({ state: 'fresh' }) }), 0);
  assert.match(text.lines.find((l) => l.startsWith('squad')), / rivet: squad_parry\.gd +n3\(squad\)/);
  assert.match(text.lines.at(-1), /2 lane\(s\) whose head conflicts with another's$/);
  assert.deepEqual(conflictsOf(r.main, ['n3-gfx'], 'n3', () => { throw new Error('git is gone'); }), { 'n3-gfx': [] }, 'git cannot say: no claim');
  git(r.int, 'merge', '-q', '--no-ff', '-m', 'merge rivet', 'n3-rivet');
  const after = say();
  assert.equal(status(['--night=n3', '--json'], { ...after, here: r.main, runs: [], fresh: () => ({ state: 'fresh' }) }), 0);
  const merged = Object.fromEntries(JSON.parse(after.lines[0]).lanes.map((l) => [l.lane, l.conflicts]));
  assert.deepEqual(merged, { gfx: [], rivet: [], squad: ['int-n3: squad_parry.gd'], '(int)': [] }, 'a merged lane is out of it; the open one conflicts with the base that holds it');
});

test('clean: lists runs in the int worktree, the sweep\'s leftovers and old raw avi; nothing changes without --apply', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  const gfx = join(r.dir, 'n3-gfx');
  write(gfx, 'build/film/take/shot.avi', 'x'.repeat(2048));
  write(gfx, 'build/film/take/new.avi', 'y');
  write(gfx, 'build/film/take/shot.mp4', 'z');
  const old = new Date(Date.now() - 3 * 3600000);
  utimesSync(join(gfx, 'build/film/take/shot.avi'), old, old);
  assert.deepEqual(rawCaptures(join(gfx, 'build')).map((c) => c.path.replace(/\\/g, '/').split('/').pop()).sort(), ['new.avi', 'shot.avi']);
  const runs = [{ pid: 11, childPid: 12, kind: 'unit', start: Date.now() - 600000, worktree: r.int, branch: 'int-n3' }, { pid: 21, childPid: 22, kind: 'film', start: Date.now(), worktree: gfx, branch: 'n3-gfx' }];
  const killed = [];
  const sweeps = [];
  const deps = { here: r.main, runs, kill: (pid) => { killed.push(pid); return true; },
    sweepMain: (argv, d) => { sweeps.push(argv.join(' ')); d.out('stale  9 h  1800 MB worktree T/gtai-film-abc'); d.out('sweep: 1 gtai-* leftover(s), 1800 MB, 1 stale (older than 60 min, no live owner) (dry run; --apply removes them)'); return 0; } };
  const dry = say();
  assert.equal(clean(['--night=n3'], { ...dry, ...deps }), 0);
  assert.deepEqual(killed, []);
  assert.deepEqual(sweeps, ['--older=60']);
  assert.ok(dry.lines.some((l) => /^clean: run   unit pid 12\/11 for 10 min in /.test(l)), dry.lines.join('\n'));
  assert.ok(dry.lines.some((l) => /^clean: note  1 live Godot run\(s\) in lane worktrees are left alone \(n3-gfx\); --lanes includes them$/.test(l)));
  assert.ok(dry.lines.some((l) => /^clean: temp  stale .*gtai-film-abc$/.test(l)));
  assert.ok(dry.lines.some((l) => /^clean: avi .* 3\.0 h old .*shot\.avi$/.test(l)));
  assert.match(dry.lines.at(-1), /^clean: DRY RUN: 1 Godot run\(s\); temp: 1 gtai-\* leftover\(s\), .*; 1 raw avi older than 60 min, 0 MB; --apply removes what is listed as stale$/);
  assert.ok(existsSync(join(gfx, 'build/film/take/shot.avi')));
  const real = say();
  assert.equal(clean(['--night=n3', '--older=30', '--lanes', '--apply'], { ...real, ...deps }), 0);
  assert.deepEqual(killed, [12, 11, 22, 21], '--lanes ends the lane runs too, by the ledger\'s pids only');
  assert.deepEqual(sweeps.at(-1), '--older=30 --apply');
  assert.equal(existsSync(join(gfx, 'build/film/take/shot.avi')), false);
  assert.ok(existsSync(join(gfx, 'build/film/take/new.avi')) && existsSync(join(gfx, 'build/film/take/shot.mp4')), 'a young avi and every mp4 stay');
  assert.match(real.lines.at(-1), /^clean: DONE: 2 Godot run\(s\) \(2 ended\); .*1 raw avi older than 30 min, 0 MB \(1 removed\)$/);
  assert.equal(clean(['--older=x', '--night=n3'], { ...say(), ...deps }), 2);
  assert.equal(clean([], { ...say(), ...deps }), 2);
});

test('night.mjs: routes to a command, and an unknown or missing one is usage', async () => {
  const log = say();
  assert.equal(await night(['nope'], log), 2);
  assert.match(log.lines[0], /unknown command nope/);
  assert.equal(await night([], say()), 2);
  assert.equal(await night(['status'], say()), 2, 'the command saw its own (missing) flags');
  const help = say();
  assert.equal(await night(['help'], help), 0);
  for (const c of ['setup', 'status', 'collect', 'rehearse', 'merge', 'clean']) assert.ok(help.lines[0].includes(`\n  ${c} `), `help lists ${c}`);
});

test('setup: a new lane gets the donor\'s fresh DLLs before wt_init looks, so a stale sibling cannot leave it without', (t) => {
  const r = repo(t);
  const order = [];
  for (const f of ['gdformat.json', 'gdlint.json', 'tool-tests.json']) write(r.main, `build/lint-cache/${f}`, '{}');
  const log = say();
  const code = setup(['--night=n5', '--lanes=a'], { ...log, here: r.main,
    native: (path) => { order.push(`native ${existsSync(path)}`); return 'synced'; }, init: () => { order.push('wt_init'); return 0; } });
  assert.equal(code, 0);
  assert.deepEqual(order, ['native true', 'wt_init']);
  const made = worktrees(r.main).find((w) => w.branch === 'n5-a').path;
  assert.equal(existsSync(join(made, 'build/lint-cache/gdlint.json')), true, 'the lane starts with this worktree\'s pass cache');
  assert.equal(existsSync(join(made, 'build/lint-cache/tool-tests.json')), false, 'never the tool-test record: that one is about a tree');
  assert.ok(log.lines.some((l) => /^a +n5-a +add .* ready +synced /.test(l)), log.lines.join('\n'));
});

// n39: every lane adds its row to the flag registry; rows added into the same gap conflict as text only.
const registryText = (rows) => `${JSON.stringify({ flags: Object.fromEntries(Object.keys(rows).sort().map((k) => [k, rows[k]])), schema: 'gtai.launch-flags/1' }, null, 2)}\n`;
const flagRow = (lane, extra = {}) => ({ default: 'off', flag: `--${lane}`, lane, ...extra });

test('merge: two lanes that each added a flag row merge without a person; the table holds both rows and stays canonical', (t) => {
  const r = repo(t);
  const T = 'project/data/tables/launch_flags.json';
  commit(r.main, T, registryText({ alpha: flagRow('a'), omega: flagRow('z') }), 'registry');
  const int = join(r.dir, 'n3-int');
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n3', int);
  const [gfx, foes] = [lane(r, 'n3', 'gfx'), lane(r, 'n3', 'foes')];
  commit(gfx, T, registryText({ alpha: flagRow('a'), gfx_rim: flagRow('gfx'), omega: flagRow('z') }), 'n3(gfx): flag');
  commit(foes, T, registryText({ alpha: flagRow('a'), foes_shield: flagRow('foes'), omega: flagRow('z') }), 'n3(foes): flag');
  const cars = lane(r, 'n3', 'cars');
  commit(cars, T, registryText({ alpha: flagRow('a'), cars_horn: flagRow('cars'), omega: flagRow('z') }), 'n3(cars): flag');
  const before = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes,cars', '--dry-run'], { ...before, here: r.main }), 0, before.lines.join('\n'));
  assert.ok(before.lines.includes('preview: + n3-foes: merges project/data/tables/launch_flags.json row by row'), before.lines.join('\n'));
  assert.ok(before.lines.includes('preview: + n3-cars: merges project/data/tables/launch_flags.json row by row'), 'the third lane is judged on the table with both earlier rows in it');
  assert.ok(!before.lines.some((l) => /conflict on code/.test(l)), 'a pair that only adds rows is no code conflict');
  assert.equal(git(int, 'status', '--porcelain'), '', 'the dry run left the integration worktree alone');
  const log = say();
  const code = merge(['--night=n3', '--lanes=gfx,foes', '--lint=off', '--steps=merge'], { ...log, here: r.main, runner: runner({}), env: { GTAI_CAP_STATUS: 'x' } });
  assert.equal(code, 0, log.lines.join('\n'));
  assert.ok(log.lines.some((l) => /launch_flags\.json conflicted merging n3-foes as text only: merged row by row/.test(l)), log.lines.join('\n'));
  const text = readFileSync(join(int, T), 'utf8');
  assert.deepEqual(Object.keys(JSON.parse(text).flags), ['alpha', 'foes_shield', 'gfx_rim', 'omega']);
  assert.equal(text, registryText({ alpha: flagRow('a'), foes_shield: flagRow('foes'), gfx_rim: flagRow('gfx'), omega: flagRow('z') }), 'canonical: what lint requires of a table');
  assert.equal(git(int, 'status', '--porcelain'), '');
  const dry = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--dry-run'], { ...dry, here: r.main }), 0, dry.lines.join('\n'));
});

test('merge: two lanes that changed the same value of a row stop, and the value is named', (t) => {
  const r = repo(t);
  const T = 'project/data/tables/launch_flags.json';
  commit(r.main, T, registryText({ alpha: flagRow('a') }), 'registry');
  const int = join(r.dir, 'n3-int');
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n3', int);
  const [gfx, foes] = [lane(r, 'n3', 'gfx'), lane(r, 'n3', 'foes')];
  commit(gfx, T, registryText({ alpha: flagRow('a', { default: 'on' }) }), 'n3(gfx): on');
  commit(foes, T, registryText({ alpha: flagRow('a', { default: 'stop' }) }), 'n3(foes): stop');
  const log = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--lint=off', '--steps=merge'], { ...log, here: r.main, runner: runner({}), env: { GTAI_CAP_STATUS: 'x' } }), 1);
  assert.ok(log.lines.some((l) => /^STOPPED: project\/data\/tables\/launch_flags\.json conflicted merging n3-foes and both sides changed the same value: flags\.alpha\.default$/.test(l)), log.lines.join('\n'));
  const dry = say();
  git(int, 'merge', '--abort');
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--dry-run'], { ...dry, here: r.main }), 1);
  assert.ok(dry.lines.some((l) => /STOP on .*launch_flags\.json \(both sides changed flags\.alpha\.default\)/.test(l)), dry.lines.join('\n'));
});

// The rehearsal: the real merges and lints on a throwaway worktree, without stopping at the first red.
test('rehearse: a conflicting lane is left out and named, a red lint is recorded, later lanes still merge; nothing is left behind', (t) => {
  const r = nightRepo(t, { gfx: { 'project/same.gd': 'gfx side', 'project/g.gd': 'g' }, foes: { 'project/same.gd': 'foes side' }, cars: { 'project/c.gd': 'c' }, rivet: { 'project/r.gd': 'r' } });
  const intHead = git(r.int, 'rev-parse', 'HEAD');
  const tmp = join(r.dir, 'tmp');
  mkdirSync(tmp);
  const lints = [];
  const toolRuns = [];
  const run = (cwd, args) => {
    if (args[0] === 'tools/debt/debt.mjs') return { status: 1, out: 'debt-ratchet: gd_over_200 project/c.gd 0 -> 1\n' };
    if (args[0] === 'tools/tests/run_tools.mjs') { toolRuns.push(args.join(' ')); return { status: 0, out: 'run_tools: fast: 3 file(s), exit 0\n' }; }
    assert.equal(args[1], '--no-tool-tests', 'the tool tests are not run after every lane');
    lints.push(readFileSync(args[2].slice('--scope='.length), 'utf8').trim());
    return lints.length === 2 ? { status: 1, out: 'ok   layers\nFAIL gd-size\n     project/c.gd: 301 lines\n' } : { status: 0, out: 'lint: all pass\n' };
  };
  const log = say();
  const code = rehearse(['--night=n3', '--lanes=gfx,foes,cars,rivet'], { ...log, here: r.main, run, tmp, pid: 77, env: {} });
  assert.equal(code, 1, log.lines.join('\n'));
  assert.ok(log.lines.includes('rehearse: n3-gfx: merge clean, lint green'), log.lines.join('\n'));
  assert.ok(log.lines.includes('rehearse: n3-foes: merge CONFLICT (on project/same.gd)'));
  assert.ok(log.lines.includes('rehearse: n3-cars: merge clean, lint RED (lint: gd-size: project/c.gd: 301 lines)'), log.lines.join('\n'));
  assert.deepEqual(toolRuns, ['tools/tests/run_tools.mjs --fast'], 'once, on the merged tree');
  assert.ok(log.lines.includes('rehearse: n3-rivet: merge clean, lint green'));
  assert.deepEqual(lints, ['project/g.gd\nproject/same.gd', 'project/c.gd', 'project/r.gd'], 'each lint is scoped to what its lane brought');
  assert.ok(log.lines.includes('rehearse: debt: debt-ratchet: gd_over_200 project/c.gd 0 -> 1'));
  assert.match(log.lines.at(-1), /^rehearse: WOULD STOP: 3 of 4 lane\(s\) merge; conflict: n3-foes \(project\/same\.gd\); lint red after: n3-cars \(gd-size\); tool tests: green; debt: OVER the baseline \(give the merge --debt-reason="<why>", or shrink what is named above\); the rehearsal worktree and branch are removed$/);
  assert.equal(existsSync(join(tmp, 'gtai-rehearse-n3-77')), false);
  assert.equal(git(r.main, 'branch', '--list', 'rehearse-*'), '');
  assert.equal(worktrees(r.main).some((w) => /rehearse/.test(w.path)), false);
  assert.equal(git(r.int, 'rev-parse', 'HEAD'), intHead, 'the integration branch did not move');
});

test('rehearse: all green is exit 0; --keep leaves the worktree on its branch; clean lists and removes a rehearsal branch nobody is on', (t) => {
  const r = nightRepo(t, { gfx: { 'project/g.gd': 'g' } });
  const tmp = join(r.dir, 'tmp');
  mkdirSync(tmp);
  const run = () => ({ status: 0, out: '' });
  const log = say();
  assert.equal(rehearse(['--night=n3', '--lanes=gfx', '--lint=off', '--keep'], { ...log, here: r.main, run, tmp, pid: 5, env: {} }), 0, log.lines.join('\n'));
  assert.match(log.lines.at(-1), /^rehearse: OK: 1 of 1 lane\(s\) merge; tool tests: green; debt: green; kept .*gtai-rehearse-n3-5 on rehearse-n3-5$/);
  assert.ok(existsSync(join(tmp, 'gtai-rehearse-n3-5', 'project', 'g.gd')));
  git(r.main, 'worktree', 'remove', '--force', join(tmp, 'gtai-rehearse-n3-5'));
  const deps = { here: r.main, runs: [], sweepMain: (argv, d) => { d.out('sweep: 0 gtai-* leftover(s), 0 MB, 0 stale'); return 0; } };
  const dry = say();
  assert.equal(clean(['--night=n3'], { ...dry, ...deps }), 0);
  assert.ok(dry.lines.includes("clean: branch rehearse-n3-5 (a rehearsal's, no worktree is on it)"), dry.lines.join('\n'));
  assert.notEqual(git(r.main, 'branch', '--list', 'rehearse-n3-5'), '');
  assert.equal(clean(['--night=n3', '--apply'], { ...say(), ...deps }), 0);
  assert.equal(git(r.main, 'branch', '--list', 'rehearse-n3-5'), '');
  for (const argv of [[], ['--night=n3', '--lanes=nope'], ['--night=n3', '--lanes=gfx', '--lint=maybe'], ['--night=n3', '--lanes=gfx', '--base=nope']]) {
    assert.equal(rehearse(argv, { ...say(), here: r.main, run, tmp, pid: 6, env: {} }), 2, argv.join(' '));
  }
});

test('merge: the integration worktree gets this worktree\'s gdformat/gdlint pass cache when it has none, never the tool-test record, never over its own', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  for (const f of ['gdformat.json', 'gdlint.json', 'tool-tests.json']) write(r.main, `build/lint-cache/${f}`, `{"from":"main","file":"${f}"}`);
  write(r.int, 'build/lint-cache/gdlint.json', '{"from":"int"}');
  assert.deepEqual(warmLintCache(r.main, r.int), ['gdformat.json']);
  assert.equal(readFileSync(join(r.int, 'build/lint-cache/gdlint.json'), 'utf8'), '{"from":"int"}');
  assert.equal(existsSync(join(r.int, 'build/lint-cache/tool-tests.json')), false);
  assert.deepEqual(warmLintCache(r.main, r.int), [], 'a second call copies nothing');
  assert.equal(git(r.int, 'status', '--porcelain'), '', 'build/ is ignored: the tree stays clean for the merge');
});

test('merge run from the integration worktree itself warms its lint cache from a lane, tooling first', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, tooling: { 'tools/t.mjs': 't' } });
  write(join(r.dir, 'n3-gfx'), 'build/lint-cache/gdformat.json', '{"from":"gfx"}');
  write(join(r.dir, 'n3-tooling'), 'build/lint-cache/gdformat.json', '{"from":"tooling"}');
  const log = say();
  assert.equal(merge(['--night=n3', '--steps=merge'], { ...log, here: r.int, runner: runner({}), env: { GTAI_CAP_STATUS: 'x' } }), 0, log.lines.join('\n'));
  assert.equal(readFileSync(join(r.int, 'build/lint-cache/gdformat.json'), 'utf8'), '{"from":"tooling"}');
  assert.ok(log.lines.some((l) => /^merge: lint pass cache copied from .*n3-tooling /.test(l)), log.lines.join('\n'));
});

test('a lint whose only red check is the debt ratchet does not stop the merge (the debt step folds once); with another red check it does', (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, foes: { 'project/b.gd': 'b' } });
  const debtRed = { status: 1, out: 'ok   layers\nFAIL debt-ratchet\n     files_past_soft_cap: 114 -> 115\nlint: 1 of 22 checks failed (debt-ratchet)\n' };
  const run = runner({ 'lint-n3-gfx': debtRed, 'lint-n3-foes': { status: 1, out: 'FAIL debt-ratchet\nFAIL gdlint\n' } });
  const log = say();
  assert.equal(merge(['--night=n3', '--lanes=gfx,foes', '--steps=merge'], { ...log, here: r.main, runner: run, env: { GTAI_CAP_STATUS: 'x' } }), 1);
  assert.ok(log.lines.some((l) => /^merge: lint after n3-gfx: only the debt ratchet is red .*and will ask for --debt-reason\)$/.test(l)), log.lines.join('\n'));
  assert.ok(existsSync(join(r.int, 'project/b.gd')), 'the next lane was merged');
  assert.ok(log.lines.some((l) => /^STOPPED: lint is red after merging n3-foes/.test(l)));
  const tmp = join(r.dir, 'tmp');
  mkdirSync(tmp);
  const reh = say();
  const fake = (cwd, args) => (args[0] === 'tools/lint/lint.mjs' ? debtRed : args[0] === 'tools/debt/debt.mjs'
    ? { status: 1, out: 'dev_loc:  NEW project/dev/n3_x (40) (accepted in tools/debt/accepted.jsonl)\nfiles_past_soft_cap: 114 -> 115 project/a.gd (212)\ndebt-ratchet: FAIL (debt went up)\n' } : { status: 0, out: '' });
  const r2 = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  assert.equal(rehearse(['--night=n3', '--lanes=gfx'], { ...reh, here: r2.main, run: fake, tmp, pid: 9, env: {} }), 1);
  assert.ok(reh.lines.includes('rehearse: n3-gfx: merge clean, lint green but the debt ratchet (lint: debt-ratchet: files_past_soft_cap: 114 -> 115)'), reh.lines.join('\n'));
  assert.ok(reh.lines.includes('rehearse: debt: files_past_soft_cap: 114 -> 115 project/a.gd (212)'));
  assert.ok(reh.lines.includes('rehearse: debt: 1 more line(s) are accepted in tools/debt/accepted.jsonl'));
  assert.match(reh.lines.at(-1), /^rehearse: NEEDS --debt-reason: 1 of 1 lane\(s\) merge; tool tests: green; debt: OVER the baseline \(give the merge --debt-reason="<why>", or shrink what is named above\)/);
  assert.ok(!/lint red after/.test(reh.lines.at(-1)), 'debt alone is not a red lint');
});

test('collect: per lane its report, commits since the night began, its flags and its takes; a missing report, frames.json or take is named', (t) => {
  const r = repo(t);
  commit(r.main, 'project/data/tables/launch_flags.json', JSON.stringify({ flags: {} }), 'registry');
  const [gfx, foes] = [lane(r, 'n4', 'gfx'), lane(r, 'n4', 'foes')];
  commit(gfx, 'project/data/tables/launch_flags.json', JSON.stringify({ flags: { rim: { flag: '--rim', lane: 'n4-gfx', default: 'off' }, old: { flag: '--old', lane: 'n1-x' } } }), 'n4(gfx): rim light');
  commit(gfx, 'docs/night/2026-12-12/n4-gfx/REPORT.md', 'done', 'n4(gfx): report');
  commit(foes, 'project/f.gd', 'f', 'n4(foes): a new foe');
  const masters = join(r.dir, 'masters');
  write(masters, 'gfx/frames.json', JSON.stringify([{ file: 'rim.mp4', title: 'Rim light', kind: 'after', what: 'the | edge' }, { file: 'before.png', kind: 'before' }]));
  write(masters, 'gfx/rim.mp4', 'x'.repeat(1024));
  write(masters, 'gfx/before.png', 'p');
  write(masters, 'foes/frames.json', JSON.stringify([{ file: 'gone.mp4', title: 'A take that was deleted' }]));
  const out = join(r.dir, 'page.md');
  const log = say();
  assert.equal(collect(['--night=n4', `--masters=${masters}`, `--out=${out}`], { ...log, here: r.main }), 1);
  assert.match(log.lines.find((l) => l.startsWith('gfx')), /^gfx +2 +yes +1 +2 +0 +-$/);
  assert.match(log.lines.find((l) => l.startsWith('foes')), /^foes +1 +NO +0 +1 +0 +no REPORT\.md; frames\.json names 1 file\(s\) that are not there: gone\.mp4$/);
  assert.match(log.lines.at(-1), /^collect: INCOMPLETE: n4: 2 lane\(s\), 1 report\(s\) committed, 2 with takes listed \(3 takes, 0 MB\); missing: foes \(no REPORT\.md; frames\.json names 1 file/);
  const md = readFileSync(out, 'utf8');
  assert.match(md, /## gfx \(`n4-gfx`, 2 commit\(s\) past [0-9a-f]+\)/);
  assert.match(md, /- flags: `--rim \(default off\)`\n/);
  assert.match(md, /\| `rim\.mp4` Rim light \| after \| the \/ edge \|/);
  assert.match(md, /\*\*Missing:\*\* no REPORT\.md; frames\.json names 1 file/);
  assert.match(md, /\| \*\*MISSING\*\* `gone\.mp4` A take that was deleted \|/);
  const json = say();
  commit(foes, 'docs/night/2026-12-12/n4-foes/REPORT.md', 'r', 'n4(foes): report');
  write(masters, 'foes/gone.mp4', 'back');
  assert.equal(collect(['--night=n4', `--masters=${masters}`, '--json'], { ...json, here: r.main }), 0);
  const data = JSON.parse(json.lines[0]);
  assert.deepEqual(data.lanes.map((l) => [l.lane, l.commits.length, l.problems]), [['foes', 2, []], ['gfx', 2, []]]);
  assert.match(json.lines.at(-1), /^collect: OK: n4: 2 lane\(s\), 2 report\(s\) committed/);
  assert.equal(mastersOf(join(masters, 'nobody')).problem, 'no masters folder');
  write(masters, 'bad/frames.json', '{ not json');
  assert.match(mastersOf(join(masters, 'bad')).problem, /^frames\.json does not parse/);
  write(masters, 'none/take.mp4', 'x');
  assert.equal(mastersOf(join(masters, 'none')).problem, 'no frames.json');
  write(masters, 'wrapped/frames.json', JSON.stringify({ frames: [{ file: 'a.png', line: 'said' }] }));
  write(masters, 'wrapped/a.png', 'p');
  assert.deepEqual(mastersOf(join(masters, 'wrapped')).frames, [{ file: 'a.png', title: '', kind: '', what: 'said', missing: false }]);
  write(masters, 'odd/frames.json', '{"a": 1}');
  assert.match(mastersOf(join(masters, 'odd')).problem, /neither a list nor/);
  assert.equal(collect([], { ...say(), here: r.main }), 2);
  assert.equal(collect(['--night=n9'], { ...say(), here: r.main }), 2);
});

test('uncommitted work in a lane is said before a merge or a rehearsal; rehearse without --lanes takes every lane, tooling first', (t) => {
  const r = nightRepo(t, { gfx: { 'project/g.gd': 'g' }, tooling: { 'tools/t.mjs': 't' }, cars: { 'project/c.gd': 'c' } });
  write(join(r.dir, 'n3-gfx'), 'project/half.gd', 'cut off mid-step');
  write(join(r.dir, 'n3-gfx'), 'project/g.gd', 'edited');
  const trees = nightTrees(r.main, 'n3');
  assert.deepEqual(defaultOrder(trees), ['n3-tooling', 'n3-cars', 'n3-gfx']);
  assert.deepEqual(dirtyLanes(trees, ['n3-gfx', 'n3-cars']).map((d) => [d.branch, d.files]), [['n3-gfx', 2]]);
  assert.deepEqual(dirtyLanes(trees, ['n3-gfx'])[0].sample.split(', ').sort(), ['project/g.gd', 'project/half.gd'], 'whole paths: the first porcelain line arrives trimmed');
  assert.deepEqual(['M project/a.gd', ' M project/a.gd', '?? project/a.gd', 'MM project/a.gd', 'R  old.gd -> project/a.gd', 'A  "project/a.gd"'].map(porcelainPath), Array(6).fill('project/a.gd'));
  const dry = say();
  merge(['--night=n3', '--lanes=cars,gfx', '--dry-run'], { ...dry, here: r.main });
  assert.ok(dry.lines.some((l) => /^merge: note: n3-gfx has 2 uncommitted file\(s\) \(.*\): only what is committed is merged$/.test(l)), dry.lines.join('\n'));
  const tmp = join(r.dir, 'tmp');
  mkdirSync(tmp);
  const log = say();
  assert.equal(rehearse(['--night=n3', '--lint=off'], { ...log, here: r.main, run: () => ({ status: 0, out: '' }), tmp, pid: 3, env: {} }), 0, log.lines.join('\n'));
  assert.ok(log.lines.some((l) => /^rehearse: note: n3-gfx has 2 uncommitted file\(s\)/.test(l)));
  assert.deepEqual(log.lines.filter((l) => /: merge (clean|auto)/.test(l)).map((l) => l.split(':')[1].trim()), ['n3-tooling', 'n3-cars', 'n3-gfx']);
  assert.equal(rehearse(['--night=n8'], { ...say(), here: r.main, run: () => ({ status: 0, out: '' }), tmp, pid: 4, env: {} }), 2);
});
