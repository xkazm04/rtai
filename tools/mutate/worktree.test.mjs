import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmdirSync, unlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { SNAPSHOT_SKIP } from '../lib/checkout.mjs';
import { LOCK, MARKER, SIDECAR, UnsafePath, assertSafe, defaultWorktreePath, ensureWorktree, removeWorktree, repairSidecars, restoreFile,
  writeSidecar } from './worktree.mjs';

// The fixtures are absolute paths of the host OS: a drive-letter path is not absolute on Linux (CI),
// and only Windows folds case and backslashes (the module's norm()).
const WIN = process.platform === 'win32';
const HOME = WIN ? 'C:/Users/kazda' : '/home/kazda';
const ROOT = `${HOME}/kiro/gtai`;
const TMP = tmpdir();
const slash = (p) => p.replace(/\\/g, '/');
const ident = (p) => p; // fixture paths do not exist: no symlink resolution
const opts = (extra = {}) => ({ root: ROOT, tmp: TMP, realpath: ident, ...extra });
const KIRO = { tmp: `${HOME}/kiro` }; // a fake temp dir so repo-internal fixtures reach the right check

test('default path is under the temp dir, stable per root, differs per root', () => {
  const p = defaultWorktreePath(ROOT);
  assert.match(slash(p), /\/gtai-mutate-[0-9a-f]{8}$/);
  assert.equal(p, defaultWorktreePath(WIN ? 'c:\\Users\\kazda\\kiro\\gtai\\' : `${ROOT}/`));
  assert.notEqual(p, defaultWorktreePath(WIN ? 'C:/other/repo' : '/other/repo'));
  assert.doesNotThrow(() => assertSafe(p, opts()));
});

test('refuses the repo root', () => {
  assert.throws(() => assertSafe(ROOT, opts(KIRO)), /repo root/);
  assert.throws(() => assertSafe(WIN ? 'c:\\Users\\kazda\\kiro\\gtai\\' : `${ROOT}/`, opts(KIRO)), UnsafePath);
});

test('refuses paths inside the repo root (project/, build/, tools/)', () => {
  for (const sub of ['project', 'build/mutate', 'tools/mutate/x']) {
    assert.throws(() => assertSafe(`${ROOT}/${sub}`, opts(KIRO)), /inside the repo root/);
  }
});

test('refuses gtai-wt lane worktrees', () => {
  for (const lane of ['d6-combat-notes', 'n7-king/project', '']) {
    assert.throws(() => assertSafe(`${HOME}/kiro/gtai-wt/${lane}`, opts(KIRO)), /gtai-wt/);
  }
  assert.throws(() => assertSafe(`${TMP}/gtai-wt/x`, opts()), /gtai-wt/);
});

test('refuses anything outside the OS temp dir', () => {
  const outside = WIN ? ['D:/elsewhere/gtai-mutate-abcd1234', 'C:/Windows/System32', `${HOME}/Desktop/wt`]
    : ['/elsewhere/gtai-mutate-abcd1234', '/usr/bin', `${HOME}/Desktop/wt`];
  for (const p of outside) {
    assert.throws(() => assertSafe(p, opts()), /not under the OS temp dir/);
  }
  assert.throws(() => assertSafe(TMP, opts()), /not under the OS temp dir/, 'the temp dir itself');
  assert.throws(() => assertSafe('relative/path', opts()), /not an absolute path/);
  assert.throws(() => assertSafe('', opts()), UnsafePath);
});

test('a symlink-style escape is judged by the real path', () => {
  const real = (p) => (p.endsWith('link') ? ROOT : p);
  assert.throws(() => assertSafe(`${TMP}/link`, opts({ realpath: real })), /repo root/);
});

test('removal and reuse require the marker, and the marker must belong to this checkout', () => {
  const dir = mkdtempSync(join(TMP, 'gtai-mutate-test-'));
  try {
    assert.throws(() => assertSafe(dir, { root: ROOT, tmp: TMP, requireMarker: true }), /no \.gtai-mutate-worktree marker/);
    assert.throws(() => removeWorktree({ root: ROOT, path: dir }), /marker/);
    writeFileSync(join(dir, MARKER), JSON.stringify({ root: 'C:/some/other/repo' }));
    assert.throws(() => assertSafe(dir, { root: ROOT, tmp: TMP, requireMarker: true }), /another checkout/);
    writeFileSync(join(dir, MARKER), JSON.stringify({ root: ROOT }));
    assert.doesNotThrow(() => assertSafe(dir, { root: ROOT, tmp: TMP, requireMarker: true }));
    assert.ok(existsSync(dir), 'the refusals deleted nothing');
  } finally {
    try { unlinkSync(join(dir, MARKER)); } catch { /* absent */ }
    rmdirSync(dir);
  }
});

test('sidecar crash repair restores the original bytes and removes the sidecar', () => {
  const wt = mkdtempSync(join(TMP, 'gtai-mutate-test-'));
  const dir = join(wt, 'project', 'core');
  mkdirSync(dir, { recursive: true });
  const file = join(dir, 'a.gd');
  const original = Buffer.from('func f() -> bool:\r\n\treturn a < b\r\n', 'utf8');
  try {
    writeSidecar(file, original);
    writeFileSync(file, 'func f() -> bool:\r\n\treturn a >= b\r\n'); // the "crash" left a mutant behind
    const repaired = repairSidecars(wt);
    assert.deepEqual(repaired.map(slash), [slash(file)]);
    assert.ok(readFileSync(file).equals(original));
    assert.ok(!existsSync(file + SIDECAR));
    assert.deepEqual(repairSidecars(wt), []);
    writeFileSync(file, 'x');
    restoreFile(file, original);
    assert.ok(readFileSync(file).equals(original));
  } finally {
    unlinkSync(file);
    rmdirSync(dir);
    rmdirSync(join(wt, 'project'));
    rmdirSync(wt);
  }
});

test('a live lock protects the running fault and its sidecar from startup repair', { skip: SNAPSHOT_SKIP }, () => {
  const wt = mkdtempSync(join(TMP, 'gtai-mutate-test-'));
  const dir = join(wt, 'project');
  const file = join(dir, 'target.gd');
  mkdirSync(dir);
  try {
    writeFileSync(join(wt, MARKER), JSON.stringify({ root: process.cwd() }));
    writeFileSync(join(wt, LOCK), String(process.ppid));
    writeSidecar(file, Buffer.from('original'));
    writeFileSync(file, 'live fault');
    assert.throws(() => ensureWorktree({ root: process.cwd(), path: wt }), /another mutate run/);
    assert.equal(readFileSync(file, 'utf8'), 'live fault');
    assert.equal(readFileSync(file + SIDECAR, 'utf8'), 'original');
  } finally {
    for (const p of [file, file + SIDECAR, join(wt, LOCK), join(wt, MARKER)]) if (existsSync(p)) unlinkSync(p);
    rmdirSync(dir);
    rmdirSync(wt);
  }
});
