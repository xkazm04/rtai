import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, test } from 'node:test';
import { current, FILE, mustWait, release, reserve, waitForReservation } from './reservation.mjs';
import { parse } from '../perf/reserve.mjs';

const made = [];
const dir = () => {
  const d = mkdtempSync(join(tmpdir(), 'gtai-resv-'));
  made.push(d);
  return d;
};
after(() => { for (const d of made) rmSync(d, { recursive: true, force: true }); });
const ALIVE = (pids) => (pid) => pids.has(pid);

test('a reservation holds, is capped at 60 min, and only its holder releases it', () => {
  const d = dir();
  const r = reserve({ minutes: 90, reason: 'W1', pid: 7, dir: d, now: 0, alive: ALIVE(new Set([7])) });
  assert.equal(r.until, 60 * 60000);
  assert.equal(r.capped, true);
  assert.match(reserve({ minutes: 5, reason: 'x', pid: 8, dir: d, now: 1, alive: ALIVE(new Set([7, 8])) }).error, /held by pid 7/);
  assert.equal(release({ pid: 8, dir: d, now: 1, alive: ALIVE(new Set([7, 8])) }), false);
  assert.equal(release({ pid: 7, dir: d, now: 1, alive: ALIVE(new Set([7])) }), true);
  assert.equal(existsSync(join(d, FILE)), false);
});

test('a dead holder, a past until or a torn file is no reservation', () => {
  const d = dir();
  reserve({ minutes: 10, reason: 'W', pid: 7, dir: d, now: 0, alive: () => true });
  assert.equal(current({ dir: d, now: 1, alive: () => false }), null, 'dead holder');
  reserve({ minutes: 10, reason: 'W', pid: 7, dir: d, now: 0, alive: () => true });
  assert.equal(current({ dir: d, now: 10 * 60000, alive: () => true }), null, 'past until');
  writeFileSync(join(d, FILE), '{"pid":');
  assert.equal(current({ dir: d, now: 0, alive: () => true }), null, 'torn');
  assert.equal(existsSync(join(d, FILE)), false, 'reaped');
});

test('who waits: other kinds wait; perf kinds, the holder children and the escape do not', () => {
  const r = { token: 'abc', until: 1e12, pid: 1 };
  assert.equal(mustWait(r, 'scenarios', {}), true);
  assert.equal(mustWait(r, 'unit', {}), true);
  assert.equal(mustWait(r, 'fight-gate', {}), false);
  assert.equal(mustWait(r, 'bench', {}), false);
  assert.equal(mustWait(r, 'unit', { GTAI_RESERVATION: 'abc' }), false);
  assert.equal(mustWait(r, 'unit', { GTAI_RESERVATION: 'zzz' }), true);
  assert.equal(mustWait(r, 'unit', { GTAI_IGNORE_RESERVATION: '1' }), false);
  assert.equal(mustWait(null, 'unit', {}), false);
});

test('a waiter is released when the time is up, or when the holder dies, never later', async () => {
  const d = dir();
  let t = 0;
  reserve({ minutes: 2, reason: 'W', pid: 7, dir: d, now: 0, alive: () => true });
  const logs = [];
  const waited = await waitForReservation({
    kind: 'unit', env: {}, dir: d, now: () => t, sleep: async (ms) => { t += ms; }, pollMs: 10000, log: (l) => logs.push(l), alive: () => true,
  });
  assert.equal(waited, 2 * 60000);
  assert.ok(logs[0].includes('ETA 2 min'));
  reserve({ minutes: 30, reason: 'W', pid: 9, dir: d, now: t, alive: () => true });
  const t1 = t;
  let alive = true;
  const w2 = await waitForReservation({
    kind: 'unit', env: {}, dir: d, now: () => t, pollMs: 10000, log: () => {}, alive: () => alive,
    sleep: async (ms) => { t += ms; if (t - t1 >= 20000) alive = false; },
  });
  assert.equal(w2, 20000, 'the holder died after 20 s');
});

test('a dead holder never blocks anyone', async () => {
  const d = dir();
  reserve({ minutes: 30, reason: 'W', pid: 7, dir: d, now: 0, alive: () => true });
  const w = await waitForReservation({ kind: 'unit', env: {}, dir: d, now: () => 0, sleep: async () => { throw new Error('slept'); }, alive: () => false });
  assert.equal(w, 0);
});

test('reserve.mjs argument parsing', () => {
  assert.deepEqual(parse(['--minutes=30', '--reason=W1', '--', 'node', 'x.mjs']).command, ['node', 'x.mjs']);
  assert.equal(parse(['--status']).status, true);
  assert.match(parse(['--minutes=3']).error, /give -- <command>/);
  assert.match(parse(['--bogus']).error, /unknown argument/);
});
