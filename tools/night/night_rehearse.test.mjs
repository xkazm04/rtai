// The night's merge of flag rows, lint caches and debt, and rehearse (n39), on real throwaway repos; split from night.test.mjs in n40 so the three files run side by
// side where run_tools runs files in parallel (without the governor: 43 s in one file).
// Run: node --test tools/night/night_rehearse.test.mjs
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
