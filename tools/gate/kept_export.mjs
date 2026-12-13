// The pre-commit hook's export of the index, KEPT between commits and brought up to date instead of written anew
// (n39 round 4). A commit made beside unstaged edits lints an export of the index (staged_tree.mjs); a fresh
// export is 14 k files checked out, linked and removed again, 3.2 s idle and several seconds more under a night's
// load, for every such commit. Between two commits of one worktree only a handful of entries change.
// Layout: <temp>/gtai-hookkeep-<id>/ (id from the worktree's path) holds `tree/` (the export), `manifest.json`
// (per path: index blob id, size and mtime of the exported file, linked or not) and `lock` (one hook at a time).
// A sync, under the lock:
//   1. reads and DELETES the manifest (a sync that does not finish leaves none, and the next one starts over);
//   2. walks `tree/`: a file the index does not hold (a removed path, anything a check or tool test wrote) goes;
//   3. keeps a file only when its blob id is the index's AND its size and mtime are what the manifest recorded
//      (an edit in the export, or in place through a hard link, changes them); the rest is written again exactly
//      as the fresh export writes it: text by `git checkout-index`, a binary the tree holds unchanged as a hard
//      link to the tree's file, one that differs checked out with Git LFS smudging it;
//   4. writes the manifest. The lock is released when the hook is done with the export (after lint).
// So the export always holds the index's bytes, as the fresh one does (the test compares the two byte for byte
// after every kind of change). A busy lock (another commit of the same worktree, under 15 min old) or any error:
// the caller falls back to the fresh export. The Temp sweep removes a kept export nobody used for 6 h (its folder's
// mtime is touched on every use); the next commit then pays one fresh sync. GTAI_HOOK_EXPORT=fresh turns it off.
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, linkSync, mkdirSync, readdirSync, readFileSync, rmdirSync, rmSync, statSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { BINARY, checkout, driftPaths, wanted } from './staged_tree.mjs';

export const KEEP_PREFIX = 'gtai-hookkeep-';
export const LOCK_STALE_MS = 15 * 60000;
const NUL = String.fromCharCode(0);

/** The kept export's folder for a worktree: one per worktree path. */
export const keepDir = (cwd, base = tmpdir()) => join(base, `${KEEP_PREFIX}${createHash('sha1').update(resolve(cwd).replace(/\\/g, '/').toLowerCase()).digest('hex').slice(0, 12)}`);

/** The wanted index entries (GIT_INDEX_FILE is honoured, as in the hook): Map path -> blob id. A gitlink (a
 *  submodule: native/godot-cpp) is checked out as an empty folder; its id is marked `dir:`. */
export function indexEntries(cwd, git = spawnSync) {
  const r = git('git', ['ls-files', '-s', '-z'], { cwd, encoding: 'utf8', windowsHide: true, maxBuffer: 256 * 1024 * 1024 });
  if (r.status !== 0 || typeof r.stdout !== 'string') throw new Error('git ls-files -s failed');
  const out = new Map();
  for (const e of r.stdout.split(NUL).filter(Boolean)) {
    const tab = e.indexOf('\t');
    const path = e.slice(tab + 1);
    const [mode, sha] = e.slice(0, tab).split(' ');
    if (wanted(path)) out.set(path, mode === '160000' ? `dir:${sha}` : sha);
  }
  return out;
}

/** Takes the lock or throws; a lock older than LOCK_STALE_MS (a killed hook) is taken over. */
function lock(dir, now) {
  const f = join(dir, 'lock');
  mkdirSync(dir, { recursive: true });
  try { writeFileSync(f, `${process.pid} ${new Date(now).toISOString()}\n`, { flag: 'wx' }); } catch (e) {
    if (e.code !== 'EEXIST') throw e;
    let age = 0;
    try { age = now - statSync(f).mtimeMs; } catch { /* released meanwhile */ }
    if (age < LOCK_STALE_MS) throw new Error(`the kept export is busy (${readFileSync(f, 'utf8').trim()})`);
    writeFileSync(f, `${process.pid} ${new Date(now).toISOString()}\n`);
  }
  return () => rmSync(f, { force: true });
}

const rel = (root, d) => {
  const parent = d.parentPath ?? d.path;
  return `${parent.length > root.length ? `${parent.slice(root.length + 1)}/` : ''}${d.name}`.replace(/\\/g, '/');
};

/** Files under `tree` (relative, '/'), and its folders deepest first. */
function walk(tree) {
  let all = [];
  try { all = readdirSync(tree, { recursive: true, withFileTypes: true }); } catch { return { files: [], dirs: [] }; }
  const files = all.filter((d) => !d.isDirectory()).map((d) => rel(tree, d));
  const dirs = all.filter((d) => d.isDirectory()).map((d) => join(tree, rel(tree, d))).sort((a, b) => b.length - a.length);
  return { files, dirs };
}

const fileStat = (p) => { try { const s = statSync(p); return [s.size, s.mtimeMs]; } catch { return null; } };

/** Brings the kept export up to date with the index: {dir, count, linked, release, root, synced, removed, full}. */
export function syncExport(cwd, { git = spawnSync, base = tmpdir(), drift = null, now = Date.now() } = {}) {
  const home = keepDir(cwd, base);
  const release = lock(home, now);
  try {
    const tree = join(home, 'tree');
    const mf = join(home, 'manifest.json');
    let manifest = {};
    try { manifest = JSON.parse(readFileSync(mf, 'utf8')).files ?? {}; } catch { manifest = null; }
    rmSync(mf, { force: true });
    if (!manifest) { rmSync(tree, { recursive: true, force: true }); manifest = {}; }
    const index = indexEntries(cwd, git);
    const seen = walk(tree);
    const removed = seen.files.filter((p) => !index.has(p));
    for (const p of removed) rmSync(join(tree, p), { force: true });
    const present = new Set(seen.files);
    for (const [p, sha] of index) if (sha.startsWith('dir:') && existsSync(join(tree, p))) present.add(p);
    const gitlinks = new Set([...index].filter(([, sha]) => sha.startsWith('dir:')).map(([p]) => resolve(tree, p)));
    if (removed.length) for (const d of seen.dirs) { if (!gitlinks.has(resolve(d))) try { rmdirSync(d); } catch { /* not empty */ } }
    const keep = {};
    const stale = [];
    for (const [p, sha] of index) {
      const m = manifest[p];
      const st = m && m[0] === sha && present.has(p) ? fileStat(join(tree, p)) : null;
      if (st && st[0] === m[1] && st[1] === m[2]) keep[p] = m;
      else stale.push(p);
    }
    const differs = new Set(stale.some((p) => BINARY.test(p)) ? (drift ?? driftPaths(cwd, git) ?? [...index.keys()]) : []);
    for (const p of stale) if (present.has(p)) rmSync(join(tree, p), { recursive: true, force: true });
    mkdirSync(tree, { recursive: true });
    const text = stale.filter((p) => !BINARY.test(p));
    const smudged = stale.filter((p) => BINARY.test(p) && differs.has(p));
    checkout(git, cwd, tree, text, { GIT_LFS_SKIP_SMUDGE: '1' });
    checkout(git, cwd, tree, smudged, {});
    const links = new Set();
    for (const p of stale.filter((x) => BINARY.test(x) && !differs.has(x))) {
      mkdirSync(dirname(join(tree, p)), { recursive: true });
      try { linkSync(join(cwd, p), join(tree, p)); links.add(p); } catch { copyFileSync(join(cwd, p), join(tree, p)); }
    }
    for (const p of stale) {
      const st = fileStat(join(tree, p));
      if (!st) throw new Error(`the kept export has no ${p} after the sync`);
      keep[p] = [index.get(p), st[0], st[1], links.has(p) ? 1 : 0];
    }
    writeFileSync(mf, JSON.stringify({ schema: 'gtai.hook-export/1', worktree: resolve(cwd), files: keep }));
    try { utimesSync(home, now / 1000, now / 1000); } catch { /* the sweep's clock only */ }
    const linked = Object.entries(keep).filter(([, m]) => m[3]).map(([path, m]) => ({ path, size: m[1], mtimeMs: m[2] }));
    return { dir: tree, root: tree, count: index.size, linked, release, synced: stale.length, removed: removed.length, full: Object.keys(manifest).length === 0 };
  } catch (e) {
    release();
    throw e;
  }
}

/** The hook's exporter: the kept export, else (busy, an error, or GTAI_HOOK_EXPORT=fresh) the fresh one. */
export function hookExporter({ env = process.env, fresh, sync = syncExport, note = () => {} } = {}) {
  return (cwd, git, base, drift) => {
    if (env.GTAI_HOOK_EXPORT !== 'fresh') {
      try { return sync(cwd, { git, drift }); } catch (e) { note(`pre-commit: kept export not used (${e.message}): a fresh one`); }
    }
    return fresh(cwd, git, base, drift);
  };
}

