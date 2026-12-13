#!/usr/bin/env node
// Where every lane of a night stands, in one table (the director asked each of ten worktrees by hand).
//   node tools/night/night.mjs status --night=n39 [--base=<ref>] [--since=<HH:MM|ISO>] [--json]
// --base defaults to the night's integration branch (int-<night>) when it exists, so a merged lane reads
// 0 ahead, else main.
// Per lane: branch, commits ahead of and behind the base, the last commit's age and subject, dirty files,
// whether a REPORT exists (and is committed), the native DLLs' state, live Godot runs there, and which other
// lane its committed head would conflict with in a merge, on which files (git merge-tree, pair by pair: the
// news a lane can still act on while it is awake). Only lanes with commits the base lacks take part, and the base
// with them: a lane already merged has nothing left to conflict, and an open lane's clash with it reads `int-<night>`.
// --since=<time> (a round's start: "13:05" is today's, or an ISO time): a report last committed before it reads
// `old`, and a lane whose report was committed since then and whose tree is clean is `finished`. That is the
// question a closing run asks ("have the lanes all closed this round?") without opening ten journals.
// Reads only. Exit: 0 (the last line is the verdict), 2 usage or no such night.
import { pathToFileURL } from 'node:url';
import { relative } from 'node:path';
import { filmedRoot } from '../film/side.mjs';
import { activeRuns } from '../lib/run_ledger.mjs';
import { freshness } from '../native/stamp.mjs';
import { gitIn, pairs } from '../merge/preview.mjs';
import { ago, git, intBranch, nightTrees, parseFlags, porcelainPath, reportOf, table } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs status --night=<name> [--base=<ref>] [--since=<HH:MM|ISO>] [--json]';
const SPEC = { night: 'value', base: 'value', since: 'value', json: 'switch' };

/** "13:05" (today, local) or an ISO time as epoch ms; NaN when it is neither. */
export function sinceMs(text, now = Date.now()) {
  const m = /^(\d{1,2}):(\d{2})$/.exec(text);
  if (!m) return /^\d{4}-\d{2}-\d{2}/.test(text) ? Date.parse(text) : NaN;
  const d = new Date(now);
  d.setHours(Number(m[1]), Number(m[2]), 0, 0);
  return Number(m[1]) < 24 && Number(m[2]) < 60 ? d.getTime() : NaN;
}
const norm = (p) => String(p ?? '').replace(/\\/g, '/').toLowerCase();

/** One lane's facts. `run` is git, `now` the clock, `runs` the live run ledger. */
export function laneFacts(w, base, { run = git, now = Date.now(), runs = [], fresh = freshness, since = null } = {}) {
  const count = (range) => Number(run(w.path, ['rev-list', '--count', range]).stdout || 0);
  const head = w.side ? w.branch : 'HEAD';
  const [at, subject] = run(w.path, ['log', '-1', '--format=%ct%x09%s', head]).stdout.split('\t');
  const dirty = run(w.path, ['status', '--porcelain']).stdout.split('\n').filter(Boolean);
  const report = reportOf(w.path, w.branch);
  const relReport = report ? relative(w.path, report).replace(/\\/g, '/') : null;
  const committed = relReport ? run(w.path, ['ls-files', '--error-unmatch', relReport]).ok && !dirty.some((l) => porcelainPath(l) === relReport) : false;
  const reportAt = committed ? Number(run(w.path, ['log', '-1', '--format=%ct', head, '--', relReport]).stdout || 0) * 1000 : 0;
  const state = !report ? 'no' : !committed ? 'uncommitted' : since !== null && reportAt < since ? 'old' : 'yes';
  let native = '?';
  try { native = fresh(w.path).state; } catch { /* not a game tree */ }
  return { lane: w.lane ?? w.branch, branch: w.branch, path: w.path, side: w.side ?? null, ahead: count(`${base}..${head}`), behind: count(`${head}..${base}`),
    last_min: at ? Math.round((now - Number(at) * 1000) / 60000) : null, subject: subject ?? '', dirty: dirty.length,
    report: state, finished: since !== null && !w.side && state === 'yes' && dirty.length === 0, native, runs: runs.filter((r) => norm(r.worktree) === norm(w.path)).length };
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
  const since = p.flags.since ? sinceMs(p.flags.since, now) : null;
  if (Number.isNaN(since)) { err(`status: --since takes HH:MM or an ISO time, not ${p.flags.since}\n${USAGE}`); return 2; }
  const known = (ref) => run(here, ['rev-parse', '--verify', '-q', `${ref}^{commit}`]).ok;
  const base = p.flags.base ?? (known(intBranch(night)) ? intBranch(night) : 'main');
  if (!known(base)) { err(`status: git does not know the base ${base}\n${USAGE}`); return 2; }
  const trees = nightTrees(here, night, run);
  if (!trees.lanes.length && !trees.int) { err(`status: no worktree is on a ${night}-* branch (git worktree list)`); return 2; }
  const live = runs ?? activeRuns({ excludeSelf: false });
  const rows = [...trees.lanes, ...(trees.int ? [{ ...trees.int, lane: '(int)' }] : [])].map((w) => laneFacts(w, base, { run, now, runs: live, fresh, since }));
  // Only lanes with commits the base lacks can still conflict, and the base is one of the parties: once the
  // director has merged a lane, its old clash with another lane is settled in the base and the question for the
  // rest is whether they merge onto THAT.
  const open = rows.filter((r) => r.lane !== '(int)' && r.ahead > 0).map((r) => r.branch);
  const clash = open.length ? conflictsOf(here, [base, ...open], night, pairsOf) : {};
  for (const r of rows) r.conflicts = r.lane === '(int)' ? [] : clash[r.branch] ?? [];
  if (p.flags.json) { out(JSON.stringify({ schema: 'gtai.night-status/1', night, base, since, lanes: rows }, null, 1)); return 0; }
  for (const l of table(['lane', 'branch', 'ahead', 'behind', 'last commit', 'dirty', 'report', 'native', 'runs', 'conflicts with', 'subject'],
    rows.map((r) => [r.lane, r.side ? `${r.branch} (tree on ${r.side})` : r.branch, r.ahead, r.behind, r.last_min === null ? '-' : `${ago(r.last_min * 60000)} ago`, r.dirty, r.report, r.native, r.runs, r.conflicts.join('; ') || '-', r.subject.slice(0, 60)]))) out(l);
  const lanes = rows.filter((r) => r.lane !== '(int)');
  const n = (f) => lanes.filter(f).length;
  out(`status: ${night}: ${lanes.length} lane(s), ${n((r) => r.ahead > 0)} with commits (${lanes.reduce((a, r) => a + r.ahead, 0)} ahead of ${base}), `
    + `${n((r) => r.dirty > 0)} dirty, ${n((r) => r.report === 'yes')} report(s) committed, ${n((r) => r.native === 'fresh')} with fresh DLLs, ${rows.reduce((a, r) => a + r.runs, 0)} live Godot run(s), `
    + `${n((r) => r.conflicts.length > 0)} lane(s) whose head conflicts with another's`
    + (since === null ? '' : `, ${n((r) => r.finished)} finished since ${p.flags.since} (report committed since then, tree clean)${n((r) => r.finished) < lanes.length ? `: not yet ${lanes.filter((r) => !r.finished).map((r) => r.lane).join(', ')}` : ''}`));
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
