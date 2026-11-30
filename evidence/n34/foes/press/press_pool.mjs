// n34 foes F1: pool two tools/gauntlet/waiting.mjs --idle dirs the n33 lever way (waves 1-4, ranged kinds):
// idle = clear_in_unengaged_s / clear_in_s, HP = sum of wave damage_taken per seed (run result),
// rounds per living ranged foe-second, idle causes, paired HP difference.
//   node evidence/n34/foes/press_pool.mjs <dirA> <dirB>
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

function pool(dir) {
  const out = { clear: 0, idle: 0, rounds: 0, alive: 0, hp: {}, causes: {}, deaths: 0, ended: 0, seeds: 0 };
  for (const f of readdirSync(join(dir, 'runs')).filter((x) => /^average-\d+\.json$/.test(x))) {
    const seed = Number(f.match(/\d+/)[0]);
    const doc = JSON.parse(readFileSync(join(dir, 'runs', f), 'utf8'));
    const res = JSON.parse(readFileSync(join(dir, 'runs', f.replace('.json', '.result.json')), 'utf8'));
    out.seeds++;
    for (const w of doc.waves.slice(0, 4))
      for (const a of Object.values(w.archetypes ?? {})) {
        if (a.melee) continue;
        out.clear += a.clear_in_s ?? 0; out.idle += a.clear_in_unengaged_s ?? 0;
        out.rounds += a.rounds ?? 0; out.alive += a.alive_s ?? 0;
      }
    for (const [w, kinds] of Object.entries(doc.idle_cause ?? {})) if (Number(w) <= 4)
      for (const c of Object.values(kinds)) for (const [k, n] of Object.entries(c)) out.causes[k] = (out.causes[k] ?? 0) + n;
    out.hp[seed] = res.waves.slice(0, 4).reduce((s, w) => s + (w.damage_taken ?? 0), 0);
    out.deaths += res.death_wave > 0 || res.died ? 1 : 0;
    out.ended += 1;
  }
  return out;
}
const [a, b] = process.argv.slice(2).map(pool);
const mean = (xs) => xs.reduce((s, x) => s + x, 0) / xs.length;
for (const [name, p] of [['A', a], ['B', b]]) {
  const hp = Object.values(p.hp);
  console.log(name, `seeds ${p.seeds} idle ${(100 * p.idle / p.clear).toFixed(2)} % hp ${mean(hp).toFixed(2)}`,
    `rounds/foe-s ${(p.rounds / p.alive).toFixed(4)} causes ${JSON.stringify(p.causes)}`);
}
const d = Object.keys(a.hp).map((s) => b.hp[s] - a.hp[s]);
const m = mean(d); const sd = Math.sqrt(d.reduce((s, x) => s + (x - m) ** 2, 0) / (d.length - 1));
console.log(`paired HP B-A ${m.toFixed(2)} sd ${sd.toFixed(2)} n ${d.length}`);
