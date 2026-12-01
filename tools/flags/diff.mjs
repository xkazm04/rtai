// Which flags a change to the registry touches (09 CH-01b): the rows added, removed or changed between
// two texts of project/data/tables/launch_flags.json. The test map selects the registry tests plus the
// tests naming those flags, instead of every test that reaches FlagRegistry.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from '../lib/repo.mjs';
import { TABLE_REL } from './registry.mjs';

const rowsOf = (text) => {
  try {
    return JSON.parse(text)?.flags ?? {};
  } catch {
    return null;
  }
};

/** Pure. The flags of the rows that differ; null when either side does not parse (callers fall back). */
export function changedFlags(oldText, newText) {
  const [a, b] = [oldText == null ? {} : rowsOf(oldText), newText == null ? {} : rowsOf(newText)];
  if (!a || !b) return null;
  const out = new Set();
  for (const id of new Set([...Object.keys(a), ...Object.keys(b)])) {
    if (JSON.stringify(a[id]) !== JSON.stringify(b[id])) out.add((b[id] ?? a[id]).flag);
  }
  return [...out].filter(Boolean).sort();
}

const show = (root, ref) => {
  try {
    return execFileSync('git', ['-C', root, 'show', `${ref}:${TABLE_REL}`], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 26 });
  } catch {
    return null;
  }
};

/** The working tree's changed flags vs `ref` (default: the merge-base with main, else HEAD). */
export function changedFlagsInTree(root = ROOT, ref = null) {
  let base = ref;
  if (!base) {
    try {
      base = execFileSync('git', ['-C', root, 'merge-base', 'HEAD', 'main'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();
    } catch {
      base = 'HEAD';
    }
  }
  const path = join(root, TABLE_REL);
  return changedFlags(show(root, base), existsSync(path) ? readFileSync(path, 'utf8') : null);
}

/** The flags one commit changed (its first parent vs it). */
export const changedFlagsInCommit = (sha, root = ROOT) => changedFlags(show(root, `${sha}^`), show(root, sha));
