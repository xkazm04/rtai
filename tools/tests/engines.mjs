// Running several engines of one test run side by side (`--parts`): a private user:// each, a start one
// after another so a load governor can count them, and the wall time of each file as it prints.
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

/** Wait between two starts under a budget: the governor's status is a few seconds behind the machine,
 *  and parts launched in one instant would all read the same room. */
export const STAGGER_MS = 8000;
export const staggerMs = (env = process.env) => (env.GTAI_CAP_STATUS ? STAGGER_MS : 0);

/** One user:// per part under a fresh temp dir. Godot puts user:// under APPDATA (Windows) or
 *  XDG_DATA_HOME (Linux), so parts cannot meet in settings, saves or logs, nor another worktree's run.
 *  -> {env(part, base), remove()} */
export function privateUsers() {
  const root = mkdtempSync(join(tmpdir(), `gtai-parts-${process.pid}-`));
  return {
    env: (part, base = process.env) => ({ ...base, APPDATA: join(root, String(part)), XDG_DATA_HOME: join(root, String(part)) }),
    remove: () => {
      try { rmSync(root, { recursive: true, force: true, maxRetries: 3, retryDelay: 500 }); } catch { /* tools/merge/sweep.mjs takes it */ }
    },
  };
}

/** Runs `jobs` side by side; each is (started) => Promise and calls started() at its first output line.
 *  The next one is launched `gapMs` after that (or after the job ended without any), so one that
 *  waits for room is not overtaken. With no room for a second engine they run one by one. */
export async function sideBySide(jobs, { gapMs = staggerMs() } = {}) {
  const running = [];
  for (const [i, job] of jobs.entries()) {
    let started;
    const up = new Promise((r) => { started = r; });
    const p = job(started);
    p.then(started, started);
    running.push(p);
    if (i === jobs.length - 1) break;
    await up;
    if (gapMs) await new Promise((r) => setTimeout(r, gapMs));
  }
  return Promise.all(running);
}

const HEADING = /^res:\/\/(tests\/\S+?\.gd)(?:\.\w+)*$/;
const SUMMARY = /^=+\s*Run Summary/;

/** Wall seconds per test file from GUT's script headings, as the lines arrive: the load, before_all
 *  and every wait of a file, which the JUnit times leave out. -> {line(l), done(), times, seen} */
export function fileClock(clock = Date.now) {
  const times = {};
  const seen = new Set();
  let file = null;
  let since = 0;
  const close = () => {
    if (file) times[file] = (times[file] ?? 0) + (clock() - since) / 1000;
    file = null;
  };
  return {
    times, seen, done: close,
    line(l) {
      const m = HEADING.exec(l.trim());
      if (m) {
        close();
        [file, since] = [m[1], clock()];
        seen.add(file);
      } else if (SUMMARY.test(l.trim())) close();
    },
  };
}
