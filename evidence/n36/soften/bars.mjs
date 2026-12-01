#!/usr/bin/env node
// n36 soften S2 bars over two gtai.ttk/1 reports: the n36 report (rows = light floor on, rows_off = types off)
// and the n35 base (rows = types on, no floor). Prints PASS/MISS lines and the light-gun table; exit 1 on a MISS.
// node evidence/n36/soften/bars.mjs <n36 ttk.json> <n35 base-ttk.json> [--md=<out.md>]
import { readFileSync, writeFileSync } from 'node:fs';

const [n36Path, n35Path] = process.argv.slice(2, 4);
const md = (process.argv.find((a) => a.startsWith('--md=')) ?? '').slice(5);
const n36 = JSON.parse(readFileSync(n36Path, 'utf8'));
const n35 = JSON.parse(readFileSync(n35Path, 'utf8'));
const LIMIT = n36.limit_s;
const ROBOTS = ['robot_thug', 'robot_gunner', 'sentry_turret', 'shield_robot', 'war_machine'];
const ARMOURED = ['sentry_turret', 'shield_robot', 'war_machine'];
const LIGHT = ['pistol', 'machine_pistol', 'gloria'];
const COUNTERS = [['shield_robot', 'plasma_sword'], ['shield_robot', 'ray_gun'], ['shield_robot', 'plasma_rifle'],
  ['war_machine', 'chainsaw'], ['sentry_turret', 'chainsaw']];
const cell = (rows, w, k, f) => rows.find((r) => r.weapon === w && r.kind === k && r.face === f);
const sec = (r) => (r == null || r.median_s == null ? LIMIT : r.median_s);
const fmt = (r) => (r == null ? 'n/a' : r.median_s == null ? 'timeout' : r.median_s.toFixed(2));
const out = [];
let miss = 0;
const bar = (ok, text) => { if (!ok) miss++; out.push(`- ${ok ? 'PASS' : 'MISS'} ${text}`); };

for (const k of ROBOTS) for (const w of LIGHT) {
  const r = cell(n36.rows, w, k, 'front');
  bar(r && r.median_s != null, `${k} front ${w} kills (${fmt(r)} s)`);
}
for (const k of ROBOTS) {
  const r = cell(n36.rows, 'pistol', k, 'front');
  bar(sec(r) <= 12.0, `${k} front pistol ${fmt(r)} s <= 12 s`);
}
for (const k of ROBOTS) for (const f of ['front', 'rear']) {
  const per = {};
  for (const r of n36.rows) if (r.kind === k && r.face === f && r.type) per[r.type] = Math.min(per[r.type] ?? Infinity, sec(r));
  const vals = Object.values(per);
  const best = Math.min(...vals), worst = Math.max(...vals);
  const name = (v) => Object.keys(per).find((t) => per[t] === v);
  bar(best <= worst / 2.5, `${k} ${f} best type ${name(best)} ${best.toFixed(2)} s <= worst ${name(worst)} ${worst.toFixed(2)} / 2.5`);
}
for (const [k, w] of COUNTERS) for (const f of ['front', 'rear']) {
  const a = sec(cell(n35.rows, w, k, f)), b = sec(cell(n36.rows, w, k, f));
  bar(Math.abs(b - a) <= 0.1 * a + 1e-9, `${k} ${f} counter ${w} ${a.toFixed(2)} -> ${b.toFixed(2)} s (within 10 %)`);
}
const changed = n36.rows.filter((r) => {
  const b = cell(n35.rows, r.weapon, r.kind, r.face);
  return !b || b.median_s !== r.median_s;
});
const allowed = changed.filter((r) => LIGHT.includes(r.weapon) && ARMOURED.includes(r.kind));
bar(changed.length === allowed.length,
  `only light guns on armoured robots moved (${changed.length} rows moved, ${changed.length - allowed.length} others)`);
const offSame = n36.rows_off.every((r) => { const b = cell(n35.rows_off, r.weapon, r.kind, r.face); return b && b.median_s === r.median_s; });
bar(offSame, 'types-off rows identical to the base');

out.push('', '| robot | face | weapon | types off | n35 | n36 |', '|---|---|---|---:|---:|---:|');
for (const k of ARMOURED) for (const f of ['front', 'rear']) for (const w of [...LIGHT, 'gatling', 'chainsaw', 'plasma_sword']) {
  out.push(`| ${k} | ${f} | ${w} | ${fmt(cell(n36.rows_off, w, k, f))} | ${fmt(cell(n35.rows, w, k, f))} | ${fmt(cell(n36.rows, w, k, f))} |`);
}
console.log(out.join('\n'));
if (md) writeFileSync(md, `# n36 soften: TTK bars\n\nMedian seconds over ${n36.seeds} paired seeds (FoeTtkTrial, guns at 8 m), timeout ${LIMIT} s.\n\n${out.join('\n')}\n`);
process.exit(miss ? 1 : 0);
