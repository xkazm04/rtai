// sum.mjs over real git histories: an integration branch, lanes that sign what they add, merges.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { cpSync, mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, sep } from 'node:path';
import { test } from 'node:test';
import { acceptRegression, check, update } from './debt.mjs';
import { parseSteps } from './sum.mjs';

const made = [];
const temp = () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-debt-sum-'));
  made.push(dir);
  return dir;
};
test.after(() => {
  for (const r of made) {
    assert.ok(r.startsWith(tmpdir()) && r.split(sep).some((s) => s.startsWith('gtai-debt-sum-')));
    rmSync(r, { recursive: true, force: true });
  }
});

function repo(root) {
  const git = (...args) => execFileSync('git', ['-C', root, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
  const paths = { root, baselinePath: join(root, 'tools/debt/baseline.json'), ledgerPath: join(root, 'tools/debt/accepted.jsonl') };
  const put = (path, text) => {
    mkdirSync(dirname(join(root, path)), { recursive: true });
    writeFileSync(join(root, path), text);
  };
  const r = {
    ...paths, git, put,
    gd: (path, lines) => put(path, 'var x: int = 0\n'.repeat(lines)),
    rm: (path) => rmSync(join(root, path)),
    commit: (message) => { git('add', '-A'); git('commit', '-q', '--allow-empty', '-m', message); },
    on: (branch) => git('checkout', '-q', branch),
    lane(name, from = 'int-n7') { git('checkout', '-q', '-b', name, from); },
    sign(reason = 'deliberate') {
      const res = acceptRegression({ ...paths, reason, now: '2026-01-03' });
      assert.ok(res.ok, res.issues.join('\n'));
      r.commit(`sign: ${reason}`);
    },
    merge(branch) { git('checkout', '-q', 'int-n7'); git('merge', '-q', '--no-ff', '-m', `merge ${branch}`, branch); },
    check: (opts = {}) => check({ ...paths, own: null, ...opts }),
    fold() {
      const res = update({ ...paths });
      assert.ok(res.ok, res.issues.join('\n'));
      put('tools/debt/baseline.json', JSON.stringify(res.baseline, null, 2));
      r.commit('fold');
    },
  };
  return r;
}

/** int-n7 with a shared dev folder of 1000 lines and a 220-line file, folded into the baseline; built once. */
let template = null;
function fixture() {
  if (!template) {
    template = temp();
    const t = repo(template);
    t.git('init', '-q', '-b', 'int-n7');
    for (const [k, v] of [['user.email', 't@t'], ['user.name', 't'], ['commit.gpgsign', 'false'], ['core.autocrlf', 'false']]) t.git('config', k, v);
    t.put('.gitattributes', 'tools/debt/accepted.jsonl merge=union\n');
    for (let i = 0; i < 10; i++) t.gd(`project/dev/shared/base${i}.gd`, 100);
    t.gd('project/features/a/big.gd', 220);
    t.put('project/features/a/uses.gd', 'var u: String = "res://dev/shared/"\n');
    t.put('tools/debt/accepted.jsonl', '');
    t.fold();
  }
  const root = temp();
  cpSync(template, root, { recursive: true });
  return repo(root);
}
const ok = (r, why) => {
  const c = r.check();
  assert.ok(c.ok, `${why}\n${c.issues.join('\n')}`);
  return c;
};
const red = (r, needle, opts) => {
  const c = r.check(opts);
  assert.equal(c.ok, false, `expected red: ${needle}`);
  assert.ok(c.issues.join('\n').includes(needle), c.issues.join('\n'));
};
/** A lane from int-n7 that adds `lines` to the shared folder (and signs them). */
function piece(r, name, lines, { from = 'int-n7', signed = true } = {}) {
  r.lane(name, from);
  r.gd(`project/dev/shared/${name}.gd`, lines);
  r.commit(name);
  if (signed) r.sign(name);
}
const example = (r) => {
  piece(r, 'n7-a', 200);
  piece(r, 'n7-b', 150);
  r.gd('project/dev/shared/n7-b2.gd', 150);
  r.commit('b grows');
  r.sign('n7-b');
  r.merge('n7-a');
  r.merge('n7-b');
};

test('baseline 1000, A signs 1200, B signs 1300: merged 1500 is accepted without a new line, 1501 is not', () => {
  const r = fixture();
  example(r);
  const c = ok(r, 'the merged sum');
  assert.ok(c.notes.some((n) => n.includes('project/dev/shared grew from 1000 to 1500') && n.includes('sum of what merged branches signed; holds on int-* only')), c.notes.join('\n'));
  red(r, 'grew from 1000 to 1500', { branch: 'main' });
  r.lane('n7-next');
  red(r, 'grew from 1000 to 1500');
  r.on('int-n7');
  r.gd('project/dev/shared/one.gd', 1);
  r.git('add', '-A');
  red(r, 'grew from 1000 to 1501');
  r.commit('one more line');
  red(r, 'grew from 1000 to 1501');
  r.rm('project/dev/shared/one.gd');
  r.commit('taken back');
  ok(r, 'shrinking what was not signed pays it off');
});

test('the merge in progress counts, and --update on the integration branch folds the sum', () => {
  const r = fixture();
  piece(r, 'n7-a', 200);
  piece(r, 'n7-b', 180);
  r.merge('n7-a');
  r.git('merge', '-q', '--no-ff', '--no-commit', 'n7-b');
  ok(r, 'B merged, not yet committed');
  r.commit('merge n7-b');
  r.fold();
  ok(r, 'folded');
  r.gd('project/dev/shared/free.gd', 1);
  r.commit('unsigned after the fold');
  red(r, 'grew from 1380 to 1381');
});

test('B started from a tree that already holds A: only what B added counts, not its whole total again', () => {
  const r = fixture();
  piece(r, 'n7-a', 200);
  r.merge('n7-a');
  piece(r, 'n7-b', 100);
  piece(r, 'n7-c', 50, { from: 'int-n7' });
  r.merge('n7-b');
  r.merge('n7-c');
  ok(r, '1000 + 200 + 100 + 50');
  r.gd('project/dev/shared/free.gd', 150);
  r.commit('unsigned: from + from would have had room up to 1650');
  red(r, 'grew from 1000 to 1500');
});

test('two lines of one branch are two versions of it, not a sum', () => {
  const r = fixture();
  piece(r, 'n7-a', 200);
  piece(r, 'n7-b', 180);
  r.gd('project/dev/shared/b-more.gd', 2);
  r.commit('b grows');
  r.sign('b again');
  assert.equal(readFileSync(r.ledgerPath, 'utf8').split('\n').filter((l) => l.includes('"n7-b"') && l.includes('dev_loc')).length, 2);
  r.merge('n7-a');
  r.merge('n7-b');
  ok(r, '1000 + 200 + 182');
  r.gd('project/dev/shared/free.gd', 1);
  r.commit('unsigned');
  red(r, 'grew from 1000 to 1383');
});

test('a rise nobody signed stays red: a lane without a line, and lines added while resolving a signed merge', () => {
  const r = fixture();
  piece(r, 'n7-a', 200);
  piece(r, 'n7-b', 180, { signed: false });
  r.merge('n7-a');
  r.merge('n7-b');
  red(r, 'grew from 1000 to 1380');
  const s = fixture();
  piece(s, 'n7-a', 200);
  piece(s, 'n7-b', 180);
  s.merge('n7-a');
  s.git('merge', '-q', '--no-ff', '--no-commit', 'n7-b');
  s.gd('project/dev/shared/extra.gd', 5);
  s.commit('merge n7-b, with five lines of its own');
  red(s, 'grew from 1000 to 1385');
});

test('a metric that shrank hands out no room: before the merge and after it', () => {
  const r = fixture();
  piece(r, 'n7-a', 200);
  r.gd('project/dev/shared/n7-a.gd', 50);
  r.commit('a shrinks after it signed 1200');
  piece(r, 'n7-b', 180);
  r.merge('n7-a');
  r.merge('n7-b');
  ok(r, '1230');
  r.gd('project/dev/shared/free.gd', 100);
  r.commit('unsigned: two signatures would have had room up to 1380');
  red(r, 'grew from 1000 to 1330');
  const u = fixture();
  piece(u, 'n7-c', 100, { signed: false });
  piece(u, 'n7-a', 200);
  u.gd('project/dev/shared/n7-a.gd', 10);
  u.commit('a shrinks after it signed 1200');
  piece(u, 'n7-b', 150);
  u.merge('n7-c');
  u.merge('n7-a');
  u.merge('n7-b');
  red(u, 'grew from 1000 to 1260'); // the old line of 1200 does not forgive C's unsigned hundred
  const s = fixture();
  example(s);
  s.rm('project/dev/shared/n7-a.gd');
  s.commit('A is taken out again: 1300');
  ok(s, "B's own line still says 1300");
  s.gd('project/dev/shared/free.gd', 200);
  s.commit('unsigned, into the room A left');
  red(s, 'grew from 1000 to 1500');
});

test('two pieces that grow one file: what each added counts', () => {
  const r = fixture();
  const grow = (name, at, more) => {
    r.lane(name);
    const lines = 'var x: int = 0\n'.repeat(220).split('\n').slice(0, -1);
    lines.splice(at, 0, ...Array(more).fill(`var ${name.replace('-', '_')}: int = 0`));
    r.put('project/features/a/big.gd', `${lines.join('\n')}\n`);
    r.commit(name);
    r.sign(name);
  };
  grow('n7-a', 10, 10);
  grow('n7-b', 200, 15);
  r.merge('n7-a');
  r.merge('n7-b');
  ok(r, '220 + 10 + 15');
  const path = 'project/features/a/big.gd';
  r.put(path, `${readFileSync(join(r.root, path), 'utf8')}var y: int = 0\n`);
  r.commit('unsigned');
  red(r, 'big.gd grew from 220 to 246');
});

test('parseSteps counts .gd lines and new ledger lines per commit, headers aside', () => {
  const patch = ['\x01aaa\tp1 p2', '', 'diff --git a/tools/debt/accepted.jsonl b/tools/debt/accepted.jsonl', '--- a/tools/debt/accepted.jsonl',
    '+++ b/tools/debt/accepted.jsonl', '@@ -1,0 +2 @@', '+{"metric":"dev_loc","to":3}', 'diff --git a/project/dev/a/x.gd b/project/dev/a/x.gd',
    'new file mode 100644', '--- /dev/null', '+++ b/project/dev/a/x.gd', '@@ -0,0 +1,2 @@', '+++counter', '+b', 'diff --git a/project/dev/a/x.json b/project/dev/a/x.json',
    '@@ -0,0 +1 @@', '+{}'].join('\n');
  assert.deepEqual(parseSteps(patch), [{ rev: 'aaa', parents: ['p1', 'p2'], delta: 2, lines: [{ metric: 'dev_loc', to: 3 }] }]);
});
