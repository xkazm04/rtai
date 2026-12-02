#!/usr/bin/env node
// PF-05: the per-lane perf counters check. Counts do not depend on machine load, so any lane can run
// it on a busy machine: draw calls, nodes, objects, orphans, texture MB, pipeline compiles after the
// first second, cold and late strip decodes (StreetStrips). Wall-clock time is never judged here.
//   node tools/perf/check.mjs [--scenes=city,street,range] [--update] [--accept-regression="<why>"] [--json]
// Runs each scene once (editor binary, windowed on the secondary screen, 1280x800, --fixed-fps 60,
// --disable-vsync) with FightFrames, then compares with tools/perf/baseline.json (gtai.perf-baseline/1).
// A regression is: draw calls p50/p99/max +8 % or +30 (whichever is larger); nodes max/end +20;
// objects at the end +2 % or +50 (two runs gave identical node and object counts);
// texture MB end +32; any rise of pipelines or texture uploads after warm-up, cold decodes, orphans at
// the end; late warms +2.
// --update only tightens (a lower count replaces the baseline's); a rise needs --accept-regression,
// which writes the new count with {lane, reason, date} beside it for the director's merge review.
// Exit 0 PASS, 1 FAIL (one line per scene names the metric), 2 usage or a run that wrote no log.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { branchOf } from '../lib/run_ledger.mjs';

export const BASELINE = join(ROOT, 'tools', 'perf', 'baseline.json');
const ENGINE = ['--position', '0,1440', '--resolution', '1280x800', '--fixed-fps', '60', '--disable-vsync'];
export const SCENES = {
  city: ['res://dev/arena/arena.tscn', '--bot=reel', '--reel=pit', '--arena=city', '--riot', '--rigs',
    '--loadout=pistol,plasma_rifle,rocket_launcher,molotov', '--ppm=32', '--clean', '--view=combo', '--frames-ticks=2100'],
  street: ['res://dev/gauntlet/gauntlet.tscn', '--seed=7', '--bot=average', '--pick=greedy', '--controls=wheel', '--pick-view', '--waves=3'],
  range: ['res://dev/range/range.tscn', '--demo', '--frames-ticks=1800'],
  survival: ['res://dev/survival/survival.tscn', '--seed=1', '--bot=average', '--waves=3', '--pick-view', '--frames-ticks=5400'],
};
/** metric -> how a rise is judged: [kind, relative, absolute]. */
export const TOLERANCE = {
  draws_p50: ['grow', 0.08, 30], draws_p99: ['grow', 0.08, 30], draws_max: ['grow', 0.08, 30],
  nodes_max: ['grow', 0, 20], nodes_end: ['grow', 0, 20], objects_end: ['grow', 0.02, 50], // identical run to run: a 20-node leak trips it
  tex_mb_end: ['grow', 0, 32], pipelines_after_warm: ['any'], cold: ['any'], uploads_after_warm: ['grow', 0, 2], late: ['grow', 0, 2], orphans_end: ['any'], // late warms race a worker: +2
};

const pct = (a, q) => {
  const s = [...a].sort((x, y) => x - y);
  return s.length ? s[Math.min(s.length - 1, Math.floor(s.length * q))] : 0;
};

/** The counts of one FightFrames log (gtai.fight-frames/1). */
export function countsOf(doc) {
  // Warm-up = the first second of SIM time (60 ticks), not of wall time: a busy machine stretches
  // wall time, and a compile near the edge would move in and out of the count (run 2, range: 5 -> 6).
  const ticks = doc.tick ?? [];
  let settle = ticks.findIndex((t) => t - ticks[0] >= 60);
  if (settle < 0) settle = ticks.length;
  const draws = (doc.draw_calls ?? []).slice(settle);
  const pipes = (doc.pipelines ?? []).slice(settle).reduce((s, v) => s + v, 0);
  const c = doc.counts ?? {};
  return {
    draws_p50: pct(draws, 0.5), draws_p99: pct(draws, 0.99), draws_max: draws.length ? Math.max(...draws) : 0,
    nodes_max: c.nodes_max ?? null, nodes_end: c.nodes_end ?? null, objects_end: c.objects_end ?? null, orphans_end: c.orphans_end ?? null,
    tex_mb_end: Math.round((doc.tex_mb_end ?? 0) * 10) / 10, pipelines_after_warm: pipes,
    uploads_after_warm: c.uploads_after_warm ?? null, cold: doc.strips?.cold ?? null, late: doc.strips?.late ?? null,
  };
}

/** [{metric, base, now, why}] for every metric of `now` that regressed against `base`. */
export function regressions(base, now) {
  const out = [];
  for (const [m, [kind, rel, abs]] of Object.entries(TOLERANCE)) {
    const b = base?.[m];
    const v = now[m];
    if (b === undefined || b === null || v === null || v === undefined) continue;
    const limit = kind === 'any' ? b : b + Math.max(b * rel, abs);
    if (v > limit) out.push({ metric: m, base: b, now: v, why: kind === 'any' ? 'any rise' : `over ${limit.toFixed(1)}` });
  }
  return out;
}

/** The baseline after a run: lower counts tighten; a rise is written only when accepted. */
export function nextBaseline(baseline, scene, now, { accept = '', lane = '', date = '' } = {}) {
  const old = baseline.scenes?.[scene] ?? {};
  const merged = { ...old };
  for (const m of Object.keys(TOLERANCE)) {
    const v = now[m];
    if (v === null || v === undefined) continue;
    if (old[m] === undefined || old[m] === null || v < old[m] || (accept && v > old[m])) merged[m] = v;
  }
  const scenes = { ...(baseline.scenes ?? {}), [scene]: merged };
  const accepted = [...(baseline.accepted ?? [])];
  if (accept) accepted.push({ date, lane, reason: accept, scene });
  return { schema: 'gtai.perf-baseline/1', ...baseline, scenes, accepted };
}

export function parseArgs(argv) {
  const o = { scenes: ['city', 'street', 'range'], update: false, accept: '', json: false };
  for (const a of argv) {
    const [k, ...rest] = a.replace(/^--/, '').split('=');
    const v = rest.join('=');
    if (k === 'scenes') o.scenes = v.split(',');
    else if (k === 'update') o.update = true;
    else if (k === 'accept-regression') o.accept = v;
    else if (k === 'json') o.json = true;
    else throw new Error(`check: unknown argument ${a}`);
  }
  for (const s of o.scenes) if (!SCENES[s]) throw new Error(`check: unknown scene ${s} (${Object.keys(SCENES)})`);
  if (o.accept && !o.accept.trim()) throw new Error('check: --accept-regression needs a reason');
  return o;
}

async function runScene(scene, dir) {
  const file = join(dir, `${scene}.json`).replace(/\\/g, '/');
  const [path, ...user] = SCENES[scene];
  const r = await runGodot([...ENGINE, path, '--', ...user, `--frames=${file}`], { headless: false, name: 'check-counters', timeoutMs: 15 * 60000 });
  writeFileSync(join(dir, `${scene}.log`), r.out ?? '');
  if (!existsSync(file)) return { error: `${scene}: no frame log (exit ${r.status})` };
  const errors = ((r.out ?? '').match(new RegExp(SCRIPT_ERROR.source, 'g')) ?? []).length;
  return { counts: countsOf(JSON.parse(readFileSync(file, 'utf8'))), errors, exit: r.status };
}

async function main(argv) {
  let o;
  try { o = parseArgs(argv); } catch (e) { console.error(e.message); return 2; }
  const dir = join(ROOT, 'build', 'perf', 'check', new Date().toISOString().replace(/[:.]/g, '-'));
  mkdirSync(dir, { recursive: true });
  let baseline = existsSync(BASELINE) ? JSON.parse(readFileSync(BASELINE, 'utf8')) : { schema: 'gtai.perf-baseline/1', scenes: {}, accepted: [] };
  let failed = 0;
  const results = {};
  for (const scene of o.scenes) {
    const r = await runScene(scene, dir);
    if (r.error) { console.log(`FAIL ${scene}: ${r.error}`); failed += 1; continue; }
    const regs = regressions(baseline.scenes?.[scene], r.counts);
    results[scene] = { ...r, regressions: regs };
    const ok = !regs.length && !r.errors;
    if (!ok && !o.accept) failed += 1;
    const what = regs.map((x) => `${x.metric} ${x.base} -> ${x.now} (${x.why})`).join('; ');
    console.log(`${ok ? 'PASS' : o.accept ? 'ACCEPTED' : 'FAIL'} ${scene}: ${r.errors ? `${r.errors} SCRIPT ERROR; ` : ''}${what || 'no count rose'}`
      + ` [draws p50 ${r.counts.draws_p50}, nodes max ${r.counts.nodes_max}, tex ${r.counts.tex_mb_end} MB, cold ${r.counts.cold}, pipelines ${r.counts.pipelines_after_warm}]`);
    if (o.update || o.accept) baseline = nextBaseline(baseline, scene, r.counts, { accept: o.accept, lane: branchOf(ROOT), date: new Date().toISOString().slice(0, 10) });
  }
  if (o.update || o.accept) writeFileSync(BASELINE, `${JSON.stringify(baseline, null, 2)}\n`);
  if (o.json) console.log(JSON.stringify(results, null, 1));
  console.log(`check: ${failed ? 'FAIL' : 'PASS'}; logs ${dir}`);
  return failed ? 1 : 0;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
