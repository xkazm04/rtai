// The GUT pass of run_unit.mjs split into parts: one engine per part, their reports put back together.
// A part that crashes, times out or writes no report names every file it was given and did not report.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { removeStale } from '../lib/godot.mjs';
import { fileClock, privateUsers, sideBySide } from './engines.mjs';
import { parseJunit } from './junit.mjs';
import { loadTimes, mergeJunit, missingText, partition, saveTimes, together, unaccounted } from './parts.mjs';

export const partName = (kind, i) => `unit-tests.part${i}.${kind}`;
const DEFINES_TEST = /^func test_/m;

const read = (path) => { try { return readFileSync(path, 'utf8'); } catch { return null; } };

/** Test seconds per file of an older JUnit report: the guess for a file no times file knows. */
export function junitTimes(xml) {
  const out = {};
  for (const c of xml ? parseJunit(xml).cases : []) {
    const f = c.file.slice('res://'.length);
    out[f] = (out[f] ?? 0) + c.time;
  }
  return out;
}

/** The parts to run: [{i, files}] with 1-based `i`; `--part` keeps one, an empty part is dropped. */
export function planParts(files, o, outDir, older = {}) {
  const n = o.part ? o.part.n : o.parts;
  const times = loadTimes('unit', outDir, { committedOnly: Boolean(o.part), older });
  return partition(files, times, n, together('unit')).map((list, k) => ({ i: k + 1, n, files: list }))
    .filter((p) => p.files.length && (!o.part || p.i === o.part.i));
}

/** The assigned files a part did not report. With no report at all, every one. A file without a
 *  `func test_` has no suite to show: its printed heading is enough. */
export function partMissing(files, cases, seen, index, hasReport) {
  if (!hasReport) return files;
  const reported = [...cases.map((c) => c.file.slice('res://'.length)),
    ...[...seen].filter((f) => !DEFINES_TEST.test(index.tests[f] ?? ''))];
  return unaccounted(files, reported);
}

async function runPart(part, { pass, user, env }, started) {
  const clock = fileClock();
  const onLine = (l) => { started(); clock.line(l); };
  const got = await pass(part.files, partName('junit.xml', part.i),
    { name: `gut`, configName: partName('gutconfig.json', part.i), env: user.env(part.i, env), onLine });
  clock.done();
  return { ...part, ...got, clock };
}

/** -> {steps: [[name, godot result, failed cases in it]], count, gut: {r, counts, cases, missing},
 *  problems, notes}. `pass(files, junitName, opts)` is run_unit's one GUT pass; `beside(opts)`, when
 *  given, is the load_all step: a short engine that runs next to the parts instead of before them. */
export async function gutParts({ outDir, files, o, index, pass, env, junitName, beside = null }) {
  const older = junitTimes(read(join(outDir, junitName)));
  removeStale(join(outDir, junitName));
  const parts = planParts(files, o, outDir, older);
  const user = privateUsers();
  let ran;
  const jobs = parts.map((p) => (started) => runPart(p, { pass, user, env }, started));
  if (beside) jobs.unshift((started) => beside({ env: user.env(0, env), onLine: started }));
  try { ran = await sideBySide(jobs); }
  finally { user.remove(); }
  const first = beside ? ran.shift() : null;
  const done = ran;
  const problems = [];
  const notes = [];
  const measured = {};
  for (const p of done) {
    const label = `part ${p.i}/${p.n}`;
    Object.assign(measured, p.clock.times);
    const missing = partMissing(p.files, p.cases, p.clock.seen, index, !p.missing);
    if (p.missing) problems.push(`${label}: no JUnit report`);
    if (missing.length) {
      problems.push(missingText(label, missing));
      notes.push(...missing.map((f) => `${label}: MISSING ${f}`));
    }
    notes.push(`${label}: ${p.files.length} file(s), ${p.cases.length} test(s), ${(p.r.durationMs / 1000).toFixed(1)} s`);
  }
  saveTimes('unit', measured, outDir);
  const xmls = done.map((p) => read(join(outDir, partName('junit.xml', p.i)))).filter(Boolean);
  if (xmls.length) writeFileSync(join(outDir, junitName), mergeJunit(xmls), 'utf8');
  // fewer files than parts: that `--part` has nothing to do, which is not "zero tests ran"
  const all = combined(done);
  if (first) all.steps.unshift(['load_all', first, 0]);
  return { ...all, count: parts.length, problems, notes, empty: Boolean(o.part) && files.length > 0 && !parts.length };
}

/** The parts' results as one GUT pass: counts and cases added up, the outputs after each other. */
export function combined(done) {
  const counts = { passed: 0, failed: 0, skipped: 0 };
  for (const p of done) for (const k of Object.keys(counts)) counts[k] += p.counts[k];
  const steps = done.map((p) => [`gut part ${p.i}/${p.n}`, p.r, p.cases.filter((c) => c.status === 'fail').length]);
  const r = { out: done.map((p) => p.r.out).join('\n') };
  return { steps, gut: { r, counts, cases: done.flatMap((p) => p.cases), missing: false },
    wallMs: Math.max(0, ...done.map((p) => p.r.durationMs)) };
}
