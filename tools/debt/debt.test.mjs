import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, sep } from 'node:path';
import { test } from 'node:test';
import { readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { acceptRegression, check, ownChanges, update } from './debt.mjs';
import { readLedger, toV2 } from './ledger.mjs';
import { LANE_NAME } from './metrics.mjs';

const made = [];
function fixture() {
  const root = mkdtempSync(join(tmpdir(), 'gtai-debt-fixture-'));
  made.push(root);
  const f = {
    root,
    baselinePath: join(root, 'baseline.json'),
    ledgerPath: join(root, 'accepted.jsonl'),
    put(path, text) {
      mkdirSync(dirname(join(root, path)), { recursive: true });
      writeFileSync(join(root, path), text);
    },
    gd(path, lines, head = '') {
      f.put(path, `${head}${'var x: int = 0\n'.repeat(Math.max(0, lines - head.split('\n').length + 1))}`);
    },
    save(accept) {
      const r = update({ root, baselinePath: f.baselinePath, ledgerPath: f.ledgerPath, accept, now: '2026-01-02', branch: 'wk-test' });
      if (r.ok) writeFileSync(f.baselinePath, JSON.stringify(r.baseline));
      return r;
    },
    // own: null = not a lane of a night: every rise is its own (the fixture is no git repo; said, not guessed)
    check: (own = null) => check({ root, baselinePath: f.baselinePath, ledgerPath: f.ledgerPath, own }),
    accept: (reason, opts = { own: null }) => acceptRegression({ root, baselinePath: f.baselinePath, ledgerPath: f.ledgerPath, reason, now: '2026-01-03', branch: 'wk-lane', ...opts }),
  };
  f.gd('project/features/a/big.gd', 275);
  f.gd('project/features/a/mid.gd', 220);
  f.put('project/boot/launch_args.gd', 'func a() -> void:\n\tOS.get_cmdline_user_args()\n');
  f.put('project/features/a/cl.gd', '# OS.get_cmdline_args() in a comment\nfunc a() -> void:\n\tOS.get_cmdline_args()\n');
  f.put('project/dev/tool/tool_run.gd', 'class_name ToolRun\nextends Node\nvar z: int = 0\n');
  f.put('project/dev/tool/other.gd', 'extends Node\n');
  f.put('project/features/a/uses.gd', 'func f() -> void:\n\tToolRun.new()\n\tprint("res://dev/tool/")\n');
  f.put('project/addons/x/skip.gd', 'x\n'.repeat(500));
  return f;
}
const GREEN = (f) => {
  const r = f.save();
  assert.ok(r.ok, r.issues.join('\n'));
  assert.ok(f.check().ok, f.check().issues.join('\n'));
  return f;
};
const fails = (f, ...needles) => {
  const c = f.check();
  assert.equal(c.ok, false, 'expected a regression');
  const text = c.issues.join('\n');
  for (const n of needles) assert.ok(text.includes(n), `missing "${n}" in:\n${text}`);
};

test.after(() => {
  for (const r of made) {
    assert.ok(r.startsWith(tmpdir()) && r.split(sep).some((s) => s.startsWith('gtai-debt-fixture')));
    rmSync(r, { recursive: true, force: true });
  }
});

test('clean fixture is green and counts the expected debt', () => {
  const f = GREEN(fixture());
  assert.equal(f.check().issues.length, 0);
});

test('a listed file growing fails files_near_cap and files_past_soft_cap, naming file and old -> new', () => {
  const f = GREEN(fixture());
  f.gd('project/features/a/big.gd', 280);
  fails(f, 'files_near_cap', 'project/features/a/big.gd grew from 275 to 280', 'files_past_soft_cap');
});

test('a new file crossing 270 and one crossing 200 are named as NEW', () => {
  const f = GREEN(fixture());
  f.gd('project/core/n.gd', 271);
  f.gd('project/core/s.gd', 201);
  fails(f, 'NEW project/core/n.gd (271 lines)', 'NEW project/core/s.gd (201 lines)');
});

test('a new direct cmdline read fails, in a new file and in a listed one; allowlist and comments are ignored', () => {
  const f = GREEN(fixture());
  f.put('project/boot/arena_args.gd', 'OS.get_cmdline_args()\n');
  assert.ok(f.check().ok);
  f.put('project/features/a/cl.gd', 'func a() -> void:\n\tOS.get_cmdline_args()\n\tOS.get_cmdline_user_args()\n');
  fails(f, 'direct_cmdline_reads: 1 -> 2', 'project/features/a/cl.gd grew from 1 to 2 reads');
  const g = GREEN(fixture());
  g.put('project/dev/tool/new.gd', 'OS.get_cmdline_user_args()\n');
  fails(g, 'NEW project/dev/tool/new.gd');
});

test('dev_loc growth fails and names the dir', () => {
  const f = GREEN(fixture());
  f.gd('project/dev/tool/more.gd', 30);
  fails(f, 'dev_loc', 'project/dev/tool grew from 4 to 34 lines');
});

test('a new lane-named or unreferenced dev dir fails', () => {
  const f = GREEN(fixture());
  f.put('project/dev/n7_night/run.gd', 'extends Node\n');
  fails(f, 'lane_named_dev_dirs', 'NEW project/dev/n7_night', 'lane/day-style name');
  const g = GREEN(fixture());
  g.put('project/dev/orphan/a.gd', 'class_name OrphanA\nextends Node\n');
  fails(g, 'NEW project/dev/orphan', 'nothing outside references it');
  g.put('project/features/a/ref.gd', 'var a: OrphanA\n');
  assert.ok(!g.check().issues.join('\n').includes('lane_named_dev_dirs'));
});

test('a new unused class_name fails and names the class', () => {
  const f = GREEN(fixture());
  f.put('project/features/a/lonely.gd', 'class_name Lonely\nextends Node\n');
  fails(f, 'unused_class_names', 'NEW project/features/a/lonely.gd', '[Lonely]');
  f.put('project/features/a/lonely_user.gd', 'var l: Lonely\n');
  assert.ok(f.check().ok);
});

test('an improvement passes with a tighten notice; --update then tightens', () => {
  const f = GREEN(fixture());
  f.gd('project/features/a/big.gd', 150);
  const c = f.check();
  assert.ok(c.ok);
  assert.ok(c.notes.join().includes('tighten: run node tools/debt/debt.mjs --update'));
  assert.ok(f.save().ok);
  assert.equal(f.check().notes.length, 0);
});

test('--update refuses to raise without a reason, and records the reason when given', () => {
  const f = GREEN(fixture());
  f.gd('project/features/a/big.gd', 290);
  const refused = f.save();
  assert.equal(refused.ok, false);
  assert.ok(refused.issues.join('\n').includes('project/features/a/big.gd grew from 275 to 290'));
  assert.equal(f.check().ok, false);
  const ok = f.save('needed for the boss port');
  assert.ok(ok.ok);
  assert.equal(ok.baseline.metrics.files_near_cap.accepted, undefined, 'v2 baselines hold numbers only');
  assert.deepEqual(readLedger(f.ledgerPath).filter((e) => e.metric === 'files_near_cap'), [
    { branch: 'wk-test', date: '2026-01-02', file: 'project/features/a/big.gd', from: 275, metric: 'files_near_cap', reason: 'needed for the boss port', to: 290 },
  ]);
  assert.ok(f.check().ok);
});

test('the split-to-the-cap pattern warns without failing', () => {
  const f = fixture();
  f.gd('project/features/a/cap.gd', 299);
  GREEN(f);
  f.gd('project/features/a/cap.gd', 297);
  const c = f.check();
  assert.ok(c.ok);
  assert.ok(c.warnings.join().includes('project/features/a/cap.gd went 299 -> 297'));
  f.gd('project/features/a/cap.gd', 200);
  assert.equal(f.check().warnings.length, 0);
});

test('a missing baseline fails with the way out', () => {
  const f = fixture();
  assert.match(f.check().issues[0], /baseline\.json missing/);
});

test('--accept-regression appends a ledger line, never writes baseline.json; past its `to` it fails again', () => {
  const f = GREEN(fixture());
  const before = readFileSync(f.baselinePath, 'utf8');
  f.gd('project/features/a/big.gd', 285);
  assert.equal(f.check().ok, false);
  const r = f.accept('the boss port');
  assert.ok(r.ok);
  assert.equal(r.added, 2, "files_near_cap and files_past_soft_cap");
  assert.equal(readFileSync(f.baselinePath, 'utf8'), before, 'baseline.json untouched');
  const c = f.check();
  assert.ok(c.ok, c.issues.join('\n'));
  assert.ok(c.notes.some((n) => n.includes('accepted in tools/debt/accepted.jsonl')));
  assert.equal(f.accept('again').added, 0, 'nothing new to accept');
  f.gd('project/features/a/big.gd', 290);
  assert.equal(f.check().ok, false, '290 is past the accepted 285');
  f.gd('project/features/a/big.gd', 285);
  assert.ok(f.save().ok, '--update folds the accepted 285 into the baseline');
  assert.equal(JSON.parse(readFileSync(f.baselinePath, 'utf8')).metrics.files_near_cap.files['project/features/a/big.gd'], 285);
  assert.ok(f.check().ok, 'the spent line changes nothing');
});

test('two lanes accept regressions from one base; the union of their ledgers checks green on the merged tree', () => {
  const f = GREEN(fixture());
  f.gd('project/features/a/big.gd', 280);
  f.gd('project/features/a/mid.gd', 205);
  assert.ok(f.accept('lane A grows big').ok);
  const laneA = readFileSync(f.ledgerPath, 'utf8');
  rmSync(f.ledgerPath);
  f.gd('project/features/a/big.gd', 275); // lane B branches from the base tree
  f.gd('project/features/a/mid.gd', 220);
  f.put('project/dev/n40_probe/p.gd', 'extends Node\n');
  assert.ok(f.accept('lane B adds a probe').ok);
  const laneB = readFileSync(f.ledgerPath, 'utf8');
  writeFileSync(f.ledgerPath, laneA + laneB); // merge=union: both sides' lines, no conflict
  f.gd('project/features/a/big.gd', 280); // the merged tree holds both lanes' changes
  f.gd('project/features/a/mid.gd', 205);
  const c = f.check();
  assert.ok(c.ok, c.issues.join('\n'));
  assert.deepEqual(readLedger(f.ledgerPath).map((e) => `${e.metric} ${e.file}`).sort(), [
    'dev_loc project/dev/n40_probe', 'files_near_cap project/features/a/big.gd',
    'files_past_soft_cap project/features/a/big.gd', 'lane_named_dev_dirs project/dev/n40_probe',
  ]);
});

test('a v1 baseline converts to numbers plus legacy ledger lines, keeping every reason', () => {
  const v1 = { schema: 'gtai.debt-baseline/1', metrics: {
    dev_loc: { files: { 'project/dev/a': 3 }, total: 3, accepted: ['2026-11-06: d8 chars: a probe (dev_loc 18080 -> 18115)', 'free text'] },
    files_near_cap: { files: {}, total: 0 },
  } };
  const { baseline, legacy } = toV2(v1);
  assert.equal(baseline.schema, 'gtai.debt-baseline/2');
  assert.deepEqual(baseline.metrics.dev_loc, { files: { 'project/dev/a': 3 }, total: 3 });
  assert.equal(legacy.length, 2);
  assert.deepEqual(legacy[0], { branch: 'legacy', date: '2026-11-06', file: null, from: 18080, legacy: true, metric: 'dev_loc', reason: 'd8 chars: a probe', to: 18115 });
  assert.equal(legacy[1].reason, 'free text');
});

test('LANE_NAME knows lane prefixes and lane suffixes, not functional names', () => {
  for (const d of ['n7_melee', 'foes_n31', 'routes_n36', 'fight-n33', 'night', '2026-11-30']) assert.ok(LANE_NAME.test(d), d);
  for (const d of ['gauntlet', 'arena', 'bench', 'ghost-forms', 'test_menu']) assert.ok(!LANE_NAME.test(d), d);
});

test('a lane answers for its own debt: a rise in a file it did not change is inherited, named, and does not fail; its own still fails', () => {
  const f = GREEN(fixture());
  f.gd('project/features/a/mid.gd', 231);          // came with the merge the lane stands on
  f.put('project/dev/tool/extra.gd', 'extends Node\n'.repeat(30));   // dev_loc is keyed by the folder
  const mine = new Set(['project/dev', 'project/dev/tool', 'project/dev/tool/extra.gd']);
  const own = (p) => mine.has(p);
  const c = f.check(own);
  assert.equal(c.ok, false);
  assert.ok(c.issues.join('\n').includes('project/dev/tool grew from'), c.issues.join('\n'));
  assert.equal(c.issues.join('\n').includes('mid.gd'), false, 'the inherited line is not an issue');
  assert.ok(c.notes.some((n) => /^inherited, not this lane's .*: files_past_soft_cap: project\/features\/a\/mid\.gd grew from 220 to 231 lines$/.test(n)), c.notes.join('\n'));
  assert.match(c.note, /^1 inherited rise\(s\) left for the merge: files_past_soft_cap: project\/features\/a\/mid\.gd grew from 220 to 231/);
  // the lane signs for its own line only
  const a = f.accept('the extra dev file is deliberate', { own });
  assert.deepEqual(a.issues, ['accepted: dev_loc project/dev/tool 4 -> 34', 'not accepted, inherited (--all signs for it too): files_past_soft_cap: project/features/a/mid.gd grew from 220 to 231 lines']);
  assert.deepEqual(readLedger(f.ledgerPath).map((l) => l.file), ['project/dev/tool']);
  assert.equal(f.check(own).ok, true, 'the lane can commit: what is left is the merge\'s');
  assert.equal(f.check(null).ok, false, 'on the integration branch the same tree is still red: the fold has to answer');
  const all = f.accept('the merge folds it', { all: true });
  assert.deepEqual(all.issues, ['accepted: files_past_soft_cap project/features/a/mid.gd 220 -> 231']);
  assert.equal(f.check(null).ok, true);
});

test('ownChanges: what a lane changed since its night\'s integration branch (committed, staged, edited, untracked), folders included; null off a lane', () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-debt-fixture-'));
  made.push(dir);
  const git = (...args) => execFileSync('git', ['-C', dir, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
  const put = (path, text) => { mkdirSync(dirname(join(dir, path)), { recursive: true }); writeFileSync(join(dir, path), text); };
  git('init', '-q', '-b', 'main');
  git('config', 'user.email', 't@t'); git('config', 'user.name', 't'); git('config', 'commit.gpgsign', 'false');
  for (const p of ['project/features/squad/arena_squad.gd', 'project/features/fx/a.gd', 'project/dev/frames/x.gd', 'project/features/fx/b.gd']) put(p, 'base\n');
  git('add', '.'); git('commit', '-q', '-m', 'the merge every lane stands on');
  git('branch', 'int-n7');
  assert.equal(ownChanges(dir), null, 'main is no lane');
  git('checkout', '-q', '-b', 'n7-impact');
  put('project/features/fx/a.gd', 'committed\n'); git('add', '.'); git('commit', '-q', '-m', 'n7(impact): a');
  put('project/features/fx/b.gd', 'staged\n'); git('add', 'project/features/fx/b.gd');
  put('project/dev/frames/x.gd', 'edited, not staged\n');
  put('project/dev/n7_impact/new.gd', 'untracked\n');
  const own = ownChanges(dir);
  assert.deepEqual(['project/features/fx/a.gd', 'project/features/fx/b.gd', 'project/dev/frames/x.gd', 'project/dev/n7_impact/new.gd', 'project/dev/frames', 'project/dev/n7_impact', 'project/features/squad/arena_squad.gd', 'project/features/squad'].map(own),
    [true, true, true, true, true, true, false, false]);
  git('checkout', '-q', '-b', 'rehearse-n7-123');
  assert.equal(ownChanges(dir), null, 'a rehearsal branch is judged whole');
  git('checkout', '-q', 'int-n7');
  assert.equal(ownChanges(dir), null, 'the integration branch is judged whole: the fold answers');
  git('checkout', '-q', '-b', 'n8-solo');
  assert.equal(ownChanges(dir), null, 'a lane with no int-<night> branch answers for everything');
});
