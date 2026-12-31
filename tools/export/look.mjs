#!/usr/bin/env node
// Look at a run of the exported release build, or at the same run in the editor's build (n45 release-look).
//   node tools/export/look.mjs --exe=<RTAI-test.exe>|--editor --out=<dir> [--scene=res://...] [--seconds=30] [--keys=2000:2,9000:S:800]
//     [--shots=3000,20000] [--drive=12000-132000] [--crash=<ms>] [--res=1280x720] [--take=<from tick>+<frames>] [--maxfps=<n>] [--headless] [-- <game flags>]
// A release template refuses a scene argument and has no -s script. Both builds do read an override.cfg (beside the
// exe, beside project.godot): it names the scene and look_probe.gd as one more autoload. It is removed afterwards.
// The probe presses keys, holds the stick of a car, saves pictures and writes look.json: when the first frame was
// drawn and the first step of the game was made, and every frame's time. Times count from the first frame.
// --crash fells the engine on purpose, to see what is left of it.
// --take: the scene as a child of dev/frames/take.tscn at a fixed step, so both builds save the same ticks (jpg).
// --maxfps: the engine's own limiter from the start (frame_cap.gd keeps it): how a limit would play, without a new export.
// Prints one verdict line; <out>/run.log is the engine's own text. Exit 0 the run ended well, 1 not, 2 usage.
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { runGodot, runProcess, placed } from '../lib/godot.mjs';
import { godotEstMB, waitForBudget } from '../lib/mem_budget.mjs';
import { register } from '../lib/run_ledger.mjs';
import { ROOT } from '../lib/repo.mjs';

const USAGE = 'usage: node tools/export/look.mjs --exe=<exe>|--editor --out=<dir> [--scene=res://...] [--seconds=30] [--keys=<ms>:<key>[:<held ms>],...] [--shots=<ms>,...] [--drive=<ms>-<ms>] [--crash=<ms>] [--res=1280x720] [--take=<tick>+<frames>] [--maxfps=<n>] [--headless] [-- <game flags>]';
const PROBE = resolve(dirname(fileURLToPath(import.meta.url)), 'look_probe.gd').replaceAll('\\', '/');
const TAKE = 'res://dev/frames/take.tscn';
const NO_PROBE = /Failed to instantiate an autoload/;
const FAULT = /^(SCRIPT ERROR|USER ERROR|ERROR|WARNING|USER WARNING|\[ERROR\]|\[WARN\])/;

/** {o, game} or {error}. */
export function parseArgv(argv) {
  const cut = argv.indexOf('--');
  const o = { seconds: 30, res: '1280x720', keys: [], shots: [], drive: [], scene: '', take: null, editor: false, headless: false };
  for (const a of cut < 0 ? argv : argv.slice(0, cut)) {
    const [, k, v] = /^--([a-z]+)(?:=(.+))?$/.exec(a) ?? [];
    if (['editor', 'headless'].includes(k) && v === undefined) o[k] = true;
    else if (['exe', 'out', 'scene', 'res'].includes(k) && v) o[k] = v;
    else if (['seconds', 'crash', 'maxfps'].includes(k) && Number(v) > 0) o[k] = Number(v);
    else if (k === 'shots' && /^\d+(,\d+)*$/.test(v)) o.shots = v.split(',').map(Number);
    else if (k === 'keys' && /^\d+:\w+(:\d+)?(,\d+:\w+(:\d+)?)*$/.test(v)) o.keys = v.split(',').map((p) => p.split(':')).map(([ms, key, held]) => [Number(ms), key, Number(held ?? 120)]);
    else if (k === 'drive' && /^\d+-\d+$/.test(v)) o.drive = v.split('-').map(Number);
    else if (k === 'take' && /^\d+\+\d+$/.test(v)) o.take = v.split('+').map(Number);
    else return { error: `look: bad argument ${a}` };
  }
  if (!o.out || !!o.exe === o.editor) return { error: 'look: --out and one of --exe, --editor are needed' };
  if (o.take && !o.scene) return { error: 'look: --take needs --scene' };
  return { o, game: cut < 0 ? [] : argv.slice(cut + 1) };
}

/** The override.cfg: the scene for every feature that has a main scene of its own, and the probe. */
export function override(scene, features, probe = PROBE) {
  const keys = scene ? ['run/main_scene', ...features.map((f) => `run/main_scene.${f}`)].map((k) => `${k}="${scene}"`) : [];
  return ['[application]', '', ...keys, '', '[autoload]', '', `LookProbe="*${probe}"`, ''].join('\n');
}

/** The features project.godot names a main scene for. */
export const featuresOf = (text) => [...text.matchAll(/^run\/main_scene\.(\w+)=/gm)].map((m) => m[1]);

const at = (list, q) => (list.length ? list[Math.min(list.length - 1, Math.floor(list.length * q))] : 0);

/** The numbers of a run. `started`: unix ms when the process was started. */
export function summary(info, log, started) {
  const frames = info?.frames_ms ?? [];
  const sorted = [...frames].sort((a, b) => a - b);
  return {
    marks: (info?.marks ?? []).map((m) => ({ what: m.what, s: +((m.unix * 1000 - started) / 1000).toFixed(2) })),
    frames: frames.length, p50: at(sorted, 0.5), p99: at(sorted, 0.99), worst: sorted.at(-1) ?? 0, over25: frames.filter((f) => f > 25).length,
    again: (info?.steps ?? []).filter((n) => n === 0).length, leftOut: (info?.steps ?? []).filter((n) => n > 1).length,
    faults: [...log.split(/\r?\n/).filter((l) => FAULT.test(l)).reduce((m, l) => m.set(l, (m.get(l) ?? 0) + 1), new Map())].map(([l, n]) => `${n} x ${l}`),
  };
}

async function launch(o, args, env) {
  // the launcher waits for room before it starts the editor's build: its first line is taken for the start
  const first = () => { o.started ??= Date.now(); };
  if (o.editor) return runGodot(args, { onLine: first, headless: o.headless, env, name: 'release-look', timeoutMs: (o.seconds + 60) * 1000, stopOn: NO_PROBE });
  await waitForBudget({ estMB: godotEstMB(), label: `release ${args.join(' ')}`.slice(0, 120) });
  const entry = register({ kind: 'release-look', root: ROOT });
  o.started = Date.now();
  try {
    return await runProcess(resolve(o.exe), [...(o.headless ? ['--headless'] : []), ...(o.headless ? args : placed(args, env))], { cwd: dirname(resolve(o.exe)), env, timeoutMs: (o.seconds + 60) * 1000, stopOn: NO_PROBE, onSpawn: (pid) => entry.setChild(pid) });
  } finally { entry.release(); }
}

async function main(argv) {
  const { o, game, error } = parseArgv(argv);
  if (error) { console.error(`${error}\n${USAGE}`); return 2; }
  const out = resolve(o.out);
  mkdirSync(out, { recursive: true });
  const cfg = join(o.editor ? join(ROOT, 'project') : dirname(resolve(o.exe)), 'override.cfg');
  if (existsSync(cfg)) { console.error(`look: ${cfg} is there already: another run, or a leftover; remove it first`); return 2; }
  rmSync(join(out, 'look.json'), { force: true });
  const plan = join(out, 'plan.json');
  writeFileSync(plan, JSON.stringify({ out: out.replaceAll('\\', '/'), ms: o.take ? 1e9 : o.seconds * 1000, keys: o.keys, shots: o.shots, drive: o.drive, ...(o.crash && { crash: o.crash }) }));
  const env = { ...process.env, GTAI_LOOK: plan, ...(o.take && { GTAI_TAKE_SCENE: o.scene, GTAI_TAKE_OUT: out.replaceAll('\\', '/'), GTAI_TAKE_FROM: String(o.take[0]), GTAI_TAKE_COUNT: String(o.take[1]), GTAI_TAKE_UNIT: 'tick' }) };
  const args = ['--resolution', o.res, '--audio-driver', 'Dummy', ...(o.take ? ['--fixed-fps', '60', '--disable-vsync'] : []), ...(o.maxfps ? ['--max-fps', String(o.maxfps)] : []), ...(game.length ? ['--', ...game] : [])];
  let r;
  writeFileSync(cfg, override(o.take ? TAKE : o.scene, featuresOf(readFileSync(join(ROOT, 'project/project.godot'), 'utf8'))));
  try { r = await launch(o, args, env); } finally { rmSync(cfg, { force: true }); }
  writeFileSync(join(out, 'run.log'), r.out);
  const file = join(out, 'look.json');
  const s = summary(existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : null, r.out, o.started ?? 0);
  writeFileSync(join(out, 'summary.json'), `${JSON.stringify({ side: o.editor ? 'editor' : basename(o.exe), scene: o.scene, game, exit: r.status, ...s }, null, 1)}\n`);
  for (const m of s.marks) console.log(`${String(m.s).padStart(8)} s  ${m.what}`);
  for (const l of s.faults.slice(0, 12)) console.log(`  ${l}`);
  console.log(`look: ${o.editor ? 'editor' : 'release'} exit ${r.status}${r.timedOut ? ' (timed out)' : ''}, ${s.frames} frames, p50 ${s.p50} ms, p99 ${s.p99}, worst ${s.worst}, ${s.over25} over 25 ms, ${s.again} pictures without a step, ${s.leftOut} with two or more, ${s.faults.length} kinds of error or warning; ${out}`);
  return r.status === 0 && !r.timedOut ? 0 : 1;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === resolve(process.argv[1])) process.exitCode = await main(process.argv.slice(2));
