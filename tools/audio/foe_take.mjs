// node tools/audio/foe_take.mjs <out-dir> [--base=<commit>] [--kind=<id>|--kind=street|--test] [--ppm=64]
// Import the project first. The comparison can read the original three audio files from git
// without switching the working tree. Both arms attach their respective StageAudio to the take.
import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { basename, join, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { viewportConfig } from '../fight_n33/stage_project.mjs';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { ROOT } from '../lib/repo.mjs';

const subjects = [
  ['riot_cop', 1.4, 'foe_baton'], ['robot_thug', 1.6, 'foe_claw'],
  ['shield_robot', 1.5, 'foe_shield'], ['appliance_warden', 1.4, 'foe_warden'],
  ['sentry_turret', 9, 'foe_turret'], ['rocket_trooper', 12, 'foe_rocket'],
  ['sergeant_mulroney', 6, 'shotgun'], ['war_machine', 13, 'foe_war_cannon'],
];
const { values, positionals } = parseArgs({ allowPositionals: true, options: {
  base: { type: 'string' }, kind: { type: 'string' }, ppm: { type: 'string', default: '32' }, test: { type: 'boolean' },
} });
if (positionals.length !== 1 || !['32', '64'].includes(values.ppm)) throw Error('expected out-dir and ppm=32|64');
const street = values.kind === 'street';
const selected = street ? [['street', 0, '']] : subjects.filter(([id]) => !values.kind || values.kind === id);
if (!selected.length) throw Error('unknown kind');
const label = values.base ? 'before' : 'after';
const out = resolve(positionals[0]);
const scratch = join(ROOT, 'build/n35-audio', label);
const project = join(scratch, 'project');
mkdirSync(out, { recursive: true });

// Keep writable scratch parents for the comparison's old sources and otherwise share this
// slot's imported assets. No junction is followed for an overwrite.
const originals = ['features/audio/stage_audio.gd', 'features/audio/tell_cues.gd', 'data/tables/audio_cues.json'];
function stage(dir = '') {
  const dst = join(project, dir);
  mkdirSync(dst, { recursive: true });
  for (const f of readdirSync(join(ROOT, 'project', dir), { withFileTypes: true })) {
    const rel = dir ? dir + '/' + f.name : f.name;
    const source = join(ROOT, 'project', rel), dest = join(project, rel);
    if (rel === 'project.godot') writeFileSync(dest, viewportConfig(readFileSync(source, 'utf8')));
    else if (values.base && originals.includes(rel)) writeFileSync(dest, execFileSync('git', ['show', values.base + ':project/' + rel]));
    else if (f.isDirectory() && originals.some((p) => p.startsWith(rel + '/'))) stage(rel);
    else if (f.isDirectory()) {
      if (!existsSync(dest)) symlinkSync(source, dest, 'junction');
    } else copyFileSync(source, dest);
  }
}
stage();
if (values.test) {
  copyFileSync(join(ROOT, 'tools/audio/test_foe_audio.gd'), join(project, 'test_foe_audio.gd'));
  const config = JSON.parse(readFileSync(join(ROOT, 'project/.gutconfig.json'), 'utf8'));
  writeFileSync(join(scratch, 'gut.json'), JSON.stringify({ ...config, dirs: [], tests: ['res://test_foe_audio.gd'] }));
  const result = await runGodot(['-s', 'res://addons/gut/gut_cmdln.gd', '-gconfig=' + join(scratch, 'gut.json')],
    { cwd: scratch, ensure: false, name: 'foe-audio-test', stopOn: SCRIPT_ERROR });
  console.log(result.out);
  process.exit(result.status || Number(SCRIPT_ERROR.test(result.out) || !result.out.includes('All tests passed')));
}
copyFileSync(join(ROOT, 'tools/audio/foe_take.gd'), join(project, 'foe_take.gd'));
writeFileSync(join(project, 'foe_take.tscn'), '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://foe_take.gd" id="1"]\n[node name="AudioTake" type="Node"]\nscript = ExtResource("1")\n');

const ff = (args) => execFileSync('ffmpeg', ['-nostdin', '-hide_banner', '-loglevel', 'error', '-y', ...args], { cwd: scratch, stdio: 'inherit' });
const chapters = [];
for (const [kind, distance, cue] of selected) {
  const stem = kind + '_' + values.ppm;
  const movie = join(scratch, stem + '.avi');
  const frames = street ? 1440 : 180;
  const env = { ...process.env, GTAI_AUDIO_KIND: kind, GTAI_AUDIO_DISTANCE: String(distance), GTAI_TAKE_PPM: values.ppm };
  const run = await runGodot(['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '1920x1080',
    '--write-movie', movie, '--fixed-fps', '60', '--quit-after', String(frames), 'res://foe_take.tscn',
    '--', '--pick-view', '--seed=35', '--controls=wheel', ...(street ? ['--bot=expert', '--pick=greedy'] : [])], {
    cwd: scratch, headless: false, ensure: false, name: 'foe-audio', timeoutMs: 600_000, stopOn: SCRIPT_ERROR, env,
  });
  writeFileSync(join(scratch, stem + '.log'), run.out);
  if (run.status || SCRIPT_ERROR.test(run.out)) throw Error(run.out.slice(-5000));
  const summary = run.out.match(/\[INFO\] foe-mix: \S+ (\{.*\})/);
  if (!summary) throw Error('missing playback counters for ' + kind);
  const counts = JSON.parse(summary[1]);
  console.log(kind, counts);
  if (!values.base && cue && !counts[cue]) throw Error(kind + ' never played ' + cue);
  const text = street ? 'WAVE 5' : kind.replaceAll('_', ' ').toUpperCase();
  const title = "drawtext=fontfile='C\\:/Windows/Fonts/arial.ttf':text='" + text + "':x=w-tw-42:y=42:fontsize=32:fontcolor=white:box=1:boxborderw=9:boxcolor=black@0.72";
  const clip = stem + '.mp4';
  ff(['-i', movie, '-map', '0:v:0', '-map', '0:a:0', '-vf', title, '-c:v', 'libx264', '-threads', '4', '-crf', '20',
    '-preset', 'fast', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', clip]);
  rmSync(movie);
  chapters.push({ kind, distance, cue, counts, clip });
}
const stem = (values.kind || 'enemy_attacks') + '_' + label + '_' + values.ppm;
const list = join(scratch, stem + '.txt');
writeFileSync(list, chapters.map((c) => "file '" + c.clip + "'").join('\n') + '\n');
ff(['-f', 'concat', '-safe', '0', '-i', basename(list), '-c', 'copy', '-movflags', '+faststart', join(out, stem + '.mp4')]);
writeFileSync(join(out, stem + '.json'), JSON.stringify({ seed: 35, fps: 60, framesPerKind: street ? 1440 : 180, ppm: Number(values.ppm), chapters }, null, 2) + '\n');
