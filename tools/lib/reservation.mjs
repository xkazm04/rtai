// PF-14: the perf window's reservation. While a live reservation exists, every runGodot of a non-perf
// kind waits (tools/lib/godot.mjs), so a timing taken inside the window runs on a quiet machine.
//   file:  <run ledger dir>/reservation.lock  {pid, token, until, reason, start, branch, worktree}
//          (`.lock`, not `.json`: the ledger reads every *.json there as a run entry)
// A dead holder pid, a past `until` or an unreadable file is no reservation (and the file is
// reaped). The holder's own children carry GTAI_RESERVATION=<token> and never wait; perf kinds
// never wait; GTAI_IGNORE_RESERVATION=1 is the director's escape. A waiter never waits past
// `until`. Hard cap: MAX_MINUTES per reservation.
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { randomBytes } from 'node:crypto';
import { branchOf, ledgerDir, pidAlive } from './run_ledger.mjs';
import { ROOT } from './repo.mjs';

export const FILE = 'reservation.lock';
export const MAX_MINUTES = 60;
/** Run kinds that belong to the window and never wait (runGodot `name`, or the -s script's name). */
export const PERF_KINDS = /^(perf|fight-gate|bench|check-counters|handheld|nightly|rig_bench)/;

const realSleep = (ms) => new Promise((r) => setTimeout(r, ms));

/** The live reservation, or null (a dead holder, a past `until` or a torn file is reaped). */
export function current({ dir = ledgerDir(), now = Date.now(), alive = pidAlive } = {}) {
  const file = join(dir, FILE);
  let r;
  try {
    r = JSON.parse(readFileSync(file, 'utf8'));
  } catch (e) {
    if (e.code !== 'ENOENT') rmSync(file, { force: true });
    return null;
  }
  if (!r || !alive(r.pid) || !(now < r.until)) {
    rmSync(file, { force: true });
    return null;
  }
  return r;
}

/** Takes the reservation for `minutes` (capped at MAX_MINUTES) held by `pid`; returns it, or
 *  {error} when another live holder has it. */
export function reserve({ minutes, reason, pid = process.pid, dir = ledgerDir(), now = Date.now(), root = ROOT, alive = pidAlive } = {}) {
  if (!(minutes > 0)) return { error: 'reserve: --minutes must be > 0' };
  if (!reason) return { error: 'reserve: --reason is required' };
  const held = current({ dir, now, alive });
  if (held && held.pid !== pid) return { error: `reserve: held by pid ${held.pid} (${held.reason}) until ${new Date(held.until).toISOString()}` };
  mkdirSync(dir, { recursive: true });
  const r = {
    pid, token: randomBytes(6).toString('hex'), start: now, until: now + Math.min(minutes, MAX_MINUTES) * 60000,
    reason, branch: branchOf(root), worktree: root, capped: minutes > MAX_MINUTES,
  };
  writeFileSync(join(dir, FILE), JSON.stringify(r));
  return r;
}

/** Removes the reservation if `pid` holds it; true when removed. */
export function release({ pid = process.pid, dir = ledgerDir(), now = Date.now(), alive = pidAlive } = {}) {
  const r = current({ dir, now, alive });
  if (!r || r.pid !== pid) return false;
  rmSync(join(dir, FILE), { force: true });
  return true;
}

/** True when a run of `kind` started from `env` must wait for `r`. */
export function mustWait(r, kind, env = process.env) {
  if (!r) return false;
  if (env.GTAI_IGNORE_RESERVATION === '1') return false;
  if (env.GTAI_RESERVATION && env.GTAI_RESERVATION === r.token) return false;
  return !PERF_KINDS.test(String(kind ?? ''));
}

/** Waits while a reservation holds the machine against `kind`. Prints one ETA line a minute.
 *  Never waits past the reservation's `until`. Resolves the ms waited. */
export async function waitForReservation({ kind, env = process.env, dir = ledgerDir(), now = () => Date.now(), sleep = realSleep,
  pollMs = 5000, log = (l) => console.error(l), alive = pidAlive } = {}) {
  const t0 = now();
  let lastLog = -Infinity;
  for (;;) {
    const r = current({ dir, now: now(), alive });
    if (!mustWait(r, kind, env)) return now() - t0;
    const left = r.until - now();
    if (now() - lastLog >= 60000) {
      lastLog = now();
      log(`reservation: ${kind} waits for the perf window (${r.reason}, pid ${r.pid}); ETA ${Math.ceil(left / 60000)} min (GTAI_IGNORE_RESERVATION=1 skips)`);
    }
    await sleep(Math.max(1, Math.min(pollMs, left)));
  }
}
