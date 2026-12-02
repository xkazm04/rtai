#!/usr/bin/env node
// Pacing judge (plan 02 CL-02): one batch against tools/gauntlet/targets.json v2, PASS/MISS per row,
// and with --baseline the paired death-wave delta (bootstrap CI95), the boss-1 clear change (exact
// sign test on discordant seeds) and, with --null, the null-salt floor.
//   node tools/gauntlet/pacing.mjs --batch=<batch.json|dir> [--baseline=<..>] [--null=<..>]
//     [--mode=gauntlet|survival] [--targets=<json>] [--out=<dir>]
import { existsSync, mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { PROJECT, readJson } from '../lib/repo.mjs';
import { paired, signP } from '../perf/paired.mjs';
import { readTargets } from './compare.mjs';
import { entryFlagsOf } from './compare_metrics.mjs';
import { deathScore, recordedRuns } from './death_score.mjs';
import { pacingRows, waveStatus } from './pacing_metrics.mjs';
import { loadBatch } from './report.mjs';
import { fmt, missing } from './report_tables.mjs';

export const PACING_SCHEMA = 'gtai.pacing/1';
const batchPath = (p) => { const abs = resolve(p); return statSync(abs).isDirectory() ? join(abs, 'batch.json') : abs; };
const keyOf = (run) => run.profile + '|' + run.seed + '|' + run.controls;

/** Paired rows of `b` against `a` by profile, seed and controls. */
function pairs(a, b) {
  const left = new Map(recordedRuns(a).map(({ run }) => [keyOf(run), run]));
  return recordedRuns(b).flatMap(({ run }) => left.has(keyOf(run)) ? [{ a: left.get(keyOf(run)), b: run }] : []);
}

/** Death-wave delta b - a per seed (median, CI95, call) and the boss-1 clear change with its sign test. */
export function pairedDelta(base, arm, bossWave, { floorBatch } = {}) {
  const out = {};
  for (const profile of [...new Set(pairs(base, arm).map((p) => p.a.profile))]) {
    const mine = pairs(base, arm).filter((p) => p.a.profile === profile);
    const byRound = mine.map(({ a, b }) => ({ a: deathScore(a, base.args?.waves)?.wave, b: deathScore(b, arm.args?.waves)?.wave }));
    const censored = mine.filter(({ a, b }) => deathScore(a, base.args?.waves)?.censored || deathScore(b, arm.args?.waves)?.censored).length;
    const death = paired(byRound);
    let up = 0, down = 0, known = 0, clearA = 0, clearB = 0;
    for (const { a, b } of mine) {
      const sa = waveStatus(a, bossWave, base.args?.waves), sb = waveStatus(b, bossWave, arm.args?.waves);
      if (sa === 'unknown' || sb === 'unknown') continue;
      known++;
      clearA += sa === 'clear';
      clearB += sb === 'clear';
      if (sa === 'fail' && sb === 'clear') up++;
      if (sa === 'clear' && sb === 'fail') down++;
    }
    const row = { pairs: mine.length, censored_pairs: censored, death_wave: death,
      boss1: { wave: bossWave, known, before: known ? clearA / known : null, after: known ? clearB / known : null,
        delta_points: known ? 100 * (clearB - clearA) / known : null, up, down, signP: up + down ? signP(down, up + down) : null } };
    if (floorBatch) {
      const f = pairs(base, floorBatch).filter((p) => p.a.profile === profile)
        .map(({ a, b }) => ({ a: deathScore(a, base.args?.waves)?.wave, b: deathScore(b, floorBatch.args?.waves)?.wave }));
      const ci = paired(f).ci95;
      row.null_floor = { pairs: f.length, ci95: ci, floor: f.length ? Math.max(...ci.map(Math.abs)) : null };
      row.death_wave.beyond_floor = Number.isFinite(row.null_floor.floor) && Math.abs(death.median) > row.null_floor.floor;
    }
    out[profile] = row;
  }
  return out;
}

const md = (s) => String(s).replaceAll('|', '\\|');

export function renderPacing(doc) {
  const lines = ['# Pacing: ' + doc.mode, '',
    '- batch: `' + doc.batch.path + '` (' + (doc.batch.sha ?? missing).slice(0, 12) + ')'
      + (doc.batch.entry_flags.length ? ', flags `' + doc.batch.entry_flags.join(' ') + '`' : ''),
    ...(doc.baseline ? ['- baseline: `' + doc.baseline.path + '`' + (doc.baseline.entry_flags.length
      ? ', flags `' + doc.baseline.entry_flags.join(' ') + '`' : '')] : []),
    '- targets: ' + doc.targets.schema + (doc.targets.status ? ' (' + doc.targets.status + ')' : '')
      + ', boss every ' + doc.boss_every, ''];
  for (const p of doc.profiles) {
    lines.push('## ' + p.profile + ' (' + p.runs + ' runs, ' + p.deaths + ' deaths, ' + p.capped + ' alive at the cap)', '',
      '| Row | Value | Target | Verdict |', '|---|---|---|---|');
    for (const r of p.rows) lines.push('| ' + [r.label, r.display, r.target ?? '', r.verdict].map(md).join(' | ') + ' |');
    lines.push('');
  }
  if (doc.separation.length) {
    lines.push('## Separation', '', '| Pair | Gap | Later seeds | Verdict |', '|---|---|---|---|');
    for (const s of doc.separation)
      lines.push('| ' + s.a + ' → ' + s.b + ' | ' + fmt(s.observedGap) + ' | ' + s.later + '/' + s.shared + ' | ' + s.verdict + ' |');
    lines.push('');
  }
  if (doc.paired) {
    lines.push('## Paired against the baseline', '',
      '| Profile | Pairs | Death-wave delta, median [CI95] | Call | Boss 1 clear before → after | Discordant up/down, sign p | Null floor |',
      '|---|---|---|---|---|---|---|');
    for (const [profile, r] of Object.entries(doc.paired)) {
      const d = r.death_wave, b = r.boss1;
      const rate = (v) => v == null ? missing : fmt(100 * v) + '%';
      lines.push('| ' + [profile, r.pairs + (r.censored_pairs ? ' (' + r.censored_pairs + ' censored)' : ''),
        fmt(d.median) + ' [' + fmt(d.ci95[0]) + ', ' + fmt(d.ci95[1]) + ']', d.call,
        rate(b.before) + ' → ' + rate(b.after) + (b.delta_points == null ? '' : ' (' + (b.delta_points > 0 ? '+' : '') + fmt(b.delta_points) + ' pts)'),
        b.up + '/' + b.down + (b.signP == null ? '' : ', p ' + fmt(b.signP)),
        r.null_floor ? '±' + fmt(r.null_floor.floor) + (d.beyond_floor ? ' (beyond)' : ' (inside)') : 'not run'].join(' | ') + ' |');
    }
    lines.push('');
  }
  return lines.join('\n');
}

const describe = (path, batch) => ({ path, sha: batch.git?.sha ?? null, entry_flags: entryFlagsOf(batch), args: batch.args });

export function pacing(argv) {
  const { values: v } = parseArgs({ args: argv, options: Object.fromEntries(
    ['batch', 'baseline', 'null', 'mode', 'targets', 'out'].map((k) => [k, { type: 'string' }])) });
  if (!v.batch) throw new Error('--batch=<batch.json or its folder> is required');
  if (v.null && !v.baseline) throw new Error('--null needs --baseline');
  const path = batchPath(v.batch);
  const batch = loadBatch(path, { lookupTables: false });
  const mode = v.mode ?? (batch.args?.runner === 'survival' ? 'survival' : 'gauntlet');
  if (!['gauntlet', 'survival'].includes(mode)) throw new Error('--mode must be gauntlet|survival');
  const targets = readTargets(v.targets && resolve(v.targets));
  const economyFile = join(PROJECT, 'data', 'tables', 'run_economy.json');
  const economy = existsSync(economyFile) ? readJson(economyFile) : null;
  const doc = { schema: PACING_SCHEMA, batch: describe(path, batch),
    targets: { schema: targets.schema, status: targets.status ?? null, path: v.targets ? resolve(v.targets) : 'tools/gauntlet/targets.json' },
    ...pacingRows(batch, targets, mode, { economy }) };
  if (v.baseline) {
    const basePath = batchPath(v.baseline);
    const base = loadBatch(basePath, { lookupTables: false });
    doc.baseline = describe(basePath, base);
    const floorBatch = v.null ? loadBatch(batchPath(v.null), { lookupTables: false }) : undefined;
    doc.paired = pairedDelta(base, batch, doc.boss_every, { floorBatch });
  }
  const markdown = renderPacing(doc);
  if (v.out) {
    mkdirSync(resolve(v.out), { recursive: true });
    writeFileSync(join(resolve(v.out), 'pacing.json'), JSON.stringify(doc, null, 2) + '\n');
    writeFileSync(join(resolve(v.out), 'pacing.md'), markdown + '\n');
  }
  return { doc, markdown };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    console.log(pacing(process.argv.slice(2)).markdown);
  } catch (err) {
    console.error('pacing: ' + err.message);
    process.exitCode = 2;
  }
}
