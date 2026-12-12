#!/usr/bin/env node
// n38 king: the report's table from two feel summaries (evidence/bosses/<label>-king.json).
//   node report_table.mjs <base.json> <final.json>
import { readFileSync } from 'node:fs';
const [a, b] = process.argv.slice(2).map((f) => JSON.parse(readFileSync(f, 'utf8')).bots);
const cell = (r) => r ? [`${r.downed}/${r.n}`, r.ttk_mean_s ?? '-', r.taken_mean, r.deaths, r.feel.picks_per_min, r.feel.entropy_bits,
  Object.values(r.feel.dead_hist).join('/')] : ['-', '-', '-', '-', '-', '-', '-'];
console.log('| bot | downed | ttk s | taken | deaths | picks/min | entropy bits | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |');
console.log('|---|---|---|---|---|---|---|---|');
for (const bot of ['humanduel', 'duel', 'orbit', 'hug', 'kite']) {
  const x = cell(a[bot]), y = cell(b[bot]);
  console.log(`| ${bot} | ${x.map((v, i) => `${v} -> ${y[i]}`).join(' | ')} |`);
}
