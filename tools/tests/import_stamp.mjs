// The unit runner's import stamp (09 CH-08, n39): `run_unit` skips its explicit `--import` (10-50 s on a
// loaded night machine) when nothing an import READS changed since the last successful one.
// The stamp is HEAD plus the porcelain of project/ (untracked included) with each dirty path's size and
// mtime; the class cache must also be fresh (tools/lib/class_cache.mjs).
// n39: an import turns source assets into .godot/imported files and refreshes the class list; a script's
// body and a data table are read straight from disk at run time. So when the only paths that differ from
// the last import (committed since, or dirty then or now) are scripts (`*.gd`) and data tables
// (`project/data/**/*.json`), and the class cache is fresh (a new, moved or removed `class_name` makes it
// stale), the import is skipped too. Before, every edit and every commit paid it: HEAD moving alone did.
// Any doubt imports: no stamp, an unreadable or old-format one, a git failure, any other kind of path,
// or `run_unit --import`.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { isStale } from '../lib/class_cache.mjs';
import { PROJECT, ROOT } from '../lib/repo.mjs';

export const STAMP = 'import-stamp.json';

/** True for a path an import does not read: a script, or a data table under project/data/. */
export const importBlind = (path) => /^project\/.+\.gd$/.test(path) || /^project\/data\/.+\.json$/.test(path);

const gitIn = (root) => (...a) => execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', maxBuffer: 1 << 26, stdio: ['ignore', 'pipe', 'ignore'] });

/** The current stamp {head, tree, dirty: {path: 'XY size:mtime'}} or null when git cannot say. */
export function currentStamp(root = ROOT) {
  try {
    const git = gitIn(root);
    const head = git('rev-parse', 'HEAD').trim();
    const porcelain = git('status', '--porcelain', '--untracked-files=all', '--', 'project').split('\n').filter(Boolean).sort();
    const h = createHash('sha256');
    const dirty = {};
    for (const l of porcelain) {
      const p = l.slice(3).replace(/^"|"$/g, '').split(' -> ').pop();
      let st = '-';
      try { const s = statSync(join(root, p)); st = `${s.size}:${Math.round(s.mtimeMs)}`; } catch { /* deleted */ }
      h.update(`${l}\t${st}\n`);
      dirty[p] = `${l.slice(0, 2)} ${st}`;
      // A rename also changes the path it left.
      if (l.includes(' -> ')) dirty[l.slice(3).split(' -> ')[0].replace(/^"|"$/g, '')] = `${l.slice(0, 2)} gone`;
    }
    return { head, tree: h.digest('hex'), dirty };
  } catch {
    return null;
  }
}

const statOf = (root, p) => { try { const st = statSync(join(root, p)); return `${st.size}:${Math.round(st.mtimeMs)}`; } catch { return '-'; } };
const sizeTime = (entry) => String(entry).slice(3);

/** The project/ paths that differ between two stamps (committed between their HEADs, or dirty in one
 *  and not the same in the other), or null when that cannot be known. A file that was dirty at the last
 *  import and is committed now with the same size and mtime is no change (a commit does not rewrite it). */
export function changedSince(saved, now, root = ROOT) {
  if (!saved?.dirty || !now?.dirty) return null;
  const seen = new Set([...Object.keys(saved.dirty), ...Object.keys(now.dirty)]);
  if (saved.head !== now.head) {
    try { for (const p of gitIn(root)('diff', '--name-only', saved.head, now.head, '--', 'project').split('\n')) if (p.trim()) seen.add(p.trim()); }
    catch { return null; }
  }
  const changed = (p) => {
    const then = saved.dirty[p];
    if (then === undefined) return true; // clean at the last import: dirty now, or a commit since changed it
    return sizeTime(then) !== (now.dirty[p] === undefined ? statOf(root, p) : sizeTime(now.dirty[p]));
  };
  return [...seen].filter(changed).sort();
}

/** {skip, reason}: skip when the saved stamp equals the current one, or differs only by paths an import
 *  does not read; either way the class cache must be fresh. */
export function decide(outDir, { root = ROOT, project = PROJECT, force = false, cacheStale = () => isStale(project) } = {}) {
  if (force) return { skip: false, reason: '--import asked' };
  const path = join(outDir, STAMP);
  if (!existsSync(path)) return { skip: false, reason: 'no import stamp yet' };
  let saved;
  try { saved = JSON.parse(readFileSync(path, 'utf8')); } catch { return { skip: false, reason: 'import stamp unreadable' }; }
  const now = currentStamp(root);
  if (!now) return { skip: false, reason: 'git could not stamp the tree' };
  const same = saved.head === now.head && saved.tree === now.tree;
  let blind = null;
  if (!same) {
    const changed = changedSince(saved, now, root);
    const seen = changed?.find((p) => !importBlind(p));
    if (!changed || seen) {
      if (saved.head !== now.head && !changed) return { skip: false, reason: `HEAD moved (${String(saved.head).slice(0, 9)} -> ${now.head.slice(0, 9)})` };
      return { skip: false, reason: seen ? `project/ changed since the last import (${seen}${changed.length > 1 ? ` and ${changed.length - 1} more` : ''})` : 'project/ changed since the last import' };
    }
    blind = changed;
  }
  const cache = cacheStale();
  if (cache.stale) return { skip: false, reason: `class cache stale: ${cache.reason}` };
  if (blind?.length === 0) return { skip: true, reason: `import skipped (HEAD moved to ${now.head.slice(0, 9)}, the files are as the last import left them)` };
  if (blind) return { skip: true, reason: `import skipped (only scripts and data tables changed since the last import: ${blind.length} file(s); class cache fresh)` };
  return { skip: true, reason: `import skipped (stamp ${now.head.slice(0, 9)}, tree unchanged)` };
}

export function save(outDir, root = ROOT) {
  const now = currentStamp(root);
  if (now) writeFileSync(join(outDir, STAMP), `${JSON.stringify(now)}\n`, 'utf8');
}
