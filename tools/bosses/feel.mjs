// Boss duel "feel" numbers (BossFeel, boss-feel-gauge): move variety, reaction latency and the
// dead-time histogram, aggregated per bot from the runs' `brain.feel` blocks, and the small committed
// summary under evidence/bosses/ (schema gtai.boss-feel/1: not a PoF envelope, so no new evidence kind).
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';

export const FEEL_SCHEMA = 'gtai.boss-feel/1';
export const DEAD_BUCKETS = ['lt_0.5s', '0.5-1s', '1-2s', 'ge_2s'];
const TPS = 60;

const mean = (xs, d = 2) => (xs.length ? +(xs.reduce((a, c) => a + c, 0) / xs.length).toFixed(d) : null);

/** One bot's feel block from its runs' rows (runRow output), or null when no run carries one. */
export function feel(rs) {
  const b = rs.filter((r) => r.brain?.feel);
  if (!b.length) return null;
  const fs = b.map((r) => r.brain.feel);
  const hist = DEAD_BUCKETS.map((_, i) => fs.reduce((a, f) => a + (f.dead_hist?.[i] ?? 0), 0));
  const stretches = hist.reduce((a, c) => a + c, 0);
  const reactN = fs.reduce((a, f) => a + f.react_n, 0);
  const lat = fs.reduce((a, f) => a + f.react_mean_ticks * f.react_n, 0);
  const instN = fs.reduce((a, f) => a + (f.instant_n ?? 0), 0);
  const instLat = fs.reduce((a, f) => a + (f.instant_mean_ticks ?? 0) * (f.instant_n ?? 0), 0);
  const inst = fs.filter((f) => (f.instant_p50_ticks ?? -1) >= 0).map((f) => f.instant_p50_ticks);
  const picks = {};
  for (const f of fs) for (const [k, n] of Object.entries(f.picks || {})) picks[k] = (picks[k] || 0) + n;
  const minutes = b.reduce((a, r) => a + r.brain.ticks, 0) / TPS / 60;
  return {
    runs: b.length,
    picks_per_min: +(fs.reduce((a, f) => a + f.n_picks, 0) / Math.max(minutes, 1e-9)).toFixed(1),
    repeat_share: mean(fs.map((f) => f.repeat_share), 3),
    entropy_bits: mean(fs.map((f) => f.entropy_bits), 3),
    react_mean_ticks: reactN ? +(lat / reactN).toFixed(1) : null,
    react_p50_ticks: mean(fs.filter((f) => f.react_p50_ticks >= 0).map((f) => f.react_p50_ticks), 1),
    react_samples: reactN,
    instant_n: instN,
    instant_missed: fs.reduce((a, f) => a + (f.instant_missed ?? 0), 0),
    instant_mean_ticks: instN ? +(instLat / instN).toFixed(1) : null,
    instant_p50_ticks: mean(inst, 1),
    dead_hist: Object.fromEntries(DEAD_BUCKETS.map((k, i) => [k, hist[i]])),
    dead_ge_2s_share: stretches ? +(hist[3] / stretches).toFixed(3) : null,
    picks,
  };
}

/** The committed summary: per bot, the headline numbers and the feel block (no run logs). */
export function feelSummary({ boss, label, seeds, quit, gameFlags, summary }) {
  const bots = {};
  for (const [bot, s] of Object.entries(summary)) {
    bots[bot] = {
      n: s.n, downed: s.downed, ttk_mean_s: s.ttk_mean_s, taken_mean: s.taken_mean, deaths: s.deaths,
      script_errors: s.script_errors,
      idle_share: s.brain?.idle_share_mean ?? null, idle_longest_mean_s: s.brain?.idle_longest_mean_s ?? null,
      far_share: s.brain?.far_share_mean ?? null, feel: s.feel ?? null,
    };
  }
  return { schema: FEEL_SCHEMA, boss, label, seeds, quit_after: quit, game_flags: gameFlags, bots };
}

/** Writes the summary; an existing file of the same boss and label keeps its other bots (one call per bot). */
export function writeFeel(file, summary) {
  const path = resolve(file);
  mkdirSync(dirname(path), { recursive: true });
  let out = summary;
  if (existsSync(path)) {
    const old = JSON.parse(readFileSync(path, 'utf8'));
    if (old.schema === FEEL_SCHEMA && old.boss === summary.boss && old.label === summary.label) {
      out = { ...summary, bots: { ...old.bots, ...summary.bots } };
    }
  }
  writeFileSync(path, JSON.stringify(out, null, 2) + '\n');
  return path;
}

/** One line per bot for the terminal. */
export function feelLines(summary) {
  return Object.entries(summary).filter(([, v]) => v.feel).map(([b, v]) => {
    const x = v.feel;
    return `${b.padEnd(9)} feel: ${x.picks_per_min}/min repeat ${(x.repeat_share * 100).toFixed(0)}% `
      + `entropy ${x.entropy_bits} bits react ${x.react_mean_ticks}t (n ${x.react_samples}) instant ${x.instant_mean_ticks ?? '-'}t (n ${x.instant_n ?? 0}, missed ${x.instant_missed ?? 0}) dead ${JSON.stringify(x.dead_hist)}`;
  });
}
