// Pacing rows for one batch against targets v2 (plan 02 CL-02). Pure: no I/O.
// A row is {id, label, value, display, target, verdict}; verdict is PASS, MISS, OPEN (censored runs
// leave the answer between its bounds) or '-' (no target, or not measured).
import { quantile, mean } from '../perf/stats.mjs';
import { median } from '../perf/paired.mjs';
import { separation } from './death_report.mjs';
import { deathScore, profileScores, recordedRuns } from './death_score.mjs';
import { fmt, missing } from './report_tables.mjs';

export const SURVIVE_WAVES = [5, 10, 12, 15, 20];
const finite = (values) => values.filter(Number.isFinite);
const pct = (n) => Number.isFinite(n) ? fmt(100 * n) + '%' : missing;

/** clear | fail | unknown for wave `w`: fail also covers a wave never entered after an earlier death. */
export function waveStatus(run, w, limit) {
  if (run.death && run.death.by !== 'timeout') return w < run.death.wave ? 'clear' : 'fail';
  if (run.death) return w < run.death.wave ? 'clear' : 'unknown';
  const atLimit = !run.capped && Number.isInteger(limit) && limit > 0 && run.wave_reached >= limit;
  if (w < run.wave_reached || (atLimit && w === run.wave_reached)) return 'clear';
  return 'unknown';
}

function shareRow(id, label, runs, w, limit, target) {
  const counts = { clear: 0, fail: 0, unknown: 0 };
  for (const run of runs) counts[waveStatus(run, w, limit)]++;
  const n = runs.length;
  const lower = n ? counts.clear / n : NaN, upper = n ? (counts.clear + counts.unknown) / n : NaN;
  let verdict = '-';
  if (Number.isFinite(target) && n) verdict = lower >= target ? 'PASS' : upper < target ? 'MISS' : 'OPEN';
  const display = !n ? missing : counts.unknown ? pct(lower) + '–' + pct(upper) : pct(lower);
  return { id, label, value: lower, upper, n, ...counts, display: display + ' (' + counts.clear + '/' + n + ')',
    target: Number.isFinite(target) ? '>= ' + pct(target) : null, verdict };
}

/** PASS when value lies in [lo, hi] (either may be null); MISS outside; '-' when not measured. */
function ranged(id, label, value, [lo, hi] = [null, null], unit = '') {
  const has = lo != null || hi != null;
  const ok = (lo == null || value >= lo) && (hi == null || value <= hi);
  const target = !has ? null : lo == null ? '<= ' + hi : hi == null ? '>= ' + lo : lo + '–' + hi;
  return { id, label, value: Number.isFinite(value) ? value : null,
    display: Number.isFinite(value) ? fmt(value) + unit : missing, target: target ? target + unit : null,
    verdict: !has || !Number.isFinite(value) ? '-' : ok ? 'PASS' : 'MISS' };
}

/** Simulation seconds of a run: the result's ticks or sim_s, else the launcher row's ticks. */
export function runSeconds(run, row = {}) {
  if (Number.isSafeInteger(run.ticks) && run.ticks >= 0) return run.ticks / 60;
  if (Number.isFinite(run.sim_s)) return run.sim_s;
  if (Number.isSafeInteger(row.ticks) && row.ticks >= 0) return row.ticks / 60;
  return NaN;
}

function bossRows(runs, profile, targets, mode, limit) {
  const every = mode.boss_every ?? targets.boss_every;
  const top = Math.max(0, ...runs.map((r) => r.wave_reached));
  const rows = [];
  for (let k = 1; k * every <= top; k++) {
    const b = k * every;
    const entrants = runs.filter((r) => r.wave_reached >= b);
    const status = entrants.map((r) => waveStatus(r, b, limit));
    const clear = status.filter((s) => s === 'clear').length, fail = status.filter((s) => s === 'fail').length;
    const known = clear + fail;
    const rate = known ? clear / known : NaN;
    const target = targets.boss_clear?.[profile]?.[String(k)];
    const killers = Object.entries(Object.groupBy(entrants.filter((r) => r.death?.wave === b), (r) => r.death.by ?? '?'))
      .map(([id, list]) => [id, list.length]).sort((x, y) => y[1] - x[1] || x[0].localeCompare(y[0]));
    const hp = finite(entrants.map((r) => r.waves.find((w) => w.n === b)?.damage_taken));
    rows.push({ id: 'boss' + k + '_clear', label: 'boss ' + k + ' (wave ' + b + ') clear rate of entrants', value: rate,
      display: (Number.isFinite(rate) ? pct(rate) : missing) + ' (' + clear + '/' + known
        + (known < entrants.length ? ', ' + (entrants.length - known) + ' open' : '') + ')',
      target: Number.isFinite(target) ? '>= ' + pct(target) : null, verdict: Number.isFinite(target) && known ? (rate >= target ? 'PASS' : 'MISS') : '-',
      entrants: entrants.length, clear, fail, killers });
    rows.push(ranged('boss' + k + '_hp', 'boss ' + k + ' mean HP lost (' + hp.length + ' entrants)', mean(hp),
      [null, targets.damage_rail?.boss_mean_max ?? null]));
    rows.push(ranged('boss' + k + '_lethal', 'boss ' + k + ' lethal share of entrants',
      entrants.length ? fail / entrants.length : NaN, [null, targets.damage_rail?.boss_lethal_share_max ?? null]));
    rows.push({ id: 'boss' + k + '_killers', label: 'boss ' + k + ' killers', value: killers,
      display: killers.map(([id, n]) => id + ' ' + n).join(', ') || 'none', target: null, verdict: '-' });
  }
  return rows;
}

function bandMean(runs, lo, hi) {
  return mean(finite(runs.flatMap((r) => r.waves.filter((w) => w.n >= lo && w.n <= hi).map((w) => w.damage_taken))));
}

function timingRows(records, runs, profile, targets, mode, economy) {
  const every = mode.boss_every ?? targets.boss_every;
  const average = profile === 'average';
  const timed = runs.flatMap((r) => r.waves.filter((w) => Number.isFinite(w.seconds) && !w.timed_out));
  const ordinary = median(timed.filter((w) => w.n % every !== 0).map((w) => w.seconds));
  const boss = median(timed.filter((w) => w.n % every === 0).map((w) => w.seconds));
  const seconds = records.map(({ run, row }) => runSeconds(run, row));
  const cycle = mean(finite(records.map(({ run, row }, i) => run.wave_reached ? seconds[i] / run.wave_reached : NaN)));
  const early = [1, 2, 3, 4].map((n) => bandMean(runs, n, n));
  const starts = finite(runs.flatMap((r) => r.waves.filter((w) => w.n >= 2 && w.hp?.max > 0).map((w) => w.hp.start / w.hp.max)));
  const scrap = finite(runs.flatMap((r) => r.waves.filter((w) => w.n % every !== 0).map((w) => w.scrap)));
  const price = economy?.prices?.reroll_cost ?? economy?.reroll_cost;
  const rerolls = targets.economy?.scrap_per_ordinary_wave_rerolls;
  const rail = targets.damage_rail ?? {};
  return [
    ranged('ordinary_s', 'ordinary wave clear, median', ordinary, average ? mode.wave_seconds : undefined, ' s'),
    ranged('boss_s', 'boss wave clear, median', boss, average ? mode.boss_wave_seconds : undefined, ' s'),
    ranged('cycle_s', 'wave cycle (run sim s / waves started), mean', cycle, average ? mode.cycle_seconds : undefined, ' s'),
    ranged('hp_1_4', 'HP lost waves 1-4, sum of per-wave means', early.every(Number.isFinite) ? early.reduce((s, v) => s + v, 0) : NaN,
      [null, rail.waves_1_4_sum_max ?? null]),
    ranged('hp_6_9', 'HP lost per wave, waves 6-9, mean', bandMean(runs, 6, 9), rail.late_band),
    ranged('hp_11_14', 'HP lost per wave, waves 11-14, mean', bandMean(runs, 11, 14), rail.late_band),
    ranged('start_hp_p25', 'start-HP share of max, p25 (waves 2+)', starts.length ? quantile(starts, 0.25) : NaN,
      [targets.start_hp_min_share ?? null, null]),
    ranged('run_min', 'run length, median sim minutes', median(finite(seconds)) / 60, targets.run_minutes?.[profile]),
    ranged('scrap_wave', 'scrap per ordinary wave, mean', scrap.length ? mean(scrap) : NaN,
      Number.isFinite(price) && rerolls ? rerolls.map((k) => k * price) : undefined)
  ];
}

/** Every pacing row for one batch, grouped by profile, plus the profile separation verdicts. */
export function pacingRows(batch, targets, modeName, { economy } = {}) {
  const mode = targets.modes?.[modeName] ?? { boss_every: targets.boss_every, boss_wave_seconds: targets.boss_wave_seconds,
    wave_seconds: [targets.wave_seconds.average * 0.8, targets.wave_seconds.average * 1.2] };
  const records = recordedRuns(batch);
  const limit = batch.args?.waves;
  const scores = profileScores(batch, records);
  const profiles = scores.filter((s) => records.some(({ run }) => run.profile === s.profile)).map((score) => {
    const mine = records.filter(({ run }) => run.profile === score.profile);
    const runs = mine.map(({ run }) => run);
    const target = targets.death_wave[score.profile];
    const censored = score.upper > score.median;
    const depth = { id: 'death_wave', label: 'median death wave' + (censored ? ' (censored: lower bound)' : ''),
      value: score.median, display: Number.isFinite(score.median) ? (censored ? '>= ' : '') + fmt(score.median) : missing,
      target: '>= ' + target,
      verdict: !Number.isFinite(score.median) ? '-' : score.median >= target ? 'PASS' : score.upper < target ? 'MISS' : 'OPEN' };
    const survive = SURVIVE_WAVES.map((w) => shareRow('s' + w, 'S(' + w + '): share of runs clearing wave ' + w,
      runs, w, limit, targets.survive?.[score.profile]?.[String(w)]));
    return { profile: score.profile, runs: runs.length, deaths: score.deaths, capped: score.capped,
      rows: [depth, ...survive, ...bossRows(runs, score.profile, targets, mode, limit),
        ...timingRows(mine, runs, score.profile, targets, mode, economy)] };
  });
  const present = scores.filter((s) => s.scores.length);
  const pairs = present.slice(1).map((b, i) => separation(present[i], b, targets.separation));
  return { mode: modeName, boss_every: mode.boss_every ?? targets.boss_every, profiles, separation: pairs };
}

export { deathScore };
