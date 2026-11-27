// b3: cover walks by start reason (waves 1-4) from waiting-probe run files.
//   node build/n32/b3-walks.mjs <label>=<dir>[,<dir>...] ...   prints a markdown table per label
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const WAVES = [1, 2, 3, 4];
const median = (xs) => {
  if (!xs.length) return null;
  const s = [...xs].sort((a, b) => a - b);
  const m = s.length >> 1;
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
};
const r1 = (x) => (x == null ? '-' : (Math.round(x * 10) / 10).toFixed(1));

function load(dirs) {
  const rows = [];
  let travel = 0;
  let coverTicks = 0;
  for (const d of dirs) {
    const runs = join(d, 'runs');
    for (const n of readdirSync(runs).filter((n) => /^[a-z]+-\d+\.json$/.test(n))) {
      const doc = JSON.parse(readFileSync(join(runs, n), 'utf8'));
      const f = doc.cover_walks.fields;
      for (const w of doc.cover_walks.walks) rows.push(Object.fromEntries(f.map((k, i) => [k, w[i]])));
      for (const wv of WAVES)
        for (const [k, c] of Object.entries(doc.travel_cause?.[wv] ?? {})) {
          if (k === 'fight') continue;
          travel += c;
          if (k.startsWith('cover')) coverTicks += c;
        }
    }
  }
  return { rows: rows.filter((w) => WAVES.includes(w.wave)), travel, coverTicks };
}

function table(label, dirs) {
  const { rows, travel, coverTicks } = load(dirs);
  const by = {};
  for (const w of rows) (by[w.reason] ??= []).push(w);
  const bucket = rows.reduce((a, w) => a + w.bucket, 0);
  const ticks = rows.reduce((a, w) => a + w.ticks, 0);
  const out = [`### ${label}`, '',
    `waves 1-4: ${rows.length} walks, ${ticks} walk-ticks, ${bucket} bucket ticks (clear line, in range, cause cover*; waiting_cause counts ${coverTicks} of ${travel} TRAVEL = ${r1((100 * coverTicks) / travel)} %)`, '',
    '| start reason | walks | walk-ticks | bucket ticks | bucket % | median walked m | median straight m | > 3 m walks | toward Rivet | median spot-Rivet m |',
    '|---|---|---|---|---|---|---|---|---|---|'];
  const keys = Object.keys(by).sort((a, b) => by[b].reduce((s, w) => s + w.bucket, 0) - by[a].reduce((s, w) => s + w.bucket, 0));
  for (const k of keys) {
    const ws = by[k];
    const b = ws.reduce((s, w) => s + w.bucket, 0);
    out.push(`| ${k} | ${ws.length} | ${ws.reduce((s, w) => s + w.ticks, 0)} | ${b} | ${r1((100 * b) / bucket)} | ${r1(median(ws.map((w) => w.walked_m)))} | ${r1(median(ws.map((w) => w.straight_m)))} | ${ws.filter((w) => w.straight_m > 3).length} | ${ws.filter((w) => w.toward).length} | ${r1(median(ws.map((w) => w.spot_rivet_m)))} |`);
  }
  return out.join('\n');
}

for (const arg of process.argv.slice(2)) {
  const [label, list] = arg.split('=');
  console.log(table(label, list.split(',')) + '\n');
}
