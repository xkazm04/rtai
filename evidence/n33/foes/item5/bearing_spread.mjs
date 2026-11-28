// Bearing spread of firing shooters from Rivet, from gtai.foes-tracks/1 files (kinds.mjs --tracks-seeds).
// node bearing_spread.mjs <dir with runs/*.tracks.json> [windowSamples=10]
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
const dir = process.argv[2]; const W = Number(process.argv[3] ?? 10);
const ang = (a, b) => { let d = Math.abs(a - b) % (2 * Math.PI); return d > Math.PI ? 2 * Math.PI - d : d; };
function circ(bs) { // 360 - largest gap between sorted bearings
  const s = [...bs].sort((a, b) => a - b); let gap = 2 * Math.PI - (s.at(-1) - s[0]);
  for (let i = 1; i < s.length; i++) gap = Math.max(gap, s[i] - s[i - 1]);
  return 2 * Math.PI - gap;
}
const deg = (r) => r * 180 / Math.PI;
const pairs = [], arcs = [], sizes = [], inst = [];
for (const f of readdirSync(join(dir, 'runs')).filter((n) => n.endsWith('.tracks.json'))) {
  const t = JSON.parse(readFileSync(join(dir, 'runs', f), 'utf8'));
  const riv = new Map(t.rivet.map((r) => [r[0], r]));
  const ticks = [...new Set(t.foes.flatMap((x) => x.s.map((s) => s[0])))].sort((a, b) => a - b);
  const fire = new Map(); // tick -> [{uid, bearing}]
  for (const foe of t.foes) for (const s of foe.s) {
    if (s[3] !== 'fire' || !riv.has(s[0])) continue;
    const r = riv.get(s[0]); const b = Math.atan2(s[2] - r[2], s[1] - r[1]);
    if (!fire.has(s[0])) fire.set(s[0], []);
    fire.get(s[0]).push({ uid: foe.uid, b });
  }
  const step = t.step;
  for (const [tk, list] of fire) if (new Set(list.map((x) => x.uid)).size >= 2) inst.push(circ(list.map((x) => x.b)));
  // sliding windows of W samples: latest firing bearing per distinct shooter
  for (let i = 0; i < ticks.length; i += W) {
    const lo = ticks[i], hi = lo + W * step; const last = new Map();
    for (const [tk, list] of fire) if (tk >= lo && tk < hi) for (const x of list) last.set(x.uid, x.b);
    if (last.size < 2) continue;
    const bs = [...last.values()]; let mx = 0;
    for (const a of bs) for (const b of bs) mx = Math.max(mx, ang(a, b));
    pairs.push(mx); arcs.push(circ(bs)); sizes.push(bs.length);
  }
}
const mean = (a) => a.reduce((x, y) => x + y, 0) / (a.length || 1);
const med = (a) => [...a].sort((x, y) => x - y)[Math.floor(a.length / 2)];
console.log(JSON.stringify({ windows: pairs.length, shooters_per_window: +mean(sizes).toFixed(2),
  max_pair_deg_mean: +deg(mean(pairs)).toFixed(1), max_pair_deg_p50: +deg(med(pairs)).toFixed(1),
  arc_deg_mean: +deg(mean(arcs)).toFixed(1), arc_deg_p50: +deg(med(arcs)).toFixed(1),
  same_tick_moments: inst.length, same_tick_arc_deg_mean: +deg(mean(inst)).toFixed(1) }));
