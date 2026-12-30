// Lays two state traces (project/dev/play_watch/sim_trace.gd) beside each other: the first tick that
// differs, and every value that differs on it.
import { readFileSync } from 'node:fs';

export const rows = (text) => text.split('\n').filter(Boolean).map((l) => JSON.parse(l));
export const load = (file) => rows(readFileSync(file, 'utf8'));

function unlike(a, b, path = '') {
  if (a && b && typeof a === 'object' && typeof b === 'object') {
    return [...new Set([...Object.keys(a), ...Object.keys(b)])]
      .flatMap((k) => unlike(a[k], b[k], path ? `${path}.${k}` : k));
  }
  return a === b ? [] : [{ path, a, b }];
}

/** {tick, values, ticks}: tick null when every shared tick is equal; `ticks` = both lengths. */
export function firstDifference(a, b) {
  const n = Math.min(a.length, b.length);
  for (let i = 0; i < n; i++) {
    const values = unlike(a[i], b[i]);
    if (values.length) return { tick: a[i].tick, values, ticks: [a.length, b.length] };
  }
  return { tick: null, values: [], ticks: [a.length, b.length] };
}

export function say(d) {
  const [x, y] = d.ticks;
  if (d.tick === null) return x === y ? `the same fight, ${x} ticks` : `the same for ${Math.min(x, y)} ticks, then one goes on (${x} / ${y})`;
  return `parts at tick ${d.tick} of ${x} / ${y}: ${d.values.slice(0, 8).map((v) => `${v.path} ${v.a} / ${v.b}`).join('; ')}`;
}
