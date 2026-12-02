import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, utimesSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, join } from 'node:path';
import test from 'node:test';
import { survey, verdict } from './sweep.mjs';

test('verdict: live, locked and lock-held rows are kept; only old idle ones are stale', () => {
  const base = { ageH: 10, registered: false, locked: false, live: false, lockAlive: false };
  assert.equal(verdict(base), 'stale');
  assert.match(verdict({ ...base, live: true }), /live run/);
  assert.match(verdict({ ...base, locked: true }), /locked/);
  assert.match(verdict({ ...base, lockAlive: true }), /mutate lock/);
  assert.match(verdict({ ...base, ageH: 1 }), /younger/);
});

test('survey lists gtai-* dirs only, ages them, and never calls a live run root stale', (t) => {
  const tmp = mkdtempSync(join(tmpdir(), 'gtai-sweeptest-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));
  for (const d of ['gtai-gate-old', 'gtai-mutate-live', 'gtai-fresh', 'other-dir']) mkdirSync(join(tmp, d));
  const now = Date.now();
  const old = (now - 12 * 3600000) / 1000;
  utimesSync(join(tmp, 'gtai-gate-old'), old, old);
  utimesSync(join(tmp, 'gtai-mutate-live'), old, old);
  const rows = survey({ tmp, root: tmp, now, runs: [{ worktree: join(tmp, 'gtai-mutate-live') }] });
  const by = Object.fromEntries(rows.map((r) => [basename(r.path), r.verdict]));
  assert.deepEqual(Object.keys(by).sort(), ['gtai-fresh', 'gtai-gate-old', 'gtai-mutate-live']);
  assert.equal(by['gtai-gate-old'], 'stale');
  assert.match(by['gtai-mutate-live'], /live run/);
  assert.match(by['gtai-fresh'], /younger/);
});
