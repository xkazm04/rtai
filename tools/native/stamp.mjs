// What the native DLLs in a tree were BUILT from (n39). The DLLs are git-ignored and get copied between
// worktrees, so neither their place nor their date says which `native/` they are: for a month every
// worktree ran DLLs from 2026-11-19 against a `native/` of 2026-12-02 and three unit tests were red
// everywhere. A build writes a stamp beside them: the git tree object of `native/` and each DLL's hash.
//   fresh      the stamp names this tree's `native/` object and the DLLs are the stamped bytes
//   stale      the stamp names other code, the DLLs are not the stamped ones, the build was from a
//              dirty `native/`, or (no stamp) the DLL is older than the last commit that touched `native/`
//   unstamped  no stamp and the DLL is not older than that commit: nothing proves it either way
//   missing    a DLL is not there
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

export const BIN = 'project/native/bin';
export const STAMP = `${BIN}/gtai_sim.stamp.json`;
export const TARGETS = ['template_debug', 'template_release'];
export const dllName = (target) => `gtai_sim.windows.${target}.x86_64.dll`;
export const SCHEMA = 'gtai.native-stamp/1';
export const REBUILD = 'node tools/native/build.mjs';

export const realGit = (cwd, ...args) => {
  try {
    return execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] }).trim();
  } catch { return null; }
};

export const sha1Of = (file) => createHash('sha1').update(readFileSync(file)).digest('hex');
const short = (id) => String(id ?? '?').slice(0, 8);

/** The git tree object of `native/` at HEAD, or null outside a checkout. */
export const nativeTree = (tree, git = realGit) => git(tree, 'rev-parse', 'HEAD:native');

/** True when `native/` has uncommitted changes (the submodule's own build output does not count). */
export const nativeDirty = (tree, git = realGit) => Boolean(git(tree, 'status', '--porcelain', '--ignore-submodules=all', '--', 'native'));

/** The stamp object, or null when there is none or it does not parse. */
export function readStamp(tree) {
  try {
    const s = JSON.parse(readFileSync(join(tree, STAMP), 'utf8'));
    return s?.schema === SCHEMA && typeof s.native_tree === 'string' ? s : null;
  } catch { return null; }
}

/** Writes the stamp for the DLLs just built in `tree` (`targets`). Only a build calls this. A target
 *  that was not built now keeps its record only when the old stamp was for this same clean `native/`
 *  and its DLL is still the stamped file: `just native` builds one target, and the other must not
 *  become "fresh" by being on disk. */
export function writeStamp(tree, { git = realGit, now = new Date(), targets = TARGETS } = {}) {
  const old = readStamp(tree);
  const stamp = { schema: SCHEMA, native_tree: nativeTree(tree, git), commit: git(tree, 'rev-parse', 'HEAD'), dirty: nativeDirty(tree, git),
    built_at: now.toISOString(), targets: {} };
  const carry = old && old.native_tree === stamp.native_tree && !old.dirty && !stamp.dirty;
  for (const t of TARGETS) {
    const f = join(tree, BIN, dllName(t));
    if (!existsSync(f)) continue;
    const rec = { sha1: sha1Of(f), bytes: statSync(f).size };
    if (targets.includes(t) || (carry && old.targets?.[t]?.sha1 === rec.sha1)) stamp.targets[t] = rec;
  }
  writeFileSync(join(tree, STAMP), `${JSON.stringify(stamp, null, 1)}\n`);
  return stamp;
}

/** {state, why, want, built}: see the header. `want` is this tree's `native/` object. */
export function freshness(tree, { git = realGit, targets = TARGETS } = {}) {
  const want = nativeTree(tree, git);
  const gone = targets.filter((t) => !existsSync(join(tree, BIN, dllName(t))));
  if (gone.length) return { state: 'missing', want, built: null, why: `no ${gone.map(dllName).join(', ')}` };
  const stamp = readStamp(tree);
  if (!stamp) {
    const last = Number(git(tree, 'log', '-1', '--format=%ct', '--', 'native')) * 1000;
    const oldest = Math.min(...targets.map((t) => statSync(join(tree, BIN, dllName(t))).mtimeMs));
    const day = (ms) => new Date(ms).toISOString().slice(0, 10);
    if (last && oldest < last) return { state: 'stale', want, built: null, why: `no build stamp, and the DLL (${day(oldest)}) is older than the last native/ commit (${day(last)})` };
    return { state: 'unstamped', want, built: null, why: 'no build stamp: nothing says which native/ these DLLs are' };
  }
  const built = stamp.native_tree;
  const swapped = targets.filter((t) => stamp.targets?.[t]?.sha1 !== sha1Of(join(tree, BIN, dllName(t))));
  if (swapped.length) return { state: 'stale', want, built, why: `${swapped.map(dllName).join(', ')} is not the file the stamp describes` };
  if (built !== want) return { state: 'stale', want, built, why: `built from native/ ${short(built)}, this tree's is ${short(want)}` };
  if (stamp.dirty) return { state: 'stale', want, built, why: 'built from a native/ with uncommitted changes' };
  return { state: 'fresh', want, built, why: `built from this tree's native/ (${short(want)}) at ${stamp.built_at}` };
}

/** The one line every tool prints for a tree's DLLs. */
export function freshLine(tree, f = freshness(tree)) {
  const tail = f.state === 'fresh' ? '' : `; rebuild: ${REBUILD}`;
  return `native: ${f.state.toUpperCase()} in ${tree}: ${f.why}${tail}`;
}

/** A runner's note when the DLLs here are provably not this tree's (stale or missing), else null. Never throws. */
export function staleNote(tree, opts = {}) {
  try {
    const f = freshness(tree, opts);
    if (f.state !== 'stale' && f.state !== 'missing') return null;
    return `the native DLLs are ${f.state.toUpperCase()} (${f.why}): tests of the native sim judge other code and can be red for that alone; ${REBUILD} (or node tools/native/sync.mjs from a built worktree)`;
  } catch { return null; }
}
