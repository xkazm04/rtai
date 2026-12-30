// Soft memory budget: when an outer wrapper caps the whole run (a Windows Job Object that writes a
// status JSON every 5 s, path in GTAI_CAP_STATUS), wait until a new heavy launch fits before starting it.
// No status file, a finished run or a stale file means no cap is in force and nothing waits.
// Room is not enough: runs that look at the same instant all see it, so they pass one at a time
// (mem_ticket.mjs), and the next one only on a status written after the last one started.
// With GTAI_WAIT_LOG naming a file, every launch that had to wait adds one line to it (wait_report.mjs).
import { appendFileSync, readFileSync } from 'node:fs';
import { basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gateDir, joinQueue, lastPass, takePass } from './mem_ticket.mjs';

const STALE_MS = 60_000;
const num = (v, d) => (Number.isFinite(Number(v)) && v !== undefined && v !== '' ? Number(v) : d);

/** Reads the status file; null when no cap is in force (unset, missing, unreadable, done or stale). */
export function readStatus(env = process.env, now = Date.now()) {
  const file = env.GTAI_CAP_STATUS;
  if (!file) return null;
  try {
    const s = JSON.parse(readFileSync(file, 'utf8').replace(/^﻿/, ''));
    if (!s || s.done === true || !Number.isFinite(s.usedMB) || !Number.isFinite(s.capMB)) return null;
    const ts = Date.parse(s.ts);
    if (!Number.isFinite(ts) || now - ts > STALE_MS) return null;
    return s;
  } catch {
    return null;
  }
}

const TREE = basename(fileURLToPath(new URL('../..', import.meta.url)));
export const WAIT_SCHEMA = 'gtai.wait/1';

/** What a launch is for: tests, take, import or probe, from its label and the script that asked. */
export function purpose(label, script = process.argv[1] ?? '') {
  const by = script.replaceAll('\\', '/');
  if (/ --import\b/.test(label)) return 'import';
  if (/\/tools\/film\/|write-movie/.test(`${by} ${label}`)) return 'take';
  if (/\/tools\/tests\/|gut_cmdln|--scenario/.test(`${by} ${label}`)) return 'tests';
  return 'probe';
}

/** Why one look did not let the run in. A status with cpu and ram percentages says which of them is high
 *  (GTAI_WAIT_CPU_PCT 62, GTAI_WAIT_RAM_PCT 72: the n45 governor's marks); with both low the gate is shut
 *  for another run's sake. A status of usedMB alone is memory, and the window slot's own is the window. */
export function whyBlocked(s, fits, env = process.env) {
  if (fits || !s) return 'turn';
  if (env.GTAI_WIN_STATUS) return 'window';
  if (!Number.isFinite(s.cpu) || !Number.isFinite(s.ram)) return 'memory';
  if (s.cpu > num(env.GTAI_WAIT_CPU_PCT, 62)) return 'processor';
  return s.ram > num(env.GTAI_WAIT_RAM_PCT, 72) ? 'memory' : 'turn';
}

/** Appends one line for a wait that is over. Whatever goes wrong here, the launch goes on. */
function logWait(split, label, env, now) {
  try {
    const parts = Object.entries(split).sort((a, b) => b[1] - a[1]);
    if (!env.GTAI_WAIT_LOG || !parts.length) return;
    const sec = (ms) => Math.round(ms / 100) / 10;
    appendFileSync(env.GTAI_WAIT_LOG, `${JSON.stringify({ schema: WAIT_SCHEMA, at: new Date(now).toISOString(),
      tree: TREE, for: purpose(label), s: sec(parts.reduce((a, [, ms]) => a + ms, 0)), why: parts[0][0],
      split: Object.fromEntries(parts.map(([k, ms]) => [k, sec(ms)])), label: label.slice(0, 80) })}\n`);
  } catch { /* a log that cannot be written is ignored */ }
}

export const godotEstMB = (env = process.env) => num(env.GTAI_GODOT_EST_MB, 1200);

/** A status counts for the run after a pass when written this long after it: the governor reads the
 *  process list before it stamps the time, and a new engine takes a moment to be there. */
const SETTLE_MS = 3000;
/** The distance between two starts when no status can vouch for one (cap gone mid-wait, or given up). */
const GAP_MS = 8000;
/** Looks without a status before a waiting run believes the cap is gone (a file being replaced reads as none). */
const GONE_LOOKS = 3;

/** One look by the run that is next. -> true when it may start (and has stamped its pass). */
function tryPass(dir, s, { fits, env, now }) {
  const last = lastPass(dir);
  if (last.pid) {
    const free = s && fits
      ? Date.parse(s.ts) > last.time + num(env.GTAI_GATE_SETTLE_MS, SETTLE_MS)
      : now >= last.time + num(env.GTAI_GATE_GAP_MS, GAP_MS);
    if (!free) return false;
  }
  return takePass(dir, last, now);
}

/** Waits for a turn and for room: usedMB + estMB within GTAI_MEM_BUDGET_MB (default 80 % of capMB).
 *  After GTAI_MEM_WAIT_MAX_S (default 1800) room no longer counts, only the distance between starts.
 *  Resolves { waitedS }. */
export async function waitForBudget({ estMB, label = 'launch', log = console.error, env = process.env,
  pollMs = 1000, sleep = (ms) => new Promise((r) => setTimeout(r, ms)), clock = Date.now } = {}) {
  if (!env.GTAI_CAP_STATUS) return { waitedS: 0 };
  // twice: a file caught while it is being replaced reads as none
  if (!readStatus(env, clock()) && !(await sleep(50), readStatus(env, clock()))) return { waitedS: 0 };
  const t0 = clock();
  const waitedS = () => Math.round((clock() - t0) / 1000);
  const dir = gateDir(env.GTAI_CAP_STATUS);
  let ticket = null;
  const split = {}; // ms waited per reason
  try {
    ticket = joinQueue(dir, t0);
    await waitTurn({ ticket, dir, t0, estMB, label, log, env, pollMs, sleep, clock, split });
  } catch (e) {
    log(`mem-budget: no gate beside the status file (${e.code ?? e.message}), starting`);
  } finally {
    ticket?.leave();
  }
  logWait(split, label, env, clock());
  return { waitedS: waitedS() };
}

/** What one look says: { fits, budget }; without a status nothing fits. */
function room(s, estMB, env) {
  const budget = s ? num(env.GTAI_MEM_BUDGET_MB, s.capMB * 0.8) : 0;
  return { fits: !!s && s.usedMB + estMB <= budget, budget };
}

async function waitTurn({ ticket, dir, t0, estMB, label, log, env, pollMs, sleep, clock, split }) {
  const maxMs = num(env.GTAI_MEM_WAIT_MAX_S, 1800) * 1000;
  let announced = false;
  let gaveUp = false;
  for (let gone = 0; ;) {
    const s = readStatus(env, clock());
    gone = s ? 0 : gone + 1;
    const { fits, budget } = room(s, estMB, env);
    const over = clock() - t0 >= maxMs;
    if (over && !gaveUp) log(`mem-budget: waited ${Math.round((clock() - t0) / 1000)} s, starting anyway`);
    gaveUp ||= over;
    const next = ticket.isNext(); // also keeps the ticket fresh
    // whoever has given up no longer queues: an older run with a longer limit must not hold it
    const may = over || (next && (fits || gone >= GONE_LOOKS));
    if (may && tryPass(dir, s, { fits: fits && !over, env, now: clock() })) return;
    if (!announced && !over) {
      const why = fits || !s ? 'its turn' : `${estMB} MB (${s.usedMB}/${Math.round(budget)} MB used)`;
      log(`mem-budget: waiting for ${why} before ${label}`);
      announced = true;
    }
    const why = whyBlocked(s, fits, env);
    const from = clock();
    await sleep(Math.round(pollMs * (0.7 + 0.6 * Math.random()))); // not all at once
    split[why] = (split[why] ?? 0) + (clock() - from);
  }
}
