// n33 fight 02a: the drawn reach per weapon and facing against the hit reach + body, from blade_volume's
// drawn_ticks.json (one or more labels). Usage: node tools/melee/reach_table.mjs --labels=<a,b> [--metric=rig|start]
// Drawn reach = max over the cut ticks (cut_ks) of the per-tick bulk reach: `start` = reach_p95 (off his start,
// n32 03b's before.md metric), `rig` = reach_rig_p95 (off where he stands that tick: the sweep tests from there).
// Hit reach = the single_swing row's sweep_reach_m (MeleeHit.adopt_sweep, --melee-sweep is the default) else
// reach_m; body = combat.json human.radius_m (the hurt radius MeleeSweep.crosses adds).
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(fileURLToPath(new URL('../..', import.meta.url)));
const FACINGS = ['0', '45', '90', '135', '180', '225', '270', '315'];
const table = (name) => JSON.parse(readFileSync(join(ROOT, 'project/data/tables', name), 'utf8'));

/** {weapon: hit reach_m} for the gauntlet's five melee weapons (hands = the claw's swing row). */
export function hitReach() {
  const out = { hands: table('rivet_melee.json').claw.swing.reach_m };
  for (const [id, w] of Object.entries(table('melee_weapons.json').weapons)) out[id] = w.swing.sweep_reach_m ?? w.swing.reach_m;
  return out;
}

/** Per facing: max over the cut ticks of `key`, null where no cut tick drew. */
export function drawnReach(byFacing, key) {
  const out = {};
  for (const f of FACINGS) {
    const d = byFacing[f];
    const r = d ? d.cut_ks.map((k) => d.ticks[k]?.[key]).filter((v) => typeof v === 'number') : [];
    out[f] = r.length ? Math.max(...r) : null;
  }
  return out;
}

/** One table row: reaches, min, max, spread (max/min - 1), facings within +-tol of target. */
export function judgeRow(reach, target, tol = 0.1) {
  const vs = Object.values(reach).filter((v) => v !== null);
  const min = Math.min(...vs), max = Math.max(...vs);
  const within = vs.filter((v) => Math.abs(v / target - 1) <= tol + 1e-9).length;
  return { min, max, spread: max / min - 1, within, of: vs.length };
}

function main() {
  const arg = (n, d) => process.argv.find((a) => a.startsWith(`--${n}=`))?.slice(n.length + 3) ?? d;
  const key = arg('metric', 'rig') === 'start' ? 'reach_p95' : 'reach_rig_p95';
  const body = table('combat.json').human.radius_m;
  const hits = hitReach();
  const lines = [`metric ${key}; body ${body} m; bar +-10 % of hit reach + body`, '',
    `| weapon | ${FACINGS.join(' | ')} | hit reach_m | min | max | spread | within +-10 % |`,
    `|---|${FACINGS.map(() => '---').join('|')}|---|---|---|---|---|`];
  for (const label of arg('labels', '').split(',').filter(Boolean)) {
    const dir = join(ROOT, 'evidence/n31-melee/01-volumes', label);
    const dt = existsSync(join(dir, 'drawn_ticks.json')) ? JSON.parse(readFileSync(join(dir, 'drawn_ticks.json'), 'utf8')).weapons
      : Object.fromEntries(readdirSync(dir).filter((f) => /^[a-z_]+\.json$/.test(f) && f !== 'volumes.json') // a run that stopped early
        .map((f) => [f.slice(0, -5), JSON.parse(readFileSync(join(dir, f), 'utf8')).drawn]));
    for (const [w, byFacing] of Object.entries(dt)) {
      const reach = drawnReach(byFacing, key);
      const target = hits[w] + body;
      const j = judgeRow(reach, target);
      const cells = FACINGS.map((f) => (reach[f] === null ? '-' : reach[f].toFixed(2)));
      lines.push(`| ${w} | ${cells.join(' | ')} | ${hits[w]} (+${body} = ${target.toFixed(2)}) | ${j.min.toFixed(2)} | `
        + `${j.max.toFixed(2)} | ${Math.round(j.spread * 100)} % | ${j.within}/${j.of} |`);
    }
  }
  console.log(lines.join('\n'));
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main();
