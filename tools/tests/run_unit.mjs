#!/usr/bin/env node
// Unit + integration tests headless (TST-01 layers 1-2): import, load every script, then GUT.
//   node tools/tests/run_unit.mjs [--select=<name|glob>[,..]]... [--test=<test function>]
//                                 [--changed[=<git ref>]] [--fast] [--all] [--no-rerun] | --failed
//                                 [--controls=wheel|legacy] [--parts=<n> | --part=<i>/<n>]
// No args = EVERYTHING (the gate). --fast skips the slow tier (tools/tests/tiers.json). --select
// takes test file basenames (test_x, x or a glob); a name that matches nothing is said with the
// nearest stem, the rest still run, and a green run exits 3 UNVERIFIABLE, never 0 (none matched:
// exit 2). --test runs the files that define that test function. --changed maps the changed files to tests (tools/tests/test_map.mjs), skipping the slow
// tier unless it is mapped (--all adds it to a full-suite fallback). Unknown args exit 2.
// After failures each failing test FILE is re-run once in isolation: fail-then-pass is FLAKY
// (loud line, one JSON line in the machine-wide ledger, see flakes.mjs; the run stays ok, the
// summary says FLAKY n and the evidence carries metrics.flaky); failing twice fails the run.
// --no-rerun turns that off. --failed re-runs only the files that failed in the previous
// build/test-results/unit-tests.junit.xml (with --test= when they share one failing name).
// A red run prints one triage block per failure (tools/tests/triage.mjs: cause, REACHED / FULL /
// UNMAPPED / UNREACHED verdict against your diff, flake history, rerun command) and writes
// build/test-results/unit-triage.json (gtai.unit-triage/1); a green run removes it. Selections write a temp gutconfig under build/test-results/ (dirs emptied, tests = the files).
// --parts=<n> splits the GUT pass over n engines side by side (parts.mjs: evenly by each file's last
// time), one report at the end; a file no part reported is named and the run is red. --part=<i>/<n>
// runs one of those parts alone (split by the committed times only, so machines agree).
// Guards GUT's silent-green hazard (a test file that fails to parse is skipped and GUT exits 0):
// any SCRIPT ERROR / Parse Error line, or zero tests run, is a failure.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { PROJECT, ROOT, readJson } from '../lib/repo.mjs';
import { SCRIPT_ERROR, describe, removeStale, runGodot } from '../lib/godot.mjs';
import { digestLines, parseJunit, slowest } from './junit.mjs';
import { newLeakers, parseLeaks } from './leaks.mjs';
import * as importStamp from './import_stamp.mjs';
import { devSources, guardList } from './compile_guard.mjs';
import { classifyRerun, flakeEntry, recordFlake } from './flakes.mjs';
import { changedFiles, mapChanges, realIndex } from './test_map.mjs';
import { TRIAGE_NAME, blockLines, triage, writeTriage } from './triage.mjs';
import { didYouMean } from '../dev/entries.mjs';
import { staleNote } from '../native/stamp.mjs';
import { parsePart, parseParts } from './parts.mjs';
import { gutParts } from './unit_parts.mjs';

export const JUNIT_NAME = 'unit-tests.junit.xml';
export const LOG_NAME = 'unit-tests.log';
export const CONFIG_NAME = 'unit-tests.gutconfig.json';
const FLAGS = ['--all', '--fast'];
export const RERUN_JUNIT = 'unit-tests.rerun.junit.xml';

export class UsageError extends Error {}

const godot = (name, args, opts = {}) => runGodot(args, { name, ...opts });

/** argv -> {select, test, changed (false | true | ref), all, fast, rerun, failed}; unknown args throw UsageError. */
export function parseArgs(argv) {
  const o = { select: [], test: null, changed: false, all: false, fast: false, rerun: true, failed: false, import: false };
  const unknown = [];
  for (const a of argv) {
    const k = a.split('=')[0];
    const v = a.includes('=') ? a.slice(a.indexOf('=') + 1) : null;
    if (k === '--select' && v) o.select.push(...v.split(',').filter(Boolean));
    else if (k === '--test' && v) o.test = v;
    else if (k === '--controls' && ['wheel', 'legacy'].includes(v)) o.controls = v;
    else if (k === '--changed') o.changed = v || true;
    else if (k === '--parts' && parseParts(v)) o.parts = parseParts(v);
    else if (k === '--part' && parsePart(v)) o.part = parsePart(v);
    else if (a === '--no-rerun') o.rerun = false;
    else if (a === '--failed') o.failed = true;
    else if (a === '--import') o.import = true;
    else if (FLAGS.includes(a)) o[a.slice(2)] = true;
    else unknown.push(a);
  }
  if (unknown.length) throw new UsageError(`unknown or malformed argument(s): ${unknown.join(' ')}`);
  if (o.parts && o.part) throw new UsageError('--parts and --part exclude each other');
  return o;
}

const globRe = (g) => new RegExp(`^${g.replace(/[.+?^${}()|[\]\\]/g, '\\$&').replace(/\*/g, '.*')}$`);
const stem = (p) => p.split('/').pop().replace(/\.gd$/, '');

/** Slow tier (tools/tests/tiers.json), as paths relative to project/. */
export const slowTier = () => readJson(join(ROOT, 'tools', 'tests', 'tiers.json')).slow;

const previousJunit = () => {
  const p = join(ROOT, 'build', 'test-results', JUNIT_NAME);
  return existsSync(p) ? readFileSync(p, 'utf8') : null;
};

/** --failed: the files (and, when they share one, the test name) that failed in `xml`. */
function failedPlan(o, index, xml) {
  if (o.select.length || o.changed || o.test) throw new UsageError('--failed takes no --select, --test or --changed');
  if (xml == null) throw new UsageError(`no previous unit run to re-run (build/test-results/${JUNIT_NAME} is missing)`);
  const failed = parseJunit(xml).cases.filter((c) => c.status === 'fail');
  if (!failed.length) throw new UsageError('the previous unit run had no failures to re-run');
  const named = [...new Set(failed.map((c) => c.file.slice('res://'.length)))].sort();
  const files = named.filter((f) => index.tests[f] !== undefined);
  const notes = [`--failed: ${failed.length} test(s) in ${files.length} file(s) from the previous run`];
  if (files.length < named.length) notes.push(`--failed: ${named.length - files.length} file(s) no longer exist`);
  if (!files.length) throw new UsageError('none of the previously failing test files exists any more');
  const names = [...new Set(failed.map((c) => c.name))];
  return { files, skipped: 0, notes, targeted: true, testName: names.length === 1 ? names[0] : null };
}

/** Which test files to run. -> {files: null (everything, the config's own dirs) | string[] (relative
 *  to project/), skipped, notes, targeted, testName}. Throws UsageError for a select that matches
 *  nothing. `previous` is the last run's junit text (null = none; default: read from build/). */
export function buildPlan(o, index = realIndex(), slow = slowTier(), changedList = null, previous = undefined) {
  if (o.failed) return failedPlan(o, index, previous === undefined ? previousJunit() : previous);
  const all = Object.keys(index.tests).sort();
  const fastOnly = (list) => (o.all ? list : list.filter((f) => !slow.includes(f)));
  const notes = [];
  let files = null;
  const unmatched = [];
  if (o.select.length) {
    files = [...new Set(o.select.flatMap((g) => {
      const want = g.replace(/\.gd$/, '');
      const res = globRe(want);
      const hit = all.filter((f) => res.test(stem(f)) || (!want.includes('*') && stem(f) === `test_${want}`));
      if (!hit.length) unmatched.push(g);
      return hit;
    }))].sort();
    const said = unmatched.map((g) => selectMiss(g, all));
    if (!files.length) throw new UsageError(said.join('; '));
    notes.push(...said.map((m) => `${m}: the other ${files.length} file(s) run, and this run cannot pass`));
  } else if (o.changed) {
    const map = mapChanges(changedList ?? changedFiles(o.changed === true ? null : o.changed), index);
    notes.push(...map.notes);
    if (map.full) { notes.push(`FULL suite: ${map.full}`); files = fastOnly(all); } else files = map.tests;
    if (!files.length) notes.push('no unit tests needed for this change');
  }
  if (o.test) {
    // the whole name: `test_share` must not select a file that only defines `test_shared`
    const re = new RegExp(`^func ${o.test.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}[ \\t]*\\(`, 'm');
    files = (files ?? fastOnly(all)).filter((f) => re.test(index.tests[f]));
    if (!files.length) throw new UsageError(`--test=${o.test}: no selected test file defines it`);
  }
  if (!files && o.fast) files = fastOnly(all);
  const targeted = Boolean(o.select.length || o.changed || o.test);
  const skipped = files && !targeted ? all.length - files.length : 0;
  if (skipped) notes.push(`slow tier skipped: ${skipped} file(s): ${slow.join(', ')}`);
  return { files, skipped, notes, targeted, testName: o.test, unmatched };
}

/** `--select=<g> matches no test file`, with the nearest test file stem when one is close. */
export function selectMiss(g, all) {
  const want = g.replace(/\.gd$/, '');
  const stems = all.map(stem);
  const near = stems.filter((s) => !want.includes('*') && s.includes(want)).sort((a, b) => a.length - b.length)[0]
    ?? didYouMean(want.startsWith('test_') ? want : `test_${want}`, stems);
  return `--select=${g} matches no test file${near ? ` (did you mean ${near}?)` : ''}`;
}

/** A temp gutconfig (dirs emptied, tests = the res:// files) under outDir; returns its path. */
function writeConfig(outDir, files, testName, name = CONFIG_NAME) {
  const cfg = readJson(join(PROJECT, '.gutconfig.json'));
  cfg.dirs = [];
  cfg.tests = files.map((f) => `res://${f}`);
  if (testName) cfg.unit_test_name = testName;
  const path = join(outDir, name);
  writeFileSync(path, `${JSON.stringify(cfg, null, 2)}\n`, 'utf8');
  return path.replace(/\\/g, '/');
}

/** SCRIPT ERROR and load_all FAILED lines, each followed by its `at:` line (file:line) when present. */
export function scriptErrors(out) {
  const lines = out.split('\n');
  return lines.flatMap((l, i) => (/^load_all: FAILED /.test(l) ? [l.trim()] : SCRIPT_ERROR.test(l)
    ? [l.trim(), ...(/^\s*at:/.test(lines[i + 1] ?? '') ? [lines[i + 1].trim()] : [])] : []));
}

/** `import timed out after 600 s at "[ 97% ] reimport | x.png"`: how far it came tells slow from hung. */
export function timeoutNote(name, r) {
  const last = r.out.split('\n').map((l) => l.trim()).filter((l) => l && !l.startsWith('[timeout:')).at(-1);
  return `${name} timed out after ${Math.round(r.durationMs / 1000)} s${last ? ` at "${last.slice(0, 120)}"` : ''}`;
}

const NONE = { passed: 0, failed: 0, skipped: 0 };

export function gutEnv(controls) {
  return { ...process.env, GTAI_CONTROLS: controls ?? '' };
}

/** One GUT pass over `files` (null = the config's own dirs). */
async function gutPass(outDir, files, testName, junitName, controls, { configName, env, onLine, name = 'gut' } = {}) {
  const junit = join(outDir, junitName).replace(/\\/g, '/');
  removeStale(join(outDir, junitName)); // never read a previous run's tally
  const config = files ? writeConfig(outDir, files, testName, configName) : 'res://.gutconfig.json';
  const args = ['-s', 'res://addons/gut/gut_cmdln.gd', `-gconfig=${config}`, `-gjunit_xml_file=${junit}`];
  const r = await godot(name, args, { env: env ?? gutEnv(controls), onLine });
  let parsed = { counts: NONE, cases: [] };
  let missing = false;
  try { parsed = parseJunit(readFileSync(junit, 'utf8')); } catch { missing = true; }
  return { r, ...parsed, missing };
}

export async function runUnit(outDir, opts = {}) {
  mkdirSync(outDir, { recursive: true });
  const o = { select: [], test: null, changed: false, all: false, fast: false, rerun: true, failed: false, ...opts };
  const index = realIndex();
  const plan = buildPlan(o, index);
  // n39: three tests were red in every worktree for a month on DLLs older than native/; the run now says so
  const dll = staleNote(ROOT);
  if (dll) plan.notes.push(dll);
  if (plan.files && plan.files.length === 0) {
    return { ok: true, counts: NONE, summary: `unit-tests: ${plan.notes.at(-1)}; 0 passed, 0 failed, 0 skipped`,
      artifacts: [], notes: plan.notes, digest: [], slowest: [], ran: 0 };
  }
  // ensure: false - the explicit --import step below refreshes the cache; letting the probe do it too ran two imports
  const probe = await godot('version', ['--version'], { ensure: false });
  if (probe.status !== 0) {
    const summary = `unit-tests: ${probe.out.split('\n')[0]}; 0 passed, 0 failed, 0 skipped`;
    return { ok: false, counts: { ...NONE }, summary, artifacts: [], notes: plan.notes, digest: [], slowest: [] };
  }
  // 09 CH-08: the explicit --import is skipped when the tree is as the last successful import left it
  const stamp = importStamp.decide(outDir, { force: o.import });
  const steps = [];
  if (stamp.skip) plan.notes.push(stamp.reason);
  else {
    const imp = await godot('import', ['--import']);
    steps.push(['import', imp]);
    if (imp.status === 0 && !imp.timedOut) importStamp.save(outDir);
  }
  const split = o.parts || o.part;
  const loadAll = !plan.targeted && !(o.part?.i > 1); // of separate --part runs, part 1 alone compiles everything
  const compileAll = (opts) => godot('load_all', ['-s', 'res://tests/load_all.gd'], opts);
  if (loadAll && !split) steps.push(['load_all', await compileAll()]);
  else if (o.changed) {
    // 09 CH-08 compile guard: the dev/ scripts naming a changed class or res:// path must still compile
    const list = guardList(changedFiles(o.changed === true ? null : o.changed), devSources(), index.classNames);
    if (list.length) {
      const file = join(outDir, 'compile-guard.txt');
      writeFileSync(file, `${list.join('\n')}\n`, 'utf8');
      plan.notes.push(`compile guard: ${list.length} dev/ script(s) name a changed class or path`);
      steps.push(['compile guard', await godot('load_all', ['-s', 'res://tests/load_all.gd', '--', `--only=${file}`])]);
    }
  }
  const t0 = Date.now();
  const pass = (files, junitName, opts) => gutPass(outDir, files, plan.testName, junitName, o.controls, opts);
  const parted = split ? await gutParts({ outDir, files: plan.files ?? Object.keys(index.tests).sort(), o, index, pass,
    env: gutEnv(o.controls), junitName: JUNIT_NAME, beside: loadAll ? compileAll : null }) : null;
  const gutMs = Date.now() - t0;
  const gut = parted ? parted.gut : await pass(plan.files, JUNIT_NAME);
  if (parted) steps.push(...parted.steps);
  else steps.push(['gut', gut.r]);
  if (parted) plan.notes.push(...parted.notes);
  const failed = gut.cases.filter((c) => c.status === 'fail');
  const flake = failed.length && opts.rerun !== false ? await rerunFailures(outDir, failed, o.controls) : { flaky: [], failing: failed, log: '', notes: [] };
  if (flake.rerun) steps.push(['gut rerun', flake.rerun]);
  const log = steps.map(([name, r]) => `===== ${name} (${describe(r)})\n${r.out}`).join('\n');
  writeFileSync(join(outDir, LOG_NAME), log, 'utf8');
  const explained = failed.length > 0 && flake.failing.length === 0; // every failure passed on re-run
  const problems = [...(parted?.problems ?? [])];
  for (const [name, r, fails] of steps) {
    // GUT exits non-zero for a failing test; excused when all of them passed on re-run (a part must have had one)
    const excused = explained && (name === 'gut' || fails > 0);
    if (r.timedOut) problems.push(timeoutNote(name, r));
    else if (r.status !== 0 && !excused) problems.push(`${name} exit ${r.status}`);
    if (SCRIPT_ERROR.test(r.out)) problems.push(`${name} reported script errors`);
  }
  if (gut.missing) problems.push('no JUnit report');
  const n = flake.flaky.length;
  const counts = { ...gut.counts, passed: gut.counts.passed + n, failed: gut.counts.failed - n };
  if (counts.passed + counts.failed === 0 && !parted?.empty) problems.push('zero tests ran');
  if (counts.failed > 0) problems.push(`${counts.failed} failing`);
  if (n) problems.push(`FLAKY ${n}`);
  // 09 CH-04 phase 2: a script that leaves shared state behind fails unless tools/tests/leak_allow.json lists it
  const leaks = parseLeaks(gut.r.out);
  const leakers = newLeakers(leaks);
  if (leakers.length) problems.push(`LEAK ${leakers.length} script(s) not in tools/tests/leak_allow.json: ${leakers.join(', ')}`);
  const green = problems.every((p) => p.startsWith('FLAKY'));
  // a named test file that does not exist never ran: green elsewhere is not a pass (hero n11 REQUEST)
  const unverifiable = green && plan.unmatched?.length > 0;
  const ok = green && !unverifiable;
  const tally = `${counts.passed} passed, ${counts.failed} failed, ${counts.skipped} skipped`;
  const leakScripts = new Set(leaks.map((l) => l.script)).size;
  const partScope = o.part ? `, PART ${o.part.i} of ${o.part.n} only` : o.parts ? `, ${parted.count} part(s)` : '';
  const scope = partScope + (plan.skipped ? `, slow tier skipped (${plan.skipped} file)` : '') + (n ? `, FLAKY ${n}` : '')
    + (leakScripts ? `, LEAK ${leakScripts} allowlisted script(s)` : '');
  const summary = ok ? `unit-tests: ${tally} (GUT, headless${scope})` : unverifiable
    ? `unit-tests: UNVERIFIABLE: --select=${plan.unmatched.join(',')} matched no test file and never ran (${tally} in the rest)`
    : `unit-tests: ${problems.join('; ')} (${tally})`;
  // parts (and load_all beside them) run side by side: their wall time counts, not their sum
  const together = (name) => parted && (name === 'load_all' || name.startsWith('gut part'));
  const durationMs = steps.reduce((a, [name, r]) => a + (together(name) ? 0 : r.durationMs), parted ? gutMs : 0);
  const errs = steps.flatMap(([, r]) => scriptErrors(r.out));
  const flakyLines = flake.flaky.map((c) => `FLAKY: ${c.file} ${c.name}`);
  const tri = triageFor(outDir, green, { failing: flake.failing, gut, steps, o, index });
  return { ok, outcome: ok ? 'pass' : unverifiable ? 'unverifiable' : 'fail', counts, summary, durationMs, notes: [...plan.notes, ...flake.notes, ...tri.notes], ran: gut.cases.length,
    artifacts: [JUNIT_NAME, LOG_NAME, ...(flake.rerun ? [RERUN_JUNIT] : []), ...(tri.written ? [TRIAGE_NAME] : [])],
    ...(n ? { metrics: { flaky: n } } : {}), flaky: flakyLines, digest: [...digestLines(flake.failing), ...errs],
    errors: errs, triage: tri.entries, slowest: slowest(gut.cases) };
}

/** Triage of a red run (written to unit-triage.json), or removal of a stale one; never throws. */
function triageFor(outDir, ok, { failing, gut, steps, o, index }) {
  try {
    const entries = ok ? [] : triage({ failing, gutOut: gut.r.out, outs: steps.map(([, r]) => r.out), index,
      changed: changedFiles(o.changed && o.changed !== true ? o.changed : null) });
    return { entries, written: Boolean(writeTriage(outDir, entries, ok)), notes: [] };
  } catch (e) {
    return { entries: [], written: false, notes: [`triage not written: ${e.message}`] };
  }
}

/** Re-runs each failing test file once in isolation. -> {flaky, failing, rerun (godot result), notes};
 *  every flaky test is appended to the machine-wide ledger. */
async function rerunFailures(outDir, failed, controls) {
  const files = [...new Set(failed.map((c) => c.file.slice('res://'.length)))].sort();
  const pass = await gutPass(outDir, files, null, RERUN_JUNIT, controls);
  const { flaky, failing } = classifyRerun(failed, pass.cases);
  const notes = [];
  for (const c of flaky) {
    try { recordFlake(flakeEntry(c.file, c.name)); } catch (e) { notes.push(`flake ledger not written: ${e.message}`); }
  }
  return { flaky, failing, rerun: pass.r, notes };
}

/** Prints the notes, the failure digest, and (for a full run) the 10 slowest tests. */
export function report(result, full) {
  for (const n of result.notes ?? []) console.log(`note: ${n}`);
  console.log(result.summary);
  for (const l of result.flaky ?? []) console.log(l);
  if (result.triage?.length) {
    for (const e of result.triage) console.log(blockLines(e).join('\n'));
    const shown = new Set(result.triage.flatMap((e) => [e.message, ...e.cause]));
    for (const l of (result.errors ?? []).filter((x) => !shown.has(x))) console.log(`  ERROR ${l}`);
    const again = result.triage.some((e) => e.name) ? '; re-run just the failures: node tools/tests/run_unit.mjs --failed' : '';
    console.log(`triage: build/test-results/${TRIAGE_NAME}${again}`);
  } else for (const l of result.digest ?? []) console.log(`  FAIL ${l}`);
  if (full && result.slowest?.length) console.log(`10 slowest tests:\n${result.slowest.join('\n')}`);
  if (result.durationMs) console.log(`log: build/test-results/${LOG_NAME} (${(result.durationMs / 1000).toFixed(1)} s)`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  let opts;
  try { opts = parseArgs(process.argv.slice(2)); } catch (e) {
    if (!(e instanceof UsageError)) throw e;
    console.error(`run_unit: ${e.message}`);
    process.exit(2);
  }
  let result;
  try { result = await runUnit(join(ROOT, 'build', 'test-results'), opts); } catch (e) {
    if (!(e instanceof UsageError)) throw e;
    console.error(`run_unit: ${e.message}`);
    process.exit(2);
  }
  report(result, !opts.select.length && !opts.test && !opts.changed && !opts.failed);
  process.exit(result.ok ? 0 : result.outcome === 'unverifiable' ? 3 : 1);
}
