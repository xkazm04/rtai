// n34 foes F3: run res://dev/foes_n34/wall_probe.tscn per seed (average bot, greedy, wheel) and pool
// the gtai.foes-wall/1 files.  node evidence/n34/foes/wall/run_wall.mjs --out=<dir> [--seeds=20]
//   [--waves=6] [--flags="--foe-wall=off"] [--from]  (--from only re-pools <out>/*.wall.json)
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { runGodot, SCRIPT_ERROR } from '../../../../tools/lib/godot.mjs';

const { values: v } = parseArgs({ options: { out: { type: 'string' }, seeds: { type: 'string' },
  waves: { type: 'string' }, flags: { type: 'string' }, from: { type: 'boolean' } } });
const out = resolve(v.out);
const seeds = Number(v.seeds ?? 20);
const waves = v.waves ?? '6';
const flags = v.flags ? v.flags.split(/\s+/) : [];
mkdirSync(out, { recursive: true });
const slash = (p) => p.replaceAll('\\', '/');
for (let seed = 1; seed <= seeds && !v.from; seed++) {
  const wall = join(out, `average-${seed}.wall.json`);
  if (existsSync(wall)) continue;
  const args = ['res://dev/foes_n34/wall_probe.tscn', '--', '--seed=' + seed, '--bot=average', '--pick=greedy',
    '--controls=wheel', '--waves=' + waves, '--result=' + slash(join(out, `average-${seed}.result.json`)),
    '--wall-out=' + slash(wall), ...flags];
  const r = await runGodot(args, { name: 'n34-wall', timeoutMs: 900000, stopOn: SCRIPT_ERROR });
  writeFileSync(join(out, `average-${seed}.log`), r.out);
  if (r.status !== 0 || r.timedOut || SCRIPT_ERROR.test(r.out)) { console.log('seed', seed, 'FAILED'); continue; }
  console.log('seed', seed, readFileSync(wall, 'utf8').replace(/\s+/g, ' ').slice(0, 220));
}
const sum = { seeds: 0, eligible: 0, in_slot: 0, rank_ticks: 0, intact_ticks: 0, err: 0, stalls_over_3s: 0,
  stall_max_ticks: 0, miss: {}, hp14: [], worst: null };
for (let seed = 1; seed <= seeds; seed++) {
  const f = join(out, `average-${seed}.wall.json`);
  if (!existsSync(f)) continue;
  const w = JSON.parse(readFileSync(f, 'utf8'));
  const res = JSON.parse(readFileSync(join(out, `average-${seed}.result.json`), 'utf8'));
  sum.seeds++; sum.eligible += w.eligible; sum.in_slot += w.in_slot; sum.rank_ticks += w.rank_ticks;
  sum.intact_ticks += w.intact_ticks; sum.err += w.slot_err_sum_m; sum.stalls_over_3s += w.stalls_over_3s;
  if (w.stall_max_ticks > sum.stall_max_ticks) { sum.stall_max_ticks = w.stall_max_ticks; sum.worst = { seed, ...w.stall_worst }; }
  for (const [k, n] of Object.entries(w.miss)) sum.miss[k] = (sum.miss[k] ?? 0) + n;
  const wv = (res.waves ?? []).slice(0, 4);
  sum.hp14.push(wv.reduce((a, x) => a + (x.damage_taken ?? x.hp_lost ?? 0), 0));
}
const pct = (a, b) => (100 * a / Math.max(b, 1)).toFixed(2) + ' %';
const report = { ...sum, in_slot_share: pct(sum.in_slot, sum.eligible), intact_share: pct(sum.intact_ticks, sum.rank_ticks),
  mean_slot_err_m: (sum.err / Math.max(sum.eligible, 1)).toFixed(3),
  hp14_mean: (sum.hp14.reduce((a, b) => a + b, 0) / Math.max(sum.hp14.length, 1)).toFixed(2) };
writeFileSync(join(out, 'wall.json'), JSON.stringify(report, null, 2) + '\n');
console.log(JSON.stringify({ ...report, hp14: undefined }));
