#!/usr/bin/env node
// Sets a night up: one worktree per lane on a new branch from the base, each able to run the game.
//   node tools/night/night.mjs setup --night=n40 --lanes=a,b,c [--base=main] [--int] [--root=<dir>]
//     [--reuse=<worktree,...>] [--donor=<worktree>] [--dry-run]
// Per lane `<night>-<lane>` (and `int-<night>` with --int), the first that applies:
//   keep     a worktree is already on that branch: fast-forwarded to the base when it is clean and has
//            no commits of its own
//   repoint  `<root>/<night>-<lane>` is a worktree on another branch, or a --reuse worktree is free: it
//            is switched to the new branch (keeps its 1 GB checkout and import cache). Only when clean.
//   add      `git worktree add <root>/<night>-<lane> -b <branch> <base>`
// then, when the donor's DLLs are fresh and the lane's are not, tools/native/sync.mjs's copy, and
// tools/dev/wt_init.mjs (bake, import cache, godot-cpp, hooks; it refuses a stale donor DLL), and this
// worktree's gdformat/gdlint pass cache, so the lane's first lint does not re-judge every script. --root defaults to the folder the
// existing lane worktrees sit in. It only ever adds, switches and fast-forwards: nothing is reset,
// removed or overwritten, and the main worktree and main/master are never touched.
// Exit: 0 every lane ready, 1 a lane is not ready, 2 usage or a refused plan (nothing changed).
import { existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { main as wtInit } from '../dev/wt_init.mjs';
import { copyPassCache } from '../lint/pass_cache.mjs';
import { freshness, readStamp } from '../native/stamp.mjs';
import { copyInto, planOne } from '../native/sync.mjs';
import { git, intBranch, laneBranch, parseFlags, table, worktrees } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs setup --night=<name> --lanes=<a,b,c> [--base=main] [--int] [--root=<dir>] [--reuse=<worktree,...>] [--donor=<worktree>] [--dry-run]';
const SPEC = { night: 'value', lanes: 'value', base: 'value', root: 'value', reuse: 'value', donor: 'value', int: 'switch', 'dry-run': 'switch' };
const same = (a, b) => resolve(a).toLowerCase() === resolve(b).toLowerCase();
const PROTECTED = new Set(['main', 'master']);

/** One row per lane: {lane, branch, path, action: 'keep'|'repoint'|'add'|'refuse', why?}. Pure over its inputs. */
export function plan({ night, lanes, root, reuse = [], withInt = false }, trees, { dirty = () => 0, exists = existsSync } = {}) {
  const targets = lanes.map((l) => ({ lane: l, branch: laneBranch(night, l) }));
  if (withInt) targets.push({ lane: '(int)', branch: intBranch(night) });
  const wanted = new Set(targets.map((t) => t.branch));
  const usable = (w) => (w.main ? 'the main worktree' : PROTECTED.has(w.branch) ? `on ${w.branch}` : wanted.has(w.branch) ? `already a lane of ${night}` : null);
  const pool = reuse.map((p) => trees.find((w) => same(w.path, p)) ?? { path: resolve(p), missing: true });
  return targets.map((t) => {
    const path = join(root, t.lane === '(int)' ? `${night}-int` : t.branch);
    const on = trees.find((w) => w.branch === t.branch);
    if (on) return { ...t, path: on.path, action: 'keep' };
    const repoint = (w, from) => {
      if (w.missing) return { ...t, path: w.path, action: 'refuse', why: `${from} is not a worktree git lists` };
      const no = usable(w);
      if (no) return { ...t, path: w.path, action: 'refuse', why: `${from} is ${no}` };
      const n = dirty(w.path);
      return n ? { ...t, path: w.path, action: 'refuse', why: `${from} has ${n} uncommitted file(s)` } : { ...t, path: w.path, action: 'repoint', from: w.branch ?? 'detached' };
    };
    const at = trees.find((w) => same(w.path, path));
    if (at) return repoint(at, 'its folder');
    if (pool.length) return repoint(pool.shift(), 'the --reuse worktree');
    if (exists(path)) return { ...t, path, action: 'refuse', why: 'the folder exists and is not a worktree' };
    return { ...t, path, action: 'add' };
  });
}

/** Carries one row out: {ok, note}. Only `worktree add`, `switch` and `merge --ff-only` are ever run. */
export function carryOut(row, { here, base, run = git }) {
  const has = run(here, ['show-ref', '--verify', '-q', `refs/heads/${row.branch}`]).ok;
  if (row.action === 'add') {
    const r = run(here, ['worktree', 'add', ...(has ? [row.path, row.branch] : ['-b', row.branch, row.path, base])]);
    return r.ok ? { ok: true, note: has ? 'added on the existing branch' : `added from ${base}` } : { ok: false, note: r.out.trim().split('\n').at(-1) };
  }
  if (row.action === 'repoint') {
    const r = run(row.path, ['switch', ...(has ? [row.branch] : ['-c', row.branch, base])]);
    return r.ok ? { ok: true, note: `was ${row.from}` } : { ok: false, note: r.out.trim().split('\n').at(-1) };
  }
  const behind = Number(run(row.path, ['rev-list', '--count', `HEAD..${base}`]).stdout || 0);
  if (!behind) return { ok: true, note: 'at or past the base' };
  const own = Number(run(row.path, ['rev-list', '--count', `${base}..HEAD`]).stdout || 0);
  if (own || run(row.path, ['status', '--porcelain']).stdout) return { ok: true, note: `${behind} behind ${base}, not moved (${own ? `${own} commit(s) of its own` : 'uncommitted files'})` };
  const ff = run(row.path, ['merge', '--ff-only', base]);
  return ff.ok ? { ok: true, note: `fast-forwarded ${behind} commit(s)` } : { ok: false, note: ff.out.trim().split('\n').at(-1) };
}

/** Fresh DLLs for a lane whose own are not: 'fresh' | 'synced' | '<state>' (nothing proven fresh to copy). */
export function nativeFor(path, donor, { fresh = freshness } = {}) {
  const mine = fresh(path).state;
  if (mine === 'fresh' || !donor || fresh(donor).state !== 'fresh') return mine;
  const stamp = readStamp(donor);
  if (planOne(donor, path, stamp).action !== 'copy') return mine;
  try { copyInto(donor, path, stamp); return 'synced'; } catch (e) { return `${mine} (sync failed: ${e.code ?? e.message})`; }
}

/** Where a night's new worktrees go: beside the night's own, else in a folder called gtai-wt, else beside any other;
 *  never beside a copy under the temp folder (a builder's measuring copy, which git lists among the rest), unless the whole clone lies there. */
export function laneRoot(trees, night, tmp = tmpdir()) {
  const low = (p) => `${resolve(p)}${sep}`.toLowerCase();
  const temp = (p) => low(p).startsWith(low(tmp));
  const homes = trees.filter((w) => !w.main && (temp(trees[0].path) || !temp(w.path)));
  const near = homes.find((w) => w.branch === `int-${night}` || w.branch?.startsWith(`${night}-`))
    ?? homes.find((w) => basename(dirname(w.path)) === 'gtai-wt') ?? homes[0];
  return near ? dirname(near.path) : join(dirname(trees[0].path), 'gtai-wt');
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, init = wtInit, native = nativeFor } = {}) {
  const p = parseFlags(argv, SPEC, 'setup');
  const f = p.flags ?? {};
  const lanes = (f.lanes ?? '').split(',').filter(Boolean);
  const bad = p.error ?? (!f.night ? 'setup: --night=<name> is required' : !lanes.length ? 'setup: --lanes=<a,b,c> is required'
    : lanes.find((l) => !/^[a-z0-9][a-z0-9-]*$/.test(l)) ? 'setup: a lane name is lowercase letters, digits and dashes' : null);
  if (bad) { err(`${bad}\n${USAGE}`); return 2; }
  const base = f.base ?? 'main';
  if (!run(here, ['rev-parse', '--verify', '-q', `${base}^{commit}`]).ok) { err(`setup: git does not know the base ${base}\n${USAGE}`); return 2; }
  const trees = worktrees(here, run);
  const root = resolve(f.root ?? laneRoot(trees, f.night));
  const rows = plan({ night: f.night, lanes, root, reuse: (f.reuse ?? '').split(',').filter(Boolean), withInt: f.int === true }, trees,
    { dirty: (path) => run(path, ['status', '--porcelain']).stdout.split('\n').filter(Boolean).length });
  const refused = rows.filter((r) => r.action === 'refuse');
  if (refused.length || f['dry-run']) {
    for (const l of table(['lane', 'branch', 'plan', 'worktree', 'note'], rows.map((r) => [r.lane, r.branch, r.action === 'refuse' ? 'REFUSED' : `would ${r.action}`, r.path, r.why ?? (r.from ? `now on ${r.from}` : '')]))) out(l);
    out(refused.length ? `setup: REFUSED: ${refused.length} lane(s) cannot be set up as asked; nothing was changed`
      : `setup: DRY RUN: ${rows.length} worktree(s) from ${base}: ${['add', 'repoint', 'keep'].map((a) => `${rows.filter((r) => r.action === a).length} ${a}`).join(', ')}; nothing was changed`);
    return refused.length ? 2 : 0;
  }
  const done = rows.map((r) => {
    const step = carryOut(r, { here, base, run });
    if (!step.ok) return [r, step, 'not run', '-'];
    // DLLs first: with a fresh pair in place wt_init has nothing stale to refuse or to report.
    const dll = native(r.path, f.donor ? resolve(f.donor) : here);
    const lines = [];
    const code = init([r.path, ...(f.donor ? [`--donor=${resolve(f.donor)}`] : [])], { out: (l) => lines.push(l), err: (l) => lines.push(l) });
    // A new lane's first lint (and first commit hook) starts from this worktree's pass cache, not from nothing.
    copyPassCache(here, r.path);
    return [r, step, code === 0 ? 'ready' : (lines.at(-1) ?? '').replace(/^wt_init: /, '').slice(0, 70), dll];
  });
  for (const l of table(['lane', 'branch', 'did', 'head', 'wt_init', 'native', 'worktree', 'note'], done.map(([r, step, init_, dll]) => [r.lane, r.branch,
    step.ok ? r.action : 'FAILED', run(r.path, ['rev-parse', '--short', 'HEAD']).stdout || '-', init_, dll, r.path, step.note]))) out(l);
  const ready = done.filter(([, step, init_]) => step.ok && init_ === 'ready').length;
  const stale = done.filter(([, , , dll]) => !['fresh', 'synced'].includes(dll)).length;
  out(`setup: ${ready === rows.length ? 'OK' : 'FAIL'}: ${ready} of ${rows.length} worktree(s) ready on ${f.night} from ${base}`
    + `${stale ? `; ${stale} without fresh native DLLs (node tools/native/build.mjs once, then node tools/native/sync.mjs)` : '; native DLLs fresh everywhere'}`);
  return ready === rows.length ? 0 : 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
