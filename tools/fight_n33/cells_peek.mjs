// n34 react: print hit facts of selected matrix cells: node tools/fight_n33/cells_peek.mjs <cells.json> <kind> [<kind>...]
import { readFileSync } from 'node:fs';
const [file, ...kinds] = process.argv.slice(2);
const doc = JSON.parse(readFileSync(file, 'utf8'));
const f = (v) => (typeof v === 'number' ? v.toFixed(3) : String(v));
console.log('weapon'.padEnd(16), 'kind'.padEnd(15), 'knock_m'.padEnd(9), 'body_m'.padEnd(9), 'stagger'.padEnd(8), 'blocked', 'status');
for (const c of doc.cells) {
  if (kinds.length && !kinds.includes(c.kind)) continue;
  const h = c.hit;
  console.log(c.weapon.padEnd(16), c.kind.padEnd(15), f(h.knockback_m).padEnd(9), f(h.body_travel_m).padEnd(9), String(h.stagger_ticks).padEnd(8), String(h.blocked).padEnd(7), h.status);
}
