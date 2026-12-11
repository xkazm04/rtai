#!/usr/bin/env node
// n37 torque: one filmed take of a boss fight (the dev arena under project/dev/n37_torque/torque_take.tscn):
// windowed on the secondary screen, fixed 60 Hz, a probe row per tick (gtai.boss-take/1), stills at the
// ticks asked, an mp4 when --movie (the raw avi is deleted after the encode), then the grounding numbers.
//   node tools/bosses/take.mjs --boss=torque --out=<dir> [--bot=humanduel|duel|orbit|hug|kite] [--seed=1]
//     [--ticks=1200] [--ppm=32] [--view=combo|top] [--follow=boss|mid] [--stills=300,400-410] [--movie] [--res=1280x800]
//     [--timeout=<s>] [-- extra arena flags]
// The duel flags (--boss-brain=on --duel-kit=on --stance=on) are always passed; an extra flag wins.
import { existsSync, mkdirSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot } from '../lib/godot.mjs';
import { ground, readTake } from './ground.mjs';
import { BOTS } from './numbers.mjs';

const SCENE = 'res://dev/n37_torque/torque_take.tscn';
const DUEL = ['--boss-brain=on', '--duel-kit=on', '--stance=on'];

export function parseArgs(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const one = (k, d) => { const a = own.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const o = { boss: one('boss', ''), out: one('out', ''), bot: one('bot', 'humanduel'), seed: one('seed', '1'), ticks: Number(one('ticks', '1200')),
    ppm: one('ppm', '32'), view: one('view', 'combo'), follow: one('follow', ''), stills: one('stills', ''), res: one('res', '1280x800'), movie: own.includes('--movie'),
    timeoutMs: Number(one('timeout', '900')) * 1000, extra: dash >= 0 ? argv.slice(dash + 1) : [] };
  if (!/^[a-z][a-z0-9_]*$/.test(o.boss)) throw new Error('take: --boss=<id> is required');
  if (!o.out) throw new Error('take: --out=<dir> is required');
  if (!(o.bot in BOTS)) throw new Error(`take: unknown bot ${o.bot}`);
  if (!Number.isInteger(o.ticks) || o.ticks < 1) throw new Error('take: --ticks must be a whole number');
  o.out = resolve(o.out);
  return o;
}

export function godotArgs(o) {
  const movie = o.movie ? ['--write-movie', join(o.out, 'take.avi')] : [];
  return ['--rendering-driver', 'd3d12', '--position', '0,1440', '--resolution', o.res, '--fixed-fps', '60', ...movie,
    '--quit-after', String(o.ticks), SCENE, '--', '--rigs', '--clean', '--silent', `--view=${o.view}`, `--ppm=${o.ppm}`,
    `--boss=${o.boss}`, '--bot=boss', `--seed=${o.seed}`, ...BOTS[o.bot], ...(o.follow ? [] : ['--boss-cam']), ...DUEL, ...o.extra];
}

function encode(dir) {
  const avi = join(dir, 'take.avi');
  if (!existsSync(avi)) return null;
  const mp4 = join(dir, 'take.mp4');
  const r = spawnSync('ffmpeg', ['-y', '-loglevel', 'error', '-i', avi, '-an', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '20', mp4], { windowsHide: true });
  rmSync(avi, { force: true });
  for (const f of readdirSync(dir)) if (/^take.*\.wav$/.test(f)) rmSync(join(dir, f), { force: true });
  return r.status === 0 ? mp4 : null;
}

async function main(argv) {
  const o = parseArgs(argv);
  mkdirSync(o.out, { recursive: true });
  for (const f of readdirSync(o.out)) if (/^(t\d+\.png|probe\.json|take\.(avi|mp4|wav))$/.test(f)) rmSync(join(o.out, f), { force: true });
  const args = godotArgs(o);
  const env = { ...process.env, GTAI_TAKE_OUT: o.out, GTAI_TAKE_STILLS: o.stills, GTAI_TAKE_FOLLOW: o.follow };
  const res = await runGodot(args, { headless: false, timeoutMs: o.timeoutMs, name: `take-${o.boss}`, env });
  writeFileSync(join(o.out, 'take.log'), `# ${args.join(' ')}\n# ${describe(res)}\n${res.out}`);
  const mp4 = o.movie ? encode(o.out) : null;
  const errors = (res.out.match(/SCRIPT ERROR/g) || []).length;
  let g = null;
  try { g = ground(readTake(o.out)); } catch (e) { console.error(String(e.message)); }
  if (g) writeFileSync(join(o.out, 'ground.json'), `${JSON.stringify(g, null, 1)}\n`);
  console.log(`take: ${describe(res)}, script errors ${errors}${mp4 ? `, ${mp4}` : ''}`);
  if (g) console.log(`take: moving ${g.moving}/${g.ticks} ticks, no stepping pose ${(g.no_step_share * 100).toFixed(1)} %, sole slide ${g.slide_k}, ${g.m_per_cycle} m per walk cycle, own poses ${g.posed}`);
  return res.status === 0 && !res.timedOut && errors === 0 && g ? 0 : 1;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  main(process.argv.slice(2)).then((code) => process.exit(code), (e) => { console.error(String(e.message ?? e)); process.exit(2); });
}
