#!/usr/bin/env node
// PF-11: the memory soak. Runs the street or survival for N waves (default 20) with the seeded bot,
// editor binary, windowed on the secondary screen, --fixed-fps 60, FightFrames on, and reads per wave
// (the first frame at or after each "wave <n> tick <t>" line of the log): texture, video and static
// MB, nodes and objects, StreetStrips entries so far, cold strip decodes in that wave.
// Counts and memory, not timings: any machine state.
//   node tools/perf/soak.mjs [--scene=street|survival] [--waves=20] [--device=<row>] [--out=<dir>] [--dry-run] [-- <extra flags>]
// Bar (PF-11): objects and nodes at the last wave within 5 % of wave 2, else the leak is named.
// Writes <out>/soak-<scene>.json (gtai.perf-soak/1). Exit 0 inside the bar, 1 outside, 2 usage/no log.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { runGodot } from '../lib/godot.mjs';

export const GROWTH_MAX = 0.05;
const BASE = {
  street: ['res://dev/gauntlet/gauntlet.tscn', '--seed=7', '--bot=average', '--pick=greedy', '--controls=wheel', '--pick-view'],
  survival: ['res://dev/survival/survival.tscn', '--seed=1', '--bot=average', '--pick-view'],
};

export function parseArgs(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const o = { scene: 'street', waves: 20, device: '', out: '', dryRun: false, extra: dash >= 0 ? argv.slice(dash + 1) : [] };
  for (const a of own) {
    const [k, ...rest] = a.replace(/^--/, '').split('=');
    const v = rest.join('=');
    if (k === 'scene' || k === 'device' || k === 'out') o[k] = v;
    else if (k === 'waves') o.waves = Number(v);
    else if (k === 'dry-run') o.dryRun = true;
    else throw new Error(`soak: unknown argument ${a}`);
  }
  if (!BASE[o.scene]) throw new Error(`soak: unknown scene ${o.scene} (${Object.keys(BASE)})`);
  if (!(o.waves >= 2)) throw new Error('soak: --waves must be 2 or more');
  return o;
}

/** {wave: first tick} from the gauntlet's "wave <n> tick <t>" log lines. */
export function waveTicks(log) {
  const out = {};
  for (const m of String(log).matchAll(/wave (\d+) tick (\d+)/g)) {
    const w = Number(m[1]);
    if (out[w] === undefined) out[w] = Number(m[2]);
  }
  return out;
}

/** One row per wave from the frame log and the wave ticks. */
export function perWave(doc, ticks) {
  const t = doc.tick ?? [];
  const misses = doc.strips?.misses ?? [];
  const waves = Object.keys(ticks).map(Number).sort((a, b) => a - b);
  return waves.map((w, k) => {
    const i = t.findIndex((x) => x >= ticks[w]);
    const at = (s) => (i >= 0 && doc[s] ? doc[s][i] : null);
    const end = k + 1 < waves.length ? ticks[waves[k + 1]] : Infinity;
    return {
      wave: w, tick: ticks[w], tex_mb: round(at('tex_mb')), video_mb: round(at('video_mb')), static_mb: round(at('static_mb')),
      nodes: at('nodes'), objects: at('objects'), cold: misses.filter((m) => m.kind === 'cold' && m.tick >= ticks[w] && m.tick < end).length,
    };
  });
}

const round = (v) => (v === null || v === undefined ? null : Math.round(v * 10) / 10);

/** The PF-11 bar: objects and nodes at the last wave against wave 2. */
export function growth(rows) {
  const w2 = rows.find((r) => r.wave === 2);
  const last = rows[rows.length - 1];
  if (!w2 || !last || last === w2) return { ok: false, why: 'fewer than 3 waves logged' };
  const g = (k) => (w2[k] ? (last[k] - w2[k]) / w2[k] : NaN);
  const nodes = g('nodes');
  const objects = g('objects');
  const ok = nodes <= GROWTH_MAX && objects <= GROWTH_MAX;
  return { ok, nodes: +nodes.toFixed(4), objects: +objects.toFixed(4), from: w2.wave, to: last.wave,
    why: ok ? `nodes ${pct(nodes)}, objects ${pct(objects)} wave 2 -> ${last.wave}` : `growth over 5 %: nodes ${pct(nodes)}, objects ${pct(objects)}` };
}

const pct = (v) => `${(v * 100).toFixed(1)} %`;

async function main(argv) {
  let o;
  try { o = parseArgs(argv); } catch (e) { console.error(e.message); return 2; }
  const out = resolve(ROOT, o.out || join('build', 'perf', 'soak'));
  const frames = join(out, `soak-${o.scene}.frames.json`).replace(/\\/g, '/');
  const [path, ...user] = BASE[o.scene];
  const args = ['--position', '0,1440', '--resolution', '1280x800', '--fixed-fps', '60', path, '--', ...user,
    `--waves=${o.waves}`, `--frames=${frames}`, ...(o.device ? [`--device=${o.device}`] : []), ...o.extra];
  console.log(`soak: godot ${args.join(' ')}`);
  if (o.dryRun) return 0;
  mkdirSync(out, { recursive: true });
  const r = await runGodot(args, { headless: false, name: 'perf-soak', timeoutMs: 90 * 60000 });
  writeFileSync(join(out, `soak-${o.scene}.log`), r.out ?? '');
  if (!existsSync(frames)) { console.error(`soak: no frame log (exit ${r.status})`); return 2; }
  const doc = JSON.parse(readFileSync(frames, 'utf8'));
  const rows = perWave(doc, waveTicks(r.out ?? ''));
  const g = growth(rows);
  writeFileSync(join(out, `soak-${o.scene}.json`), JSON.stringify({ schema: 'gtai.perf-soak/1', scene: o.scene, waves: o.waves, device: o.device || 'desktop',
    strips_entries_end: doc.strips?.entries, rows, growth: g }, null, 1));
  console.log('wave  tick   tex MB  video MB  static MB  nodes  objects  cold');
  for (const w of rows) console.log(`${String(w.wave).padStart(4)} ${String(w.tick).padStart(6)} ${String(w.tex_mb).padStart(8)} ${String(w.video_mb).padStart(9)} ${String(w.static_mb).padStart(10)} ${String(w.nodes).padStart(6)} ${String(w.objects).padStart(8)} ${String(w.cold).padStart(5)}`);
  console.log(`soak: ${g.ok ? 'PASS' : 'FAIL'} ${g.why}`);
  return g.ok ? 0 : 1;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
