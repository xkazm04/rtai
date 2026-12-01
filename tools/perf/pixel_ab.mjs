#!/usr/bin/env node
// Protocol M4 pixel identity for a perf lever (PF-06, PF-12): film the same fixed-fps stretch under
// arm A, A again (the A/A twin) and arm B with Movie Maker as PNG frames (no .avi to clean up), then
// compare frame by frame. A lever is pixel-identical when no frame differs A/B that does not also
// differ A/A (chunk pop-in and worker timing differ run to run; LEDGER F5).
//   node tools/perf/pixel_ab.mjs --scene=city|street|range --a=<flags> --b=<flags> [--frames=1200]
//        [--res=1280x720] [--out=<dir>] [--keep] [--dry-run]
// Flags are space separated user flags, e.g. --a="--warm-kills=off" --b="--warm-kills=on".
// Editor binary, windowed on the secondary screen. Refuses to start with less than 20 GB free on the
// output drive; deletes the frames after comparing unless --keep. Writes <out>/pixel_ab.json.
// Exit 0 identical, 1 A/B-only frames, 2 usage or a failed run.
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, statfsSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { runGodot } from '../lib/godot.mjs';
import { diffImages, readPng } from '../film/png.mjs';
import { SCENES } from './check.mjs';

export const MIN_FREE_GB = 20;

export function parseArgs(argv) {
  const o = { scene: 'city', a: '', b: '', frames: 1200, res: '1280x720', out: '', keep: false, dryRun: false };
  for (const arg of argv) {
    const [k, ...rest] = arg.replace(/^--/, '').split('=');
    const v = rest.join('=');
    if (k === 'scene' || k === 'a' || k === 'b' || k === 'res' || k === 'out') o[k] = v;
    else if (k === 'frames') o.frames = Number(v);
    else if (k === 'keep') o.keep = true;
    else if (k === 'dry-run') o.dryRun = true;
    else throw new Error(`pixel_ab: unknown argument ${arg}`);
  }
  if (!SCENES[o.scene]) throw new Error(`pixel_ab: unknown scene ${o.scene} (${Object.keys(SCENES)})`);
  if (o.a === o.b) throw new Error('pixel_ab: --a and --b are the same arm');
  if (!(o.frames > 0)) throw new Error('pixel_ab: --frames must be > 0');
  return o;
}

/** The verdict from per-frame difference sets: frames that differ A/B but not A/A. */
export function verdict(aaDiff, abDiff) {
  const noise = new Set(aaDiff);
  const only = abDiff.filter((f) => !noise.has(f));
  return { identical: only.length === 0, abOnly: only, aaFrames: aaDiff.length, abFrames: abDiff.length };
}

/** Frame indexes whose PNGs differ (bytes first; a byte difference is confirmed by pixels, tolerance 0). */
export function differing(dirA, dirB, read = readFileSync, decode = readPng) {
  const out = [];
  const names = readdirSync(dirA).filter((n) => n.endsWith('.png')).sort();
  names.forEach((n, i) => {
    const fb = join(dirB, n);
    if (!existsSync(fb)) { out.push(i); return; }
    if (read(join(dirA, n)).equals(read(fb))) return;
    if (diffImages(decode(join(dirA, n)), decode(fb), 0).changed > 0) out.push(i);
  });
  return out;
}

async function film(o, arm, flags, dir) {
  mkdirSync(dir, { recursive: true });
  const [path, ...user] = SCENES[o.scene];
  const args = ['--position', '0,1440', '--resolution', o.res, '--write-movie', join(dir, 'f.png').replace(/\\/g, '/'),
    '--fixed-fps', '60', '--quit-after', String(o.frames), path, '--', ...user.filter((u) => !u.startsWith('--frames-ticks')),
    ...flags.split(' ').filter(Boolean)];
  if (o.dryRun) { console.log(`pixel_ab: ${arm}: godot ${args.join(' ')}`); return true; }
  const r = await runGodot(args, { headless: false, name: 'perf-pixel-ab', timeoutMs: 30 * 60000 });
  const n = existsSync(dir) ? readdirSync(dir).filter((f) => f.endsWith('.png')).length : 0;
  console.log(`pixel_ab: ${arm}: exit ${r.status}, ${n} frames`);
  return n > 0;
}

async function main(argv) {
  let o;
  try { o = parseArgs(argv); } catch (e) { console.error(e.message); return 2; }
  const out = resolve(ROOT, o.out || join('build', 'perf', 'pixel-ab', new Date().toISOString().replace(/[:.]/g, '-')));
  if (!o.dryRun) {
    mkdirSync(out, { recursive: true });
    const free = statfsSync(out).bavail * statfsSync(out).bsize / 2 ** 30;
    if (free < MIN_FREE_GB) { console.error(`pixel_ab: ${free.toFixed(1)} GB free, need ${MIN_FREE_GB}`); return 2; }
  }
  const arms = [['a', o.a], ['a~aa', o.a], ['b', o.b]];
  for (const [arm, flags] of arms) if (!(await film(o, arm, flags, join(out, arm)))) { console.error(`pixel_ab: ${arm} wrote no frames`); return 2; }
  if (o.dryRun) return 0;
  const v = verdict(differing(join(out, 'a'), join(out, 'a~aa')), differing(join(out, 'a'), join(out, 'b')));
  const doc = { schema: 'gtai.pixel-ab/1', scene: o.scene, a: o.a, b: o.b, frames: o.frames, res: o.res, ...v };
  writeFileSync(join(out, 'pixel_ab.json'), JSON.stringify(doc, null, 1));
  console.log(`pixel_ab: ${v.identical ? 'IDENTICAL' : 'DIFFERS'}: A/A ${v.aaFrames} frames differ, A/B ${v.abFrames}, A/B only ${v.abOnly.length}${v.abOnly.length ? ` (first ${v.abOnly.slice(0, 10).join(', ')})` : ''}`);
  if (!o.keep) for (const [arm] of arms) rmSync(join(out, arm), { recursive: true, force: true });
  return v.identical ? 0 : 1;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
