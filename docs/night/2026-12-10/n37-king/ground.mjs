#!/usr/bin/env node
// n37 king: the grounding number from a king_film probe.json (on-foot ticks only).
//   node ground.mjs <probe.json> [--json]
// Every tick his sim body covers more than 0.5 m/s is put in one class from the SIM alone (so a before and an
// after are classed the same), and is "explained" when the drawn figure shows that kind of travel:
//   shove  somebody else moves him (not idle, not his leap, not his charge)  -> braced standing legs (row 0) in the skid pose
//   leap   the slam's hop onto the ring (windup, locked, leap row)           -> his feet off the street (hop > 5 cm)
//   run    faster than 8 m/s on his own (dash, charge)                       -> stepping legs under 3.5 cycles/s and a lean of 4 degrees or more
//                                                                               (a run straight up or down the screen cannot show a lean: stepping legs only)
//   (his own sidestep, flank and cut-off hops are runs: the probe's `stepping` column, cycle 18)
//   walk   slower, on his own                                                -> stepping legs under 3.5 cycles/s
// ungrounded = unexplained moving ticks / moving ticks. pops = ticks whose speed changed by more than 4 m/s (an instant start or stop).
import { readFileSync } from 'node:fs';
const file = process.argv[2];
const rows = JSON.parse(readFileSync(file, 'utf8')).rows.filter((r) => r.legs_row >= 0);
const IDLE = 0, WINDUP = 1, ACTIVE = 2, RECOVER = 3;
const out = { ticks: rows.length, moving: 0, unexplained: 0, pop: 0, by: {} };
let prev = 0; let changes = []; let kicked = 0;
for (let i = 1; i < rows.length; i += 1) {
  const a = rows[i - 1], b = rows[i];
  if (b.tick !== a.tick + 1) { prev = 0; continue; }
  const dx = b.pos[0] - a.pos[0], dy = b.pos[1] - a.pos[1];
  const v = Math.hypot(dx, dy) * 60;
  if (b.legs_row !== a.legs_row && b.legs_row !== 0 && a.legs_row !== 0) changes.push(i);
  changes = changes.filter((t) => i - t < 30);
  const cycles = changes.length / 4 * 2;
  const pop = Math.abs(v - prev) > 4;
  kicked = v - prev > 4 && !b.charge && !b.stepping && !(b.state === WINDUP && b.leap) ? 14 : Math.max(kicked - 1, 0); prev = v;
  if (pop) out.pop += 1;
  if (v <= 0.5) continue;
  const own = b.stepping ? true : kicked > 0 ? false : b.state === IDLE || (b.charge && (b.state === ACTIVE || b.state === RECOVER)) || (b.state === WINDUP && !b.locked);
  const kind = b.state === WINDUP && b.leap && b.locked ? 'leap' : !own ? 'shove' : v > 8 ? 'run' : 'walk';
  const lean = Math.abs(b.lean) * 57.3;
  const ok = kind === 'leap' ? b.hop_m > 0.05
    : kind === 'shove' ? b.legs_row === 0 && b.mode === 3
    : kind === 'run' ? b.legs_row !== 0 && cycles <= 3.5 && (lean >= 4 || Math.abs(dx) < 0.3 * Math.hypot(dx, dy))
    : b.legs_row !== 0 && cycles <= 3.5;
  const k = (out.by[kind] ??= { moving: 0, unexplained: 0, m: 0 });
  out.moving += 1; k.moving += 1; k.m += v / 60;
  if (!ok) { out.unexplained += 1; k.unexplained += 1; }
}
for (const k of Object.values(out.by)) k.m = +k.m.toFixed(1);
out.ungrounded = +(out.unexplained / Math.max(out.moving, 1)).toFixed(3);
out.pops_per_min = +(out.pop / (out.ticks / 3600)).toFixed(1);
if (process.argv.includes('--json')) console.log(JSON.stringify(out));
else {
  console.log(`${file}: ${out.ticks} on-foot ticks, moving ${out.moving}, unexplained ${out.unexplained} -> ungrounded ${out.ungrounded}; pops ${out.pop} (${out.pops_per_min}/min)`);
  for (const [n, k] of Object.entries(out.by)) console.log(`  ${n.padEnd(6)} moving ${k.moving} unexplained ${k.unexplained} metres ${k.m}`);
}
