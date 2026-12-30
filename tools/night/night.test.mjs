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
import { commit, flagRow, git, lane, nightRepo, registryText, repo, runner, say, write } from './night_fixture.mjs';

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
  assert.equal(parseFlags(['--message=one\n\ntwo'], { message: 'value' }, 'x').flags.message, 'one\n\ntwo', 'a commit message has lines');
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
  const prunes = [];
  const deps = { here: r.main, runs, kill: (pid) => { killed.push(pid); return true; },
    pruneMain: (argv, d) => { prunes.push(`${argv.join(' ')}@${d.root}`); d.out('prune: DRY RUN: build 0 of 0 folder(s)'); return 0; },
    sweepMain: (argv, d) => { sweeps.push(argv.join(' ')); d.out('stale  9 h  1800 MB worktree T/gtai-film-abc'); d.out('sweep: 1 gtai-* leftover(s), 1800 MB, 1 stale (older than 60 min, no live owner) (dry run; --apply removes them)'); return 0; } };
  const dry = say();
  assert.equal(clean(['--night=n3'], { ...dry, ...deps }), 0);
  assert.deepEqual(killed, []);
  assert.deepEqual(sweeps, ['--older=60']);
  assert.ok(dry.lines.some((l) => /^clean: run   unit pid 12\/11 for 10 min in /.test(l)), dry.lines.join('\n'));
  assert.ok(dry.lines.some((l) => /^clean: note  1 live Godot run\(s\) in lane worktrees are left alone \(n3-gfx\); --lanes includes them$/.test(l)));
  assert.ok(dry.lines.some((l) => /^clean: temp  stale .*gtai-film-abc$/.test(l)));
  assert.ok(dry.lines.some((l) => /^clean: avi .* 3\.0 h old .*shot\.avi$/.test(l)));
  assert.ok(dry.lines.includes('clean: store DRY RUN: build 0 of 0 folder(s)'), dry.lines.join('\n'));
  assert.match(dry.lines.at(-1), /^clean: DRY RUN: 1 Godot run\(s\); temp: 1 gtai-\* leftover\(s\), .*; 1 raw avi older than 60 min, 0 MB; --apply removes what is listed as stale$/);
  assert.ok(existsSync(join(gfx, 'build/film/take/shot.avi')));
  const real = say();
  assert.equal(clean(['--night=n3', '--older=30', '--lanes', '--apply'], { ...real, ...deps }), 0);
  assert.deepEqual(killed, [12, 11, 22, 21], '--lanes ends the lane runs too, by the ledger\'s pids only');
  assert.deepEqual(sweeps.at(-1), '--older=30 --apply');
  assert.deepEqual(prunes, [`@${r.main}`, `--apply@${r.main}`], 'the retention pass runs on the checkout, with --apply only when clean has it');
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
