// Startup sweep of mutation copies other runs left behind (the n33 disk incident: C: fell to 9 GB).
// Two leaks: every checkout root (each lane and each sub-agent worktree) keeps its own reusable
// <tmp>/gtai-mutate-<hash> worktree, several GB with its import cache; and a `--scratch` copy under
// build/mutate/ survives when an outer `timeout` kills the run before its exit handler. Removal keeps
// worktree.mjs's safety law: a Temp worktree goes only through `git worktree remove --force` after
// assertSafe with its own marker root; a scratch copy only when it sits directly in <root>/build/mutate.
import { execFileSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { LOCK, MARKER, assertSafe } from './worktree.mjs';

export const STALE_HOURS = 2;
const same = (a, b) => resolve(a).toLowerCase() === resolve(b).toLowerCase();

/** The pid in a lock file, or null when there is none or it does not parse. */
export function lockPid(dir, read = (p) => readFileSync(p, 'utf8')) {
  try {
    const pid = Number(read(join(dir, LOCK)).trim());
    return Number.isInteger(pid) && pid > 0 ? pid : null;
  } catch { return null; }
}

export function pidAlive(pid) {
  try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; }
}

/** Pure choice. rows: {path, mtimeMs, pid}; a live lock always keeps a row, `self` is never chosen.
 *  A dead lock means a killed run: stale at once. No lock: stale once idle longer than maxIdleMs. */
export function staleRows(rows, { nowMs, maxIdleMs, alive = pidAlive, self = null }) {
  return rows.filter((r) => {
    if (self && same(r.path, self)) return false;
    if (r.pid !== null && r.pid !== undefined) return !alive(r.pid);
    return nowMs - r.mtimeMs > maxIdleMs;
  });
}

const rowsIn = (dir, prefix) => (existsSync(dir) ? readdirSync(dir, { withFileTypes: true }) : [])
  .filter((e) => e.isDirectory() && e.name.startsWith(prefix))
  .map((e) => { const path = join(dir, e.name); return { path, mtimeMs: statSync(path).mtimeMs, pid: lockPid(path) }; });

function removeTempWorktree(path, root, tmp) {
  const m = JSON.parse(readFileSync(join(path, MARKER), 'utf8'));
  assertSafe(path, { root: m.root, tmp, requireMarker: true });
  const owner = existsSync(m.root) ? m.root : root; // a deleted lane root: its worktrees share the same repo
  execFileSync('git', ['-C', owner, 'worktree', 'remove', '--force', path], { windowsHide: true });
}

/** Removes stale copies; never throws. Returns {removed, failed} as path lists for the run's notes. */
export function sweepStale({ root, self = null, tmp = tmpdir(), nowMs = Date.now(),
  maxIdleMs = Number(process.env.GTAI_MUTATE_STALE_H ?? STALE_HOURS) * 3600_000 } = {}) {
  const removed = [];
  const failed = [];
  const scratchBase = join(root, 'build', 'mutate');
  const temp = rowsIn(tmp, 'gtai-mutate-').filter((r) => existsSync(join(r.path, MARKER)));
  for (const r of staleRows(temp, { nowMs, maxIdleMs, self })) {
    try { removeTempWorktree(r.path, root, tmp); removed.push(r.path); } catch (e) { failed.push(`${r.path}: ${e.message}`); }
  }
  for (const r of staleRows(rowsIn(scratchBase, 'scratch-'), { nowMs, maxIdleMs, self })) {
    if (!same(dirname(r.path), scratchBase)) { failed.push(`${r.path}: not in ${scratchBase}`); continue; }
    try { rmSync(r.path, { recursive: true, force: true }); removed.push(r.path); } catch (e) { failed.push(`${r.path}: ${e.message}`); }
  }
  try { if (removed.length) execFileSync('git', ['-C', root, 'worktree', 'prune'], { windowsHide: true }); } catch { /* prune is best effort */ }
  return { removed, failed };
}
