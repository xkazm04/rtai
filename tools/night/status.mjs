#!/usr/bin/env node
// Where every lane of a night stands, in one table (the director asked each of ten worktrees by hand).
//   node tools/night/night.mjs status --night=n39 [--base=<ref>] [--json]
// --base defaults to the night's integration branch (int-<night>) when it exists, so a merged lane reads
// 0 ahead, else main.
// Per lane: branch, commits ahead of and behind the base, the last commit's age and subject, dirty files,
// whether a REPORT exists (and is committed), the native DLLs' state, live Godot runs there, and which other
// lane its committed head would conflict with in a merge, on which files (git merge-tree, pair by pair: the
// news a lane can still act on while it is awake).
// Reads only. Exit: 0 (the last line is the verdict), 2 usage or no such night.
import { pathToFileURL } from 'node:url';
import { relative } from 'node:path';
import { filmedRoot } from '../film/side.mjs';
import { activeRuns } from '../lib/run_ledger.mjs';
import { freshness } from '../native/stamp.mjs';
import { gitIn, pairs } from '../merge/preview.mjs';
import { ago, git, intBranch, nightTrees, parseFlags, porcelainPath, reportOf, table } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs status --night=<name> [--base=<ref>] [--json]';
const SPEC = { night: 'value', base: 'value', json: 'switch' };
const norm = (p) => String(p ?? '').replace(/\\/g, '/').toLowerCase();

/** One lane's facts. `run` is git, `now` the clock, `runs` the live run ledger. */
export function laneFacts(w, base, { run = git, now = Date.now(), runs = [], fresh = freshness } = {}) {
  const count = (range) => Number(run(w.path, ['rev-list', '--count', range]).stdout || 0);
  const [at, subject] = run(w.path, ['log', '-1', '--format=%ct%x09%s']).stdout.split('\t');
  const dirty = run(w.path, ['status', '--porcelain']).stdout.split('\n').filter(Boolean);
  const report = reportOf(w.path, w.branch);
  const relReport = report ? relative(w.path, report).replace(/\\/g, '/') : null;
  const committed = relReport ? run(w.path, ['ls-files', '--error-unmatch', relReport]).ok && !dirty.some((l) => porcelainPath(l) === relReport) : false;
  let native = '?';
  try { native = fresh(w.path).state; } catch { /* not a game tree */ }
  return { lane: w.lane ?? w.branch, branch: w.branch, path: w.path, ahead: count(`${base}..HEAD`), behind: count(`HEAD..${base}`),
    last_min: at ? Math.round((now - Number(at) * 1000) / 60000) : null, subject: subject ?? '', dirty: dirty.length,
    report: !report ? 'no' : committed ? 'yes' : 'uncommitted', native, runs: runs.filter((r) => norm(r.worktree) === norm(w.path)).length };
}

/** Per branch, the lanes its head conflicts with: {branch: ['rivet: squad_parry.gd', ...]}. {} when git cannot say. */
export function conflictsOf(here, branches, night, pairsOf = pairs) {
  const out = Object.fromEntries(branches.map((b) => [b, []]));
  let found;
  try { found = pairsOf(gitIn(here), branches); } catch { return out; }
  if (!Array.isArray(found)) return out;
  const short = (b) => (b.startsWith(`${night}-`) ? b.slice(night.length + 1) : b);
  for (const p of found) {
    const files = p.code.map((f) => f.split(' ')[0].split('/').pop()).join(', ');
    out[p.a].push(`${short(p.b)}: ${files}`);
    out[p.b].push(`${short(p.a)}: ${files}`);
  }
  return out;
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, now = Date.now(), runs = null, fresh = freshness, pairsOf = pairs } = {}) {
  const p = parseFlags(argv, SPEC, 'status');
  if (p.error || !p.flags.night) { err(`${p.error ?? 'status: --night=<name> is required'}\n${USAGE}`); return 2; }
  const { night } = p.flags;
  const known = (ref) => run(here, ['rev-parse', '--verify', '-q', `${ref}^{commit}`]).ok;
  const base = p.flags.base ?? (known(intBranch(night)) ? intBranch(night) : 'main');
  if (!known(base)) { err(`status: git does not know the base ${base}\n${USAGE}`); return 2; }
  const trees = nightTrees(here, night, run);
  if (!trees.lanes.length && !trees.int) { err(`status: no worktree is on a ${night}-* branch (git worktree list)`); return 2; }
  const live = runs ?? activeRuns({ excludeSelf: false });
  const clash = conflictsOf(here, trees.lanes.map((w) => w.branch), night, pairsOf);
  const rows = [...trees.lanes, ...(trees.int ? [{ ...trees.int, lane: '(int)' }] : [])].map((w) => ({ ...laneFacts(w, base, { run, now, runs: live, fresh }), conflicts: clash[w.branch] ?? [] }));
  if (p.flags.json) { out(JSON.stringify({ schema: 'gtai.night-status/1', night, base, lanes: rows }, null, 1)); return 0; }
  for (const l of table(['lane', 'branch', 'ahead', 'behind', 'last commit', 'dirty', 'report', 'native', 'runs', 'conflicts with', 'subject'],
    rows.map((r) => [r.lane, r.branch, r.ahead, r.behind, r.last_min === null ? '-' : `${ago(r.last_min * 60000)} ago`, r.dirty, r.report, r.native, r.runs, r.conflicts.join('; ') || '-', r.subject.slice(0, 60)]))) out(l);
  const lanes = rows.filter((r) => r.lane !== '(int)');
  const n = (f) => lanes.filter(f).length;
  out(`status: ${night}: ${lanes.length} lane(s), ${n((r) => r.ahead > 0)} with commits (${lanes.reduce((a, r) => a + r.ahead, 0)} ahead of ${base}), `
    + `${n((r) => r.dirty > 0)} dirty, ${n((r) => r.report === 'yes')} report(s) committed, ${n((r) => r.native === 'fresh')} with fresh DLLs, ${rows.reduce((a, r) => a + r.runs, 0)} live Godot run(s), `
    + `${n((r) => r.conflicts.length > 0)} lane(s) whose head conflicts with another's`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
