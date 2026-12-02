// The unit runner's import stamp (09 CH-08): `run_unit` skips its explicit `--import` (10-24 s) when nothing an
// import reads changed since the last successful one. The stamp is HEAD plus the porcelain of project/ (untracked
// included) with each dirty path's size and mtime; the class cache must also be fresh (tools/lib/class_cache.mjs).
// Any doubt imports: no stamp, an unreadable one, a git failure, or `run_unit --import`.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { isStale } from '../lib/class_cache.mjs';
import { PROJECT, ROOT } from '../lib/repo.mjs';

export const STAMP = 'import-stamp.json';

/** The current stamp {head, tree} or null when git cannot say. */
export function currentStamp(root = ROOT) {
  try {
    const git = (...a) => execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', maxBuffer: 1 << 26 });
    const head = git('rev-parse', 'HEAD').trim();
    const porcelain = git('status', '--porcelain', '--untracked-files=all', '--', 'project').split('\n').filter(Boolean).sort();
    const h = createHash('sha256');
    for (const l of porcelain) {
      const p = l.slice(3).replace(/^"|"$/g, '').split(' -> ').pop();
      let st = '-';
      try { const s = statSync(join(root, p)); st = `${s.size}:${Math.round(s.mtimeMs)}`; } catch { /* deleted */ }
      h.update(`${l}\t${st}\n`);
    }
    return { head, tree: h.digest('hex') };
  } catch {
    return null;
  }
}

/** {skip, reason}: skip only when the saved stamp equals the current one and the class cache is fresh. */
export function decide(outDir, { root = ROOT, project = PROJECT, force = false, cacheStale = () => isStale(project) } = {}) {
  if (force) return { skip: false, reason: '--import asked' };
  const path = join(outDir, STAMP);
  if (!existsSync(path)) return { skip: false, reason: 'no import stamp yet' };
  let saved;
  try { saved = JSON.parse(readFileSync(path, 'utf8')); } catch { return { skip: false, reason: 'import stamp unreadable' }; }
  const now = currentStamp(root);
  if (!now) return { skip: false, reason: 'git could not stamp the tree' };
  if (saved.head !== now.head) return { skip: false, reason: `HEAD moved (${String(saved.head).slice(0, 9)} -> ${now.head.slice(0, 9)})` };
  if (saved.tree !== now.tree) return { skip: false, reason: 'project/ changed since the last import' };
  const cache = cacheStale();
  if (cache.stale) return { skip: false, reason: `class cache stale: ${cache.reason}` };
  return { skip: true, reason: `import skipped (stamp ${now.head.slice(0, 9)}, tree unchanged)` };
}

export function save(outDir, root = ROOT) {
  const now = currentStamp(root);
  if (now) writeFileSync(join(outDir, STAMP), `${JSON.stringify(now)}\n`, 'utf8');
}
