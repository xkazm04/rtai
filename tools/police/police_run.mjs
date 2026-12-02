#!/usr/bin/env node
// wk 04 AI-07: headless police runs. Runs res://dev/sim/police_run.tscn once per mode x heat x seed
// through tools/dev/run.mjs, one Godot at a time, and pools the gtai.police-run/1 files into
// police.json + police.md (one row per mode x heat).
//   node tools/police/police_run.mjs --out=<abs dir> [--mode=foot|car|foot,car] [--heat=1-3] [--seeds=1-10]
//     [--seconds=90] [--backend=native|ref] [--from=<dir>] [-- <extra entry flags>]
// --from re-pools an earlier run's files without running Godot.
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export const SCHEMA = 'gtai.police-run/1';

/** a-b or a,b,c into a list of integers. */
export function list(text) {
  return String(text).split(',').flatMap((part) => {
    const m = /^(\d+)(?:-(\d+))?$/.exec(part);
    if (!m) throw new Error(`bad list ${text}: use a-b or a,b,c`);
    const lo = Number(m[1]); const hi = Number(m[2] ?? m[1]);
    return Array.from({ length: hi - lo + 1 }, (_, i) => lo + i);
  });
}

export function parse(argv) {
  const cut = argv.indexOf('--');
  const extra = cut >= 0 ? argv.slice(cut + 1) : [];
  const { values: v } = parseArgs({ args: cut >= 0 ? argv.slice(0, cut) : argv, options: Object.fromEntries(
    ['out', 'mode', 'heat', 'seeds', 'seconds', 'backend', 'from'].map((k) => [k, { type: 'string' }])) });
  const modes = (v.mode ?? 'foot').split(',');
  for (const m of modes) if (!['foot', 'car'].includes(m)) throw new Error('unknown mode ' + m);
  const heats = list(v.heat ?? '1-3');
  if (heats.some((h) => h < 1 || h > 3)) throw new Error('--heat is 1..3');
  if (!v.out && !v.from) throw new Error('--out=<dir> is required');
  const backend = v.backend ?? 'native';
  if (!['native', 'ref'].includes(backend)) throw new Error('--backend is native or ref');
  return { out: v.out ? resolve(v.out) : null, from: v.from ? resolve(v.from) : null, modes, heats,
    seeds: list(v.seeds ?? '1-10'), seconds: Number(v.seconds ?? '90'), backend, extra };
}

/** One job per mode x heat x seed. */
export function* plan(a) {
  for (const mode of a.modes)
    for (const heat of a.heats)
      for (const seed of a.seeds) {
        const file = join(a.out, 'runs', `${mode}-h${heat}-s${seed}.json`);
        yield { mode, heat, seed, file, argv: ['police_run', '--timeout=1200', `--out=${file}`, `--mode=${mode}`,
          `--heat=${heat}`, `--seed=${seed}`, `--seconds=${a.seconds}`, `--backend=${a.backend}`, ...a.extra] };
      }
}

const round = (x, d = 3) => (Number.isFinite(x) ? Math.round(x * 10 ** d) / 10 ** d : null);
const median = (xs) => {
  const s = xs.filter((x) => x != null && x >= 0).sort((a, b) => a - b);
  return s.length ? s[Math.ceil(0.5 * s.length) - 1] : null;
};
const sum = (rs, f) => rs.reduce((a, r) => a + (r[f] ?? 0), 0);

function pool(rs) {
  const hot = sum(rs, 'hot_ticks');
  const fired = sum(rs, 'rounds_fired');
  return {
    mode: rs[0].mode, heat: rs[0].heat, runs: rs.length, seeds: rs.map((r) => r.seed),
    seen_share: round(hot ? sum(rs, 'seen_ticks') / hot : 0, 4),
    pcar_near_share: round(hot ? sum(rs, 'pcar_near_ticks') / hot : 0, 4),
    cop_dist_p10_med: median(rs.map((r) => r.cop_dist_p10)), cop_dist_p50_med: median(rs.map((r) => r.cop_dist_p50)),
    rounds_fired: fired, rounds_through_rivet: sum(rs, 'rounds_through_rivet'),
    through_share: round(fired ? sum(rs, 'rounds_through_rivet') / fired : 0, 4),
    rounds_told: sum(rs, 'rounds_told'), told_share: round(fired ? sum(rs, 'rounds_told') / fired : 0, 4),
    rounds_stopped: sum(rs, 'rounds_stopped'),
    peds_killed_hot: sum(rs, 'peds_killed_hot'), crews_out: sum(rs, 'crews_out'), bail_outs: sum(rs, 'bail_outs'),
    roadblock_runs: rs.filter((r) => r.roadblock_tick >= 0).length,
    roadblock_tick_med: median(rs.map((r) => r.roadblock_tick)),
    heat0_runs: rs.filter((r) => r.ticks_to_heat0 >= 0).length,
    ticks_to_heat0_med: median(rs.map((r) => r.ticks_to_heat0)),
    route_failed: rs.filter((r) => !r.route_ok).length,
  };
}

/** Pools run files into one row per mode x heat. */
export function aggregate(runs) {
  const groups = new Map();
  for (const r of runs) {
    const key = `${r.mode}-${r.heat}`;
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(r);
  }
  return [...groups.values()].map(pool).sort((a, b) => a.mode.localeCompare(b.mode) || a.heat - b.heat);
}

const cell = (x) => (x == null ? '-' : String(x));
const pc = (x) => (x == null ? '-' : `${Math.round(x * 1000) / 10}`);

export function markdown(rows, meta = {}) {
  const head = '| mode | heat | runs | seen % | police car within 15 m % | nearest cop p10 / p50 m (median of runs) | ' +
    'rounds fired | told % | stopped at Rivet | through Rivet (%) | peds killed (heat > 0) | crews out | bail-outs | roadblock runs, tick p50 | ' +
    'to heat 0 runs, ticks p50 |';
  const lines = [`# Police runs (${meta.title ?? 'base'})`, '', ...(meta.method ? [meta.method, ''] : []), head,
    '|' + ' --- |'.repeat(head.split('|').length - 2)];
  for (const r of rows) {
    lines.push(`| ${r.mode} | ${r.heat} | ${r.runs} | ${pc(r.seen_share)} | ${pc(r.pcar_near_share)} | ` +
      `${cell(r.cop_dist_p10_med)} / ${cell(r.cop_dist_p50_med)} | ${r.rounds_fired} | ` +
      `${pc(r.told_share)} | ${r.rounds_stopped} | ` +
      `${r.rounds_through_rivet} (${pc(r.through_share)}) | ${r.peds_killed_hot} | ${r.crews_out} | ${r.bail_outs} | ` +
      `${r.roadblock_runs}, ${cell(r.roadblock_tick_med)} | ${r.heat0_runs}, ${cell(r.ticks_to_heat0_med)} |`);
  }
  const failed = rows.filter((r) => r.route_failed);
  if (failed.length) lines.push('', 'Runs whose route found no road near A: ' +
    failed.map((r) => `${r.mode} heat ${r.heat}: ${r.route_failed}`).join(', ') + '.');
  return lines.join('\n') + '\n';
}

function readRuns(dir) {
  return readdirSync(dir).filter((n) => n.endsWith('.json')).sort()
    .map((n) => JSON.parse(readFileSync(join(dir, n), 'utf8'))).filter((d) => d.schema === SCHEMA);
}

function runJobs(a, meta, log) {
  mkdirSync(join(a.out, 'runs'), { recursive: true });
  for (const job of plan(a)) {
    const t0 = Date.now();
    const r = spawnSync(process.execPath, [join(ROOT, 'tools/dev/run.mjs'), ...job.argv],
      { cwd: ROOT, encoding: 'utf8', windowsHide: true, maxBuffer: 64 << 20 });
    const ok = r.status === 0 && existsSync(job.file);
    const last = (r.stdout ?? '').trim().split('\n').at(-1);
    log(`${job.mode} heat ${job.heat} seed ${job.seed}: exit ${r.status}, ${Math.round((Date.now() - t0) / 1000)} s; ${last}`);
    meta.jobs.push({ mode: job.mode, heat: job.heat, seed: job.seed, status: r.status, ok });
  }
}

export function main(argv, { log = console.log } = {}) {
  const a = parse(argv);
  const meta = { argv, started: new Date().toISOString(), jobs: [] };
  if (!a.from) runJobs(a, meta, log);
  meta.ended = new Date().toISOString();
  const out = a.out ?? a.from;
  const rows = aggregate(readRuns(join(a.from ?? a.out, 'runs')));
  const method = `Method: \`node tools/police/police_run.mjs ${argv.join(' ')}\` (res://dev/sim/police_run.tscn, ` +
    'sandbox city, heat forced at A on tick 180, then Rivet on a scripted route away from A: foot 6.75 m/s on the ' +
    'sidewalks, car 12 m/s in the lane). Shares are of the ticks after the raise; nearest cop = nearest live foot cop.';
  writeFileSync(join(out, 'police.json'), JSON.stringify({ schema: 'gtai.police-pool/1', rows, meta }, null, 2) + '\n');
  writeFileSync(join(out, 'police.md'), markdown(rows, { method }));
  log(`wrote ${join(out, 'police.md')}`);
  return meta.jobs.every((j) => j.ok) ? 0 : 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try { process.exit(main(process.argv.slice(2))); } catch (e) { console.error('police_run: ' + e.message); process.exit(2); }
}
