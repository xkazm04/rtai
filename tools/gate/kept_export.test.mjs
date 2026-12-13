// The hook's kept export (kept_export.mjs): after every kind of change it must hold exactly what a fresh export
// of the same index holds, byte for byte. Real git repos; every kept export lives in a test-owned temp folder.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { withoutGitEnv } from '../lint/lint.mjs';
import { hookExporter, keepDir, syncExport } from './kept_export.mjs';
import { lintTarget } from './precommit.mjs';
import { exportIndex, removeExport } from './staged_tree.mjs';

const env = withoutGitEnv();
const gitWith = (extra = {}) => (c, a, o) => spawnSync(c, a, { ...o, env: { ...env, ...(o?.env ?? {}), ...extra } });

function repo(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-keptexport-repo-'));
  const base = mkdtempSync(join(tmpdir(), 'gtai-keptexport-base-'));
  t.after(() => { rmSync(dir, { recursive: true, force: true }); rmSync(base, { recursive: true, force: true }); });
  const git = (...a) => execFileSync('git', ['-C', dir, ...a], { encoding: 'utf8', windowsHide: true, env });
  git('init', '-q');
  git('config', 'core.autocrlf', 'false');
  const files = { 'project/a.gd': 'a\n', 'project/sub/b.gd': 'b\n', 'tools/t.mjs': 't\n', 'project/art/i.png': 'PNG1', 'project/art/j.png': 'PNG2', 'JOURNAL.md': 'j\n', 'docs/d.md': 'd\n' };
  for (const [p, body] of Object.entries(files)) { mkdirSync(join(dir, p, '..'), { recursive: true }); writeFileSync(join(dir, p), body); }
  git('add', '.');
  git('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'x', '--no-verify');
  // A gitlink, as native/godot-cpp is: checked out as an empty folder (the first real sync re-wrote it every time).
  git('update-index', '--add', '--cacheinfo', `160000,${git('rev-parse', 'HEAD').trim()},native/sub`);
  git('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'sub', '--no-verify');
  return { dir, base, git };
}

/** {relative path: bytes as text} of every file under `root`. */
function snapshot(root) {
  const out = {};
  for (const d of readdirSync(root, { recursive: true, withFileTypes: true })) {
    if (d.isDirectory()) continue;
    const p = join(d.parentPath, d.name);
    out[p.slice(root.length + 1).replace(/\\/g, '/')] = readFileSync(p, 'latin1');
  }
  return out;
}
const dirsOf = (root) => readdirSync(root, { recursive: true, withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => join(d.parentPath, d.name).slice(root.length + 1).replace(/\\/g, '/')).sort();

/** Syncs the kept export, makes a fresh one, and asserts the two are the same files with the same bytes. */
function same(r, why) {
  const kept = syncExport(r.dir, { git: gitWith(), base: r.base });
  kept.release();
  const fresh = exportIndex(r.dir, gitWith());
  try {
    assert.deepEqual(snapshot(kept.dir), snapshot(fresh.dir), `${why}: the kept export holds the fresh export's files and bytes`);
    assert.deepEqual(dirsOf(kept.dir), dirsOf(fresh.dir), `${why}: no folder the fresh export lacks`);
    assert.equal(kept.count, fresh.count);
  } finally { removeExport(fresh.dir); }
  return kept;
}

test('kept export: the first sync is a full one, a second with nothing changed rewrites nothing; both equal a fresh export', (t) => {
  const r = repo(t);
  const first = same(r, 'first');
  assert.deepEqual([first.full, first.synced, first.removed], [true, 6, 0]);
  assert.equal(first.dir, join(keepDir(r.dir, r.base), 'tree'));
  assert.deepEqual(first.linked.map((l) => l.path).sort(), ['project/art/i.png', 'project/art/j.png'], 'binaries the tree holds unchanged are links');
  assert.equal(statSync(join(first.dir, 'project/art/i.png')).nlink, 2);
  const second = same(r, 'second');
  assert.deepEqual([second.full, second.synced, second.removed], [false, 0, 0]);
  assert.equal(existsSync(join(keepDir(r.dir, r.base), 'lock')), false, 'released');
});

test('kept export: staged edits, adds, removes, unstaged edits, a binary that differs and writes into the export all come out as the fresh export', (t) => {
  const r = repo(t);
  same(r, 'start');
  writeFileSync(join(r.dir, 'project/a.gd'), 'a2\n'); r.git('add', 'project/a.gd');
  writeFileSync(join(r.dir, 'project/a.gd'), 'a3 unstaged\n');
  mkdirSync(join(r.dir, 'project/new'), { recursive: true }); writeFileSync(join(r.dir, 'project/new/n.gd'), 'n\n'); r.git('add', 'project/new/n.gd');
  r.git('rm', '-q', 'project/sub/b.gd');
  writeFileSync(join(r.dir, 'project/untracked.gd'), 'u\n');
  let k = same(r, 'staged edit + add + remove');
  assert.deepEqual([k.synced, k.removed], [2, 1]);
  assert.equal(readFileSync(join(k.dir, 'project/a.gd'), 'utf8'), 'a2\n', 'the staged bytes, not the unstaged ones');
  assert.equal(existsSync(join(k.dir, 'project/sub')), false, 'the emptied folder went too');
  // A binary edited IN PLACE in the tree (same file, so the export's link sees it): the export gets the index's bytes.
  writeFileSync(join(r.dir, 'project/art/i.png'), 'PNG-unstaged');
  k = same(r, 'a linked binary edited in place in the tree');
  assert.equal(readFileSync(join(k.dir, 'project/art/i.png'), 'latin1'), 'PNG1');
  assert.equal(readFileSync(join(r.dir, 'project/art/i.png'), 'latin1'), 'PNG-unstaged', 'the tree is untouched');
  // A check or tool test wrote into the export: an edited file, a new file in a new folder.
  writeFileSync(join(k.dir, 'tools/t.mjs'), 'written by a test\n');
  const later = (Date.now() + 5000) / 1000;
  utimesSync(join(k.dir, 'tools/t.mjs'), later, later);
  mkdirSync(join(k.dir, 'build/x'), { recursive: true }); writeFileSync(join(k.dir, 'build/x/out.txt'), 'o');
  k = same(r, 'writes into the export');
  assert.deepEqual([k.synced, k.removed], [1, 1]);
  // A staged binary change.
  writeFileSync(join(r.dir, 'project/art/j.png'), 'PNG3'); r.git('add', 'project/art/j.png');
  same(r, 'a staged binary');
});

test('kept export: an index other than the ordinary one (GIT_INDEX_FILE, as `git commit <paths>` gives the hook) is what it holds', (t) => {
  const r = repo(t);
  same(r, 'start');
  const other = join(r.base, 'other.index');
  writeFileSync(join(r.dir, 'project/a.gd'), 'only in the other index\n');
  execFileSync('git', ['-C', r.dir, 'add', 'project/a.gd'], { env: { ...env, GIT_INDEX_FILE: other }, stdio: 'ignore' });
  execFileSync('git', ['-C', r.dir, 'read-tree', 'HEAD'], { env: { ...env, GIT_INDEX_FILE: other }, stdio: 'ignore' });
  execFileSync('git', ['-C', r.dir, 'add', 'project/a.gd'], { env: { ...env, GIT_INDEX_FILE: other }, stdio: 'ignore' });
  const k = syncExport(r.dir, { git: gitWith({ GIT_INDEX_FILE: other }), base: r.base });
  k.release();
  assert.equal(readFileSync(join(k.dir, 'project/a.gd'), 'utf8'), 'only in the other index\n');
  same(r, 'back on the ordinary index');
});

test('kept export: a sync that did not finish (no manifest) starts over; a busy lock refuses, a stale one is taken over', (t) => {
  const r = repo(t);
  const k = same(r, 'start');
  const home = keepDir(r.dir, r.base);
  rmSync(join(home, 'manifest.json'));
  writeFileSync(join(k.dir, 'project/a.gd'), 'half-written\n');
  writeFileSync(join(k.dir, 'stray.gd'), 's');
  const again = same(r, 'after an interrupted sync');
  assert.equal(again.full, true);
  const held = syncExport(r.dir, { git: gitWith(), base: r.base });
  assert.throws(() => syncExport(r.dir, { git: gitWith(), base: r.base }), /the kept export is busy/);
  const old = (Date.now() - 20 * 60000) / 1000;
  utimesSync(join(home, 'lock'), old, old);
  const taken = syncExport(r.dir, { git: gitWith(), base: r.base });
  taken.release();
  held.release();
  assert.equal(existsSync(join(home, 'lock')), false);
});

test('hookExporter: the kept export, else the fresh one (busy, an error, or GTAI_HOOK_EXPORT=fresh), saying why', () => {
  const said = [];
  const fresh = () => ({ dir: 'fresh' });
  assert.equal(hookExporter({ env: {}, fresh, sync: () => ({ dir: 'kept' }) })('c').dir, 'kept');
  assert.equal(hookExporter({ env: {}, fresh, sync: () => { throw new Error('the kept export is busy (1 t)'); }, note: (l) => said.push(l) })('c').dir, 'fresh');
  assert.deepEqual(said, ['pre-commit: kept export not used (the kept export is busy (1 t)): a fresh one']);
  assert.equal(hookExporter({ env: { GTAI_HOOK_EXPORT: 'fresh' }, fresh, sync: () => assert.fail('not asked') })('c').dir, 'fresh');
});

test('lintTarget on the kept export: says so, keeps the export after lint (the lock is released), and still names a write through a linked binary', (t) => {
  const r = repo(t);
  writeFileSync(join(r.dir, 'project/a.gd'), 'unstaged\n');
  const exporter = (cwd, git, base, drift) => syncExport(cwd, { git, base: r.base, drift });
  const target = lintTarget(r.dir, { git: gitWith(), exporter });
  assert.match(target.line, /linting the staged snapshot \(6 files, kept: written in full\) in .*gtai-hookkeep-[0-9a-f]{12}[\\/]tree$/);
  assert.deepEqual(target.written(), []);
  writeFileSync(join(target.dir, 'project/art/i.png'), 'written through the link');
  assert.deepEqual(target.written(), ['project/art/i.png']);
  target.cleanup();
  assert.ok(existsSync(target.dir), 'kept');
  assert.equal(existsSync(join(keepDir(r.dir, r.base), 'lock')), false);
  writeFileSync(join(r.dir, 'project/art/i.png'), 'PNG1');
  const next = lintTarget(r.dir, { git: gitWith(), exporter });
  assert.match(next.line, /kept: 1 file\(s\) brought up to date, 0 removed/);
  next.cleanup();
});
