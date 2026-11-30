// n34 foes F2: run res://dev/foes_n34/pair_probe.tscn per seed (average bot, greedy, wheel) and pool
// the gtai.foes-pair/1 files.  node evidence/n34/foes/wall/run_wall.mjs --out=<dir> [--seeds=20]
//   [--waves=6] [--flags="--foe-wall=off"] [--from]  (--from only re-pools <out>/*.pair.json)
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { runGodot, SCRIPT_ERROR } from '../../../../tools/lib/godot.mjs';

const { values: v } = parseArgs({ options: { out: { type: 'string' }, seeds: { type: 'string' },
  waves: { type: 'string' }, flags: { type: 'string' }, from: { type: 'boolean' } } });
const out = resolve(v.out);
const seeds = Number(v.seeds ?? 20);
const waves = v.waves ?? '10';
const flags = v.flags ? v.flags.split(/\s+/) : [];
mkdirSync(out, { recursive: true });
const slash = (p) => p.replaceAll('\\', '/');
for (let seed = 1; seed <= seeds && !v.from; seed++) {
  const wall = join(out, `average-${seed}.pair.json`);
  if (existsSync(wall)) continue;
  const args = ['res://dev/foes_n34/pair_probe.tscn', '--', '--seed=' + seed, '--bot=average', '--pick=greedy',
    '--controls=wheel', '--waves=' + waves, '--result=' + slash(join(out, `average-${seed}.result.json`)),
    '--pair-out=' + slash(wall), ...flags];
  const r = await runGodot(args, { name: 'n34-pair', timeoutMs: 900000, stopOn: SCRIPT_ERROR });
  writeFileSync(join(out, `average-${seed}.log`), r.out);
  if (r.status !== 0 || r.timedOut || SCRIPT_ERROR.test(r.out)) { console.log('seed', seed, 'FAILED'); continue; }
  console.log('seed', seed, readFileSync(wall, 'utf8').replace(/\s+/g, ' ').slice(0, 220));
}
const legs = [];
const sum = { seeds: 0, alive: 0, flank: 0, hp14: [] };
for (let seed = 1; seed <= seeds; seed++) {
  const f = join(out, `average-${seed}.pair.json`);
  if (!existsSync(f)) continue;
  const w = JSON.parse(readFileSync(f, 'utf8'));
  const res = JSON.parse(readFileSync(join(out, `average-${seed}.result.json`), 'utf8'));
  sum.seeds++; sum.alive += w.alive; sum.flank += w.flank;
  for (const l of w.legs) legs.push({ seed, ...l });
  sum.hp14.push((res.waves ?? []).slice(0, 4).reduce((a, x) => a + (x.damage_taken ?? 0), 0));
}
const ticks = legs.map((l) => l.ticks).sort((a, b) => a - b);
const median = ticks.length ? ticks[Math.floor((ticks.length - 1) / 2)] : 0;
const report = { seeds: sum.seeds, flank_share: (100 * sum.flank / Math.max(sum.alive, 1)).toFixed(2) + ' %',
  alive_ticks: sum.alive, flank_ticks: sum.flank, legs: legs.length, median_leg_s: (median / 60).toFixed(3),
  arrived: legs.filter((l) => l.arrived).length,
  hp14_mean: (sum.hp14.reduce((a, b) => a + b, 0) / Math.max(sum.hp14.length, 1)).toFixed(2), hp14: sum.hp14 };
writeFileSync(join(out, 'pair.json'), JSON.stringify({ ...report, legs_all: legs }, null, 2) + '\n');
console.log(JSON.stringify({ ...report, hp14: undefined }));
