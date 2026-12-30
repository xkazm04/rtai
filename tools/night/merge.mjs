#!/usr/bin/env node
// The night's merge: lanes into the integration branch in the order given, lint after each merge (so a
// red lint names the lane that brought it), fresh native DLLs, the unit and scenario gate once, then
// the debt fold. It is tools/merge/morning.mjs (its merge, conflict advice, resume state, logged and
// timed steps, no push, never main) with three steps of its own.
//   node tools/night/night.mjs merge --night=n39 [--lanes=a,b,c] [--int=<worktree>] [--lint=scoped|full|off]
//     [--steps=merge,native,gates,debt] [--debt-reason="<why>"] [--date=<yyyy-mm-dd>] [--timeout=<min>] [--resume] [--dry-run]
// --lanes are lane names or branches, in merge order; without it every lane of the night, tooling first (the
// tree then lints with the night's own tools). A lane is found by its BRANCH (`<night>-<lane>`), whatever its
// folder is called. --int defaults to the worktree on int-<night>; run it from any worktree of the repo.
//   merge   per lane: `git merge --no-ff`; a conflict STOPS with the files named and what to do with each
//           (a data table that conflicts only as text is merged row by row); then lint without the tool
//           tests: `scoped` (default) runs the whole-tree checks and gdformat/gdlint on the files the
//           lane changed (a lane that touched tools/ gets every file), `full` the whole lint, `off` none.
//           A lint whose only red check is the debt ratchet does not stop: the debt step folds it once.
//   native  DLLs that are not this tree's are synced from a worktree that has them fresh, else built.
//   gates   the tool tests (`run_tools.mjs --all`), `run_unit.mjs`, `run_scenarios.mjs` (both `--parts=3`): each once. Each is
//           also a step of its own (`--steps=tool-tests`, `unit`, `scenarios`), so one gate can be run alone.
//   debt    the ratchet; a rise needs --debt-reason (09 CH-06: the merge step folds and tightens).
// Every step and every gate is recorded in <int>/build/merge-state.json as it goes green: --resume skips what
// is recorded (a lane merged, a lane linted, a gate, a step) and goes on from the red one.
// --dry-run changes nothing: it prints the order, the command(s) each step would run (with --resume: what is
// already done) and what `git merge-tree` says each lane would conflict on.
// Logs: <int>/build/merge/logs/<step>.log. Exit: 0 done, 1 stopped at a red step (fix, commit, --resume), 2 refused.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { copyPassCache } from '../lint/pass_cache.mjs';
import { STEP_RUNNERS, main as morning, mergeLane } from '../merge/morning.mjs';
import { gitIn, main as preview } from '../merge/preview.mjs';
import { freshness, readStamp } from '../native/stamp.mjs';
import { copyInto } from '../native/sync.mjs';
import { defaultOrder, dirtyLanes, git, intBranch, laneBranch, nightTrees, parseFlags } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs merge --night=<name> [--lanes=<a,b,c>] [--int=<worktree>] [--lint=scoped|full|off] [--steps=merge,native,gates,debt|tool-tests|unit|scenarios] [--debt-reason="<why>"] [--date=<yyyy-mm-dd>] [--timeout=<min>] [--resume] [--dry-run]';
const SPEC = { night: 'value', lanes: 'value', int: 'value', lint: 'value', steps: 'value', 'debt-reason': 'value', date: 'value', timeout: 'value', resume: 'switch', 'dry-run': 'switch' };
export const STEPS = ['merge', 'native', 'gates', 'debt'];
/** The gates, each also a step of its own: [name, script, args, how to re-run the red ones]. */
export const GATES = [['tool-tests', 'tools/tests/run_tools.mjs', ['--all'], 'node --test <the file named>'], ['unit', 'tools/tests/run_unit.mjs', ['--parts=3'], 'node tools/tests/run_unit.mjs --failed'],
  ['scenarios', 'tools/tests/run_scenarios.mjs', ['--parts=3'], 'node tools/tests/run_scenarios.mjs --only=<names>']];
const ALL_STEPS = [...STEPS, ...GATES.map((g) => g[0])];
const LINT = ['scoped', 'full', 'off'];
const red = (text, re) => String(text).split(/\r?\n/).filter((l) => re.test(l)).slice(0, 12);

/** The lint after one lane's merge: {ok} or {ok: false, advice}. `paths` are what the merge changed. */
export function lintAfter(ctx, lane, mode, paths) {
  // The tool tests run once, in the gates: after every lane they were 2 to 3 minutes each (ten lanes, 25 min).
  const args = ['tools/lint/lint.mjs', '--no-tool-tests'];
  if (mode === 'scoped') {
    const scope = join(ctx.cwd, 'build', 'merge', `scope-${lane}.txt`);
    // On --resume the lane's merge is already in HEAD's history: the scope written then is the one to re-lint.
    if (paths !== null || !existsSync(scope)) { mkdirSync(join(ctx.cwd, 'build', 'merge'), { recursive: true }); writeFileSync(scope, `${(paths ?? []).join('\n')}\n`); }
    args.push(`--scope=${scope}`);
  }
  const r = ctx.run(`lint-${lane}`, 'node', args);
  if (r.status === 0) return { ok: true };
  // Each lane accepted its own debt against the base; merged, the sums are new numbers nobody accepted.
  // That is the debt step's fold, once, not a reason to stop after every lane (n39 rehearsal: six of ten).
  const checks = red(r.out, /^FAIL /).map((l) => l.slice(5).trim());
  if (checks.length && checks.every((c) => c === 'debt-ratchet')) return { ok: true, debt: true };
  return { ok: false, advice: [`STOPPED: lint is red after merging ${lane} (it was green before this lane); log ${r.log}`, ...red(r.out, /^FAIL |^✖ /).map((l) => `  ${l}`),
    'Fix it in the integration worktree, commit, and run again with --resume (the lint of this lane runs again first).'] };
}

/** The night's own steps over morning's: lint per merged lane, DLLs by sync before build, unit + scenarios. */
export function nightRunners({ lint = 'scoped', trees = [], fresh = freshness, copy = copyInto } = {}) {
  return { ...STEP_RUNNERS,
    merge: (ctx) => {
      for (const lane of ctx.lanes) {
        let paths = null;
        if (!ctx.done.includes(`merge:${lane}`)) {
          const before = ctx.git(['rev-parse', 'HEAD']).stdout;
          const r = mergeLane(ctx.git, ctx.cwd, lane, ctx.date, ctx.out);
          if (!r.ok) return r;
          ctx.mark(`merge:${lane}`);
          paths = ctx.git(['diff', '--name-only', before, 'HEAD']).stdout.split('\n').filter(Boolean);
          ctx.out(`merge: ${r.note} (${paths.length} file(s))`);
        }
        if (lint === 'off' || ctx.done.includes(`lint:${lane}`)) continue;
        const l = lintAfter(ctx, lane, lint, paths);
        if (!l.ok) return l;
        ctx.mark(`lint:${lane}`);
        ctx.out(l.debt ? `merge: lint after ${lane}: only the debt ratchet is red (the merged sums are over the baseline: the debt step folds it${ctx.debtReason ? '' : ', and will ask for --debt-reason'})`
          : `merge: lint green after ${lane} (${lint})`);
      }
      return { ok: true };
    },
    native: (ctx) => {
      const mine = fresh(ctx.cwd);
      if (mine.state === 'fresh') { ctx.out('merge: native DLLs are this tree\'s already'); return { ok: true }; }
      const donor = trees.find((t) => { try { return resolve(t) !== resolve(ctx.cwd) && fresh(t).state === 'fresh' && readStamp(t).native_tree === mine.want; } catch { return false; } });
      if (donor) {
        try { copy(donor, ctx.cwd, readStamp(donor)); ctx.out(`merge: native DLLs synced from ${donor} (native/ ${String(mine.want).slice(0, 8)})`); return { ok: true }; }
        catch (e) { ctx.out(`merge: could not sync the DLLs from ${donor} (${e.code ?? e.message}): building`); }
      }
      return STEP_RUNNERS.native(ctx);
    },
    gates: (ctx) => {
      for (const g of GATES) {
        if (ctx.done.includes(`gate:${g[0]}`)) { ctx.out(`merge: ${g[0]}: green earlier, skipped`); continue; }
        const r = gate(ctx, g);
        if (!r.ok) return r;
      }
      return { ok: true };
    },
    ...Object.fromEntries(GATES.map((g) => [g[0], (ctx) => gate(ctx, g)])),
  };
}

/** One gate: runs it, prints its verdict line, records `gate:<name>` when green. */
function gate(ctx, [name, script, args, again]) {
  const r = ctx.run(name, 'node', [script, ...args]);
  const verdict = red(r.out, /^(run_tools|unit-tests|scenario-tests):/).at(-1) ?? `${name}: exit ${r.status}`;
  ctx.out(`merge: ${verdict}`);
  if (r.status !== 0) return { ok: false, advice: [`STOPPED: the ${name} gate is red; log ${r.log}`, ...red(r.out, /^\s+FAIL |^✖ /).map((l) => `  ${l.trim()}`),
    `Re-run the red ones in the integration worktree (${again}); fix, commit, and run again with --resume.`] };
  if (!ctx.done.includes(`gate:${name}`)) ctx.mark(`gate:${name}`);
  return { ok: true };
}

/** What each step would run, for --dry-run: the lanes in order with their two commands, then the steps.
 *  `done` is the resume record (merge:<lane>, lint:<lane>, gate:<name>, <step>). */
export function planLines({ lanes, steps, lint, debtReason, ahead = {}, done = [] }) {
  const was = (k) => (done.includes(k) ? ' [done]' : '');
  const out = [];
  if (steps.includes('merge')) {
    lanes.forEach((b, i) => {
      out.push(`  ${String(i + 1).padStart(2)}. ${b}: ${ahead[b] ?? '?'} commit(s) to merge${ahead[b] === '0' ? ' (already in: a no-op)' : ''}`,
        `        git merge --no-ff ${b}${was(`merge:${b}`)}`);
      if (lint !== 'off') out.push(`        node tools/lint/lint.mjs --no-tool-tests${lint === 'scoped' ? ` --scope=build/merge/scope-${b}.txt` : ''}${was(`lint:${b}`)}`);
    });
  }
  const gateLine = (g) => `node ${g[1]}${g[2].length ? ` ${g[2].join(' ')}` : ''}${was(`gate:${g[0]}`)}`;
  for (const s of steps) {
    const label = (name) => `  ${`${name}:`.padEnd(11)} `;
    const more = ' '.repeat(14);
    if (s === 'native') out.push(`${label('native')}node tools/native/build.mjs --check; not fresh: the DLLs of a worktree that has them fresh are copied in, else node tools/native/build.mjs${was('native')}`);
    else if (s === 'gates') GATES.forEach((g, i) => out.push(`${i ? more : label('gates')}${gateLine(g)}`));
    else if (s === 'debt') out.push(`${label('debt')}node tools/debt/debt.mjs --check${was('debt')}; every rise already accepted by its lane: node tools/debt/debt.mjs --update (tightens), then a commit of baseline.json`,
      debtReason ? `${more}a rise nobody accepted: node tools/debt/debt.mjs --update --accept-regression="${debtReason}", then a commit of baseline.json + accepted.jsonl`
        : `${more}a rise nobody accepted: it STOPS and asks for --debt-reason="<why>" (none given)`);
    else if (s !== 'merge') out.push(`${label(s)}${gateLine(GATES.find((g) => g[0] === s))}`);
  }
  out.push('  every step is recorded as it goes green: after a red one fix, commit, and run the same line with --resume; one gate alone: --steps=tool-tests | unit | scenarios');
  return out;
}

/** The integration worktree starts with this worktree's gdformat/gdlint pass cache (pass_cache.mjs). */
export const warmLintCache = copyPassCache;

const today = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, morningMain = morning, previewMain = preview, runner = null, env = process.env, deps = {} } = {}) {
  const p = parseFlags(argv, SPEC, 'merge');
  const f = p.flags ?? {};
  const steps = (f.steps ?? STEPS.join(',')).split(',').filter(Boolean);
  const bad = p.error ?? (!f.night ? 'merge: --night=<name> is required'
    : f.lint && !LINT.includes(f.lint) ? `merge: --lint is one of ${LINT.join(', ')}` : steps.find((s) => !ALL_STEPS.includes(s)) ? `merge: the steps are ${ALL_STEPS.join(', ')}` : null);
  if (bad) { err(`${bad}\n${USAGE}`); return 2; }
  const trees = nightTrees(here, f.night, run);
  const int = f.int ? resolve(f.int) : trees.int?.path;
  if (!int) { err(`merge: no worktree is on ${intBranch(f.night)}: name the integration worktree with --int=<worktree>\n${USAGE}`); return 2; }
  // No --lanes: every lane of the night, tooling first (the order the rehearsal uses).
  const names = f.lanes ? f.lanes.split(',').filter(Boolean) : defaultOrder(trees);
  if (!names.length) { err(`merge: no worktree is on a ${f.night}-* branch: name the lanes with --lanes=<a,b,c>\n${USAGE}`); return 2; }
  const known = (b) => run(here, ['show-ref', '--verify', '-q', `refs/heads/${b}`]).ok;
  const lanes = names.map((n) => (known(laneBranch(f.night, n)) ? laneBranch(f.night, n) : n));
  const missing = lanes.filter((b) => !known(b));
  if (missing.length) { err(`merge: no such branch: ${missing.join(', ')}`); return 2; }
  const lint = f.lint ?? 'scoped';
  for (const d of dirtyLanes(trees, lanes, run)) out(`merge: note: ${d.branch} has ${d.files} uncommitted file(s) (${d.sample}${d.files > 3 ? ', ...' : ''}): only what is committed is merged`);
  const target = run(int, ['symbolic-ref', '--short', '-q', 'HEAD']).stdout || '(detached)';
  if (f['dry-run']) {
    out(`merge: DRY RUN into ${target} at ${int}: ${steps.join(' -> ')}; lint per merge: ${lint}${f.lanes ? '' : '; no --lanes: every lane, tooling first'}`);
    let done = [];
    if (f.resume) { try { done = JSON.parse(readFileSync(join(int, 'build', 'merge-state.json'), 'utf8')).done ?? []; } catch { out('merge:   --resume: no build/merge-state.json there yet (nothing is recorded as done)'); } }
    const ahead = Object.fromEntries(lanes.map((b) => [b, run(here, ['rev-list', '--count', `${target}..${b}`]).stdout || '?']));
    for (const l of planLines({ lanes, steps, lint, debtReason: f['debt-reason'], ahead, done })) out(`merge: ${l}`);
    if (!steps.includes('merge')) { out('merge: DRY RUN: no merge step named; nothing was changed'); return 0; }
    const code = previewMain([`--lanes=${lanes.join(',')}`, `--base=${target}`], { git: gitIn(int), out, err });
    out(`merge: DRY RUN: ${code === 0 ? 'every lane would merge without a person' : code === 1 ? 'a lane would STOP on a conflict (named above)' : 'the preview could not run'}; nothing was changed`);
    return code === 0 ? 0 : code === 1 ? 1 : 2;
  }
  // The integration worktree's first lint should not judge every script again: it gets the gdformat/gdlint pass
  // cache of the worktree this runs from, or, run from the integration worktree itself, of a lane (tooling first).
  const warm = resolve(int) !== resolve(here) ? [here] : [...trees.lanes].sort((a, b) => (b.lane === 'tooling') - (a.lane === 'tooling')).map((w) => w.path);
  const from = lint === 'off' ? null : warm.find((d) => warmLintCache(d, int).length);
  if (from) out(`merge: lint pass cache copied from ${from} (keyed by file bytes: the first lint there does not start cold)`);
  if (!env.GTAI_CAP_STATUS) out('merge: note: GTAI_CAP_STATUS is not set: the gates run without the governor (source gtai-cap/gov/env.sh first)');
  const args = [`--worktree=${int}`, `--lanes=${lanes.join(',')}`, `--date=${f.date ?? today()}`, `--steps=${steps.join(',')}`,
    ...(f['debt-reason'] ? [`--debt-reason=${f['debt-reason']}`] : []), ...(f.timeout ? [`--timeout=${f.timeout}`] : []), ...(f.resume ? ['--resume'] : [])];
  if (!f.lanes) out(`merge: no --lanes: every lane of ${f.night}, tooling first: ${lanes.join(' -> ')}`);
  const r = morningMain(args, { out, err, run: runner, runners: nightRunners({ lint, trees: trees.all.map((w) => w.path), ...deps }) });
  const again = `node tools/night/night.mjs merge ${argv.filter((a) => a !== '--resume').join(' ')} --resume`;
  if (r.code === 0) out(`merge: OK: ${lanes.length} lane(s) in ${target} at ${run(int, ['rev-parse', '--short', 'HEAD']).stdout}; steps ${steps.join(', ')} green; nothing was pushed. Next: node tools/night/night.mjs clean --night=${f.night}`);
  else if (r.code === 1) out(`merge: STOPPED at ${r.stoppedAt} (what to do is above). Then: ${again}`);
  else out('merge: REFUSED (the reason is above); nothing was changed');
  return r.code;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
