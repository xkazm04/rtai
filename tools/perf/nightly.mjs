#!/usr/bin/env node
// PF-01 / PF-14 / PF-15: the nightly quiet baseline, inside one perf-window reservation.
//   node tools/perf/nightly.mjs [--minutes=60] [--scenes=city,horde] [--rounds=6] [--bench=auto|on|off]
//        [--quiet=1.5] [--quiet-wait=900] [--no-export] [--dry-run]
// Holds the reservation (tools/lib/reservation.mjs; every other lane's runGodot waits), then runs
//   1. fight_gate over the scenes with its A/A twin (`--quiet`, `--quiet-wait`), and
//   2. the WLD-08 bench `--runs=1 --wait=0` when `--bench=on`, or `auto` and the head touched
//      native/, project/features/city or project/features/crowd since the last night's head (PF-15).
// Writes build/perf/nightly/<date>/summary.json (gtai.perf-nightly/1), LEDGER-ready rows in
// summary.md, and copies the summary to evidence/week/08-performance/nightly/<date>.json.
// A scene is VOID when its A/A floor half-width is over FLOOR (p50 0.25 ms, p99 1.0 ms) or the median
// of others' cores is over 2: protocol M2, the night says why.
import { spawn, execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { release, reserve } from '../lib/reservation.mjs';

export const FLOOR = { p50: 0.25, p99: 1.0 };
export const LOAD_MAX = 2.0;
export const BENCH_PATHS = ['native/', 'project/features/city/', 'project/features/crowd/'];
const LAST = join(ROOT, 'build', 'perf', 'nightly', 'last.json');

export function parseArgs(argv) {
  const o = { minutes: 60, scenes: 'city,horde', rounds: 6, bench: 'auto', quiet: 1.5, quietWait: 900, export: true, dryRun: false };
  for (const a of argv) {
    const [k, ...rest] = a.replace(/^--/, '').split('=');
    const v = rest.join('=');
    if (k === 'no-export') o.export = false;
    else if (k === 'dry-run') o.dryRun = true;
    else if (k === 'minutes' || k === 'rounds' || k === 'quiet') o[k] = Number(v);
    else if (k === 'quiet-wait') o.quietWait = Number(v);
    else if (k === 'scenes') o.scenes = v;
    else if (k === 'bench' && ['auto', 'on', 'off'].includes(v)) o.bench = v;
    else throw new Error(`nightly: unknown argument ${a}`);
  }
  return o;
}

/** PF-15: is the bench due? `changed` = paths changed between the last night's head and this head
 *  (null when there was no last night: due). */
export function benchDue(mode, changed) {
  if (mode !== 'auto') return { due: mode === 'on', why: `--bench=${mode}` };
  if (changed === null) return { due: true, why: 'no earlier night recorded' };
  const hit = changed.filter((p) => BENCH_PATHS.some((b) => p.startsWith(b)));
  return hit.length ? { due: true, why: `${hit.length} path(s) under ${BENCH_PATHS.join(', ')} changed (${hit.slice(0, 3).join(', ')})` }
    : { due: false, why: `nothing under ${BENCH_PATHS.join(', ')} changed since the last night` };
}

/** A scene's verdict from fight_gate's summary: {state: 'ok'|'VOID', why}. */
export function verdict(sum) {
  const why = [];
  const f50 = sum.floor?.p50?.halfWidth;
  const f99 = sum.floor?.p99?.halfWidth;
  if (!(f50 <= FLOOR.p50)) why.push(`A/A p50 floor ${fmt(f50, 3)} > ${FLOOR.p50} ms`);
  if (!(f99 <= FLOOR.p99)) why.push(`A/A p99 floor ${fmt(f99, 3)} > ${FLOOR.p99} ms`);
  const load = Object.values(sum.medians ?? {})[0]?.load;
  if (load > LOAD_MAX) why.push(`others' cores median ${fmt(load, 1)} > ${LOAD_MAX}`);
  return why.length ? { state: 'VOID', why: why.join('; ') } : { state: 'ok', why: 'floor and load inside protocol M2' };
}

const fmt = (v, d = 2) => (Number.isFinite(v) ? v.toFixed(d) : '-');

/** LEDGER rows (protocol M5) for one night. */
export function ledgerRows(night) {
  const out = [`### Night ${night.date} (head \`${night.head}\`, ${night.machine})`, '',
    '| Scene | p50 ms | p99 ms | worst ms | >25 ms | CPU s | others\' cores | A/A floor p50 / p99 | Verdict |', '|---|---|---|---|---|---|---|---|---|'];
  for (const [scene, s] of Object.entries(night.scenes)) {
    const m = Object.values(s.summary.medians)[0] ?? {};
    out.push(`| ${scene} | ${fmt(m.p50)} | ${fmt(m.p99)} | ${fmt(m.worst, 1)} | ${fmt(m.over25, 0)} | ${fmt(m.cpu)} | ${fmt(m.load, 1)} | `
      + `${fmt(s.summary.floor?.p50?.halfWidth, 3)} / ${fmt(s.summary.floor?.p99?.halfWidth, 3)} | ${s.verdict.state}: ${s.verdict.why} |`);
  }
  out.push('', `Bench: ${night.bench.ran ? `exit ${night.bench.exit}` : 'not run'} (${night.bench.why}). Command: \`${night.command}\`.`);
  return out.join('\n');
}

const git = (...a) => execFileSync('git', ['-C', ROOT, ...a], { encoding: 'utf8' }).trim();

function changedSince(sha) {
  if (!sha) return null;
  try { return git('diff', '--name-only', `${sha}..HEAD`).split('\n').filter(Boolean); } catch { return null; }
}

function run(cmd, args, env) {
  return new Promise((done) => {
    const c = spawn(cmd, args, { cwd: ROOT, stdio: 'inherit', env });
    c.on('close', (code) => done(code ?? 1));
  });
}

async function main(argv) {
  const o = parseArgs(argv);
  const head = git('rev-parse', '--short=9', 'HEAD');
  const date = new Date().toISOString().slice(0, 16).replace(/[:]/g, '');
  const out = join(ROOT, 'build', 'perf', 'nightly', date);
  const last = existsSync(LAST) ? JSON.parse(readFileSync(LAST, 'utf8')) : null;
  const bench = benchDue(o.bench, changedSince(last?.head));
  const gateArgs = ['tools/perf/fight_gate.mjs', `--scenes=${o.scenes}`, `--rounds=${o.rounds}`, `--quiet=${o.quiet}`,
    `--quiet-wait=${o.quietWait}`, `--out=${join(out, 'fight')}`, '--wait=0', ...(o.export ? [] : ['--no-export'])];
  console.log(`nightly: head ${head}; fight_gate ${gateArgs.slice(1).join(' ')}; bench ${bench.due ? 'due' : 'skipped'} (${bench.why})`);
  if (o.dryRun) return 0;
  const r = reserve({ minutes: o.minutes, reason: `nightly perf window ${date} (${head})` });
  if (r.error) { console.error(r.error); return 3; }
  const env = { ...process.env, GTAI_RESERVATION: r.token };
  mkdirSync(out, { recursive: true });
  try {
    const gateExit = await run(process.execPath, gateArgs, env);
    const benchExit = bench.due ? await run(process.execPath, ['tools/bench/run.mjs', '--runs=1', '--wait=0'], env) : null;
    const gate = existsSync(join(out, 'fight', 'gate.json')) ? JSON.parse(readFileSync(join(out, 'fight', 'gate.json'), 'utf8')) : { scenes: {} };
    const night = { schema: 'gtai.perf-nightly/1', date, head, machine: `fight_gate exit ${gateExit}`, command: `node tools/perf/nightly.mjs ${argv.join(' ')}`.trim(),
      bench: { ran: bench.due, exit: benchExit, why: bench.why }, scenes: {} };
    for (const [scene, s] of Object.entries(gate.scenes)) night.scenes[scene] = { summary: s.summary, verdict: verdict(s.summary) };
    writeFileSync(join(out, 'summary.json'), JSON.stringify(night, null, 1));
    writeFileSync(join(out, 'summary.md'), `${ledgerRows(night)}\n`);
    const ev = join(ROOT, 'evidence', 'week', '08-performance', 'nightly');
    mkdirSync(ev, { recursive: true });
    copyFileSync(join(out, 'summary.json'), join(ev, `${date}.json`));
    writeFileSync(LAST, JSON.stringify({ head: git('rev-parse', 'HEAD'), date }));
    console.log(ledgerRows(night));
    return gateExit;
  } finally {
    release();
  }
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
