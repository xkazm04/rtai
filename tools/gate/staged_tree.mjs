// What the pre-commit lint must read: the commit, not the working tree. When a path lint could read
// differs between the tree and the index (an unstaged edit, an untracked file), the index is written
// out to a throwaway dir under the OS temp dir and lint runs there. FRICTION removed: "the pre-commit
// lint runs over the working tree, so my half-edited boss_cam.gd failed the evidence commit three
// times" (docs/day/2026-11-08/handheld:357), "an unstaged over-cap function blocked" a commit
// (docs/night/2026-11-05/king:881); and the silent reverse, a broken staged file passing because
// its fixed copy was not staged yet.
// Inside the hook git sets GIT_INDEX_FILE, so `git commit <paths>` and `-a` export their own index.
// The export is a checkout of the index: the commit's .gitattributes apply, as in any checkout.
// Binaries (PNG, audio, fonts, ...) carry their real bytes (09, 2026-12-02): lint checks and tool tests read
// them (08's textures check, the props audit), and an export without them failed every pathspec commit made
// beside other staged paths. A binary the tree holds unchanged is copied from the tree; one that differs is
// checked out of the index with Git LFS smudging it from the local object store.
// Cost (n39 round 2, 13.9 k files, 982 MB of them binaries; measured on one tree: 8.3 s before, per commit made
// beside unstaged edits): the text checkout runs on git's parallel checkout workers (3.8 s -> 1.8 s), an
// unchanged binary is a hard link to the tree's file instead of a 1 GB copy (2.0 s -> 1.0 s; a copy when the
// link is refused, e.g. across volumes), and the hook hands the finished export to a detached remover
// (discardExport: 1.7 s the commit no longer waits for). The export lives for one lint and is only read.
import { spawn, spawnSync } from 'node:child_process';
import { copyFileSync, linkSync, mkdirSync, mkdtempSync, realpathSync, renameSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, isAbsolute, join } from 'node:path';
import { isInert } from '../evidence/scope.mjs';

export const PREFIX = 'gtai-precommit-';
const NUL = String.fromCharCode(0);

/** Binary content: exported with its real bytes (copied from the tree when unchanged there). */
export const BINARY = /\.(png|jpe?g|webp|psd|exr|hdr|wav|ogg|mp3|glb|gltf|fbx|blend|ttf|otf|dll|so|dylib|exe|pck|zip|mp4|log)$/i;

export const wanted = (path) => !isInert(path);

const list = (git, cwd, args) => {
  const r = git('git', args, { cwd, encoding: 'utf8', windowsHide: true, maxBuffer: 256 * 1024 * 1024 });
  return r.status === 0 && typeof r.stdout === 'string' ? r.stdout.split(NUL).filter(Boolean) : null;
};

/** Index entries git does not compare with the tree: `ls-files -v` tags assume-unchanged entries with
 *  a lowercase letter and skip-worktree ones with S, so `git diff` cannot see their edits. */
export const hiddenOf = (entries) => entries.map((e) => /^([A-Za-z]) (.+)$/s.exec(e))
  .filter((m) => m && (m[1] === 'S' || m[1] !== m[1].toUpperCase())).map((m) => m[2]);

/** Non-inert paths whose tree content may not be the index's (unstaged edits, deletes, untracked,
 *  entries git is told not to compare), or null when git could not say. Empty means linting the
 *  tree is linting the commit. */
export function driftPaths(cwd, git = spawnSync) {
  const changed = list(git, cwd, ['diff', '--name-only', '--no-renames', '-z']);
  const untracked = list(git, cwd, ['ls-files', '--others', '--exclude-standard', '-z']);
  const tagged = list(git, cwd, ['ls-files', '-v', '-z']);
  if (!changed || !untracked || !tagged) return null;
  return [...new Set([...changed, ...untracked, ...hiddenOf(tagged)])].filter((p) => !isInert(p)).sort();
}

/** Writes every wanted index entry into a new temp dir: {dir, count}. Throws on any git failure and
 *  then leaves no dir behind. `drift` (driftPaths) says which binaries the tree does not hold as staged. */
export function exportIndex(cwd, git = spawnSync, base = tmpdir(), drift = null) {
  const paths = list(git, cwd, ['ls-files', '-z']);
  if (!paths) throw new Error('git ls-files failed');
  const keep = paths.filter(wanted);
  const dir = mkdtempSync(`${base}/${PREFIX}`);
  const linked = [];
  if (!keep.length) return { dir, count: 0, linked };
  try {
    const binaries = keep.filter((p) => BINARY.test(p));
    const differs = new Set(binaries.length ? (drift ?? driftPaths(cwd, git) ?? keep) : []);
    const copied = binaries.filter((p) => !differs.has(p));
    const text = keep.filter((p) => !BINARY.test(p));
    const smudged = binaries.filter((p) => differs.has(p));
    checkout(git, cwd, dir, text, { GIT_LFS_SKIP_SMUDGE: '1' });
    checkout(git, cwd, dir, smudged, {});
    const made = new Set();
    for (const p of copied) {
      const to = join(dir, p);
      if (!made.has(dirname(to))) { mkdirSync(dirname(to), { recursive: true }); made.add(dirname(to)); }
      // The same bytes as the tree's file, which is what the index holds for this path: a link costs no
      // copy. Lint and the tool tests only read the export; `changedLinks` proves afterwards that nothing
      // wrote through one (a write in the export would be a write in the tree).
      try {
        linkSync(join(cwd, p), to);
        const st = statSync(to);
        linked.push({ path: p, size: st.size, mtimeMs: st.mtimeMs });
      } catch { copyFileSync(join(cwd, p), to); }
    }
  } catch (e) {
    removeExport(dir, base);
    throw e;
  }
  return { dir, count: keep.length, linked };
}

/** The linked binaries of an export whose tree file is no longer what it was when the link was made (written
 *  through the export, or gone): [] is the rule. `linked` is exportIndex's list. */
export function changedLinks(cwd, linked = []) {
  return linked.filter((l) => {
    try { const st = statSync(join(cwd, l.path)); return st.size !== l.size || st.mtimeMs !== l.mtimeMs; } catch { return true; }
  }).map((l) => l.path);
}

/** git's parallel checkout for the export (11.4 k small files: 3.8 s on one worker, 1.8 s on four). */
export const PARALLEL = ['-c', 'checkout.workers=4', '-c', 'checkout.thresholdForParallelism=100'];

/** `git checkout-index` of `paths` into `dir`; throws with git's first stderr line. */
export function checkout(git, cwd, dir, paths, env) {
  if (!paths.length) return;
  const prefix = `${dir.split('\\').join('/')}/`;
  let r;
  try {
    // Without the flag checkout-index refuses a skip-worktree entry (combat's probe.sh sets one).
    r = git('git', [...PARALLEL, 'checkout-index', '--ignore-skip-worktree-bits', '-z', '--stdin', `--prefix=${prefix}`], {
      cwd, input: `${paths.join(NUL)}${NUL}`, encoding: 'utf8', windowsHide: true, env: { ...process.env, ...env },
    });
  } catch (e) { r = { status: null, stderr: e.message }; }
  if (r.status !== 0) throw new Error(`git checkout-index exit ${r.status}: ${String(r.stderr || '').trim().split('\n')[0]}`);
}

/** Removes one export. Refuses anything but an absolute path to a direct PREFIX child of the temp dir. */
export function removeExport(dir, base = tmpdir()) {
  if (!isAbsolute(dir) || !basename(dir).startsWith(PREFIX) || realpathSync(dirname(dir)) !== realpathSync(base)) {
    throw new Error(`staged_tree refuses to remove ${dir}: not a ${PREFIX}* dir in ${base}`);
  }
  rmSync(dir, { recursive: true, force: true });
}

/** The hook is done with an export: it is renamed out of the way at once and removed by a detached process, so
 *  the commit does not wait for 14 k unlinks. The same refusals as removeExport, checked before anything moves;
 *  when the rename or the spawn fails the export is removed here and now. What a killed remover leaves is a
 *  `gtai-precommit-*.gone` folder for the Temp sweep. Returns 'detached' | 'removed'. */
export function discardExport(dir, base = tmpdir(), { launch = spawn, rename = renameSync } = {}) {
  if (!isAbsolute(dir) || !basename(dir).startsWith(PREFIX) || realpathSync(dirname(dir)) !== realpathSync(base)) {
    throw new Error(`staged_tree refuses to remove ${dir}: not a ${PREFIX}* dir in ${base}`);
  }
  const gone = `${dir}.gone`;
  try {
    rename(dir, gone);
    const child = launch(process.execPath, ['-e', 'require("node:fs").rmSync(process.argv[1], { recursive: true, force: true })', gone], { detached: true, stdio: 'ignore', windowsHide: true });
    child.on?.('error', () => {});
    child.unref?.();
    return 'detached';
  } catch {
    for (const d of [gone, dir]) rmSync(d, { recursive: true, force: true });
    return 'removed';
  }
}

/** "a, b, c, +4" for a line. */
export const sample = (paths, n = 3) => `${paths.slice(0, n).join(', ')}${paths.length > n ? `, +${paths.length - n}` : ''}`;
