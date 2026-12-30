// Shared by the night commands (tools/night/*.mjs): git, the night's lanes, flags, a plain table.
// A night is a name (`n39`). Its lanes are the worktrees whose branch is `<night>-<lane>`; its
// integration worktree is the one on `int-<night>`. Nothing here writes.
import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync } from 'node:fs';
import { join, resolve } from 'node:path';

/** git in `cwd`: {ok, out (stdout+stderr), stdout (trimmed)}. --no-optional-locks: a `git status` here must
 *  never take the index lock of a lane whose builder is committing at that moment. */
export function git(cwd, args) {
  const r = spawnSync('git', ['--no-optional-locks', '-C', cwd, ...args], { encoding: 'utf8', windowsHide: true, maxBuffer: 1 << 26 });
  return { ok: r.status === 0, out: `${r.stdout ?? ''}${r.stderr ?? ''}`, stdout: (r.stdout ?? '').trim() };
}

/** Every worktree git lists from `root`: [{path, branch (null when detached), head, main (the first one)}]. */
export function worktrees(root, run = git) {
  const out = [];
  for (const l of run(root, ['worktree', 'list', '--porcelain']).stdout.split('\n')) {
    if (l.startsWith('worktree ')) out.push({ path: resolve(l.slice(9).trim()), branch: null, head: null, main: out.length === 0 });
    else if (l.startsWith('HEAD ') && out.length) out.at(-1).head = l.slice(5).trim();
    else if (l.startsWith('branch refs/heads/') && out.length) out.at(-1).branch = l.slice(18).trim();
  }
  return out;
}

export const laneBranch = (night, lane) => (lane.startsWith(`${night}-`) ? lane : `${night}-${lane}`);
export const intBranch = (night) => `int-${night}`;

/** The night's lane worktrees (by branch name, in name order) and its integration worktree (or null).
 *  A worktree on a SIDE branch of a lane (`n39-impact-mergecheck` while `n39-impact` exists: a lane trying a
 *  merge on the side) stands for that lane: `branch` is the lane's, `side` the one checked out. Merging the
 *  side branch would bring in whatever the lane merged into it. When the lane's own branch is checked out in
 *  another worktree, the side worktree is not a lane at all. */
export function nightTrees(root, night, run = git) {
  const all = worktrees(root, run);
  const mine = all.filter((w) => w.branch?.startsWith(`${night}-`));
  const known = new Set(run(root, ['for-each-ref', '--format=%(refname:short)', `refs/heads/${night}-*`]).stdout.split('\n').map((b) => b.trim()).filter(Boolean));
  const parent = (b) => { const parts = b.split('-'); for (let i = parts.length - 1; i > 1; i--) { const p = parts.slice(0, i).join('-'); if (known.has(p)) return p; } return null; };
  const lanes = [];
  for (const w of mine) {
    const p = parent(w.branch);
    if (!p) lanes.push({ ...w, lane: w.branch.slice(night.length + 1) });
    else if (!mine.some((o) => o.branch === p)) lanes.push({ ...w, branch: p, side: w.branch, lane: p.slice(night.length + 1) });
  }
  lanes.sort((a, b) => a.lane.localeCompare(b.lane));
  return { lanes, int: all.find((w) => w.branch === intBranch(night)) ?? null, all };
}

/** `--key=value` and bare `--switch` flags against a spec {key: 'value'|'switch'}: {flags} or {error}. */
export function parseFlags(argv, spec, name) {
  const flags = {};
  for (const a of argv) {
    const m = /^--([a-z-]+)(?:=(.*))?$/s.exec(a);
    const kind = m && spec[m[1]];
    if (kind === 'switch' && m[2] === undefined) flags[m[1]] = true;
    else if (kind === 'value' && m[2]) flags[m[1]] = m[2];
    else return { error: `${name}: bad argument ${a}` };
  }
  return { flags };
}

/** Rows of strings as aligned lines; `head` is the first row. */
export function table(head, rows) {
  const all = [head, ...rows].map((r) => r.map((c) => String(c ?? '')));
  const width = head.map((_, i) => Math.max(...all.map((r) => r[i].length)));
  return all.map((r) => r.map((c, i) => (i === r.length - 1 ? c : c.padEnd(width[i]))).join('  ').trimEnd());
}

/** The lane's REPORT.md in its worktree (docs/night/<date>/<branch>/REPORT.md, else the root one), or null. */
export function reportOf(tree, branch) {
  const night = join(tree, 'docs', 'night');
  const dates = existsSync(night) ? readdirSync(night).sort().reverse() : [];
  for (const d of dates) {
    const f = join(night, d, branch, 'REPORT.md');
    if (existsSync(f)) return f;
  }
  return existsSync(join(tree, 'REPORT.md')) ? join(tree, 'REPORT.md') : null;
}

/** "3 min", "2.5 h", "4 d" for a span in ms. */
export function ago(ms) {
  const min = ms / 60000;
  if (min < 90) return `${Math.max(0, Math.round(min))} min`;
  return min < 48 * 60 ? `${(min / 60).toFixed(1)} h` : `${Math.round(min / 1440)} d`;
}

/** The path of one `git status --porcelain` line. `git()` trims its output, so the first line can arrive
 *  as `M path` where the others are ` M path`: a fixed slice(3) ate a letter of the first path. */
export const porcelainPath = (line) => line.replace(/^[ MADRCTU?!]{1,2}\s+/, '').split(' -> ').pop().replace(/^"|"$/g, '');

/** Lanes whose worktree holds uncommitted work a merge will not carry: [{branch, files, sample}]. A
 *  builder cut off mid-step leaves exactly this, and the merge takes only what was committed. */
export function dirtyLanes(trees, branches, run = git) {
  const out = [];
  for (const w of trees.lanes.filter((l) => branches.includes(l.branch))) {
    const lines = run(w.path, ['status', '--porcelain']).stdout.split('\n').filter(Boolean);
    if (lines.length) out.push({ branch: w.branch, files: lines.length, sample: lines.slice(0, 3).map(porcelainPath).join(', ') });
  }
  return out;
}

/** The night's lane names in the default merge order: tooling first (the integration tree then has
 *  the tools the merge runs), the rest by name. */
export const defaultOrder = (trees) => [...trees.lanes].sort((a, b) => (b.lane === 'tooling') - (a.lane === 'tooling') || a.lane.localeCompare(b.lane)).map((w) => w.branch);
