// A throwaway checkout of one commit that can really run the game: a detached git worktree under the
// OS temp dir, with the git-ignored runtime copied in from a donor tree (the native DLLs, the baked
// city, the import cache), so nothing a run writes lands in anyone's tree and a builder can keep
// editing. Used by the film compare and the gate snapshot. The ONLY removal is `git worktree remove`
// on an exact path that sits in the temp dir and carries this module's marker.
//
// Ownership (n39; one night of "kept for the next compare" snapshots was 77 GB of Temp). A snapshot is
// about 2 GB (the checkout + the copied import cache), so nobody keeps one by default any more:
//   lease  `<path>.gtai-snapshot.lease-<pid>`, written by every process that ensures the snapshot.
//   end    at process exit (also Ctrl-C) the process drops its lease, and the LAST one out removes the
//          snapshot. GTAI_SNAPSHOT_KEEP_MIN=<n> leaves it idle for n minutes for the next film of it.
//   kill   a killed process leaves a lease whose pid is dead: the next ensureSnapshot of any commit
//          (and `node tools/merge/sweep.mjs`) reaps every leased snapshot with no live lease that is
//          past its keep time.
// A snapshot made before leases existed has a one-line marker and is never reaped here: only the
// sweep's age rule removes it (an old tool may still be filming in it).
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, realpathSync, rmSync, statSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, relative, resolve } from 'node:path';

/** The marker sits beside the checkout, never in it: an untracked file would make the tree dirty. */
export const markerOf = (path) => `${path}.gtai-snapshot`;
const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] }).trim();

/** The full hash of `rev`, or null when git does not know it. */
export function revParse(root, rev) {
  try { return git(root, 'rev-parse', '--verify', `${rev}^{commit}`); } catch { return null; }
}

/** The fixed path a commit's snapshot lives at (per tool, so a film never reuses a gate's tree). */
export const snapshotPath = (kind, sha, base = tmpdir()) => join(base, `gtai-${kind}-${sha.slice(0, 12)}`);

/** Throws unless `path` is strictly inside the temp dir and has the marker. */
export function assertRemovable(path, base = tmpdir()) {
  const inside = relative(realpathSync(base), realpathSync(path));
  if (!inside || inside.startsWith('..') || resolve(inside) === inside) throw new Error(`snapshot refuses ${path}: not inside ${base}`);
  if (!existsSync(markerOf(path))) throw new Error(`snapshot refuses ${path}: no marker`);
}

const NATIVE = 'project/native/bin';
const RUNTIME = [NATIVE, 'project/data/generated/city', 'project/.godot'];

/** True when every file in `from` has the same bytes in `to`. The snapshot dir is keyed by commit
 *  and shared by every lane, so a cached snapshot may hold DLLs another lane's donor gave it: those are
 *  copied again from this caller's donor (n16; a DLL a running Godot holds makes the copy throw). */
export function sameFiles(from, to) {
  const digest = (f) => createHash('sha1').update(readFileSync(f)).digest('hex');
  return readdirSync(from).every((n) => existsSync(join(to, n)) && digest(join(from, n)) === digest(join(to, n)));
}

/** The worktrees git lists for `root`, `root` first: where a git-ignored dir may be found. */
export function donorsOf(root) {
  const text = git(root, 'worktree', 'list', '--porcelain');
  return [root, ...text.split('\n').filter((l) => l.startsWith('worktree ')).map((l) => l.slice(9).trim())];
}

/** Copies each git-ignored runtime dir the snapshot lacks from the first donor that has it. The bake
 *  is only in some worktrees, so `donor` first, then its siblings. Returns what it copied. */
export function copyRuntime(donors, path) {
  const copied = [];
  const list = Array.isArray(donors) ? donors : [donors];
  for (const rel of RUNTIME) {
    const to = join(path, rel);
    const from = list.map((d) => join(d, rel)).find((p) => existsSync(p));
    if (existsSync(to) && !(rel === NATIVE && from && !sameFiles(from, to))) continue;
    if (!from) continue;
    cpSync(from, to, { recursive: true });
    copied.push(rel);
  }
  const cfg = join(list[0], 'project/override.cfg');
  if (existsSync(cfg) && !existsSync(join(path, 'project/override.cfg'))) {
    cpSync(cfg, join(path, 'project/override.cfg'));
    copied.push('project/override.cfg');
  }
  return copied;
}

const LEASED = 'leased';
const leaseOf = (path, pid = process.pid) => `${markerOf(path)}.lease-${pid}`;
export const pidAlive = (pid) => { try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; } };
/** Minutes an idle snapshot is kept for reuse: GTAI_SNAPSHOT_KEEP_MIN, default 0 (removed at once). */
export const keepMinutes = (env = process.env) => (/^\d+$/.test(env.GTAI_SNAPSHOT_KEEP_MIN ?? '') ? Number(env.GTAI_SNAPSHOT_KEEP_MIN) : 0);

/** The leases beside a snapshot: [{pid, file, alive}]. */
export function leasesOf(path, alive = pidAlive) {
  const prefix = `${basename(markerOf(path))}.lease-`;
  const dir = dirname(path);
  return (existsSync(dir) ? readdirSync(dir) : []).filter((n) => n.startsWith(prefix) && /^\d+$/.test(n.slice(prefix.length)))
    .map((n) => { const pid = Number(n.slice(prefix.length)); return { pid, file: join(dir, n), alive: alive(pid) }; });
}

/** {sha, leased, keepMin} read from a marker file, or null. */
export function markerInfo(path) {
  try {
    const [sha, flag, keep] = readFileSync(markerOf(path), 'utf8').split('\n');
    return { sha, leased: flag === LEASED, keepMin: Number(/^keep_min=(\d+)$/.exec(keep ?? '')?.[1] ?? 0) };
  } catch { return null; }
}

const OWNED = new Map();
let hooked = false;
function hookExit() {
  if (hooked) return;
  hooked = true;
  process.on('exit', () => { for (const [path, o] of OWNED) { try { releaseSnapshot(o.root, path, { base: o.base }); } catch { /* the sweep gets it */ } } });
  // Ctrl-C must reach the exit hook; a tool with its own handler keeps it (it exits itself).
  for (const sig of ['SIGINT', 'SIGTERM', 'SIGHUP']) if (process.listenerCount(sig) === 0) process.once(sig, () => process.exit(130));
}

/** Creates (or reuses) the snapshot of `rev`: {path, sha, created, copied}. Never touches `root`'s files.
 *  The calling process holds a lease on it until it exits (see the header); `own: false` only leases. */
export function ensureSnapshot({ root, rev, kind, donor = null, base = tmpdir(), own = true, keepMin = keepMinutes() }) {
  const sha = revParse(root, rev);
  if (!sha) throw new Error(`snapshot: git does not know ${rev}`);
  mkdirSync(base, { recursive: true });
  const path = snapshotPath(kind, sha, base);
  try { reapIdle(root, base, { except: path }); } catch { /* a reap that fails must not cost the film */ }
  // The lease goes first: a process releasing this snapshot right now sees it before it removes.
  writeFileSync(leaseOf(path), `${new Date().toISOString()}\n`);
  let created = false;
  if (!existsSync(path)) {
    git(root, 'worktree', 'prune');
    try { git(root, 'worktree', 'add', '--quiet', '--detach', path, sha); } catch (e) { rmSync(leaseOf(path), { force: true }); throw e; }
    writeFileSync(markerOf(path), `${sha}\n${LEASED}\nkeep_min=${keepMin}\n`);
    created = true;
  }
  if (!existsSync(markerOf(path))) { rmSync(leaseOf(path), { force: true }); throw new Error(`snapshot: ${path} exists without its marker`); }
  if (own) { OWNED.set(path, { root, base }); hookExit(); }
  return { path, sha, created, copied: copyRuntime(donor ? [donor] : donorsOf(root), path) };
}

/** Removes one snapshot. Refuses anything that is not ours. */
export function removeSnapshot(root, path, base = tmpdir()) {
  assertRemovable(path, base);
  git(root, 'worktree', 'remove', '--force', path);
  git(root, 'worktree', 'prune');
  rmSync(markerOf(path), { force: true });
  for (const l of leasesOf(path)) rmSync(l.file, { force: true });
  OWNED.delete(path);
}

/** This process is done with `path`: drops its lease; the last one out removes the snapshot unless it
 *  is kept for reuse. Returns 'removed' | 'kept: <why>'. */
export function releaseSnapshot(root, path, { base = tmpdir(), alive = pidAlive, pid = process.pid, now = Date.now() } = {}) {
  OWNED.delete(path);
  rmSync(leaseOf(path, pid), { force: true });
  const info = markerInfo(path);
  if (!info || !existsSync(path)) return 'kept: not a snapshot any more';
  const others = leasesOf(path, alive).filter((l) => l.alive && l.pid !== pid);
  if (others.length) return `kept: ${others.length} other process(es) use it (pid ${others.map((l) => l.pid).join(', ')})`;
  if (!info.leased) return 'kept: made by a tool without leases (node tools/merge/sweep.mjs removes it by age)';
  if (info.leased && info.keepMin > 0) {
    // Idle from now: the marker's mtime is the clock the reaper and the sweep read.
    try { utimesSync(markerOf(path), new Date(now), new Date(now)); } catch { /* the reaper then counts from the creation */ }
    return `kept: idle for up to ${info.keepMin} min (GTAI_SNAPSHOT_KEEP_MIN)`;
  }
  try { removeSnapshot(root, path, base); } catch (e) { return `kept: could not be removed (${String(e.message).split('\n')[0]}); node tools/merge/sweep.mjs`; }
  return 'removed';
}

/** Removes every LEASED snapshot under `base` that no live process holds and that is past its keep
 *  time; a marker whose checkout is gone goes too. Returns the removed paths. Legacy markers are left. */
export function reapIdle(root, base = tmpdir(), { alive = pidAlive, now = Date.now(), except = null } = {}) {
  const removed = [];
  for (const name of readdirSync(base).filter((n) => n.startsWith('gtai-') && n.endsWith('.gtai-snapshot'))) {
    const path = join(base, name.slice(0, -'.gtai-snapshot'.length));
    const info = markerInfo(path);
    if (!info?.leased || (except && resolve(except) === resolve(path))) continue;
    const leases = leasesOf(path, alive);
    if (leases.some((l) => l.alive)) continue;
    const idleMs = now - statSync(markerOf(path)).mtimeMs;
    if (leases.length === 0 && idleMs < info.keepMin * 60000) continue;
    try {
      if (existsSync(path)) removeSnapshot(root, path, base);
      else { rmSync(markerOf(path), { force: true }); for (const l of leases) rmSync(l.file, { force: true }); }
      removed.push(path);
    } catch { /* held by something: the sweep reports it */ }
  }
  return removed;
}

/** Paths of every snapshot of `kind` under the temp dir. */
export function listSnapshots(kind, base = tmpdir()) {
  return readdirSync(base).filter((n) => n.startsWith(`gtai-${kind}-`) && !n.endsWith('.gtai-snapshot')).map((n) => join(base, n))
    .filter((p) => existsSync(markerOf(p)));
}
