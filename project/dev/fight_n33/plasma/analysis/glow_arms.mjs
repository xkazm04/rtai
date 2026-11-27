// node project/dev/fight_n33/plasma/analysis/glow_arms.mjs <dir> <on|off> <ppm>
import { mkdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { runGodot, SCRIPT_ERROR } from '../../../../../tools/lib/godot.mjs';

const [dirArg, arm, ppm] = process.argv.slice(2);
const folder = join(resolve(dirArg), arm, ppm);
mkdirSync(folder, { recursive: true });
const flag = arm === 'on' ? ['--plasma-wide'] : [];
const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440',
  '--resolution', '960x720', '--fixed-fps', '60', 'res://dev/fight_n33/plasma/plasma_probe.tscn', '--',
  ...flag, '--view=tilt70', '--enemy-brain=squad', '--silent', '--seed=20261109',
  '--cam-lock=5,-38', '--clean', '--ppm=' + ppm];
const r = await runGodot(args, { name: 'plasma-glow', headless: false,
  env: { ...process.env, GTAI_BLADE_OUT: folder }, timeoutMs: 240000, stopOn: SCRIPT_ERROR });
writeFileSync(join(folder, 'godot.log'), r.out);
if (r.status !== 0 || SCRIPT_ERROR.test(r.out)) throw new Error('see ' + folder);
