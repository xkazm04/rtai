// night close (n39 round 4): wait, merge, smoke, page as one command, on real throwaway repos. The merge is the
// real `night merge` (real git merges into a real integration worktree); its lint and gates, the smoke and the
// page are stubbed runners (no Godot).
// Run: node --test tools/night/close.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { main as close, estimate, SMOKE, summary } from './close.mjs';
import { main as night } from './night.mjs';

const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
const commit = (root, rel, text, msg) => { write(root, rel, text); git(root, 'add', rel); git(root, 'commit', '-q', '-m', msg); };
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };
const PAST = new Date(Date.now() - 3600000).toISOString();

/** A repo with int-n7 and one worktree per lane; each lane commits its files, then its REPORT (it has closed). */
function nightRepo(t, lanes) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-close-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const main = join(dir, 'gtai');
  mkdirSync(main);
  git(main, 'init', '-q', '-b', 'main');
  git(main, 'config', 'user.email', 't@t'); git(main, 'config', 'user.name', 't'); git(main, 'config', 'commit.gpgsign', 'false');
  write(main, '.gitignore', '/build/\n');
  write(main, 'project/project.godot', '');
  git(main, 'add', '.'); git(main, 'commit', '-q', '-m', 'base');
  const int = join(dir, 'n7-int');
  git(main, 'worktree', 'add', '-q', '-b', 'int-n7', int);
  const paths = {};
  for (const [name, files] of Object.entries(lanes)) {
    const path = join(dir, `n7-${name}`);
    git(main, 'worktree', 'add', '-q', '-b', `n7-${name}`, path);
    for (const [f, text] of Object.entries(files)) commit(path, f, text, `n7(${name}): ${f}`);
    commit(path, `docs/night/2026-12-13/n7-${name}/REPORT.md`, `# ${name}\n`, `n7(${name}): report`);
    paths[name] = path;
  }
  return { dir, main, int, paths };
}

/** The merge's lint and gates (all green unless scripted), the smoke and page children. */
function stubs(script = {}) {
  const seen = [];
  const runner = (name, cmd, args) => { seen.push(name); return { status: 0, out: '', log: `${name}.log`, ...(script[name] ?? {}) }; };
  const exec = (name, cmd, args, minutes) => {
    seen.push(`${name} ${args.slice(1).join(' ')} (${minutes} min)`);
    const s = script[name];
    const r = typeof s === 'function' ? s() : s;
    return { status: 0, out: name === 'smoke' ? 'smoke: PASS: 4 run(s)\n' : 'page: OK: n7: 2 lane card(s)\n', log: `${name}.log`, ...(r ?? {}) };
  };
  return { seen, deps: { env: { GTAI_CAP_STATUS: 'x' }, exec, mergeDeps: { runner, deps: { fresh: () => ({ state: 'fresh' }) } }, statusDeps: { runs: [], fresh: () => ({ state: 'fresh' }) } } };
}

test('close: waits for nothing when every lane has closed, merges in order with the gates and the debt step, then the smoke and the page, and says OK', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, tooling: { 'tools/x.mjs': 'x' } });
  const s = stubs();
  const log = say();
  const code = await close(['--night=n7', `--since=${PAST}`], { ...log, here: r.main, ...s.deps });
  assert.equal(code, 0, log.lines.join('\n'));
  const out = join(r.int, 'build', 'night-close');
  assert.deepEqual(s.seen.map((x) => x.split(' ')[0]), ['lint-n7-tooling', 'lint-n7-gfx', 'tool-tests', 'unit', 'scenarios', 'debt-check', 'smoke', 'page'], 'tooling first; the gates once; then smoke and page');
  assert.ok(s.seen[6].includes(`--tree=${r.int}`) && s.seen[6].includes(`--report=${join(out, 'smoke.md')}`) && s.seen[6].endsWith('(40 min)'), s.seen[6]);
  assert.equal(s.seen[7], `page --night=n7 --out=${join(out, 'page')} (30 min)`);
  assert.ok(existsSync(join(r.int, 'project/a.gd')) && existsSync(join(r.int, 'tools/x.mjs')));
  assert.equal(git(r.main, 'rev-parse', 'main'), git(r.main, 'rev-parse', 'HEAD'), 'main is untouched');
  assert.deepEqual(JSON.parse(readFileSync(join(r.int, 'build/close-state.json'), 'utf8')).done, ['wait', 'merge', 'smoke', 'doctor', 'page']);
  const md = readFileSync(join(out, 'close.md'), 'utf8');
  assert.match(md, /\| smoke \| green \| \d+ \| smoke: PASS: 4 run\(s\) \| smoke\.log \|/);
  assert.match(md, /\| doctor \| green \| \d+ \| doctor: not in this tree \|/);
  assert.match(log.lines.at(-1), /^close: OK: n7: wait, merge, smoke, doctor, page green; int-n7 at [0-9a-f]+; summary .*close\.md\. Nothing was pushed; main was not touched\.$/);
});

test('close: a lane that has not closed stops the wait with its name and why; --wait looks again until it has', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, foes: { 'project/b.gd': 'b' } });
  write(r.paths.foes, 'project/wip.gd', 'wip');
  const s = stubs();
  const log = say();
  assert.equal(await close(['--night=n7', `--since=${PAST}`], { ...log, here: r.main, ...s.deps }), 1);
  assert.ok(log.lines.includes('  foes: 1 uncommitted file(s)'), log.lines.join('\n'));
  assert.match(log.lines.at(-1), /^close: STOPPED at wait: 1 of 2 lane\(s\) not finished\. Summary .*\. Then: node tools\/night\/night\.mjs close --night=n7 --since=\S+ --resume$/);
  assert.equal(s.seen.length, 0, 'nothing merged, smoked or paged');
  assert.equal(git(r.int, 'rev-list', '--count', 'HEAD'), '1');
  const naps = [];
  const sleep = async (ms) => { naps.push(ms); commit(r.paths.foes, 'project/wip.gd', 'wip', 'n7(foes): wip'); commit(r.paths.foes, 'docs/night/2026-12-13/n7-foes/REPORT.md', '# foes 2\n', 'n7(foes): report'); };
  const again = say();
  assert.equal(await close(['--night=n7', `--since=${PAST}`, '--wait=30', '--poll=5'], { ...again, here: r.main, sleep, ...s.deps }), 0, again.lines.join('\n'));
  assert.deepEqual(naps, [5 * 60000]);
  assert.ok(again.lines.some((l) => /^close: wait: 1 of 2 not finished yet: foes \(1 uncommitted file\(s\)\); next look in 5 min$/.test(l)), again.lines.join('\n'));
  assert.ok(existsSync(join(r.int, 'project/wip.gd')));
});

test('close: a report committed before --since is old; --lanes leaves a lane out of the wait and the merge', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' }, foes: { 'project/b.gd': 'b' } });
  const s = stubs();
  const future = new Date(Date.now() + 3600000).toISOString();
  const log = say();
  assert.equal(await close(['--night=n7', `--since=${future}`, '--steps=wait'], { ...log, here: r.main, ...s.deps }), 1);
  assert.ok(log.lines.includes('  foes: report old') && log.lines.includes('  gfx: report old'), log.lines.join('\n'));
  write(r.paths.foes, 'project/wip.gd', 'wip');
  const dirty = say();
  assert.equal(await close(['--night=n7', `--since=${PAST}`, '--steps=wait'], { ...dirty, here: r.main, ...s.deps }), 1, 'a stray file keeps foes open');
  assert.ok(dirty.lines.some((l) => /--dirty-ok/.test(l)), dirty.lines.join('\n'));
  assert.equal(await close(['--night=n7', `--since=${PAST}`, '--steps=wait', '--dirty-ok'], { ...say(), here: r.main, ...s.deps }), 0, '--dirty-ok: the committed REPORT closes it');
  const one = say();
  assert.equal(await close(['--night=n7', `--since=${PAST}`, '--lanes=gfx', '--smoke=off'], { ...one, here: r.main, ...s.deps }), 0, one.lines.join('\n'));
  assert.ok(existsSync(join(r.int, 'project/a.gd')) && !existsSync(join(r.int, 'project/b.gd')), 'foes is not merged');
  assert.ok(!s.seen.some((x) => x.startsWith('smoke')) && one.lines.includes('close: smoke: green: smoke: off (--smoke=off)'));
});

test('close: a conflict stops the merge with the file named; after the fix --resume skips the wait and resumes the merge, then smokes', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/same.gd': 'gfx side' }, foes: { 'project/same.gd': 'foes side' }, cars: { 'project/c.gd': 'c' } });
  const s = stubs();
  const argv = ['--night=n7', `--since=${PAST}`, '--lanes=gfx,foes,cars', '--lint=off'];
  const log = say();
  assert.equal(await close(argv, { ...log, here: r.main, ...s.deps }), 1);
  assert.ok(log.lines.includes('STOPPED: merging n7-foes conflicted on 1 file(s):') && log.lines.includes('  project/same.gd'), log.lines.join('\n'));
  assert.match(log.lines.at(-1), /^close: STOPPED at merge: merge: STOPPED at merge .*Then: node tools\/night\/night\.mjs close --night=n7 --since=\S+ --lanes=gfx,foes,cars --lint=off --resume$/);
  assert.ok(!s.seen.some((x) => /^(smoke|page)/.test(x)));
  write(r.int, 'project/same.gd', 'both');
  git(r.int, 'add', 'project/same.gd'); git(r.int, 'commit', '-q', '--no-edit');
  write(r.paths.cars, 'project/late.gd', 'not committed');
  const again = say();
  assert.equal(await close([...argv, '--resume'], { ...again, here: r.main, ...s.deps }), 0, again.lines.join('\n'));
  assert.ok(again.lines.includes('close: wait: green earlier, skipped'), 'a lane dirty since then does not stop a resumed close');
  assert.ok(again.lines.some((l) => l.startsWith('merge: note: n7-cars has 1 uncommitted file(s)')));
  assert.equal(git(r.int, 'log', '--merges', '--format=%s').split('\n').length, 3, 'no lane merged twice');
  assert.ok(existsSync(join(r.int, 'project/c.gd')));
  assert.deepEqual(s.seen.filter((x) => /^(smoke|page)/.test(x)).map((x) => x.split(' ')[0]), ['smoke', 'page']);
});

test('close: a red smoke stops with its failures; --resume runs only the smoke again and the page; an edited page says how to go on', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  let smokes = 0;
  const s = stubs({ smoke: () => (++smokes === 1 ? { status: 1, out: 'smoke: FAIL: arena_king@on: SCRIPT ERROR at res://x.gd:3 (owner gfx)\nsmoke: FAIL: 1 of 4 run(s)\n' } : null),
    page: () => ({ status: 2, out: 'page: C:/p/lanes.json was edited since this tool wrote it: build from it with --from=C:/p/lanes.json --out=C:/p, or add --fresh\n' }) });
  const argv = ['--night=n7', `--since=${PAST}`, '--smoke=both'];
  const log = say();
  assert.equal(await close(argv, { ...log, here: r.main, ...s.deps }), 1);
  assert.ok(log.lines.includes('  smoke: FAIL: arena_king@on: SCRIPT ERROR at res://x.gd:3 (owner gfx)'), log.lines.join('\n'));
  assert.ok(s.seen.find((x) => x.startsWith('smoke')).includes('--both') && s.seen.find((x) => x.startsWith('smoke')).endsWith(`(${SMOKE.both[1]} min)`));
  assert.match(log.lines.at(-1), /^close: STOPPED at smoke: smoke: FAIL: 1 of 4 run\(s\)\./);
  const before = s.seen.length;
  const again = say();
  assert.equal(await close([...argv, '--resume'], { ...again, here: r.main, ...s.deps }), 1);
  assert.deepEqual(s.seen.slice(before).map((x) => x.split(' ')[0]), ['smoke', 'page'], 'wait and merge are not run again');
  assert.ok(again.lines.some((l) => l.includes('was edited since this tool wrote it: build from it with --from=')), again.lines.join('\n'));
  assert.match(again.lines.at(-1), /^close: STOPPED at page: page: exit 2\./);
});

test('close --dry-run changes and waits for nothing: the lanes not finished, the merge plan with its conflict, the smoke and page commands', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/same.gd': 'gfx side' }, foes: { 'project/same.gd': 'foes side' } });
  write(r.paths.gfx, 'project/wip.gd', 'wip');
  const s = stubs();
  const head = git(r.int, 'rev-parse', 'HEAD');
  const log = say();
  let napped = false;
  assert.equal(await close(['--night=n7', `--since=${PAST}`, '--wait=60', '--dry-run'], { ...log, here: r.main, sleep: async () => { napped = true; }, ...s.deps }), 1);
  const text = log.lines.join('\n');
  assert.match(text, /close: wait: 1 of 2 lane\(s\) finished since \S+; not yet: gfx \(1 uncommitted file\(s\)\) \(it would look again every 5 min for 60 min\)/);
  assert.match(text, /merge: DRY RUN into int-n7/);
  assert.match(text, /same\.gd/, 'the conflict git merge-tree sees is named');
  assert.match(text, /close: smoke: node \S*smoke\.mjs --tree=\S+ --quick --report=\S+smoke\.md/);
  assert.match(text, /close: estimate on a quiet machine: merge ~27 min, smoke \(quick\) ~20 min, doctor ~8 min, page ~5 min: ~60 min, within the hour/);
  assert.match(text, /close: page: node \S*page\.mjs --night=n7 --out=/);
  assert.match(log.lines.at(-1), /^close: DRY RUN: 2 step\(s\) would stop \(named above\); nothing was changed$/);
  assert.equal(napped, false);
  assert.equal(s.seen.length, 0);
  assert.equal(git(r.int, 'rev-parse', 'HEAD'), head);
  assert.equal(existsSync(join(r.int, 'build')), false, 'not even a state file');
});

test('close: bad input is exit 2; the steps without wait need no --since; night.mjs routes to it; the summary is a table', async (t) => {
  const r = nightRepo(t, { gfx: { 'project/a.gd': 'a' } });
  const s = stubs();
  const deps = { here: r.main, ...s.deps };
  for (const argv of [[], ['--night=n7'], ['--night=n7', '--since=25:00'], ['--night=n7', `--since=${PAST}`, '--smoke=long'], ['--night=n7', '--steps=merge,bake'],
    ['--night=n7', `--since=${PAST}`, '--wait=soon'], ['--night=n9', '--steps=page'], ['--night=n7', `--since=${PAST}`, '--resume']]) {
    const log = say();
    assert.equal(await close(argv, { ...log, ...deps }), 2, `${argv.join(' ')}: ${log.lines.join('\n')}`);
  }
  const log = say();
  assert.equal(await close(['--night=n7', '--steps=page'], { ...log, ...deps }), 0, log.lines.join('\n'));
  assert.deepEqual(s.seen.map((x) => x.split(' ')[0]), ['page']);
  const r4 = say();
  assert.equal(await close(['--night=n7', '--steps=page', '--since=18:10', '--section=Round 4'], { ...r4, ...deps }), 0, r4.lines.join('\n'));
  assert.ok(s.seen.at(-1).endsWith('--section=Round 4 --since=18:10 (30 min)'), s.seen.at(-1));
  const help = say();
  assert.equal(await night(['help'], help), 0);
  assert.ok(help.lines[0].includes('\n  close '));
  assert.equal(await night(['close'], say()), 2);
  assert.match(summary({ night: 'n7', since: '18:10', int: 'x', started_at: 't', steps: { wait: { state: 'green', seconds: 1, verdict: 'a | b', log: null } } }), /\| wait \| green \| 1 \| a \/ b \|  \|/);
});

test('estimate: the close step by step against the hour, and what saves time when it does not fit', () => {
  assert.equal(estimate(['wait', 'merge', 'smoke', 'page'], 10, 'quick'), 'close: estimate on a quiet machine: merge ~31 min, smoke (quick) ~20 min, page ~5 min: ~56 min, within the hour');
  assert.equal(estimate(['merge', 'smoke', 'page'], 10, 'both'), 'close: estimate on a quiet machine: merge ~31 min, smoke (both) ~35 min, page ~5 min: ~71 min: MORE than the hour (--smoke=headless saves 20 min, --smoke=off 35)');
  assert.match(estimate(['smoke', 'page'], 10, 'quick'), /^close: estimate on a quiet machine: smoke \(quick\) ~20 min, page ~5 min: ~25 min, within the hour$/);
  assert.match(estimate(['merge'], 2, 'off'), /merge ~27 min: ~27 min/);
});
