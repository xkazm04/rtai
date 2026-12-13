#!/usr/bin/env node
// Copies freshly built native DLLs (and their stamp) from one worktree into every other worktree whose
// `native/` is the same code, so one build serves the whole night (n39).
//   node tools/native/sync.mjs [--from=<worktree>] [--to=<worktree,...>] [--dry-run]
// --from defaults to the tree you stand in; it must be FRESH (node tools/native/build.mjs). Without
// --to, every worktree `git worktree list` names is a target. Per target one line:
//   ok        already the same bytes
//   copy      DLLs + stamp written (a .new file renamed over the old one, never a half-written DLL)
//   skip      its native/ is other code: build there, a copy would be a stale DLL again
//   IN USE    Windows refused the write (a running Godot holds the DLL): run again when the lane is idle
// Only the two DLLs and the stamp are ever written, only inside project/native/bin of a listed worktree.
// Exit: 0 every target ok/copied/skipped, 1 a target was in use or failed, 2 usage, 3 the source is not fresh.
import { copyFileSync, existsSync, mkdirSync, renameSync, rmSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { BIN, STAMP, TARGETS, dllName, freshLine, freshness, nativeTree, readStamp, realGit, sha1Of } from './stamp.mjs';

const USAGE = 'usage: node tools/native/sync.mjs [--from=<worktree>] [--to=<worktree,...>] [--dry-run]';
const same = (a, b) => resolve(a).toLowerCase() === resolve(b).toLowerCase();

export function parseArgs(argv) {
  const o = { from: null, to: null, dryRun: false };
  for (const a of argv) {
    const m = /^--(from|to|dry-run)(?:=(.+))?$/.exec(a);
    if (!m) return { error: `sync: bad argument ${a}` };
    if (m[1] === 'dry-run' && m[2] === undefined) o.dryRun = true;
    else if (m[1] === 'from' && m[2]) o.from = resolve(m[2]);
    else if (m[1] === 'to' && m[2]) o.to = m[2].split(',').filter(Boolean).map((p) => resolve(p));
    else return { error: `sync: bad argument ${a}` };
  }
  return o;
}

/** Every worktree git lists from `tree`. */
export function worktreesOf(tree, git = realGit) {
  return (git(tree, 'worktree', 'list', '--porcelain') ?? '').split('\n').filter((l) => l.startsWith('worktree ')).map((l) => resolve(l.slice(9).trim()));
}

/** What to do with one target: {to, action: 'ok'|'copy'|'skip', why}. Reads only. */
export function planOne(from, to, stamp, { git = realGit } = {}) {
  if (!existsSync(join(to, 'project/project.godot'))) return { to, action: 'skip', why: 'not a checkout of this game' };
  const theirs = nativeTree(to, git);
  if (theirs !== stamp.native_tree) return { to, action: 'skip', why: `its native/ is other code (${String(theirs).slice(0, 8)}, the build is ${stamp.native_tree.slice(0, 8)}): build there` };
  const files = [...Object.keys(stamp.targets).map(dllName)];
  const differs = files.some((f) => !existsSync(join(to, BIN, f)) || sha1Of(join(to, BIN, f)) !== sha1Of(join(from, BIN, f)));
  if (!differs && readStamp(to)?.native_tree === stamp.native_tree) return { to, action: 'ok', why: 'already these DLLs' };
  return { to, action: 'copy', why: differs ? 'its DLLs are other bytes' : 'same DLLs, no stamp yet' };
}

/** Copies the DLLs then the stamp into `to`. Throws what the file system throws. */
export function copyInto(from, to, stamp, { copy = copyFileSync, rename = renameSync } = {}) {
  mkdirSync(join(to, BIN), { recursive: true });
  // The stamp goes last: a copy cut half way leaves DLLs the old stamp no longer describes (stale), never a lie.
  for (const rel of [...Object.keys(stamp.targets).map((t) => `${BIN}/${dllName(t)}`), STAMP]) {
    const tmp = join(to, `${rel}.new`);
    try {
      copy(join(from, rel), tmp);
      rename(tmp, join(to, rel));
    } finally { rmSync(tmp, { force: true }); }
  }
}

export function main(argv, { out = console.log, err = console.error, git = realGit, here = filmedRoot(), copy = copyFileSync } = {}) {
  const o = parseArgs(argv);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const from = o.from ?? here;
  const f = freshness(from, { git });
  if (f.state !== 'fresh') { err(`sync: refused: the source is not fresh. ${freshLine(from, f)}`); return 3; }
  const stamp = readStamp(from);
  if (TARGETS.some((t) => !stamp.targets[t])) { err(`sync: refused: ${from} was built for ${Object.keys(stamp.targets).join(', ')} only; build both targets first`); return 3; }
  const targets = (o.to ?? worktreesOf(from, git)).filter((t) => !same(t, from));
  const count = { ok: 0, copy: 0, skip: 0, failed: 0 };
  for (const to of targets) {
    const p = planOne(from, to, stamp, { git });
    if (p.action === 'copy' && !o.dryRun) {
      try { copyInto(from, to, stamp, { copy }); } catch (e) {
        count.failed++;
        out(`sync: IN USE  ${to}: ${e.code ?? e.message} (a running Godot may hold the DLL): run this again when that lane is idle`);
        continue;
      }
    }
    count[p.action]++;
    out(`sync: ${(p.action === 'copy' && o.dryRun ? 'would copy' : p.action).padEnd(7)} ${to}: ${p.why}`);
  }
  out(`sync: ${count.failed ? 'FAIL' : 'OK'}: ${targets.length} worktree(s): ${count.copy} ${o.dryRun ? 'to copy' : 'copied'}, ${count.ok} already fresh, ${count.skip} skipped, ${count.failed} in use`
    + `${o.dryRun ? ' (DRY RUN, nothing written)' : ''}; native/ ${stamp.native_tree.slice(0, 8)} from ${from}`);
  return count.failed ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
