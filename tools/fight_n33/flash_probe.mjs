#!/usr/bin/env node
// n33 fight 03i: the struck figure's luma and near-black share on hit ticks -1, +0, +1, +2, +4
// (project/dev/fight_n33/flash/flash_probe.tscn), one Godot process per arm, windowed at (0, 1440).
//   node tools/fight_n33/flash_probe.mjs --out=<abs dir> [--root=<worktree>] [--ppm=32] [--tint=print|raw|card]
//     [--feel=off] [--kinds=patrol_cop,riot_cop,robot_thug] [--weapon=pistol]
// --root renders another worktree (e.g. a temp one at the base commit; the probe is copied in first).
import { cpSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export function parseArgs(argv) {
  const o = { ppm: '32', tint: 'print', kinds: 'patrol_cop,riot_cop,robot_thug', weapon: 'pistol' };
  for (const a of argv) {
    const m = /^--(out|root|ppm|tint|feel|kinds|weapon)=(.+)$/.exec(a);
    if (!m) throw new Error('unknown option ' + a);
    o[m[1]] = m[2];
  }
  if (!o.out) throw new Error('--out=<abs dir> is required');
  if (!['32', '64'].includes(o.ppm)) throw new Error('--ppm must be 32 or 64');
  if (!['print', 'raw', 'card'].includes(o.tint)) throw new Error('--tint must be print, raw or card');
  return o;
}

export function godotArgs(o) {
  const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '800x480',
    '--fixed-fps', '60', '--disable-vsync', 'res://dev/fight_n33/flash/flash_probe.tscn', '--',
    `--weapon=${o.weapon}`, `--kinds=${o.kinds}`, `--ppm=${o.ppm}`, `--tint=${o.tint}`, `--out=${resolve(o.out)}`];
  return o.feel ? [...args, `--feel=${o.feel}`] : args;
}

async function main() {
  const { ROOT } = await import('../lib/repo.mjs');
  const { runGodot, SCRIPT_ERROR } = await import('../lib/godot.mjs');
  const o = parseArgs(process.argv.slice(2));
  const root = o.root ? resolve(o.root) : ROOT;
  if (root !== ROOT) {
    for (const d of ['flash', 'matrix']) {
      cpSync(join(ROOT, 'project/dev/fight_n33', d), join(root, 'project/dev/fight_n33', d), { recursive: true });
    }
  }
  process.env.APPDATA = 'C:/Users/kazda/kiro/gtai-n33/appdata/fight';
  process.env.GODOT_BIN = 'C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe';
  const r = await runGodot(godotArgs(o), { cwd: root, name: 'flash-probe', headless: false, timeoutMs: 10 * 60000, stopOn: SCRIPT_ERROR });
  const { writeFileSync, mkdirSync } = await import('node:fs');
  mkdirSync(o.out, { recursive: true });
  writeFileSync(join(o.out, 'probe.log'), r.out);
  if (r.status !== 0 || SCRIPT_ERROR.test(r.out)) {
    throw new Error(`flash probe failed (status ${r.status}):\n` + r.out.split('\n').slice(-30).join('\n'));
  }
  console.log(r.out.split('\n').filter((l) => l.includes('[flash]')).join('\n'));
}

if (process.argv[1] && pathToFileURL(resolve(process.argv[1])).href === import.meta.url) {
  main().catch((err) => { console.error(err.message); process.exitCode = 1; });
}
