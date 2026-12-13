#!/usr/bin/env node
// The cheap standard take (n39 round 2): a clip of any scene WITHOUT Movie Maker.
//   node tools/film/take.mjs <scene|entry> --out=<file.mp4> [--from=<n>] [--seconds=<s>|--frames=<n>] [--unit=frame|tick]
//     [--res=1280x720] [--crf=18] [--settle=30] [--tree=<worktree>] [--keep-frames] [--timeout=<s>] [--dry-run] [-- <game flags>]
// Why: Movie Maker writes every frame from the first. Measured on the gauntlet, 600 frames, 2026-12-13, the
// machine at about 70 %: no film 8 ms a frame; `--write-movie` .avi 70 ms, .ogv 76 to 95 ms, a .png sequence
// 340 ms (and 1 GB); and `--resolution` is ignored under it (1280x800, the project's size, whatever was asked).
// A lane's wave-6 take was 18 minutes a side: 80 s of pre-roll nobody keeps, at 1080p, in Theora.
// Here the scene runs as a child of dev/frames/take.tscn with the render loop OFF up to the window (the sim
// and every _process run; nothing is drawn), then each drawn frame is read back and saved as a JPEG on a
// worker thread, and ffmpeg makes the mp4 (H.264, 60 fps, no audio). The frames are deleted in the same step.
// --from / --unit: where the window starts, in drawn frames of the run (default) or in ticks of the scene's
// World (what the game's own log lines say: "wave 6 tick 4909" is --unit=tick --from=4909).
// The game flags after `--` are checked against the scene's own list and the flag registry before launch.
// It does NOT give you: audio, or the exact frame numbering of a Movie Maker file (a pick card that holds the
// sim still draws frames). For a tick-exact still or per-tick numbers use tools/film/film.mjs.
// Exit: 0 a clip was written, 1 the run failed or kept no frame, 2 usage (nothing launched).
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync } from 'node:fs';
import { dirname, join, resolve as resolvePath } from 'node:path';
import { pathToFileURL } from 'node:url';
import { resolve as resolveEntry } from '../dev/entries.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { filmedRoot } from './side.mjs';

const USAGE = 'usage: node tools/film/take.mjs <scene|entry> --out=<file.mp4> [--from=<n>] [--seconds=<s>|--frames=<n>] [--unit=frame|tick] [--res=1280x720] [--crf=18] [--settle=30] [--tree=<worktree>] [--keep-frames] [--timeout=<s>] [--dry-run] [-- <game flags>]';
const WRAPPER = 'res://dev/frames/take.tscn';
const VALUE = ['out', 'from', 'seconds', 'frames', 'unit', 'res', 'crf', 'settle', 'tree', 'timeout'];
const SWITCH = ['keep-frames', 'dry-run'];
export const FPS = 60;

/** {entry, o, game} or {error}. */
export function parseArgv(argv) {
  const dash = argv.indexOf('--');
  const game = dash >= 0 ? argv.slice(dash + 1) : [];
  const o = { from: 0, seconds: null, frames: null, unit: 'frame', res: '1280x720', crf: 18, settle: 30, timeout: 900, tree: null, out: null, 'keep-frames': false, 'dry-run': false };
  let entry = null;
  for (const a of dash >= 0 ? argv.slice(0, dash) : argv) {
    const m = /^--([a-z-]+)(?:=(.*))?$/.exec(a);
    if (m && SWITCH.includes(m[1]) && m[2] === undefined) o[m[1]] = true;
    else if (m && VALUE.includes(m[1]) && m[2]) o[m[1]] = ['out', 'unit', 'res', 'tree'].includes(m[1]) ? m[2] : Number(m[2]);
    else if (!a.startsWith('-') && entry === null) entry = a;
    else return { error: `take: bad argument ${a}` };
  }
  if (!entry) return { error: 'take: which scene? (a res:// path, a file, or a dev entry name such as gauntlet)' };
  if (!o.out || !/\.mp4$/i.test(o.out)) return { error: 'take: --out=<file.mp4> is required' };
  if (!['frame', 'tick'].includes(o.unit)) return { error: 'take: --unit is frame or tick' };
  if (!/^\d+x\d+$/.test(o.res)) return { error: 'take: --res is <width>x<height>' };
  if (o.seconds !== null && o.frames !== null) return { error: 'take: --seconds or --frames, not both' };
  o.frames = o.frames ?? Math.round((o.seconds ?? 20) * FPS);
  for (const k of ['from', 'frames', 'crf', 'settle', 'timeout']) if (!Number.isFinite(o[k]) || o[k] < 0) return { error: `take: --${k} takes a number` };
  if (o.frames < 1) return { error: 'take: the window is empty' };
  return { entry, o, game };
}

/** The Godot arguments and the environment of one take. `frames` is the folder the JPEGs go to. */
export function launch(scenePath, o, game, frames) {
  return {
    args: ['--position', '0,1440', '--resolution', o.res, '--fixed-fps', String(FPS), '--disable-vsync', '--audio-driver', 'Dummy', WRAPPER, ...(game.length ? ['--', ...game] : [])],
    env: { GTAI_TAKE_SCENE: scenePath, GTAI_TAKE_OUT: frames.replace(/\\/g, '/'), GTAI_TAKE_FROM: String(o.from), GTAI_TAKE_COUNT: String(o.frames), GTAI_TAKE_UNIT: o.unit, GTAI_TAKE_SETTLE: String(o.settle) },
  };
}

export const encodeArgs = (frames, out, crf) => ['-y', '-v', 'error', '-framerate', String(FPS), '-i', join(frames, 'f%06d.jpg'), '-c:v', 'libx264', '-preset', 'veryfast', '-crf', String(crf),
  '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out];

const ffmpeg = (args) => execFileSync('ffmpeg', args, { stdio: ['ignore', 'ignore', 'pipe'], windowsHide: true, timeout: 10 * 60 * 1000 });
const secs = (ms) => (ms / 1000).toFixed(1);

export async function main(argv, { out = console.log, err = console.error, runner = runGodot, encode = ffmpeg, root = filmedRoot(), pid = process.pid } = {}) {
  const p = parseArgv(argv);
  if (p.error) { err(`${p.error}\n${USAGE}`); return 2; }
  const { entry, o, game } = p;
  const tree = resolvePath(o.tree ?? root);
  const projectDir = join(tree, 'project');
  if (!existsSync(join(projectDir, 'dev', 'frames', 'take.tscn'))) { err(`take: ${tree} has no project/dev/frames/take.tscn (the wrapper scene: it came with n39's tooling)`); return 2; }
  const r = resolveEntry(entry, game, { projectDir });
  if (!r.ok) { err(`take: ${r.error}`); return 2; }
  if (r.kind !== 'scene') { err(`take: ${r.path} is an -s script, not a scene: a take wraps a scene`); return 2; }
  if (r.problems.length) { for (const x of r.problems) err(`take: ${r.path} does not take ${x.arg}${x.suggestion ? ` (did you mean ${x.suggestion}?)` : ''}`); err('take: refused before launch'); return 2; }
  const file = resolvePath(o.out);
  const frames = join(tree, 'build', 'film', `take-${pid}`);
  const l = launch(r.path, o, r.userArgs, frames);
  out(`take: godot --path project ${l.args.join(' ')}`);
  out(`take: ${o.frames} frame(s) from ${o.unit} ${o.from} of ${r.path} at ${o.res}; frames in ${frames}`);
  if (o['dry-run']) { out('take: dry run, nothing launched'); return 0; }
  rmSync(frames, { recursive: true, force: true });
  mkdirSync(dirname(file), { recursive: true });
  const t0 = Date.now();
  let res;
  let info = null;
  try {
    res = await runner(l.args, { cwd: tree, headless: false, timeoutMs: o.timeout * 1000, name: 'take', env: { ...process.env, ...l.env }, stopOn: SCRIPT_ERROR });
    try { info = JSON.parse(readFileSync(join(frames, 'take.json'), 'utf8')); } catch { /* the run wrote no summary */ }
    const kept = existsSync(frames) ? readdirSync(frames).filter((n) => /^f\d+\.jpg$/.test(n)).length : 0;
    const errors = (res.out.match(new RegExp(SCRIPT_ERROR.source, 'g')) ?? []).length;
    if (!kept || errors) {
      const why = errors ? `${errors} script error line(s): ${res.out.split(/\r?\n/).find((x) => SCRIPT_ERROR.test(x))?.trim().slice(0, 160)}`
        : `no frame was kept (${describe(res)}${info ? `; the run drew ${info.run_frames} frame(s)` : ''}): the scene ended before ${o.unit} ${o.from}, or never reached it within --timeout=${o.timeout}`;
      out(`take: FAIL: ${why}`);
      return 1;
    }
    const t1 = Date.now();
    encode(encodeArgs(frames, file, o.crf));
    const short = kept < o.frames ? ` (asked for ${o.frames}: the scene ended first)` : '';
    out(`take: OK: ${kept} frame(s)${short}, ${info?.unit ?? o.unit} ${info?.first ?? '?'} to ${info?.last ?? '?'}, ${info?.width ?? '?'}x${info?.height ?? '?'}, in ${secs(Date.now() - t0)} s `
      + `(pre-roll ${info ? secs(info.preroll_ms) : '?'} s, the run ${secs(res.durationMs)} s, encode ${secs(Date.now() - t1)} s); ${file} ${(statSync(file).size / 1048576).toFixed(1)} MB`);
    return 0;
  } catch (e) {
    out(`take: FAIL: ${String(e.stderr ?? e.message).trim().split('\n').pop().slice(0, 200)}`);
    return 1;
  } finally {
    if (!o['keep-frames']) rmSync(frames, { recursive: true, force: true });
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
