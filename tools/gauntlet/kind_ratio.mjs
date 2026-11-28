#!/usr/bin/env node
// Paired seed bootstrap on the raw per-kind tallies from the two waiting batches.
// node tools/gauntlet/kind_ratio.mjs <base directory> <final directory>
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const DRAWS = 2000;
const RNG_SEED = 460033;
const METRICS = ['livingMinutes', 'spawns'];

function indexRuns(runs) {
  const index = new Map();
  for (const run of runs) {
    if (run.schema !== 'gtai.foes-kinds/1' || !Number.isInteger(run.seed) || !(run.tick_hz > 0))
      throw new Error('Invalid per-kind run');
    const profiles = index.get(run.seed) ?? new Map();
    if (profiles.has(run.profile)) throw new Error('Duplicate profile and seed');
    profiles.set(run.profile, run);
    index.set(run.seed, profiles);
  }
  return index;
}

function total(runs, kind) {
  const out = { damage: 0, livingMinutes: 0, spawns: 0 };
  for (const run of runs) {
    const k = run.kinds[kind];
    if (!k) continue;
    for (const v of [k.damage_to_rivet, k.alive_ticks, k.n])
      if (!Number.isFinite(v) || v < 0) throw new Error('Invalid tally for ' + kind);
    out.damage += k.damage_to_rivet;
    out.livingMinutes += k.alive_ticks / (run.tick_hz * 60);
    out.spawns += k.n;
  }
  return out;
}

function rates(rows) {
  let damage = 0, minutes = 0, spawns = 0;
  for (const row of rows) {
    damage += row.damage;
    minutes += row.livingMinutes;
    spawns += row.spawns;
  }
  return { livingMinutes: minutes ? damage / minutes : null, spawns: spawns ? damage / spawns : null };
}

function ratio(base, final) {
  if (base == null || final == null || (base === 0 && final === 0)) return null;
  return final / base;
}

function interval(point, draws) {
  const defined = draws.filter((v) => v != null).sort((a, b) => a - b);
  const missing = draws.length - defined.length;
  // An unidentified draw can fall anywhere. Bound the percentile endpoints conservatively.
  const lo = defined[Math.ceil(draws.length * 0.025) - 1 - missing] ?? 0;
  const hi = defined[Math.ceil(draws.length * 0.975) - 1] ?? Infinity;
  let flag = 'within band';
  if (point == null) flag = 'undefined';
  else if (hi < 0.85 || lo > 1.15) flag = 'real';
  else if (point < 0.85 || point > 1.15) flag = 'noise';
  return { ratio: point, lo, hi, flag, undefinedDraws: missing };
}

export function kindRatios(baseRuns, finalRuns) {
  const base = indexRuns(baseRuns), final = indexRuns(finalRuns);
  const seeds = [...base.keys()].sort((a, b) => a - b);
  if (!seeds.length || seeds.length !== final.size) throw new Error('Unpaired seeds');
  for (const seed of seeds) {
    const a = base.get(seed), b = final.get(seed);
    if (!b || a.size !== b.size || [...a.keys()].some((p) => !b.has(p)))
      throw new Error('Unpaired profiles at seed ' + seed);
  }
  // Sample one seed cluster at a time, keeping both arms and every profile of that seed.
  let state = RNG_SEED;
  const samples = Array.from({ length: DRAWS }, () => seeds.map(() => {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return Math.floor(state / 2 ** 32 * seeds.length);
  }));
  const kinds = new Set([...baseRuns, ...finalRuns].flatMap((r) => Object.keys(r.kinds)));
  return [...kinds].sort().map((kind) => {
    const rows = [base, final].map((arm) => seeds.map((s) => total(arm.get(s).values(), kind)));
    const [a, b] = rows.map(rates);
    const draws = { livingMinutes: [], spawns: [] };
    for (const sample of samples) {
      const [x, y] = rows.map((arm) => rates(sample.map((i) => arm[i])));
      for (const m of METRICS) draws[m].push(ratio(x[m], y[m]));
    }
    const result = { kind };
    for (const m of METRICS)
      result[m] = { base: a[m], final: b[m], ...interval(ratio(a[m], b[m]), draws[m]) };
    return result;
  });
}

function load(dir) {
  const read = (file) => JSON.parse(readFileSync(file, 'utf8'));
  const runs = join(dir, 'runs');
  const names = readdirSync(runs);
  const waiting = existsSync(join(dir, 'waiting.json')) || names.some((n) => n.endsWith('.kinds.json'));
  const pattern = waiting ? /^[a-z]+-\d+\.kinds\.json$/ : /^[a-z]+-\d+\.json$/;
  const selected = names.filter((n) => pattern.test(n));
  const summary = join(dir, waiting ? 'waiting.json' : 'kinds.json');
  if (existsSync(summary)) {
    const pool = read(summary);
    const expected = waiting ? Object.entries(pool.profiles).flatMap(([profile, p]) =>
      p.seeds.map((seed) => `${profile}-${seed}.kinds.json`)) :
      pool.per_run.map((r) => `${r.profile}-${r.seed}.json`);
    if (selected.length !== expected.length || expected.some((n) => !selected.includes(n)))
      throw new Error('Per-kind runs differ from ' + summary);
  }
  return selected.map((n) => {
    const doc = read(join(runs, n));
    if (!n.startsWith(doc.profile + '-' + doc.seed + '.')) throw new Error('Run identity differs from ' + n);
    return doc;
  });
}

const fmt = (x, places) => x == null ? 'n/a' : x === Infinity ? 'inf' : x.toFixed(places);

export function table(rows) {
  const lines = ['| Kind | HP/living min, base → final | Ratio [95% CI] | Call | HP/spawn, base → final | Ratio [95% CI] | Call |',
    '|---|---:|---:|---|---:|---:|---|'];
  for (const row of rows) {
    const cells = [row.kind];
    for (const metric of METRICS) {
      const m = row[metric];
      cells.push(`${fmt(m.base, 2)} → ${fmt(m.final, 2)}`,
        `${fmt(m.ratio, 3)} [${fmt(m.lo, 3)}, ${fmt(m.hi, 3)}]`, m.flag);
    }
    lines.push('| ' + cells.join(' | ') + ' |');
  }
  return lines.join('\n');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const dirs = process.argv.slice(2);
  if (dirs.length !== 2) throw new Error('Usage: kind_ratio.mjs <base directory> <final directory>');
  console.log(table(kindRatios(...dirs.map(load))));
}
