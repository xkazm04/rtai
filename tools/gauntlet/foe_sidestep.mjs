#!/usr/bin/env node
// n32 foes b6: enemy melee strikes against a sidestepping / straight-on Rivet (post-processing).
//   node tools/gauntlet/foe_sidestep.mjs --raw=<foe_sidestep.gd json> --arcs=baton:<deg>,claw:<deg> --label=<word>
// The probe (project/dev/foes_n32/foe_sidestep.gd, run under the lane Godot lock) records the strike
// tick's geometry; this counts hits, sidestep hits, and "unfair" hits: Rivet's whole body outside
// the drawn sector (full angle per weapon, radius reach_m) at the strike tick, yet hit.
// Writes evidence/n32/foes/melee/<label>.json and <label>.md.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export function parseArgs(argv) {
  const o = { raw: null, arcs: {}, label: 'before' };
  for (const a of argv) {
    const m = /^--(raw|arcs|label)=(.+)$/.exec(a);
    if (!m) throw new Error('bad argument ' + a);
    if (m[1] === 'arcs') {
      for (const kv of m[2].split(',')) {
        const [k, v] = kv.split(':');
        o.arcs[k] = Number(v);
      }
    } else o[m[1]] = m[2];
  }
  if (!o.raw) throw new Error('--raw=<json> is required');
  if (!/^[\w.-]+$/.test(o.label)) throw new Error('--label must be a plain word');
  return o;
}

/** Rivet's body (centre at forward/lateral, radius r) touches the sector (radius reach, half-angle deg). */
export function touches(t, reach, r, halfDeg) {
  const d = Math.hypot(t.forward_m, t.lateral_m);
  if (d > reach + r) return false;
  if (d <= r) return true;
  const ang = Math.atan2(t.lateral_m, t.forward_m);
  const half = (halfDeg * Math.PI) / 180;
  if (ang <= half) return true;
  const ex = Math.cos(half), ey = Math.sin(half);
  const s = Math.min(Math.max(t.forward_m * ex + t.lateral_m * ey, 0), reach);
  return Math.hypot(t.forward_m - ex * s, t.lateral_m - ey * s) <= r;
}

export function verdict(foe, arcDeg, r) {
  const struck = foe.trials.filter((t) => t.struck);
  const hits = struck.filter((t) => t.hit);
  const side = hits.filter((t) => t.mode === 'side');
  const unfair = side.filter((t) => !touches(t, foe.reach_m, r, arcDeg / 2));
  const on = foe.trials.filter((t) => t.mode === 'straight_on');
  return {
    foe: foe.foe, weapon: foe.weapon, drawn_arc_deg: arcDeg, reach_m: foe.reach_m, trials: foe.trials.length,
    hits: hits.length, side_trials: foe.trials.length - on.length, side_hits: side.length, unfair_hits: unfair.length,
    straight_on_trials: on.length, straight_on_hits: hits.length - side.length,
    max_side_hit_angle_deg: Number(Math.max(0, ...side.map((t) => t.angle_deg)).toFixed(1)),
  };
}

export function table(vs) {
  return '| foe | weapon | drawn arc deg | trials | hits | sidestep trials | sidestep hits | unfair hits | '
    + 'straight-on/standing trials | straight-on/standing hits | max sidestep hit angle deg |\n'
    + '|---|---|---|---|---|---|---|---|---|---|---|\n'
    + vs.map((v) => `| ${v.foe} | ${v.weapon} | ${v.drawn_arc_deg} | ${v.trials} | ${v.hits} | ${v.side_trials} | `
      + `${v.side_hits} | ${v.unfair_hits} | ${v.straight_on_trials} | ${v.straight_on_hits} | ${v.max_side_hit_angle_deg} |`).join('\n') + '\n';
}

export function main(argv) {
  const o = parseArgs(argv);
  const data = JSON.parse(readFileSync(resolve(o.raw), 'utf8'));
  const vs = data.foes.map((f) => verdict(f, o.arcs[f.weapon] ?? 120, data.rivet_radius_m));
  const dir = join(ROOT, 'evidence/n32/foes/melee');
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, `${o.label}.json`), JSON.stringify({ schema: 'gtai.foe-sidestep-report/1', label: o.label,
    rivet_radius_m: data.rivet_radius_m, step_ticks: data.step_ticks, verdicts: vs, foes: data.foes }, null, 2) + '\n');
  const md = `# enemy melee vs a sidestep: ${o.label}\n\n`
    + 'Real CombatArena + ArenaSquad (FoeAttacks.swing), bare map, 60 Hz, Rivet straight on at the swing start distance. '
    + `From the tell start he waits 0..telegraph ticks (step ${data.step_ticks}), then sidesteps at 3 / 5 / 6.75 m/s, `
    + 'or walks at the foe at 3 m/s, or stands. Unfair = a sidestep hit with his whole body (radius '
    + `${data.rivet_radius_m} m) outside the drawn sector (full angle = drawn arc, radius reach_m) at the strike tick.\n\n`
    + table(vs);
  writeFileSync(join(dir, `${o.label}.md`), md);
  console.log(table(vs));
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2));
