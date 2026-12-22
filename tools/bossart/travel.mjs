#!/usr/bin/env node
// n43 weight: how far a boss's outline jumps from one tick to the next. Runs project/dev/boss_poses/pose_travel.tscn
// windowed on the secondary screen (the boss's own body view alone, one picture a tick round every change of drawing, both
// arms of --weight-n43), then per blow and facing: the pixels in only one of two successive outlines over their union, its
// peak at each change (into the tell, the strike, the recovery, back to rest, and a perfect parry).
//   node tools/bossart/travel.mjs --boss=<id> --out=<dir> [--facings=0,1,2] [--blows=a,b] [--arms=off,on]
//     [--timeout=<s>] [--measure-only] [-- extra game flags]
// Out: <arm>/<blow>_<facing>[_parry].png, travel.json, jumps.json (gtai.boss-jumps/1) and the table on stdout.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { readPng } from '../film/png.mjs';
import { difference, mask } from './poses.mjs';

const SCENE = 'res://dev/boss_poses/pose_travel.tscn';
const DUEL = ['--boss-brain=on', '--duel-kit=on', '--stance=on'];
export const SCHEMA = 'gtai.boss-jumps/1';
/** BossFight.State by number, as the lab notes it. */
const CHANGES = { tell: 1, strike: 2, spent: 3, rest: 0 };

export function parseArgs(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const one = (k, d) => { const a = own.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const o = { boss: one('boss', ''), out: one('out', ''), facings: one('facings', '0,1,2'), blows: one('blows', ''), arms: one('arms', 'off,on'),
    timeoutMs: Number(one('timeout', '900')) * 1000, measureOnly: own.includes('--measure-only'), extra: dash >= 0 ? argv.slice(dash + 1) : [] };
  if (!/^[a-z][a-z0-9_]*$/.test(o.boss)) throw new Error('travel: --boss=<id> is required');
  if (!o.out) throw new Error('travel: --out=<dir> is required');
  return { ...o, out: resolve(o.out) };
}

/** Which change a tick belongs to: the last state change at or up to `lead` ticks ahead of it, else null. `ticks` = [t, state, t in state]. */
export function changeAt(ticks, i, states, lead = 3, tail = 12) {
  for (let j = Math.min(i + lead, ticks.length - 1); j >= Math.max(1, i - tail); j -= 1) {
    if (ticks[j][1] !== ticks[j - 1][1]) return Object.keys(states).find((k) => states[k] === ticks[j][1]) ?? null;
  }
  return null;
}

/** Peak jump per change of one sheet. */
export function jumps(png, cell, cols, ticks, states, parry) {
  const peak = {};
  const at = (i) => mask(png, cell, Math.floor(i / cols), i % cols);
  let was = at(0);
  for (let i = 1; i < ticks.length; i += 1) {
    const now = at(i);
    if (ticks[i][0] === ticks[i - 1][0] + 1) {
      const d = difference(was, now);
      const into = ticks[i][1] === states.tell && i < 2 ? 'tell' : changeAt(ticks, i, states);
      const key = parry && into === 'spent' ? 'parry' : into;
      if (key && !(parry && key !== 'parry')) peak[key] = Math.max(peak[key] ?? 0, d);
    }
    was = now;
  }
  return peak;
}

export function measure(dir, states) {
  const doc = JSON.parse(readFileSync(join(dir, 'travel.json'), 'utf8'));
  const rows = doc.sheets.map((s) => ({ arm: s.arm, name: s.name,
    peak: jumps(readPng(join(dir, s.arm, `${s.name}.png`)), doc.cell, doc.cols, s.ticks, states, s.name.endsWith('_parry')) }));
  return { schema: SCHEMA, boss: doc.boss, rows };
}

const mean = (xs) => (xs.length ? xs.reduce((a, b) => a + b, 0) / xs.length : NaN);
export function table(rep) {
  const arms = [...new Set(rep.rows.map((r) => r.arm))];
  const lines = [`${rep.boss}: the outline's largest change in one tick (mean over blows and facings / worst)`];
  for (const key of ['tell', 'strike', 'spent', 'rest', 'parry']) {
    const part = arms.map((arm) => { const xs = rep.rows.filter((r) => r.arm === arm && r.peak[key] !== undefined).map((r) => r.peak[key]);
      if (!xs.length) return `${arm} -`;
      return `${arm} ${mean(xs).toFixed(3)} / ${Math.max(...xs).toFixed(3)}`; });
    lines.push(`  ${key.padEnd(7)} ${part.join('   ')}`);
  }
  return lines.join('\n');
}

async function main(argv) {
  const o = parseArgs(argv);
  mkdirSync(o.out, { recursive: true });
  if (!o.measureOnly) {
    const args = ['--rendering-driver', 'd3d12', '--position', '0,1440', '--resolution', '640x480', SCENE, '--', '--rigs', '--clean', '--silent',
      '--view=tilt', `--boss=${o.boss}`, ...DUEL, ...o.extra];
    const env = { ...process.env, GTAI_TRAVEL_OUT: o.out, GTAI_TRAVEL_FACINGS: o.facings, GTAI_TRAVEL_BLOWS: o.blows, GTAI_TRAVEL_ARMS: o.arms };
    const res = await runGodot(args, { headless: false, timeoutMs: o.timeoutMs, name: `travel-${o.boss}`, env, stopOn: /SCRIPT ERROR/ });
    writeFileSync(join(o.out, 'travel.log'), `# ${args.join(' ')}\n# ${describe(res)}\n${res.out}`);
    const errors = (res.out.match(/SCRIPT ERROR/g) || []).length;
    console.log(`travel: ${describe(res)}, script errors ${errors}`);
    if (res.status !== 0 || res.timedOut || errors) return 1;
  }
  const rep = measure(o.out, CHANGES);
  writeFileSync(join(o.out, 'jumps.json'), `${JSON.stringify(rep, null, 1)}\n`);
  console.log(table(rep));
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  main(process.argv.slice(2)).then((code) => process.exit(code), (e) => { console.error(String(e.message ?? e)); process.exit(2); });
}
