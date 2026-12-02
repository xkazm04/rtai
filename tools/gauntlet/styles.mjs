#!/usr/bin/env node
// wk 04 AI-11: the bot play styles' signature bar and baselines from gauntlet batch folders.
// Usage: node tools/gauntlet/styles.mjs --out=<dir> <style>=<batch dir>...
// Each batch dir holds runs/*.json from `tools/gauntlet/batch.mjs --bot-style=<style>`. Writes
// <out>/styles.json (gtai.bot-styles/1) and styles.md. Bars (PLAN AI-11): kite median target
// distance >= 8 m, rush melee kills >= 70 %, camp near cover >= 40 % of steered ticks, and every
// style clears wave 1 on >= 18 of 20 seeds.
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export const SCHEMA = 'gtai.bot-styles/1';
export const BARS = { kite_median_m: 8, rush_melee_pct: 70, camp_near_pct: 40, wave1_share: 18 / 20 };

/** The median of a {metre: ticks} histogram (whole-metre buckets), or null when empty. */
export function histMedian(hist) {
  const rows = Object.entries(hist).map(([m, n]) => [Number(m), n]).sort((a, b) => a[0] - b[0]);
  const total = rows.reduce((s, [, n]) => s + n, 0);
  if (!total) return null;
  let seen = 0;
  for (const [m, n] of rows) {
    seen += n;
    if (seen * 2 >= total) return m;
  }
  return rows.at(-1)[0];
}

const pct = (a, b) => (b ? Math.round((1000 * a) / b) / 10 : null);
const mean = (xs) => (xs.length ? Math.round((10 * xs.reduce((s, x) => s + x, 0)) / xs.length) / 10 : null);

/** One style's row from its parsed run results. */
export function summarise(style, runs) {
  const hist = {};
  let ticks = 0, near = 0, kills = 0, melee = 0;
  const reached = {};
  const hpByWave = {};
  for (const run of runs) {
    for (let n = 1; n <= run.wave_reached; n++) reached[n] = (reached[n] ?? 0) + 1;
    for (const wave of run.waves) {
      if (Number.isFinite(wave.damage_taken)) (hpByWave[wave.n] ??= []).push(wave.damage_taken);
      const s = wave.style;
      if (!s) continue;
      ticks += s.ticks;
      near += s.near_cover_ticks;
      kills += s.kills;
      melee += s.melee_kills;
      for (const [m, n] of Object.entries(s.dist_m)) hist[m] = (hist[m] ?? 0) + n;
    }
  }
  const cleared = runs.filter((r) => r.wave_reached >= 2 || (r.wave_reached >= 1 && r.death?.wave !== 1)).length;
  return {
    style, runs: runs.length, wave1_cleared: cleared,
    waves_reached: reached,
    hp_lost_mean_by_wave: Object.fromEntries(Object.entries(hpByWave).map(([n, xs]) => [n, mean(xs)])),
    steered_ticks: ticks, median_target_m: histMedian(hist),
    kills, melee_kill_pct: pct(melee, kills), near_cover_pct: pct(near, ticks),
  };
}

/** Pass/miss per bar for one row (null where the bar does not apply). */
export function judge(row) {
  const bar = { wave1: row.runs ? row.wave1_cleared / row.runs >= BARS.wave1_share : false };
  if (row.style === 'kite') bar.signature = (row.median_target_m ?? 0) >= BARS.kite_median_m;
  if (row.style === 'rush') bar.signature = (row.melee_kill_pct ?? 0) >= BARS.rush_melee_pct;
  if (row.style === 'camp') bar.signature = (row.near_cover_pct ?? 0) >= BARS.camp_near_pct;
  return bar;
}

function readRuns(dir) {
  const runs = join(dir, 'runs');
  return readdirSync(runs).filter((f) => /^[a-z]+-\d+\.json$/.test(f)).sort()
    .map((f) => JSON.parse(readFileSync(join(runs, f), 'utf8')));
}

function markdown(rows) {
  const waves = [...new Set(rows.flatMap((r) => Object.keys(r.waves_reached)))].map(Number).sort((a, b) => a - b);
  const lines = ['# Bot play styles (AI-11)', '',
    '| style | runs | wave 1 cleared | median target m | melee kill % | near cover % | bar |',
    '| --- | --- | --- | --- | --- | --- | --- |'];
  for (const r of rows) {
    const b = judge(r);
    const verdict = Object.entries(b).map(([k, v]) => k + ' ' + (v ? 'met' : 'missed')).join(', ');
    lines.push(`| ${r.style} | ${r.runs} | ${r.wave1_cleared} | ${r.median_target_m ?? '-'} | ${r.melee_kill_pct ?? '-'} | ${r.near_cover_pct ?? '-'} | ${verdict} |`);
  }
  lines.push('', '| style | ' + waves.map((n) => 'w' + n + ' reached / HP lost').join(' | ') + ' |',
    '| --- |' + waves.map(() => ' --- |').join(''));
  for (const r of rows)
    lines.push(`| ${r.style} | ` + waves.map((n) => `${r.waves_reached[n] ?? 0} / ${r.hp_lost_mean_by_wave[n] ?? '-'}`).join(' | ') + ' |');
  return lines.join('\n') + '\n';
}

export function main(argv) {
  const out = argv.find((a) => a.startsWith('--out='))?.slice(6);
  const pairs = argv.filter((a) => !a.startsWith('--')).map((a) => a.split('='));
  if (!out || !pairs.length || pairs.some((p) => p.length !== 2)) {
    console.error('usage: styles.mjs --out=<dir> <style>=<batch dir>...');
    return 2;
  }
  const rows = pairs.map(([style, dir]) => summarise(style, readRuns(resolve(dir))));
  mkdirSync(out, { recursive: true });
  writeFileSync(join(out, 'styles.json'), JSON.stringify({ schema: SCHEMA, bars: BARS, rows }, null, 1) + '\n');
  const md = markdown(rows);
  writeFileSync(join(out, 'styles.md'), md);
  process.stdout.write(md);
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
