#!/usr/bin/env node
// What the night's merge will hit, found before the merge window: every lane really merged, in order,
// into a THROWAWAY integration worktree, with the lint the merge runs after each lane, then the debt
// check (a lint whose only red check is the debt ratchet is `debt`: the merge folds that once, at the
// end). Unlike the merge it does not stop: a lane that conflicts is left out and named, a red lint is
// recorded and the next lane goes on, so one run lists everything a person will have to settle.
//   node tools/night/night.mjs rehearse --night=n39 [--lanes=a,b,c] [--base=<ref>] [--lint=scoped|full|off] [--no-tool-tests] [--keep]
// After the last lane the fast tier of the tool tests runs once on the merged tree (--no-tool-tests skips it).
// --lanes defaults to every lane of the night, tooling first, the rest by name. --base defaults to int-<night>. The worktree is `<temp>/gtai-rehearse-<night>-<pid>` on the branch
// `rehearse-<night>-<pid>` (not a `<night>-*` name: the lanes' commit-time clash check must not see it);
// both are removed at the end, also after an error, unless --keep. Nothing else is written: no lane, not
// the integration branch, not main. Lint reads this worktree's pass cache through a copy.
// `merge --dry-run` is the 6 s version (git merge-tree: textual conflicts only); this one takes a few
// minutes and also finds what only shows on the merged tree: lint, data tables, the debt ratchet.
// Verdict: OK, NEEDS --debt-reason (everything merges and lints; the merged debt is over the baseline, which
// the merge folds when given a reason), or WOULD STOP (a conflict, a red lint or red tool tests).
// Exit: 0 OK, 1 the other two, 2 usage.
import { spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { cacheDir } from '../lint/pass_cache.mjs';
import { git as morningGit, mergeLane } from '../merge/morning.mjs';
import { defaultOrder, dirtyLanes, git, intBranch, laneBranch, nightTrees, parseFlags, table } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs rehearse --night=<name> [--lanes=<a,b,c>] [--base=<ref>] [--lint=scoped|full|off] [--no-tool-tests] [--keep]';
const SPEC = { night: 'value', lanes: 'value', base: 'value', lint: 'value', keep: 'switch', 'no-tool-tests': 'switch' };
const LINT = ['scoped', 'full', 'off'];
const today = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

/** Runs a node tool in `cwd`: {status, out}. */
export function nodeIn(cwd, args, env = process.env, timeoutMs = 20 * 60000) {
  const r = spawnSync(process.execPath, args, { cwd, env, encoding: 'utf8', windowsHide: true, maxBuffer: 1 << 26, timeout: timeoutMs });
  return { status: r.status ?? -1, out: `${r.stdout ?? ''}${r.stderr ?? ''}` };
}

/** The red checks of a lint output, each with its first issue line: ['gd-size: project/c.gd: 301 lines']. */
export function failing(out) {
  const lines = String(out).split(/\r?\n/);
  return lines.map((l, i) => (/^FAIL /.test(l) ? `${l.slice(5).trim()}${/^ {5}\S/.test(lines[i + 1] ?? '') ? `: ${lines[i + 1].trim().slice(0, 140)}` : ''}` : null)).filter(Boolean);
}

/** One lane into the rehearsal tree: {lane, merge: 'clean'|'auto'|'CONFLICT', files, lint: 'green'|'RED'|'-', checks, note}. */
export function rehearseLane({ tree, lane, lintMode, run, env, date, mg = (args) => morningGit(tree, args) }) {
  const before = mg(['rev-parse', 'HEAD']).stdout;
  const said = [];
  const r = mergeLane(mg, tree, lane, date, (l) => said.push(l));
  if (!r.ok) {
    const files = r.advice.slice(1).filter((l) => /^ {2}\S/.test(l)).map((l) => l.trim().split(':')[0]);
    mg(['merge', '--abort']);
    return { lane, merge: 'CONFLICT', files, lint: '-', checks: [], note: files.length ? `on ${files.join(', ')}` : r.advice[0].replace(/^STOPPED: /, '').slice(0, 160) };
  }
  const paths = mg(['diff', '--name-only', before, 'HEAD']).stdout.split('\n').filter(Boolean);
  const auto = said.length ? 'auto' : 'clean';
  const note = said.map((l) => l.replace(/^morning: /, '').split(' conflicted ')[0]).join(', ');
  if (lintMode === 'off') return { lane, merge: auto, files: paths, lint: '-', checks: [], note: note ? `resolved by the tool: ${note}` : '' };
  const args = ['tools/lint/lint.mjs', '--no-tool-tests']; // as the merge: the tool tests run once, at the end
  if (lintMode === 'scoped') {
    const scope = join(tree, 'build', 'merge', `scope-${lane}.txt`);
    mkdirSync(join(tree, 'build', 'merge'), { recursive: true });
    writeFileSync(scope, `${paths.join('\n')}\n`);
    args.push(`--scope=${scope}`);
  }
  const l = run(tree, args, env);
  const checks = l.status === 0 ? [] : failing(l.out);
  // As the merge: a lint whose only red check is the debt ratchet does not stop it (the debt step folds).
  const debtOnly = checks.length > 0 && checks.every((c) => c.split(':')[0] === 'debt-ratchet');
  return { lane, merge: auto, files: paths, lint: l.status === 0 ? 'green' : debtOnly ? 'debt' : 'RED', checks,
    note: [note ? `resolved by the tool: ${note}` : '', l.status === 0 ? '' : `lint: ${checks.join(', ') || `exit ${l.status}`}`].filter(Boolean).join('; ') };
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = nodeIn, gitRun = git, tmp = tmpdir(), pid = process.pid, env = process.env } = {}) {
  const p = parseFlags(argv, SPEC, 'rehearse');
  const f = p.flags ?? {};
  const trees = f.night ? nightTrees(here, f.night, gitRun) : { lanes: [] };
  // Without --lanes: every lane of the night, tooling first, the rest by name.
  const names = f.lanes ? f.lanes.split(',').filter(Boolean) : defaultOrder(trees);
  const bad = p.error ?? (!f.night ? 'rehearse: --night=<name> is required' : !names.length ? `rehearse: no worktree is on a ${f.night}-* branch: give --lanes=<a,b,c> (in merge order)`
    : f.lint && !LINT.includes(f.lint) ? `rehearse: --lint is one of ${LINT.join(', ')}` : null);
  if (bad) { err(`${bad}\n${USAGE}`); return 2; }
  const known = (b) => gitRun(here, ['rev-parse', '--verify', '-q', `${b}^{commit}`]).ok;
  const base = f.base ?? intBranch(f.night);
  const lanes = names.map((n) => (known(laneBranch(f.night, n)) ? laneBranch(f.night, n) : n));
  const missing = [base, ...lanes].filter((b) => !known(b));
  if (missing.length) { err(`rehearse: git does not know ${missing.join(', ')}\n${USAGE}`); return 2; }
  const tree = join(tmp, `gtai-rehearse-${f.night}-${pid}`);
  const branch = `rehearse-${f.night}-${pid}`;
  const added = gitRun(here, ['worktree', 'add', '-q', '-b', branch, tree, base]);
  if (!added.ok) { err(`rehearse: could not make the rehearsal worktree: ${added.out.trim().split('\n').at(-1)}`); return 2; }
  for (const d of dirtyLanes(trees, lanes, gitRun)) out(`rehearse: note: ${d.branch} has ${d.files} uncommitted file(s) (${d.sample}${d.files > 3 ? ', ...' : ''}): they are not in this rehearsal, nor in the merge`);
  out(`rehearse: ${lanes.length} lane(s) onto ${base} (${gitRun(tree, ['rev-parse', '--short', 'HEAD']).stdout}) in ${tree}; lint per lane: ${f.lint ?? 'scoped'}`);
  const rows = [];
  let debt = null;
  let tools = 'not run';
  try {
    // The lint cache is content-keyed, so this worktree's is valid there; a copy keeps the rehearsal from writing ours.
    const cache = join(tree, 'build', 'lint-cache');
    if (existsSync(cacheDir(here, {}))) cpSync(cacheDir(here, {}), cache, { recursive: true });
    const lintEnv = { ...Object.fromEntries(Object.entries(env).filter(([k]) => !/^GIT_/i.test(k))), GTAI_LINT_CACHE_DIR: cache };
    for (const lane of lanes) {
      const row = rehearseLane({ tree, lane, lintMode: f.lint ?? 'scoped', run, env: lintEnv, date: today() });
      rows.push(row);
      out(`rehearse: ${lane}: merge ${row.merge}${row.lint === '-' ? '' : `, lint ${row.lint === 'debt' ? 'green but the debt ratchet' : row.lint}`}${row.note ? ` (${row.note})` : ''}`);
    }
    if (!f['no-tool-tests']) {
      const t = run(tree, ['tools/tests/run_tools.mjs', '--fast'], lintEnv);
      tools = t.status === 0 ? 'green' : 'RED';
      out(`rehearse: tool tests (fast tier, on the merged tree): ${tools}`);
      if (t.status !== 0) for (const l of t.out.split(/\r?\n/).filter((x) => /^✖ |^test at /.test(x)).slice(0, 12)) out(`rehearse: tool tests: ${l}`);
    }
    const d = run(tree, ['tools/debt/debt.mjs', '--check'], lintEnv);
    debt = d.status === 0 ? (/tighten/.test(d.out) ? 'can tighten' : 'green') : 'OVER the baseline';
    // What nobody accepted is what the fold has to answer for; the accepted lines are only counted.
    const lines = d.out.trim().split(/\r?\n/).filter(Boolean);
    const open = lines.filter((l) => !/\(accepted in /.test(l));
    if (d.status !== 0) {
      for (const l of open.slice(0, 20)) out(`rehearse: debt: ${l.trim()}`);
      out(`rehearse: debt: ${lines.length - open.length} more line(s) are accepted in tools/debt/accepted.jsonl${open.length > 20 ? `; ${open.length - 20} unaccepted line(s) not shown` : ''}`);
    }
  } finally {
    if (!f.keep) {
      const gone = gitRun(here, ['worktree', 'remove', '--force', tree]);
      if (!gone.ok) rmSync(tree, { recursive: true, force: true });
      gitRun(here, ['worktree', 'prune']);
      gitRun(here, ['branch', '-D', branch]);
    }
  }
  for (const l of table(['lane', 'merge', 'lint', 'files', 'note'], rows.map((r) => [r.lane, r.merge, r.lint, r.merge === 'CONFLICT' ? r.files.length : r.files.length, r.note]))) out(l);
  const conflicts = rows.filter((r) => r.merge === 'CONFLICT');
  const red = rows.filter((r) => r.lint === 'RED');
  const clean = !conflicts.length && !red.length && debt !== 'OVER the baseline' && tools !== 'RED';
  // Debt alone does not stop a merge that was given a reason for it: say that, not WOULD STOP.
  const debtOnly = !clean && !conflicts.length && !red.length && tools !== 'RED';
  out(`rehearse: ${clean ? 'OK' : debtOnly ? 'NEEDS --debt-reason' : 'WOULD STOP'}: ${rows.length - conflicts.length} of ${rows.length} lane(s) merge`
    + `${conflicts.length ? `; conflict: ${conflicts.map((r) => `${r.lane} (${r.files.slice(0, 3).join(', ') || 'see above'})`).join(', ')}` : ''}`
    + `${red.length ? `; lint red after: ${red.map((r) => `${r.lane} (${r.checks.map((c) => c.split(':')[0]).join(', ') || 'see above'})`).join(', ')}` : ''}`
    + `; tool tests: ${tools}; debt: ${debt}${debt === 'OVER the baseline' ? ' (give the merge --debt-reason="<why>", or shrink what is named above)' : ''}`
    + `${f.keep ? `; kept ${tree} on ${branch}` : '; the rehearsal worktree and branch are removed'}`);
  return clean ? 0 : 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
