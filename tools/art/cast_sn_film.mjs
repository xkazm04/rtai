// The patrol cop's directional walk film (n33 foes, b20a2): one take of cast_foot_film.tscn with the camera following the cop.
// node tools/art/cast_sn_film.mjs <projectRoot> <tag> <ppm 32|64> <down|up|downright|upright|downleft|upleft|right> <ticks> <soles.json|none> [--out=<dir>]
//   projectRoot: a worktree whose `project/` is filmed (HEAD, or a detached one for "before").
//   Copy cast_foot_film.{gd,tscn} and cast_feet_frame.gd into an old commit for identical capture.
//   soles.json: from `python tools/art/cast_sn_soles.py <out.json>`; `none` films without dots (old art).
// Writes <out>/<tag>_<dir>_<ppm>.avi and .cam.json (one drawing, camera shift and disc per tick).
// Needs APPDATA and GODOT_BIN as in AGENTS.md. Stage = the project at 1920x1080 (dirs junctioned, project.godot rewritten).
import { existsSync, mkdirSync, mkdtempSync, symlinkSync, readdirSync, copyFileSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { describe, runGodot } from '../lib/godot.mjs';

const opts = process.argv.slice(2).filter((a) => a.startsWith('--'));
const [root, tag, ppm, dir, ticks, solesArg] = process.argv.slice(2).filter((a) => !a.startsWith('--'));
if (!['down', 'up', 'downright', 'upright', 'downleft', 'upleft', 'right'].includes(dir)
    || !['32', '64'].includes(ppm) || !Number.isInteger(+ticks) || +ticks <= 0) {
  throw new Error('Expected a walk direction, 32 or 64 px/m and a positive tick count');
}
const out = resolve((opts.find((a) => a.startsWith('--out=')) ?? '--out=build/n33').slice(6));
mkdirSync(out, { recursive: true });
const source = join(resolve(root), 'project');
const stage = mkdtempSync(join(out, 'stage-'));
const dst = join(stage, 'project');
mkdirSync(dst);
for (const f of readdirSync(source, { withFileTypes: true })) {
  const a = join(source, f.name), b = join(dst, f.name);
  if (f.isDirectory()) symlinkSync(a, b, 'junction');
  else if (f.name !== 'project.godot') copyFileSync(a, b);
}
writeFileSync(join(dst, 'project.godot'), readFileSync(join(source, 'project.godot'), 'utf8')
  .replace(/viewport_width=\d+/, 'viewport_width=1920').replace(/viewport_height=\d+/, 'viewport_height=1080')
  + '\n[threading]\nworker_pool/max_threads=4\n');
let soles = solesArg;
if (soles === 'none') { soles = join(stage, 'none.json'); writeFileSync(soles, '{}'); }
const base = join(out, `${tag}_${dir}_${ppm}`);
const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '1920x1080',
  '--fixed-fps', '60', '--audio-driver', 'Dummy', '--write-movie', `${base}.avi`, '--quit-after', String(+ticks + 40),
  'res://dev/cast/cast_foot_film.tscn'];
const r = await runGodot(args, { cwd: stage, name: 'cast-foot-film', ensure: false, headless: false, timeoutMs: 900000,
  stopOn: /SCRIPT ERROR|SHADER ERROR/i,
  env: { ...process.env, GTAI_CAST_PPM: ppm, GTAI_CAST_SUBJECT: 'patrol_cop', GTAI_CAST_SPEED: '3.2', GTAI_CAST_DIR: dir,
    GTAI_CAST_TICKS: ticks, GTAI_CAST_SOLES: resolve(soles), GTAI_CAST_STILL: '', GTAI_CAST_CAMLOG: `${base}.cam.json` } });
const log = `${base}.cam.json`;
let samples = 0;
if (existsSync(log)) {
  try { samples = JSON.parse(readFileSync(log, 'utf8')).length; } catch { /* partial take */ }
}
console.log(tag, ppm, dir, describe(r), `${samples}/${ticks} camera samples`);
if (r.status !== 0 || r.stopped || samples !== Number(ticks) || !existsSync(`${base}.avi`)) {
  writeFileSync(`${base}.fail.log`, r.out);
  process.exitCode = 1;
}
