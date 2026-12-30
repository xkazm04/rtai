// The night's merge: order, conflicts, lint, DLLs, gates, dry run (n39), on real throwaway repos; split from night.test.mjs in n40 so the three files run side by
// side where run_tools runs files in parallel (without the governor: 43 s in one file).
// Run: node --test tools/night/night_merge.test.mjs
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
  for (const want of ['merge:   gates:      node tools/tests/run_tools.mjs --all', 'merge:               node tools/tests/run_unit.mjs --parts=3', 'merge:               node tools/tests/run_scenarios.mjs --parts=3',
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
  assert.ok(gate.lines.includes('merge:   unit:       node tools/tests/run_unit.mjs --parts=3') && !gate.lines.some((l) => /git merge/.test(l)), gate.lines.join('\n'));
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
