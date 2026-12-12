// The full lint's tool tests (154-168 s, sequential under the governor) run only when something they
// could read changed since they last passed in this worktree (n39 inner loop). The rule is the commit
// hook's own, applied to a wider diff: tools/lint/scope.mjs `narrow()` already decides, per commit, that
// a change wholly under project/ which touches no tool-test input (the `join(ROOT, '<path>')` literals,
// project/project.godot, project/data/, project/dev/) cannot change a tool test. Here the "commit" is every
// path that differs from the tree the tool tests last passed on: committed since, or dirty then or now
// (by content hash). Any path outside project/ that is not inert or lint-neutral (tools/, AGENTS.md,
// versions.toml, ...) runs them, as in the hook.
// The stamp is `build/lint-cache/tool-tests.json`: {head, dirty, tier, node}. A green fast-tier run does
// not vouch for the slow tier. Any doubt runs: no stamp, another Node, a git failure. `--no-cache` and the
// gates (runLint() from tools/evidence/run.mjs) always run them.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { isInert } from '../evidence/scope.mjs';
import { narrow } from './scope.mjs';

export const STAMP = 'tool-tests.json';
const gitIn = (root) => (...a) => execFileSync('git', ['--no-optional-locks', '-C', root, ...a], { encoding: 'utf8', maxBuffer: 1 << 26, stdio: ['ignore', 'pipe', 'ignore'] });

/** {head, dirty: {path: sha1 of its bytes | 'gone'}} for the whole checkout, or null when git cannot say. */
export function treeState(root) {
  try {
    const git = gitIn(root);
    const head = git('rev-parse', 'HEAD').trim();
    const dirty = {};
    for (const l of git('status', '--porcelain', '--untracked-files=all').split('\n').filter(Boolean)) {
      const names = l.slice(3).split(' -> ').map((p) => p.replace(/^"|"$/g, ''));
      for (const p of names) {
        try { dirty[p] = createHash('sha1').update(readFileSync(join(root, p))).digest('hex'); } catch { dirty[p] = 'gone'; }
      }
    }
    return { head, dirty };
  } catch { return null; }
}

const sha1File = (root, p) => { try { return createHash('sha1').update(readFileSync(join(root, p))).digest('hex'); } catch { return 'gone'; } };

/** Paths that differ between two states (committed between the HEADs, or dirty with other bytes), or null.
 *  A file that was dirty then and is committed now with the very same bytes is no change: committing
 *  what the tests passed on must not make them run again. */
export function changedSince(saved, now, root) {
  if (!saved?.dirty || !now?.dirty) return null;
  const seen = new Set([...Object.keys(saved.dirty), ...Object.keys(now.dirty)]);
  if (saved.head !== now.head) {
    try { for (const p of gitIn(root)('diff', '--name-only', saved.head, now.head).split('\n')) if (p.trim()) seen.add(p.trim()); }
    catch { return null; }
  }
  const changed = (p) => {
    const then = saved.dirty[p];
    if (then === undefined) return true; // clean then: it is dirty now, or a commit since changed it
    return then !== (now.dirty[p] ?? sha1File(root, p));
  };
  return [...seen].filter(changed).sort();
}

/** {skip, reason, state}: `state` is the tree as it is now, to save if the tests then pass. */
export function decide(dir, { root, tier, inputs = new Set(), allGd = [], state = treeState, node = process.version }) {
  const now = state(root);
  const run = (reason) => ({ skip: false, reason, state: now });
  if (!now) return run('git could not describe the tree');
  let saved;
  try { saved = JSON.parse(readFileSync(join(dir, STAMP), 'utf8')); } catch { return run('no record of a green run'); }
  if (saved.node !== node) return run(`Node changed (${saved.node} -> ${node})`);
  if (tier === 'all' && saved.tier !== 'all') return run('the last green run was the fast tier only');
  const changed = changedSince(saved, now, root);
  if (!changed) return run('the tree of the last green run cannot be compared');
  const kept = changed.filter((p) => !isInert(p));
  const at = String(saved.head).slice(0, 9);
  if (!kept.length) return { skip: true, reason: `nothing a tool test reads changed since they passed at ${at}`, state: now };
  const scope = narrow(kept, allGd, inputs);
  if (!scope) return run(`${kept.find((p) => !p.startsWith('project/')) ?? kept[0]} changed since they passed`);
  if (scope.toolTests) return run(`a tool-test input changed since they passed (${kept.find((p) => inputs.has(p) || /^project\/(project\.godot$|data\/|dev\/)/.test(p))})`);
  return { skip: true, reason: `${kept.length} path(s) changed since they passed at ${at}, none under tools/ or read by a tool test`, state: now };
}

/** Records a green run on `state` (the tree as it was when the run started). Never throws. */
export function save(dir, state, tier, node = process.version) {
  if (!state) return;
  try {
    mkdirSync(dir, { recursive: true });
    const file = join(dir, STAMP);
    writeFileSync(`${file}.${process.pid}.tmp`, JSON.stringify({ schema: 'gtai.tool-tests-stamp/1', ...state, tier, node }));
    renameSync(`${file}.${process.pid}.tmp`, file);
  } catch { /* the next lint then runs them */ }
}
