// Boss duel "feel" numbers (BossFeel, boss-feel-gauge): move variety, reaction latency and the
// dead-time histogram, aggregated per bot from the runs' `brain.feel` blocks, and the small committed
// summary under evidence/bosses/ (schema gtai.boss-feel/1: not a PoF envelope, so no new evidence kind).
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';

export const FEEL_SCHEMA = 'gtai.boss-feel/1';
export const DEAD_BUCKETS = ['lt_0.5s', '0.5-1s', '1-2s', 'ge_2s'];
const TPS = 60;

/** n38 core: a share weighted by each run's own denominator (BossGaps), null when no run has one. */
const weighted = (fs, key, weight) => {
  const w = fs.filter((f) => f[key] !== undefined && f[weight] > 0);
  const total = w.reduce((a, f) => a + f[weight], 0);
  return total ? +(w.reduce((a, f) => a + f[key] * f[weight], 0) / total).toFixed(3) : null;
};

/** n38 core: the idle-in-reach ticks by cause (gap, cooldown, free), summed over runs; null on old runs. */
const whySum = (fs) => {
  const w = fs.filter((f) => f.idle_why);
  if (!w.length) return null;
  const out = {};
  for (const f of w) for (const [k, n] of Object.entries(f.idle_why)) out[k] = (out[k] || 0) + n;
  return out;
};

/** n38 core: the owner's gaps 2 and 4 (BossGaps): idle in reach, lost target, the longest lock. */
export function gaps(fs) {
  const locks = fs.filter((f) => f.longest_lock_s !== undefined).map((f) => f.longest_lock_s);
  return {
    idle_in_reach: weighted(fs, 'idle_in_reach', 'free_in_reach_ticks'),
    lost_target: weighted(fs, 'lost_target', 'free_out_ticks'),
    longest_lock_s: locks.length ? Math.max(...locks) : null,
    longest_lock_mean_s: locks.length ? +(locks.reduce((a, c) => a + c, 0) / locks.length).toFixed(2) : null,
    locks_over_2s: locks.length ? fs.reduce((a, f) => a + (f.locks_over_2s ?? 0), 0) : null,
    free_out_ticks: locks.length ? fs.reduce((a, f) => a + (f.free_out_ticks ?? 0), 0) : null,
    idle_why: whySum(fs),
  };
}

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
    ...gaps(fs),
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
      + `entropy ${x.entropy_bits} bits react ${x.react_mean_ticks}t (n ${x.react_samples}) instant ${x.instant_mean_ticks ?? '-'}t (n ${x.instant_n ?? 0}, missed ${x.instant_missed ?? 0}) dead ${JSON.stringify(x.dead_hist)}`
      + (x.idle_in_reach === null || x.idle_in_reach === undefined ? ''
        : ` idle-in-reach ${(x.idle_in_reach * 100).toFixed(0)}% lost ${((x.lost_target ?? 0) * 100).toFixed(0)}% lock ${x.longest_lock_s}s (>2s x${x.locks_over_2s})`);
  });
}
