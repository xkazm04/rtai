#!/usr/bin/env node
// n39 bossart: the silhouette measure of every boss's blows (the n38 x-tells measure, test_torque_silhouette,
// made general). Runs project/dev/boss_poses/pose_meter.tscn windowed on the secondary screen: the boss's own
// body view alone on a clear canvas at 32 px/m in the boss view (--view=tilt: 55 degrees, what combo eases to), per blow and facing a cell at tick 9 of the wind-up, the middle
// of the strike and of the recovery, and the idle stand. Then per facing: the pixels that belong to only one of
// two outlines over their union (0 = the same outline, 1 = nothing shared). No colour, FX, floor or travel.
//   node tools/bossart/poses.mjs --boss=<id> --out=<dir> [--probe=<take dir or probe.json>] [--facings=8]
//     [--timeout=<s>] [--measure-only] [-- extra game flags, e.g. --boss-poses=on]
// Out: windup.png, strike.png, recover.png, idle.png (rows = blows, columns = facings), cells.json, poses.json
// (gtai.boss-poses-report/1) and the table on stdout. The duel flags are always passed; an extra flag wins.
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { readPng } from '../film/png.mjs';

const SCENE = 'res://dev/boss_poses/pose_meter.tscn';
const DUEL = ['--boss-brain=on', '--duel-kit=on', '--stance=on'];
export const SCHEMA = 'gtai.boss-poses-report/1';

export function parseArgs(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const one = (k, d) => { const a = own.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const o = { boss: one('boss', ''), out: one('out', ''), probe: one('probe', ''), facings: Number(one('facings', '8')),
    timeoutMs: Number(one('timeout', '600')) * 1000, measureOnly: own.includes('--measure-only'), extra: dash >= 0 ? argv.slice(dash + 1) : [] };
  if (!/^[a-z][a-z0-9_]*$/.test(o.boss)) throw new Error('poses: --boss=<id> is required');
  if (!o.out) throw new Error('poses: --out=<dir> is required');
  if (!Number.isInteger(o.facings) || o.facings < 1) throw new Error('poses: --facings must be a whole number');
  o.out = resolve(o.out);
  if (o.probe) {
    o.probe = resolve(o.probe);
    if (existsSync(o.probe) && statSync(o.probe).isDirectory()) o.probe = join(o.probe, 'probe.json');
  }
  return o;
}

/** The cell (row, col) of a sheet as a 0/1 mask (alpha at least half). */
export function mask(png, cell, row, col) {
  const out = new Uint8Array(cell * cell);
  for (let y = 0; y < cell; y += 1) {
    const from = ((row * cell + y) * png.width + col * cell) * png.channels + 3;
    for (let x = 0; x < cell; x += 1) out[y * cell + x] = png.data[from + x * png.channels] >= 128 ? 1 : 0;
  }
  return out;
}

/** Pixels in only one of the two outlines over their union (0 when both are empty). */
export function difference(a, b) {
  let either = 0;
  let changed = 0;
  for (let i = 0; i < a.length; i += 1) { either += a[i] | b[i]; changed += a[i] ^ b[i]; }
  return either ? changed / either : 0;
}

const mean = (xs) => (xs.length ? xs.reduce((s, x) => s + x, 0) / xs.length : 0);
const r3 = (x) => Math.round(x * 1000) / 1000;

/** The report from a meter's output dir. */
export function measure(dir) {
  const cells = JSON.parse(readFileSync(join(dir, 'cells.json'), 'utf8'));
  const sheets = Object.fromEntries(['windup', 'strike', 'recover', 'idle'].map((n) => [n, readPng(join(dir, `${n}.png`))]));
  const { cell, facings, blows } = cells;
  const at = (sheet, row, o) => mask(sheets[sheet], cell, row, o);
  const rows = blows.map((b, i) => {
    const idleRow = cells.idle_phases.indexOf(b.phase);
    const vs = { windup_idle: [], strike_windup: [], recover_idle: [], recover_strike: [] };
    for (let o = 0; o < facings; o += 1) {
      const [w, s, r, idle] = [at('windup', i, o), at('strike', i, o), at('recover', i, o), at('idle', idleRow, o)];
      vs.windup_idle.push(difference(w, idle));
      vs.strike_windup.push(difference(s, w));
      vs.recover_idle.push(difference(r, idle));
      vs.recover_strike.push(difference(r, s));
    }
    return { id: b.id, phase: b.phase, states: b.states, ...Object.fromEntries(Object.entries(vs).map(([k, v]) => [k, r3(mean(v))])) };
  });
  const pairs = [];
  for (let i = 0; i < blows.length; i += 1) {
    for (let j = i + 1; j < blows.length; j += 1) {
      if (blows[i].phase !== blows[j].phase) continue; // a player only has to tell apart what one phase throws
      const ds = [];
      for (let o = 0; o < facings; o += 1) ds.push(difference(at('windup', i, o), at('windup', j, o)));
      pairs.push({ a: blows[i].id, b: blows[j].id, mean: r3(mean(ds)), min: r3(Math.min(...ds)) });
    }
  }
  pairs.sort((x, y) => x.mean - y.mean);
  return { schema: SCHEMA, boss: cells.boss, poses_on: cells.poses_on, facings, blows: rows, pairs,
    pair_mean: r3(mean(pairs.map((p) => p.mean))), pair_min: pairs.length ? r3(Math.min(...pairs.map((p) => p.min))) : 0,
    windup_idle_mean: r3(mean(rows.map((r) => r.windup_idle))), windup_idle_min: rows.length ? Math.min(...rows.map((r) => r.windup_idle)) : 0 };
}

export function table(rep) {
  const lines = [`${rep.boss} (poses ${rep.poses_on ? 'on' : 'off'}, ${rep.facings} facings): wind-up pairs mean ${rep.pair_mean}, closest ${rep.pair_min}; wind-up vs idle mean ${rep.windup_idle_mean}, least ${rep.windup_idle_min}`];
  lines.push('  blow                 ph  windup/idle  strike/windup  recover/idle  recover/strike');
  for (const r of rep.blows) lines.push(`  ${r.id.padEnd(20)} ${String(r.phase + 1).padEnd(3)} ${String(r.windup_idle).padEnd(12)} ${String(r.strike_windup).padEnd(14)} ${String(r.recover_idle).padEnd(13)} ${r.recover_strike}`);
  lines.push('  closest wind-up pairs (mean over facings, least facing):');
  for (const p of rep.pairs.slice(0, 6)) lines.push(`  ${`${p.a} / ${p.b}`.padEnd(40)} ${String(p.mean).padEnd(7)} ${p.min}`);
  return lines.join('\n');
}

async function main(argv) {
  const o = parseArgs(argv);
  mkdirSync(o.out, { recursive: true });
  if (!o.measureOnly) {
    const args = ['--rendering-driver', 'd3d12', '--position', '0,1440', '--resolution', '640x480', SCENE, '--', '--rigs', '--clean', '--silent',
      '--view=tilt', `--boss=${o.boss}`, ...DUEL, ...o.extra];
    const env = { ...process.env, GTAI_POSE_OUT: o.out, GTAI_POSE_PROBE: o.probe, GTAI_POSE_FACINGS: String(o.facings) };
    const res = await runGodot(args, { headless: false, timeoutMs: o.timeoutMs, name: `poses-${o.boss}`, env, stopOn: /SCRIPT ERROR/ });
    writeFileSync(join(o.out, 'meter.log'), `# ${args.join(' ')}\n# ${describe(res)}\n${res.out}`);
    const errors = (res.out.match(/SCRIPT ERROR/g) || []).length;
    console.log(`poses: ${describe(res)}, script errors ${errors}`);
    if (res.status !== 0 || res.timedOut || errors) return 1;
  }
  const rep = measure(o.out);
  writeFileSync(join(o.out, 'poses.json'), `${JSON.stringify(rep, null, 1)}\n`);
  console.log(table(rep));
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  main(process.argv.slice(2)).then((code) => process.exit(code), (e) => { console.error(String(e.message ?? e)); process.exit(2); });
}
