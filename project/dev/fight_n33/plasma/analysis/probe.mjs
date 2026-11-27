// node project/dev/fight_n33/plasma/analysis/probe.mjs build/n33/05b/after [--baseline]
import { mkdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';
import { runGodot, SCRIPT_ERROR } from '../../../../../tools/lib/godot.mjs';

if (!process.argv[2]) throw new Error('give a fresh capture directory');
const capture = resolve(process.argv[2]);
const scene = 'res://dev/fight_n33/plasma/plasma_probe.tscn';
for (const ppm of [32, 64]) {
  const folder = join(capture, String(ppm));
  mkdirSync(folder, { recursive: true });
  const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440',
    '--resolution', '960x720', '--fixed-fps', '60', scene, '--', '--plasma-wide',
    '--view=tilt70', '--enemy-brain=squad', '--silent', '--seed=20261109',
    '--cam-lock=5,-38', '--clean', '--ppm=' + ppm];
  const result = await runGodot(args, { name: 'plasma-probe', headless: false,
    env: { ...process.env, GTAI_BLADE_OUT: folder }, timeoutMs: 240000, stopOn: SCRIPT_ERROR });
  writeFileSync(join(folder, 'godot.log'), result.out);
  if (result.status !== 0 || SCRIPT_ERROR.test(result.out)) throw new Error('see ' + folder);
}
const measure = fileURLToPath(new URL('./measure.py', import.meta.url));
const centre = process.argv.includes('--baseline') ? 'grip' : 'pivot';
execFileSync('python', [measure, capture, join(capture, 'measurements.json'),
  '--centre', centre, '--strips', join(capture, 'strips')], { stdio: 'inherit' });
