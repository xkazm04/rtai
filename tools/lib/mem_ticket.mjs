// One run at a time through the load gate (mem_budget.mjs). In the folder `<status file>.gate`:
//   w-<t0>-<pid>-<n>  a waiting run; the oldest living one is next (first come, first served)
//   p-<seq>           the stamp of a pass {pid, time}. Never held, so nothing has to be broken: all who saw
//                     stamp n create n+1 with an exclusive create, and one of them gets it.
import { mkdirSync, readdirSync, readFileSync, statSync, unlinkSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

/** A waiting ticket not touched for this long (a blocked event loop, a suspended process) is stepped over. */
export const STUCK_MS = 30_000;
const HALF_WRITTEN_MS = 10_000;
let tickets = 0;

export const gateDir = (statusFile) => `${statusFile}.gate`;

/** True while the process exists. EPERM: it does, and is someone else's. */
export function alive(pid) {
  try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; }
}

const drop = (file) => { try { unlinkSync(file); } catch { /* gone, or another process takes it */ } };

/** Waiting tickets, oldest first. */
const queue = (dir) => readdirSync(dir).filter((n) => n.startsWith('w-'))
  .map((name) => { const [t0, pid, n] = name.slice(2).split('-').map(Number); return { name, t0, pid, n }; })
  .sort((a, b) => a.t0 - b.t0 || a.pid - b.pid || a.n - b.n);

/** Puts this run in the queue. -> { isNext(), leave() }; isNext also keeps the ticket fresh. */
export function joinQueue(dir, t0, pid = process.pid) {
  mkdirSync(dir, { recursive: true });
  const name = `w-${t0}-${pid}-${++tickets}`;
  const touch = () => writeFileSync(join(dir, name), '');
  touch();
  return {
    leave: () => drop(join(dir, name)),
    isNext() {
      touch();
      for (const t of queue(dir)) {
        if (t.name === name) return true;
        if (!alive(t.pid)) { drop(join(dir, t.name)); continue; }
        try { if (Date.now() - statSync(join(dir, t.name)).mtimeMs < STUCK_MS) return false; } catch { /* left */ }
      }
      return true;
    },
  };
}

const stamps = (dir) => readdirSync(dir).filter((n) => n.startsWith('p-')).map((n) => Number(n.slice(2)));
const top = (dir) => stamps(dir).reduce((a, b) => Math.max(a, b), 0);

/** The newest pass: { seq, pid, time }. pid 0: nobody to respect (none yet, or its holder is dead). */
export function lastPass(dir) {
  const seq = top(dir);
  if (!seq) return { seq, pid: 0, time: 0 };
  const file = join(dir, `p-${seq}`);
  try {
    const { pid, time } = JSON.parse(readFileSync(file, 'utf8'));
    return { seq, pid: alive(pid) ? pid : 0, time };
  } catch {
    // being written this instant (respect it), or left empty by a holder that died in between
    try {
      const time = statSync(file).mtimeMs;
      return { seq, pid: Date.now() - time < HALF_WRITTEN_MS ? process.pid : 0, time };
    } catch {
      return { seq, pid: process.pid, time: Date.now() }; // replaced while we read: look again later
    }
  }
}

/** Takes the pass after `seen`. False when another run got there first. */
export function takePass(dir, seen, time, pid = process.pid) {
  const seq = seen.seq + 1;
  try {
    writeFileSync(join(dir, `p-${seq}`), JSON.stringify({ pid, time }), { flag: 'wx' });
  } catch (e) {
    if (['EEXIST', 'EPERM', 'EACCES'].includes(e.code)) return false; // EPERM: that name is just being deleted
    throw e;
  }
  // `seen` may be long out of date and its number free again because it was cleared away
  if (top(dir) !== seq) { drop(join(dir, `p-${seq}`)); return false; }
  for (const n of stamps(dir)) if (n < seq) drop(join(dir, `p-${n}`));
  return true;
}
