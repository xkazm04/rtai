import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { LOCK } from './worktree.mjs';
import { STALE_HOURS, lockPid, sweepStale, staleRows } from './sweep.mjs';

const H = 3600_000;
const NOW = 100 * H;
const alive = (pid) => pid === 7;

test('a live lock always keeps the copy, however old', () => {
  assert.deepEqual(staleRows([{ path: '/t/a', mtimeMs: 0, pid: 7 }], { nowMs: NOW, maxIdleMs: H, alive }), []);
});

test('a dead lock is a killed run: stale at once, even when fresh', () => {
  const rows = [{ path: '/t/a', mtimeMs: NOW, pid: 9 }];
  assert.deepEqual(staleRows(rows, { nowMs: NOW, maxIdleMs: H, alive }), rows);
});

test('no lock: stale only after the idle limit', () => {
  const young = { path: '/t/young', mtimeMs: NOW - H / 2, pid: null };
  const old = { path: '/t/old', mtimeMs: NOW - 2 * H, pid: null };
  assert.deepEqual(staleRows([young, old], { nowMs: NOW, maxIdleMs: H, alive }), [old]);
});

test('the run\'s own worktree is never chosen, compared case- and slash-blind', () => {
  // Backslashes separate only on Windows; elsewhere the same row is spelled with a doubled and a trailing slash.
  const [path, self] = process.platform === 'win32' ? ['C:\\Tmp\\gtai-mutate-aa', 'c:/tmp/gtai-mutate-aa']
    : ['/Tmp//gtai-mutate-aa/', '/tmp/gtai-mutate-aa'];
  assert.deepEqual(staleRows([{ path, mtimeMs: 0, pid: null }], { nowMs: NOW, maxIdleMs: H, alive, self }), []);
});

test('lockPid reads a positive integer and nothing else', () => {
  assert.equal(lockPid('/x', () => ' 42\n'), 42);
  assert.equal(lockPid('/x', () => 'abc'), null);
  assert.equal(lockPid('/x', () => '0'), null);
  assert.equal(lockPid('/x', () => { throw new Error('ENOENT'); }), null);
});

test('the default idle limit is two hours', () => assert.equal(STALE_HOURS, 2));

test('sweepStale removes a killed scratch copy and an idle one, keeps a live and a young one, never touches Temp without a marker', (t) => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-sweeptest-root-'));
  const tmp = mkdtempSync(join(tmpdir(), 'gtai-sweeptest-tmp-'));
  t.after(() => { rmSync(root, { recursive: true, force: true }); rmSync(tmp, { recursive: true, force: true }); });
  const base = join(root, 'build', 'mutate');
  const mk = (name, { pid = null, ageH = 0 } = {}) => {
    const p = join(base, name);
    mkdirSync(p, { recursive: true });
    writeFileSync(join(p, 'f.gd'), 'x');
    if (pid !== null) writeFileSync(join(p, LOCK), String(pid));
    const s = (Date.now() - ageH * H) / 1000;
    utimesSync(p, s, s);
    return p;
  };
  const killed = mk('scratch-killed', { pid: 2147483646 });
  const idle = mk('scratch-idle', { ageH: 3 });
  const live = mk('scratch-live', { pid: process.pid, ageH: 10 });
  const young = mk('scratch-young', { ageH: 0.5 });
  const other = mk('not-scratch', { ageH: 10 });
  const unmarked = join(tmp, 'gtai-mutate-0000beef');
  mkdirSync(unmarked);
  utimesSync(unmarked, 0, 0);
  const r = sweepStale({ root, tmp, maxIdleMs: 2 * H });
  assert.deepEqual(r.failed, []);
  assert.deepEqual(r.removed.sort(), [idle, killed].sort());
  for (const p of [live, young, other, unmarked]) assert.ok(existsSync(p), p);
  for (const p of [killed, idle]) assert.ok(!existsSync(p), p);
});
