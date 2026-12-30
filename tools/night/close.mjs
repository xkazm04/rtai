#!/usr/bin/env node
// The director's work after a round, as one command: wait until every lane has closed the round, merge the
// lanes into the integration branch in order (a data table that conflicts only as text is merged row by row),
// lint after each merge, the gates once, the debt fold, the smoke on the merged tree, the scene doctor, the morning page.
//   node tools/night/night.mjs close --night=n39 --since=<HH:MM|ISO> [--lanes=a,b,c] [--int=<worktree>]
//     [--steps=wait,merge,smoke,doctor,page] [--wait=<min>] [--poll=<min>] [--lint=scoped|full|off]
//     [--merge-steps=merge,native,gates,debt] [--debt-reason="<why>"] [--smoke=quick|headless|both|soak|all|off]
//     [--out=<dir>] [--page=<dir>] [--section="Round 4"] [--timeout=<min>] [--resume] [--dry-run]
//   wait   `night status --since`: a lane is finished when its REPORT was committed since that time and its
//          tree is clean. Not all finished: it STOPS and names them, or with --wait=<min> looks again every
//          --poll minutes (default 5) for at most that long. A lane left out with --lanes is neither waited
//          for nor merged. --dirty-ok: a lane whose REPORT is committed since then is finished even with
//          uncommitted files (only what is committed is merged; the merge names them).
//   merge  `night merge` (tools/night/merge.mjs): the lanes in the --lanes order (default every lane, tooling
//          first), a lint after each, fresh DLLs, the tool tests + unit + scenario gates once, the debt fold.
//          The first conflict or red step stops it with the files named; --merge-steps picks its steps.
//   smoke  `night smoke --tree=<int>` (--smoke: quick 20 min, the default: headless on off/on + 4 windowed cases;
//          headless 15 min, both 35, soak 20, all 55; off skips it),
//          report <out>/smoke.md.
//   doctor the scene doctor over the merged tree with --<night>=on (doctor_step.mjs, needs a window): the count and
//          the three worst stills go into close.md, all of them to <out>/doctor. It never stops the close.
//   page   `night page --night=<name> --out=<page>` (default <out>/page): the draft from the lanes' REPORTs and
//          masters. A lanes.json somebody edited is never written over: the step stops and says how to go on.
//          --section="Round 4": a later round's page (that section of each REPORT, the takes filmed since --since).
// Every step is recorded in <int>/build/close-state.json as it goes green, and <out>/close.md (default
// <int>/build/night-close/) says what each step did, its verdict line and log. After a stop: fix (in the
// integration worktree for the merge), commit, and run the same line with --resume: what is green is skipped, an
// interrupted merge carries on from its own record (merge --resume). --dry-run changes and waits for nothing:
// it reads the lanes' state, runs `merge --dry-run` (every command, and the conflicts git merge-tree sees) and
// prints the smoke and page commands. Nothing is pushed; main is never touched.
// Exit: 0 every step green, 1 stopped at a red step (or, dry, a step that would stop), 2 usage or refused.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { defaultRun } from '../merge/morning.mjs';
import { doctorStep } from './doctor_step.mjs';
import { git, intBranch, laneBranch, nightTrees, parseFlags } from './lib.mjs';
import { main as mergeMain } from './merge.mjs';
import { sinceMs, main as statusMain } from './status.mjs';

const USAGE = 'usage: node tools/night/night.mjs close --night=<name> --since=<HH:MM|ISO> [--lanes=<a,b,c>] [--int=<worktree>] [--steps=wait,merge,smoke,doctor,page] [--wait=<min>] [--poll=<min>] [--lint=scoped|full|off] [--merge-steps=<list>] [--debt-reason="<why>"] [--smoke=quick|headless|both|soak|all|off] [--out=<dir>] [--page=<dir>] [--section="Round 4"] [--timeout=<min>] [--dirty-ok] [--resume] [--dry-run]';
const SPEC = { night: 'value', since: 'value', lanes: 'value', int: 'value', steps: 'value', wait: 'value', poll: 'value', lint: 'value', 'merge-steps': 'value',
  'debt-reason': 'value', smoke: 'value', out: 'value', page: 'value', section: 'value', timeout: 'value', resume: 'switch', 'dry-run': 'switch', 'dirty-ok': 'switch' };
export const STEPS = ['wait', 'merge', 'smoke', 'doctor', 'page'];
/** --smoke: the smoke's pass flags and its time limit in minutes (the measured run times, doubled). */
export const SMOKE = { quick: [['--quick'], 40], headless: [[], 40], both: [['--both'], 80], soak: [['--soak'], 50], all: [['--both', '--soak'], 120], off: [null, 0] };
const STATE = join('build', 'close-state.json');
const tool = (name) => fileURLToPath(new URL(`./${name}.mjs`, import.meta.url));
const sleepMs = (ms) => new Promise((r) => { setTimeout(r, ms); });

/** The night's lanes that have not closed the round: [{lane, branch, why}] or {error}. `branches` limits them. */
export function unfinished({ night, since, branches, here, run, status = statusMain, statusDeps = {}, dirtyOk = false }) {
  const lines = [];
  const code = status([`--night=${night}`, `--since=${since}`, '--json'], { out: (l) => lines.push(l), err: (l) => lines.push(l), here, run, ...statusDeps });
  if (code !== 0) return { error: lines.join(' ').slice(0, 400) };
  const lanes = JSON.parse(lines.join('\n')).lanes.filter((l) => l.lane !== '(int)' && (!branches || branches.includes(l.branch)));
  const why = (l) => [l.report !== 'yes' && `report ${l.report}`, l.dirty && `${l.dirty} uncommitted file(s)`, l.side && `tree on ${l.side}`].filter(Boolean).join(', ');
  // --dirty-ok: a lane whose REPORT is committed since then is done even with files left uncommitted (a stray take,
  // a scratch note): only what is committed is merged anyway, and the merge names those files.
  const done = (l) => l.finished || (dirtyOk && l.report === 'yes' && !l.side);
  return { lanes: lanes.length, open: lanes.filter((l) => !done(l)).map((l) => ({ lane: l.lane, branch: l.branch, why: why(l) || 'not finished' })) };
}

const openLine = (open) => open.map((o) => `${o.lane} (${o.why})`).join(', ');

async function waitStep(ctx) {
  const deadline = ctx.now() + ctx.waitMin * 60000;
  for (;;) {
    const u = unfinished(ctx.statusArgs);
    if (u.error) return { ok: false, advice: [`STOPPED: night status could not read the lanes: ${u.error}`] };
    if (!u.open.length) return { ok: true, verdict: `${u.lanes} lane(s) finished since ${ctx.since}` };
    const left = deadline - ctx.now();
    if (left <= 0) {
      return { ok: false, verdict: `${u.open.length} of ${u.lanes} lane(s) not finished`, advice: [`STOPPED: ${u.open.length} of ${u.lanes} lane(s) have not finished since ${ctx.since} (REPORT committed since then, tree clean):`,
        ...u.open.map((o) => `  ${o.lane}: ${o.why}`), `Wait (--wait=<min> looks again every --poll minutes), take a lane with a committed REPORT and stray uncommitted files as done (--dirty-ok), or leave a lane out with --lanes=<the others> (its work is then not merged).`] };
    }
    const nap = Math.min(left, ctx.pollMin * 60000);
    ctx.out(`close: wait: ${u.open.length} of ${u.lanes} not finished yet: ${openLine(u.open)}; next look in ${Math.round(nap / 6000) / 10} min`);
    await ctx.sleep(nap);
  }
}

function mergeArgs(ctx, extra = []) {
  return [`--night=${ctx.night}`, ...(ctx.lanes ? [`--lanes=${ctx.lanes.join(',')}`] : []), `--int=${ctx.int}`, `--lint=${ctx.lint}`, ...(ctx.mergeSteps ? [`--steps=${ctx.mergeSteps}`] : []),
    ...(ctx.debtReason ? [`--debt-reason=${ctx.debtReason}`] : []), ...extra];
}

function mergeStep(ctx) {
  // Merge keeps its own record; a resumed close resumes the merge only when that merge has started.
  const resume = ctx.started.includes('merge') && existsSync(join(ctx.int, 'build', 'merge-state.json'));
  ctx.start('merge');
  const seen = [];
  const code = ctx.merge(mergeArgs(ctx, resume ? ['--resume'] : []), { out: (l) => { seen.push(l); ctx.out(l); }, err: (l) => { seen.push(l); ctx.err(l); }, here: ctx.here, run: ctx.run, env: ctx.env, ...ctx.mergeDeps });
  const verdict = seen.filter((l) => /^merge: (OK|STOPPED|REFUSED)/.test(l)).at(-1) ?? `merge: exit ${code}`;
  if (code === 0) return { ok: true, verdict };
  const at = seen.findIndex((l) => /^STOPPED:/.test(l));
  const named = at < 0 ? seen.filter((l) => /^merge: /.test(l) === false).slice(-6) : seen.slice(at, at + 14).filter((l, i) => i === 0 || /^\s/.test(l));
  return { ok: false, verdict, advice: [...named, `Fix it in ${ctx.int} (the merge's advice is above), commit there, then run close again with --resume.`] };
}

/** smoke and page run as child processes of their own (logged, timed, the process tree killed on a timeout). */
function childStep(ctx, name, args, minutes, re) {
  const r = ctx.exec(name, 'node', args, minutes);
  const lines = String(r.out ?? '').split(/\r?\n/);
  const verdict = lines.filter((l) => re.test(l)).at(-1) ?? `${name}: exit ${r.status}`;
  if (r.status === 0) return { ok: true, verdict, log: r.log };
  const named = lines.filter((l) => /FAIL|edited since|refused|cannot|error/i.test(l) && l !== verdict).slice(0, 10).map((l) => `  ${l.trim()}`);
  return { ok: false, verdict, log: r.log, advice: [`STOPPED: the ${name} step is red (exit ${r.status}); log ${r.log}`, `  ${verdict}`, ...named, name === 'page'
    ? 'Edit or rebuild the page (the line above says how), then run close again with --resume.' : 'Read the report, fix it in the integration worktree, commit, then run close again with --resume.'] };
}

export function smokeArgs(ctx) {
  return [tool('smoke'), `--tree=${ctx.int}`, ...SMOKE[ctx.smoke][0], `--report=${join(ctx.outDir, 'smoke.md')}`, `--out=${join(ctx.outDir, 'smoke')}`];
}
export const pageArgs = (ctx) => [tool('page'), `--night=${ctx.night}`, `--out=${ctx.page}`, ...(ctx.section ? [`--section=${ctx.section}`, ...(ctx.since ? [`--since=${ctx.since}`] : [])] : [])];

const RUNNERS = {
  wait: waitStep,
  merge: mergeStep,
  smoke: (ctx) => (ctx.smoke === 'off' ? { ok: true, verdict: 'smoke: off (--smoke=off)' } : childStep(ctx, 'smoke', smokeArgs(ctx), ctx.timeout ?? SMOKE[ctx.smoke][1], /^smoke: (PASS|FAIL)/)),
  doctor: (ctx) => {
    const r = doctorStep({ tree: ctx.int, night: ctx.night, out: join(ctx.outDir, 'doctor'), exec: ctx.exec });
    ctx.state.doctor = r.text;
    return r;
  },
  page: (ctx) => childStep(ctx, 'page', pageArgs(ctx), ctx.timeout ?? 30, /^page: (OK|FAIL)/),
};

/** <out>/close.md: one row per step as it stands. */
export function summary(state) {
  const rows = STEPS.filter((s) => state.steps[s]).map((s) => { const r = state.steps[s]; return `| ${s} | ${r.state} | ${r.seconds ?? ''} | ${String(r.verdict ?? '').replace(/\|/g, '/')} | ${r.log ?? ''} |`; });
  return [`# night close: ${state.night} (since ${state.since})`, '', `Integration worktree \`${state.int}\`; started ${state.started_at}.`, '',
    '| step | state | seconds | verdict | log |', '|---|---|---|---|---|', ...rows, '', ...(state.doctor ? [state.doctor] : [])].join('\n');
}

/** What each step costs on a quiet machine, in minutes (measured: n39 r3-r4 and n40; the governor's waits come on
 *  top when the lanes still run): a merge's scoped lint a lane (8-30 s measured), the gates once (the tool tests, the unit suite,
 *  the scenarios), the debt fold, each smoke, the page. */
export const MINUTES = { lint: 0.5, gates: 25, native: 1, smoke: { quick: 20, headless: 15, both: 35, soak: 20, all: 55, off: 0 }, doctor: 8, page: 5 };

/** The dry run's last line before its verdict: the close's time, step by step, and whether it fits the hour. */
export function estimate(steps, lanes, smoke) {
  const parts = [];
  if (steps.includes('merge')) parts.push(['merge', Math.round(lanes * MINUTES.lint + MINUTES.native + MINUTES.gates)]);
  if (steps.includes('smoke')) parts.push([`smoke (${smoke})`, MINUTES.smoke[smoke] ?? 0]);
  if (steps.includes('doctor')) parts.push(['doctor', MINUTES.doctor]);
  if (steps.includes('page')) parts.push(['page', MINUTES.page]);
  const total = parts.reduce((a, [, m]) => a + m, 0);
  return `close: estimate on a quiet machine: ${parts.map(([n, m]) => `${n} ~${m} min`).join(', ')}: ~${total} min${total > 60 ? `: MORE than the hour (--smoke=headless saves ${(MINUTES.smoke[smoke] ?? 0) - MINUTES.smoke.headless} min, --smoke=off ${MINUTES.smoke[smoke] ?? 0})` : ', within the hour'}`;
}

function dryRun(ctx, steps) {
  let stops = 0;
  ctx.out(`close: DRY RUN for ${ctx.night} into ${ctx.int}: ${steps.join(' -> ')}`);
  for (const s of steps) {
    if (ctx.done.includes(s)) { ctx.out(`close: ${s}: [done] (--resume would skip it)`); continue; }
    if (s === 'wait') {
      const u = unfinished(ctx.statusArgs);
      if (u.error) { stops++; ctx.out(`close: wait: night status could not read the lanes: ${u.error}`); continue; }
      if (u.open.length) stops++;
      ctx.out(`close: wait: ${u.lanes - u.open.length} of ${u.lanes} lane(s) finished since ${ctx.since}${u.open.length ? `; not yet: ${openLine(u.open)}${ctx.waitMin ? ` (it would look again every ${ctx.pollMin} min for ${ctx.waitMin} min)` : ' (it would STOP here)'}` : ''}`);
    } else if (s === 'merge') {
      const code = ctx.merge(mergeArgs(ctx, ['--dry-run']), { out: ctx.out, err: ctx.err, here: ctx.here, run: ctx.run, env: ctx.env, ...ctx.mergeDeps });
      if (code !== 0) stops++;
    } else if (s === 'doctor') ctx.out(`close: doctor: node tools/doctor/doctor.mjs all --seconds=20 in ${ctx.int}, the night on; it never stops the close`);
    else if (s === 'smoke') ctx.out(ctx.smoke === 'off' ? 'close: smoke: off' : `close: smoke: node ${smokeArgs(ctx).map((a) => (a.includes(' ') ? `"${a}"` : a)).join(' ')} (limit ${ctx.timeout ?? SMOKE[ctx.smoke][1]} min)`);
    else ctx.out(`close: page: node ${pageArgs(ctx).map((a) => (a.includes(' ') ? `"${a}"` : a)).join(' ')}`);
  }
  const lanes = (ctx.lanes ?? nightTrees(ctx.here, ctx.night, ctx.run).lanes.map((w) => w.branch)).length;
  ctx.out(estimate(steps.filter((s) => !ctx.done.includes(s)), lanes, ctx.smoke));
  ctx.out(`close: DRY RUN: ${stops ? `${stops} step(s) would stop (named above)` : 'every step would run'}; nothing was changed`);
  return stops ? 1 : 0;
}

function options(argv, here, run) {
  const p = parseFlags(argv, SPEC, 'close');
  const f = p.flags ?? {};
  const steps = (f.steps ?? STEPS.join(',')).split(',').filter(Boolean);
  const num = (v, d) => (v === undefined ? d : Number(v));
  const bad = p.error ?? (!f.night ? 'close: --night=<name> is required'
    : steps.find((s) => !STEPS.includes(s)) ? `close: the steps are ${STEPS.join(', ')}`
      : steps.includes('wait') && !f.since ? 'close: --since=<HH:MM|ISO> (the round\'s start) is required for the wait step'
        : f.since && Number.isNaN(sinceMs(f.since)) ? `close: --since takes HH:MM or an ISO time, not ${f.since}`
          : f.smoke && !SMOKE[f.smoke] ? `close: --smoke is one of ${Object.keys(SMOKE).join(', ')}`
            : [f.wait, f.poll, f.timeout].some((v) => v !== undefined && !(Number(v) >= 0)) ? 'close: --wait, --poll and --timeout take minutes' : null);
  if (bad) return { error: bad };
  const trees = nightTrees(here, f.night, run);
  const int = f.int ? resolve(f.int) : trees.int?.path;
  if (!int) return { error: `close: no worktree is on ${intBranch(f.night)}: name the integration worktree with --int=<worktree>` };
  const known = (b) => run(here, ['show-ref', '--verify', '-q', `refs/heads/${b}`]).ok;
  const lanes = f.lanes ? f.lanes.split(',').filter(Boolean).map((n) => (known(laneBranch(f.night, n)) ? laneBranch(f.night, n) : n)) : null;
  const out = resolve(f.out ?? join(int, 'build', 'night-close'));
  return { f, steps, int, lanes, out, waitMin: num(f.wait, 0), pollMin: num(f.poll, 5) || 5, timeout: f.timeout === undefined ? null : Number(f.timeout) };
}

export async function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, env = process.env, now = Date.now, sleep = sleepMs,
  merge = mergeMain, mergeDeps = {}, status = statusMain, statusDeps = {}, exec = null } = {}) {
  const o = options(argv, here, run);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const { f } = o;
  const stateFile = join(o.int, STATE);
  let state = { schema: 'gtai.night-close/1', night: f.night, since: f.since ?? null, int: o.int, started_at: new Date(now()).toISOString(), done: [], started: [], steps: {} };
  if (f.resume) {
    try { state = JSON.parse(readFileSync(stateFile, 'utf8')); } catch { err(`close: refused: nothing to resume (no readable ${stateFile}); run without --resume`); return 2; }
    if (!Array.isArray(state.done) || state.night !== f.night) { err(`close: refused: ${stateFile} is not a close record of ${f.night}: read it, then delete it and start again`); return 2; }
  }
  const save = () => { mkdirSync(join(o.int, 'build'), { recursive: true }); writeFileSync(stateFile, JSON.stringify(state, null, 1)); mkdirSync(o.out, { recursive: true }); writeFileSync(join(o.out, 'close.md'), summary(state)); };
  const ctx = { night: f.night, since: f.since, int: o.int, lanes: o.lanes, lint: f.lint ?? 'scoped', mergeSteps: f['merge-steps'], debtReason: f['debt-reason'], smoke: f.smoke ?? 'quick', section: f.section ?? null,
    out, err, here, run, env, now, sleep, merge, mergeDeps, waitMin: o.waitMin, pollMin: o.pollMin, timeout: o.timeout, page: resolve(f.page ?? join(o.out, 'page')),
    done: state.done, started: state.started ?? [], start: (s) => { state.started = [...new Set([...(state.started ?? []), s])]; }, outDir: o.out,
    state, statusArgs: { night: f.night, since: f.since, branches: o.lanes, here, run, status, statusDeps, dirtyOk: Boolean(f['dirty-ok']) } };
  if (f['dry-run']) return dryRun(ctx, o.steps);
  ctx.exec = exec ?? ((name, cmd, args, minutes) => defaultRun(here, join(o.out, 'logs'), minutes, out)(name, cmd, args));
  if (!env.GTAI_CAP_STATUS) out('close: note: GTAI_CAP_STATUS is not set: the gates and the smoke run without the governor (source gtai-cap/gov/env.sh first)');
  const again = `node tools/night/night.mjs close ${argv.filter((a) => a !== '--resume').join(' ')} --resume`;
  for (const s of o.steps) {
    if (state.done.includes(s)) { out(`close: ${s}: green earlier, skipped`); continue; }
    out(`close: ${s}: running`);
    const t0 = now();
    const r = await RUNNERS[s](ctx);
    state.steps[s] = { state: r.ok ? 'green' : 'STOPPED', seconds: Math.round((now() - t0) / 1000), verdict: r.verdict ?? '', log: r.log ?? null };
    if (!r.ok) { for (const l of r.advice ?? []) out(l); save(); out(`close: STOPPED at ${s}: ${r.verdict ?? 'see above'}. Summary ${join(o.out, 'close.md')}. Then: ${again}`); return 1; }
    state.done.push(s);
    save();
    out(`close: ${s}: green: ${r.verdict}`);
  }
  const head = run(o.int, ['rev-parse', '--short', 'HEAD']).stdout;
  out(`close: OK: ${f.night}: ${o.steps.join(', ')} green; ${intBranch(f.night)} at ${head}; summary ${join(o.out, 'close.md')}. Nothing was pushed; main was not touched.`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
