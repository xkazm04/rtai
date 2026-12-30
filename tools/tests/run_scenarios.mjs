#!/usr/bin/env node
// The scenario suite headless (TST-01 layer 3): tests/run_scenarios.gd, incl. the 60 s replay,
// the city replay, the bake check, the ref-vs-ref parity harness and the quest selftest.
// Scenarios may leave detail files in outDir (--evidence-dir): each quest scenario's file
// (quest-selftest.json, quest-collect-call.json) becomes an artifact of the scenario-tests
// envelope plus its metrics (quest*, collectCall*).
//   node tools/tests/run_scenarios.mjs [--quiet-wait=<minutes, default 5>] [--only=<name>[,<name>]] [--changed[=<ref>]]
//                                      [--parts=<n> | --part=<i>/<n>]
// --parts=<n> splits the scenarios over n engines side by side (parts.mjs: evenly by each one's last
// time) and adds the results up; a name no part reported is named and the run is red. --part=<i>/<n>
// runs one of those parts alone (split by the committed times only, so machines agree).
// --changed (09 CH-08): only the scenarios the change reaches (tools/tests/scenario_map.mjs), printed with
// the why; FULL reasons (autoloads, tests/support, schemas, project.godot) run all of them.
//
// CONTENDED: ~15 lanes share one machine, so the wall-clock budget scenarios (corpse_horde's step, city_chase nav
// 2 ms, rig_stress p50 1 ms) cannot be judged while others run. The runner tells Godot how many other
// runs are active (GTAI_CONTENTION at launch + a live GTAI_CONTENTION_FILE, see run_ledger.mjs); a
// budget miss then logs `CONTENDED: <metric> ...` and passes. Afterwards those scenarios alone are
// re-run ONCE when the machine is quiet (waits up to --quiet-wait) and judged strictly; a machine
// that never quiets leaves the summary saying CONTENDED (neither PASS nor FAIL, exit unchanged).
// Test-only: GTAI_BUDGET_SCALE=0.001 forces a budget miss in those scenarios.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { describe, removeStale, runGodot } from '../lib/godot.mjs';
import { contention, parseContended, settleContended } from '../lib/run_ledger.mjs';
import { staleNote } from '../native/stamp.mjs';
import { parsePart, parseParts } from './parts.mjs';
import { scenarioParts } from './scenario_parts.mjs';

export const LOG_NAME = 'scenario-tests.log';
// the suite takes ~8 min on a loaded machine; a hang past this is a parse error or a deadlock
// The suite takes 13 min here and 16 to 21 on GitHub, whose machines differ by half in speed.
const SCENARIOS_TIMEOUT_MS = 40 * 60 * 1000;
/** Quest scenario detail files and the metric prefix each one's numbers get. */
export const QUEST_EVIDENCE = [
  ['quest-selftest.json', 'quest'],
  ['quest-collect-call.json', 'collectCall'],
];

/** <prefix>* metrics from one quest scenario's detail file, or {} when it did not write one. */
function questMetrics(file, prefix) {
  if (!existsSync(file)) return {};
  const q = JSON.parse(readFileSync(file, 'utf8'));
  const checks = Object.values(q.checks ?? {});
  const m = {
    Pass: q.pass ? 1 : 0,
    Ticks: q.ticks,
    BeatsReached: q.beatsReached,
    LinesShown: (q.linesShown ?? []).length,
    CashPaid: q.cash ?? 0,
    ChecksPassed: checks.filter(Boolean).length,
    ChecksTotal: checks.length,
    Stubbed: (q.stubbed ?? []).length,
  };
  return Object.fromEntries(Object.entries(m).map(([k, v]) => [prefix + k, v]));
}

const CONTENTION_POLL_MS = 10000;
const NL = String.fromCharCode(10);

/** Live progress to stderr, one line per scenario and per failure, so a ten-minute run shows where
 *  it is (combat n11). The verdict still comes from the whole log afterwards. */
export const PROGRESS = /^(run_scenarios: \[\d+\/\d+\]|FAIL scenario_)/;
const progress = (line, prefix = '') => { if (PROGRESS.test(line)) console.error(prefix + line); };

/** One Godot scenario pass. The live contention file is refreshed while it runs, so a lane that
 *  starts mid-suite still turns a later budget miss into CONTENDED. `only` re-runs named scenarios. */
async function godotPass(outDir, { only = null, strict = false, name = 'scenarios', tag = '', env: base = process.env,
  onLine = progress, siblings = () => 0, launched = 0 } = {}) {
  const file = join(ROOT, 'build', `scenario-contention-${process.pid}${tag}.txt`);
  const sample = () => contention().count + siblings(); // the other parts of this run count too
  removeStale(file);
  const initial = strict ? 0 : contention().count + launched;
  writeFileSync(file, String(initial));
  const timer = setInterval(() => { try { writeFileSync(file, String(sample())); } catch { /* advisory */ } }, CONTENTION_POLL_MS);
  timer.unref();
  const evidenceDir = `--evidence-dir=${resolve(outDir).split(sep).join('/')}`;
  const args = ['-s', 'res://tests/run_scenarios.gd', '--', evidenceDir, ...(only ? [`--only=${only.join(',')}`] : [])];
  const env = { ...base, GTAI_CONTENTION: String(initial), GTAI_CONTENTION_FILE: file.split(sep).join('/') };
  try {
    return { ...(await runGodot(args, { name, timeoutMs: SCENARIOS_TIMEOUT_MS, env, onLine })), initial };
  } finally {
    clearInterval(timer);
    removeStale(file);
  }
}

const tally = (out) => {
  const m = /run_scenarios: (\d+) ran, (\d+) failed/.exec(out);
  return { ran: m ? Number(m[1]) : 0, failed: m ? Number(m[2]) : 0, fails: [...out.matchAll(/^FAIL (\S+):/gm)].map((f) => f[1]) };
};

export async function runScenarios(outDir, { quietWaitMs = 5 * 60 * 1000, pollMs = CONTENTION_POLL_MS, only = null,
  parts = null, part = null } = {}) {
  mkdirSync(outDir, { recursive: true });
  removeStale(...QUEST_EVIDENCE.map(([name]) => join(outDir, name)));
  const split = parts || part ? await scenarioParts({ outDir, o: { parts, part, only }, tally, progress,
    pass: (p) => godotPass(outDir, p) }) : null;
  const res = split ? split.res : await godotPass(outDir, { only });
  const head = split ? `${split.header}${NL}` : '';
  let log = `${head}===== scenarios (${describe(res)}, ${res.initial} other runs at launch)${NL}${res.out}`;
  const first = split ? split.first : tally(res.out);
  const problems = split?.problems ?? [];
  for (const n of split?.notes ?? []) console.log(`run_scenarios: note: ${n}`);
  const contended = parseContended(res.out);
  const settled = await settleContended({
    contended,
    quiet: async () => contention().count === 0,
    rerun: async (names) => {
      const again = await godotPass(outDir, { only: names, strict: true, name: 'scenarios-rejudge' });
      log += `${NL}===== re-judge alone: ${names.join(', ')} (${describe(again)})${NL}${again.out}`;
      const t = tally(again.out);
      return { ok: again.status === 0 && !again.timedOut && t.ran > 0 && t.failed === 0, contended: parseContended(again.out), fails: t.fails, status: again.status, timedOut: again.timedOut };
    },
    waitMs: quietWaitMs,
    pollMs,
    log: (line) => { log += `${NL}[contention] ${line}${NL}`; console.error(`scenarios: ${line}`); },
  });
  writeFileSync(join(outDir, LOG_NAME), log, 'utf8');
  const rejudgeFails = settled.state === 'failed' ? settled.rerun.fails : [];
  const failed = first.failed + rejudgeFails.length;
  const counts = { passed: first.ran - failed, failed, skipped: 0 };
  const fails = [...first.fails, ...rejudgeFails];
  const ok = res.status === 0 && !res.timedOut && (first.ran > 0 || split?.empty) && failed === 0
    && !problems.length && settled.state !== 'failed';
  const partScope = part ? `, PART ${part.i} of ${part.n} only` : parts ? `, ${parts} parts` : '';
  let summary = ok
    ? `scenario-tests: ${first.ran} passed (headless${partScope})`
    : res.notFound ? `scenario-tests: ${res.out}`
    : `scenario-tests: ${describe(res)},${failed} of ${first.ran} failed${fails.length ? ` (${fails.join(', ')})` : ''}`;
  if (settled.state === 'passed') summary += `; ${contended.map((c) => c.scenario).join(', ')} missed under contention, re-judged alone: within budget`;
  if (settled.state === 'failed') summary += `; budget re-judged alone on a quiet machine: FAIL (${rejudgeFails.join(', ') || 'see log'})`;
  if (settled.state === 'contended') {
    summary = `scenario-tests: ${first.ran} ran${ok ? '' : `, ${failed} failed`}, CONTENDED: ${settled.contended.map((c) => c.text).join('; ')}; budget not judged, ${settled.why}`;
  }
  if (problems.length) summary += `; ${problems.join('; ')}`;
  const metrics = { scenarioContended: settled.state === 'contended' ? settled.contended.length : 0 };
  const artifacts = [LOG_NAME];
  for (const [name, prefix] of QUEST_EVIDENCE) {
    Object.assign(metrics, questMetrics(join(outDir, name), prefix));
    if (existsSync(join(outDir, name))) artifacts.push(name);
  }
  return { ok, counts, summary, metrics, artifacts, durationMs: res.durationMs, contended: settled.state === 'contended', verdict: settled.state };
}

export class UsageError extends Error {
  name = 'UsageError';
}

/** argv -> {quietWaitMs?, only?}. Throws UsageError for an unknown flag, a wait that is not a
 *  non-negative number of minutes (NaN used to wait forever) or an empty --only. */
export function parseArgs(argv) {
  const o = {};
  for (const a of argv) {
    const [k, v] = [a.split('=')[0], a.includes('=') ? a.slice(a.indexOf('=') + 1) : null];
    if (k === '--quiet-wait' && v !== null && v.trim() !== '' && Number(v) >= 0) o.quietWaitMs = Number(v) * 60000;
    else if (k === '--only' && v && v.split(',').every(Boolean)) o.only = v.split(',');
    else if (k === '--changed') o.changed = v ?? true;
    else if (k === '--parts' && parseParts(v)) o.parts = parseParts(v);
    else if (k === '--part' && parsePart(v)) o.part = parsePart(v);
    else throw new UsageError(`unknown or malformed argument: ${a} (usage: [--quiet-wait=<minutes>] [--only=<name>[,<name>]] [--changed[=<ref>]] [--parts=<n> | --part=<i>/<n>])`);
  }
  if (o.parts && o.part) throw new UsageError('--parts and --part exclude each other');
  return o;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  let opts;
  try { opts = parseArgs(process.argv.slice(2)); } catch (e) {
    if (!(e instanceof UsageError)) throw e;
    console.error(`run_scenarios: ${e.message}`);
    process.exit(2);
  }
  if (opts.changed) {
    const { changedFiles } = await import('./test_map.mjs');
    const { mapScenarios, scenarioIndex } = await import('./scenario_map.mjs');
    const m = mapScenarios(changedFiles(opts.changed === true ? null : opts.changed), scenarioIndex());
    m.notes.forEach((n) => console.log(`run_scenarios: note: ${n}`));
    if (m.full) console.log(`run_scenarios: --changed: FULL (${m.full})`);
    else if (!m.names.length) {
      console.log('run_scenarios: --changed: no scenario reached; nothing to run');
      process.exit(0);
    } else {
      console.log(`run_scenarios: --changed: ${m.names.length} scenario(s): ${m.names.join(' ')}`);
      opts.only = [...new Set([...(opts.only ?? []), ...m.names])];
    }
  }
  // n39: scenarios run the native sim; on DLLs that are not this tree's they judge other code (as run_unit says)
  const dll = staleNote(ROOT);
  if (dll) console.log(`run_scenarios: note: ${dll}`);
  const r = await runScenarios(join(ROOT, 'build', 'test-results'), opts);
  console.log(r.summary);
  process.exit(r.ok ? 0 : 1);
}
