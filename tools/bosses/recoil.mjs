#!/usr/bin/env node
// n38 core: how far Rivet's hits push a boss, from a filmed take's probe rows (tools/bosses/take.mjs,
// probe.json gtai.boss-take/1). ground.mjs reads the drawn feet and only sees a boss with a walk sheet
// (Torque); this reads the body: for every hit (the boss's hp falls from one tick to the next) the metres he
// travels away from Rivet over the next WINDOW ticks, overlapping windows counted once.
//   per_hit_m      pushed metres / hits (the n37 King took 0.35 of a blade's shove; Servo before n38: 0.31 m)
//   pushed_share   pushed metres / all the metres he travelled (Kronk's n37 "flying on the floor": more than half)
// node tools/bosses/recoil.mjs <take dir>... [--json]
import { pathToFileURL } from 'node:url';
import { readTake } from './ground.mjs';

export const WINDOW = 10;
const round = (v, n = 3) => (Number.isFinite(v) ? +v.toFixed(n) : null);

/** Metres a row moved away from Rivet since the row before. */
function away(a, b) {
  const ux = a.pos[0] - a.rivet[0]; const uy = a.pos[1] - a.rivet[1];
  const n = Math.hypot(ux, uy) || 1;
  return ((b.pos[0] - a.pos[0]) * ux + (b.pos[1] - a.pos[1]) * uy) / n;
}

/** The push numbers of one take's rows. */
export function recoil(rows) {
  const after = new Set();
  let hits = 0; let travel = 0;
  for (let i = 1; i < rows.length; i++) {
    const a = rows[i - 1]; const b = rows[i];
    travel += Math.hypot(b.pos[0] - a.pos[0], b.pos[1] - a.pos[1]);
    if (b.tick !== a.tick + 1 || !(b.hp < a.hp - 1e-4)) continue;
    hits++;
    for (let k = i; k < Math.min(i + WINDOW, rows.length); k++) after.add(k);
  }
  let pushed = 0;
  for (const k of after) pushed += Math.max(away(rows[k - 1], rows[k]), 0);
  return { hits, pushed_m: round(pushed, 2), per_hit_m: round(hits ? pushed / hits : NaN), travel_m: round(travel, 1),
    pushed_share: round(travel ? pushed / travel : NaN) };
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const dirs = process.argv.slice(2).filter((a) => !a.startsWith('--'));
  if (!dirs.length) { console.error('usage: node tools/bosses/recoil.mjs <take dir>... [--json]'); process.exit(2); }
  for (const dir of dirs) {
    const r = recoil(readTake(dir));
    if (process.argv.includes('--json')) console.log(JSON.stringify({ dir, ...r }));
    else console.log(`${dir}: ${r.hits} hits pushed him ${r.pushed_m} m (${r.per_hit_m} m a hit), ${r.pushed_share} of his ${r.travel_m} m of travel`);
  }
}
