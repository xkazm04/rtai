#!/usr/bin/env node
// n39 bossart: one contact sheet of a filmed boss take (tools/bosses/take.mjs --movie), a row per blow:
// the wind-up at tick 9, the last wind-up tick (the lock), the middle of the strike, the middle of the
// recovery, cropped round the boss camera's centre. Also rows for the idle stand and the DOWN state.
//   node tools/bossart/strip.mjs <take dir> --out=<sheet.png> [--crop=440x400] [--at=640,420] [--nth=1]
//   node tools/bossart/strip.mjs <take dir> --clip=<attack> --out=<clip.mp4> [--nth=1] [--pad=30]
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const STATES = ['idle', 'windup', 'active', 'recover', 'transition', 'defeated', 'down', 'check'];

/** Runs of equal (attack, state) in a gtai.boss-take/1 probe. */
export function segments(rows) {
  const out = [];
  let prev = null;
  for (const r of rows) {
    const key = `${r.attack}:${r.state}`;
    if (key !== prev) out.push({ attack: r.attack, state: STATES[r.state] ?? String(r.state), tick: r.tick, frame: r.frame, n: 0 });
    out[out.length - 1].n += 1;
    prev = key;
  }
  return out;
}

/** The nth whole blow of each attack: { attack, windup, active, recover } segments. */
export function blows(segs, nth = 1) {
  const seen = new Map();
  const out = [];
  for (let i = 0; i < segs.length; i += 1) {
    const s = segs[i];
    if (s.state !== 'windup') continue;
    const count = (seen.get(s.attack) ?? 0) + 1;
    seen.set(s.attack, count);
    if (count !== nth) continue;
    const next = (st) => segs.slice(i + 1, i + 3).find((x) => x.attack === s.attack && x.state === st) ?? null;
    out.push({ attack: s.attack, windup: s, active: next('active'), recover: next('recover') });
  }
  return out;
}

/** The movie frames a blow's four cells come from. */
export function cells(blow) {
  const w = blow.windup;
  const mid = (s) => (s ? s.frame + Math.floor(s.n / 2) : null);
  return [w.frame + Math.min(9, w.n - 1), w.frame + w.n - 1, mid(blow.active), mid(blow.recover)];
}

function ff(args) {
  const r = spawnSync('ffmpeg', ['-y', '-loglevel', 'error', ...args], { windowsHide: true, encoding: 'utf8' });
  if (r.status !== 0) throw new Error(`ffmpeg: ${r.stderr}`);
}

function sheet(dir, o) {
  const rows = JSON.parse(readFileSync(join(dir, 'probe.json'), 'utf8')).rows;
  const segs = segments(rows);
  const list = blows(segs, o.nth).sort((a, b) => a.attack.localeCompare(b.attack));
  const extra = ['idle', 'down'].map((st) => segs.find((s) => s.state === st && s.n >= 20)).filter(Boolean);
  const grid = list.map((b) => ({ label: b.attack, frames: cells(b) }));
  for (const s of extra) grid.push({ label: s.state, frames: [s.frame + 5, s.frame + Math.floor(s.n / 2), s.frame + s.n - 2, null] });
  const [cw, ch] = o.crop.split('x').map(Number);
  const [cx, cy] = o.at.split(',').map(Number);
  const tmp = mkdtempSync(join(tmpdir(), 'gtai-strip-'));
  try {
    const want = [...new Set(grid.flatMap((g) => g.frames).filter((f) => f != null))].sort((a, b) => a - b);
    const sel = want.map((f) => `eq(n\\,${f})`).join('+');
    ff(['-i', join(dir, 'take.mp4'), '-vf', `select='${sel}',crop=${cw}:${ch}:${cx - cw / 2}:${cy - ch / 2}`, '-vsync', '0', join(tmp, 'c%03d.png')]);
    const file = (f) => join(tmp, `c${String(want.indexOf(f) + 1).padStart(3, '0')}.png`);
    const inputs = [];
    for (const g of grid) for (const f of g.frames) inputs.push(f == null || !existsSync(file(f)) ? file(want[0]) : file(f));
    const args = inputs.flatMap((p) => ['-i', p]);
    ff([...args, '-filter_complex', `xstack=grid=4x${grid.length}:fill=black`, '-frames:v', '1', o.out]);
  } finally { rmSync(tmp, { recursive: true, force: true }); }
  return grid.map((g) => `${g.label}: ${g.frames.join(' ')}`);
}

function clip(dir, o) {
  const rows = JSON.parse(readFileSync(join(dir, 'probe.json'), 'utf8')).rows;
  const b = blows(segments(rows), o.nth).find((x) => x.attack === o.clip);
  if (!b) throw new Error(`strip: no blow ${o.clip} #${o.nth} in ${dir}`);
  const last = b.recover ?? b.active ?? b.windup;
  const from = Math.max(b.windup.frame - o.pad, 0);
  const to = last.frame + last.n + o.pad;
  const [cw, ch] = o.crop.split('x').map(Number);
  const [cx, cy] = o.at.split(',').map(Number);
  ff(['-i', join(dir, 'take.mp4'), '-vf', `trim=start_frame=${from}:end_frame=${to},setpts=PTS-STARTPTS,crop=${cw}:${ch}:${cx - cw / 2}:${cy - ch / 2}`, '-an', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '20', o.out]);
  return [`${o.clip}: frames ${from}-${to}`];
}

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const dir = argv.find((a) => !a.startsWith('--'));
  if (!dir) throw new Error('strip: <take dir> is required');
  const out = one('out', '');
  if (!out) throw new Error('strip: --out=<file> is required');
  return { dir: resolve(dir), out: resolve(out), crop: one('crop', '440x400'), at: one('at', '640,420'), nth: Number(one('nth', '1')), clip: one('clip', ''), pad: Number(one('pad', '30')) };
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try {
    const o = parseArgs(process.argv.slice(2));
    for (const line of o.clip ? clip(o.dir, o) : sheet(o.dir, o)) console.log(line);
  } catch (e) { console.error(String(e.message ?? e)); process.exit(2); }
}
