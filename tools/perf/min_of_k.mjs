// PF-04: readings that survive a busy machine. Contention only ever ADDS time to a frame, so the
// minimum of one frame over k runs (aligned by sim tick and the frame's index within that tick)
// estimates the frame without the contention. Used by fight_gate per arm:
//   minSeries(runs)  -> {series: [{tick, k, min, n}], aligned}  (aligned = share of frames present in every run)
//   minStats(series) -> {p50, p99, max}
//   spikes(series)   -> repeatable spikes: min over all runs > 16.6 ms or > 2x the min-series median
//   voidOf(floor, load, opts) -> null | reason     (protocol M2: A/A p50 half-width, others' cores)
// Chunk streaming is sliced by wall clock (LEDGER F5), so a few frames do not align; below
// ALIGN_MIN the caller falls back to medians and says so.

export const ALIGN_MIN = 0.9;
export const SPIKE_MS = 16.6;

/** Keys every frame of one run by `${tick}:${index within that tick}`. */
export function keyed(wall, ticks) {
  const out = new Map();
  let last = null;
  let k = 0;
  for (let i = 0; i < wall.length; i++) {
    k = ticks[i] === last ? k + 1 : 0;
    last = ticks[i];
    out.set(`${ticks[i]}:${k}`, wall[i]);
  }
  return out;
}

/** The per-frame minimum over runs ([{wall, ticks}]) on the frames every run has. */
export function minSeries(runs) {
  if (!runs.length) return { series: [], aligned: 0 };
  const maps = runs.map((r) => keyed(r.wall, r.ticks));
  const first = maps[0];
  const series = [];
  for (const [key, v0] of first) {
    let min = v0;
    let n = 1;
    for (const m of maps.slice(1)) {
      if (!m.has(key)) { n = 0; break; }
      min = Math.min(min, m.get(key));
      n += 1;
    }
    if (!n) continue;
    const [tick, k] = key.split(':').map(Number);
    series.push({ tick, k, min, n });
  }
  const most = Math.max(...maps.map((m) => m.size));
  return { series, aligned: most ? series.length / most : 0 };
}

const pct = (sorted, q) => (sorted.length ? sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * q))] : NaN);

export function minStats(series) {
  const s = series.map((f) => f.min).sort((a, b) => a - b);
  return { p50: pct(s, 0.5), p99: pct(s, 0.99), max: s.length ? s[s.length - 1] : NaN };
}

/** Frames slow in EVERY run: over SPIKE_MS, or over twice the min-series median. */
export function spikes(series) {
  const med = minStats(series).p50;
  return series.filter((f) => f.min > SPIKE_MS || f.min > 2 * med).map((f) => ({ tick: f.tick, k: f.k, min_ms: +f.min.toFixed(2) }));
}

/** Why a scene's verdict is VOID (null when it may be judged). */
export function voidOf(floorHalfWidthP50, othersCoresMedian, { floorMax = 0.3, loadMax = 2.0 } = {}) {
  const why = [];
  if (!(floorHalfWidthP50 <= floorMax)) why.push(`A/A p50 floor half-width ${Number(floorHalfWidthP50).toFixed(3)} ms > ${floorMax}`);
  if (othersCoresMedian > loadMax) why.push(`others' cores median ${othersCoresMedian.toFixed(2)} > ${loadMax}`);
  return why.length ? why.join('; ') : null;
}

/** An arm spec: `name[@<export dir>]:<flags>[^ENV=VALUE...]` -> {name, dir, user, env}. */
export function parseArm(spec) {
  const i = spec.indexOf(':');
  if (i < 1) throw new Error(`fight_gate: an arm is name:<flags> (or name@<export dir>:<flags>, ^ENV=V), got "${spec}"`);
  const [name, dir = ''] = spec.slice(0, i).split('@');
  const [flags, ...envs] = spec.slice(i + 1).split('^');
  const env = {};
  for (const e of envs) {
    const j = e.indexOf('=');
    if (j < 1) throw new Error(`fight_gate: an env arm part is ^NAME=VALUE, got "^${e}"`);
    env[e.slice(0, j)] = e.slice(j + 1);
  }
  return { name, dir, user: flags.split(' ').filter(Boolean), env };
}
