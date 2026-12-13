#!/usr/bin/env node
// n39 bossart round 2: the per-boss floor of the pose meter (tools/bossart/poses.mjs). A boss's blows must stay
// apart in OUTLINE with the floor zones off: for each boss, the least pair (by each pair's best wind-up tick) may
// not fall under its floor, and no more pairs than allowed may sit under 0.25. The floors are what the poses
// measured at the end of night n39 with --boss-poses=on, minus a margin (tools/bossart/floors.json,
// gtai.boss-pose-floors/1); a pair that is one shape on purpose (the same cannon shot fired twice) is listed there
// under `same` and left out.
//   node tools/bossart/floor.mjs <dir>...          check the poses.json of each meter dir (or a *.json report)
//   node tools/bossart/floor.mjs --run --out=<dir> measure the five bosses first (one windowed Godot at a time,
//                                                  about 2 min each), then check; [--boss=<id>] for one
// Exit 0: every floor holds; 1: a floor fell (names the boss, the pair, old -> new); 2: unreadable.
// Not in the evidence gate: it needs a window and ten minutes. One line in tools/evidence/run.mjs when wanted.
import { existsSync, readFileSync, statSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
export const SCHEMA = 'gtai.boss-pose-floors/1';
const key = (a, b) => [a, b].sort().join(' / ');

export function readFloors(path = join(HERE, 'floors.json')) {
  const doc = JSON.parse(readFileSync(path, 'utf8'));
  if (doc.schema !== SCHEMA) throw new Error(`floor: ${path} is not ${SCHEMA}`);
  return doc;
}

/** The pairs of a report that count: not listed as one shape on purpose. */
export function counted(rep, row) {
  const same = new Set((row.same ?? []).map((p) => key(p[0], p[1])));
  return rep.pairs.filter((p) => !same.has(key(p.a, p.b)));
}

/** What a report (gtai.boss-poses-report/1, poses on) breaks of its boss's floor row: [] when it holds. */
export function check(rep, floors) {
  const row = floors.bosses[rep.boss];
  if (!row) return [`${rep.boss}: no floor row in floors.json`];
  if (!rep.poses_on) return [`${rep.boss}: measured with the poses off (pass -- --boss-poses=on)`];
  const pairs = counted(rep, row).map((p) => ({ ...p, best: p.best ?? p.mean }));
  if (!pairs.length) return [`${rep.boss}: no pairs measured`];
  const out = [];
  const least = pairs.reduce((m, p) => (p.best < m.best ? p : m));
  if (least.best < row.floor) out.push(`${rep.boss}: ${least.a} / ${least.b} is ${least.best}, under the floor ${row.floor}`);
  const under = pairs.filter((p) => p.best < floors.under);
  if (under.length > row.pairs_under) {
    out.push(`${rep.boss}: ${under.length} pairs under ${floors.under} (allowed ${row.pairs_under}): ${under.map((p) => `${p.a} / ${p.b} ${p.best}`).join(', ')}`);
  }
  return out;
}

function reportOf(path) {
  const at = existsSync(path) && statSync(path).isDirectory() ? join(path, 'poses.json') : path;
  return JSON.parse(readFileSync(at, 'utf8'));
}

function main(argv) {
  const floors = readFloors();
  const one = (k) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : ''; };
  let dirs = argv.filter((a) => !a.startsWith('--')).map((a) => resolve(a));
  if (argv.includes('--run')) {
    const out = one('out');
    if (!out) throw new Error('floor: --run needs --out=<dir>');
    const bosses = one('boss') ? [one('boss')] : Object.keys(floors.bosses);
    dirs = [];
    for (const boss of bosses) {
      const dir = resolve(out, boss);
      const res = spawnSync(process.execPath, [join(HERE, 'poses.mjs'), `--boss=${boss}`, `--out=${dir}`, '--', '--boss-poses=on'], { stdio: ['ignore', 'ignore', 'inherit'] });
      if (res.status !== 0) throw new Error(`floor: the meter failed on ${boss} (exit ${res.status})`);
      dirs.push(dir);
    }
  }
  if (!dirs.length) throw new Error('floor: name a meter dir or a report, or --run --out=<dir>');
  let bad = 0;
  for (const dir of dirs) {
    const rep = reportOf(dir);
    const broken = check(rep, floors);
    const row = floors.bosses[rep.boss] ?? {};
    console.log(broken.length ? `FAIL ${broken.join('\n     ')}` : `ok   ${rep.boss}: floor ${row.floor} holds (least pair ${Math.min(...counted(rep, row).map((p) => p.best ?? p.mean))})`);
    bad += broken.length;
  }
  return bad ? 1 : 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try { process.exit(main(process.argv.slice(2))); } catch (e) { console.error(String(e.message ?? e)); process.exit(2); }
}
