#!/usr/bin/env node
// n35 armedrun: before | after take of Rivet running a circle and tapping fire (scripted input,
// res://dev/armedrun_n35/armed_run_take.tscn), both arms at the same seed and ticks, Movie Maker
// 1080p60, then a side-by-side crop around Rivet (the camera follows him) and the census lines.
//   node tools/armedrun_n35/take.mjs --gun=pistol [--ppm=32] [--frames=1500] [--from=300]
//     [--crop=720x720] [--aim=out] [--walk] [--tap=12] [--boss-pitch] [--out=<dir>] [--census-only]
// --census-only runs both arms without a movie (window still needed) and prints the census.
import { mkdirSync, mkdtempSync, renameSync, rmdirSync, unlinkSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { stageProject } from '../fight_n33/stage_project.mjs';

export const SCENE = 'res://dev/armedrun_n35/armed_run_take.tscn';

export function parseArgs(argv) {
  const get = (k, d) => argv.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? d;
  return {
    gun: get('gun', 'pistol'), ppm: get('ppm', '32'), frames: Number(get('frames', '1500')),
    from: Number(get('from', '300')), crop: get('crop', '720x720'), aim: get('aim', ''),
    walk: argv.includes('--walk'), tap: get('tap', '12'), seed: get('seed', '1'),
    bossPitch: argv.includes('--boss-pitch'),
    out: resolve(get('out', 'build/armedrun/takes')), censusOnly: argv.includes('--census-only'),
  };
}

export function godotArgs(o, arm, movie) {
  const a = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440',
    '--resolution', '1920x1080', '--fixed-fps', '60', '--audio-driver', 'Dummy', '--quit-after', String(o.frames)];
  if (movie) a.push('--write-movie', movie);
  return [...a, SCENE, '--', `--seed=${o.seed}`, '--bot=average', '--pick-view', `--armed-run=${arm}`];
}

export function stackArgs(o, before, after, mp4) {
  const [w, h] = o.crop.split('x').map(Number);
  const crop = `crop=${w}:${h}:(iw-${w})/2:(ih-${h})/2`;
  return ['-hide_banner', '-loglevel', 'error', '-y', '-ss', (o.from / 60).toFixed(3), '-i', before,
    '-ss', (o.from / 60).toFixed(3), '-i', after, '-filter_complex',
    `[0:v]${crop}[a];[1:v]${crop}[b];[a][b]hstack=inputs=2:shortest=1[v]`, '-map', '[v]', '-r', '60',
    '-c:v', 'libx264', '-crf', '16', '-pix_fmt', 'yuv420p', mp4];
}

function verifyRaw(movie, frames) {
  const raw = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0',
    '-show_entries', 'stream=width,height,avg_frame_rate,nb_frames', '-of', 'json', movie], { encoding: 'utf8' });
  const s = JSON.parse(raw).streams[0];
  if (s?.width !== 1920 || s.height !== 1080 || s.avg_frame_rate !== '60/1' || Number(s.nb_frames) !== frames) {
    throw new Error(`expected ${frames} frames at 1920x1080/60 in ${movie}, got ${raw.trim()}`);
  }
}

async function main() {
  const { ROOT } = await import('../lib/repo.mjs');
  const { ensureImport, runGodot, SCRIPT_ERROR } = await import('../lib/godot.mjs');
  const o = parseArgs(process.argv.slice(2));
  mkdirSync(o.out, { recursive: true });
  process.env.GTAI_TAKE_GUN = o.gun;
  process.env.GTAI_TAKE_PPM = o.ppm;
  process.env.GTAI_ARMED_TAP = o.tap;
  process.env.GTAI_ARMED_AIM = o.aim;
  process.env.GTAI_ARMED_WALK = o.walk ? '1' : '0';
  process.env.GTAI_ARMED_BOSS_PITCH = o.bossPitch ? '1' : '0';
  const tag = `${o.gun}_${o.ppm}ppm${o.bossPitch ? '_p55' : ''}${o.aim ? `_aim-${o.aim}` : ''}${o.walk ? '_walk' : ''}`;
  // Movie Maker reads project.godot before the take's window resize. Import in the real project
  // first so a fresh worktree's staged project also mounts its generated .godot directory.
  const imported = await ensureImport();
  if (imported.imported && imported.status !== 0) throw new Error('armed-run take import failed');
  const stage = stageProject(ROOT, join(ROOT, 'build', 'armedrun', 'stage'));
  const capture = o.censusOnly ? '' : mkdtempSync(join(o.out, `.${tag}-`));
  const movies = {};
  for (const arm of ['off', 'on']) {
    const movie = o.censusOnly ? '' : join(capture, `${arm}.avi`);
    const r = await runGodot(godotArgs(o, arm, movie), { headless: false, cwd: stage, ensure: false,
      timeoutMs: 20 * 60_000, name: 'armedrun-take', stopOn: SCRIPT_ERROR });
    const census = r.out.split(/\r?\n/).find((l) => l.includes('census: armedrun'));
    if (r.status !== 0 || SCRIPT_ERROR.test(r.out) || !census) {
      throw new Error(`take ${arm} failed (status ${r.status})\n${r.out}`);
    }
    if (movie) verifyRaw(movie, o.frames);
    console.log(`${tag} armed-run=${arm}: ${census.trim()}`);
    movies[arm] = movie;
  }
  if (o.censusOnly) return;
  const mp4 = join(o.out, `${tag}_off_left_on_right.mp4`);
  const encoded = join(capture, 'pair.mp4');
  execFileSync('ffmpeg', stackArgs(o, movies.off, movies.on, encoded), { stdio: 'inherit' });
  const count = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0',
    '-show_entries', 'stream=nb_frames', '-of', 'csv=p=0', encoded], { encoding: 'utf8' });
  if (Number(count.trim()) !== o.frames - o.from) throw new Error(`short take: ${count.trim()} frames in ${capture}`);
  renameSync(encoded, mp4);
  for (const raw of Object.values(movies)) unlinkSync(raw);
  rmdirSync(capture);
  console.log(`both raws verified: ${o.frames} frames at 1920x1080/60 per arm`);
  console.log(`take: ${mp4}`);
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) await main();
