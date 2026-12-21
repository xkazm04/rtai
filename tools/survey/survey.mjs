#!/usr/bin/env node
// Survey capture: an area's real level content seen straight down, with no combat (owner 2026-12-21: "tooling to
// capture areas otherwise than from ingame combat so we can visualize areas, part of maps, and the arenas").
//   node tools/survey/survey.mjs [<target|prefix>...] [--out=<dir>] [--with-player] [--list] [--dry-run] [--timeout=<s>]
// Targets come from the game's own tables (plan.mjs `targets`): the prologue yard, each boss arena of bosses.json
// on its dev-arena area, the whole city, each city_district zone (the docks in pieces), quest 1's street and each
// places.json place. No target given = all of them; `arena-` = every target starting with that.
// Each is rendered in the `top` view (90 degrees, orthographic) at a fixed px/m (plan.mjs PPM), one window frame a
// tile, and stitched: <out>/<name>.png (lossless) and <name>.webp (longest side <= 2048 px, under 1.5 MB), with
// <out>/survey.json (gtai.survey/1: bounds in metres, px/m, tiles, commit, time); each run's Godot log is <out>/run-<i>.log. Combat is kept out by the dev
// scene (project/dev/survey/): a stage scene is paused after 30 frames and its actors, fx, markers and HUD hidden;
// the city is built with no crowd, no traffic and a world that never ticks. --with-player keeps a stage's actor
// layer (frozen where they stand). Output defaults to build/survey/<stamp>/ (pruned by tools/storage/prune.mjs).
// Exit: 0 every capture written, 1 a capture failed, 2 usage (nothing launched).
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve as resolvePath } from 'node:path';
import { pathToFileURL } from 'node:url';
import { resolve as resolveEntry } from '../dev/entries.mjs';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { ROOT } from '../lib/repo.mjs';
import { itemOf, jobOf, runsOf, targets, VIEW_PX, WEBP_QUALITY } from './plan.mjs';

const USAGE = 'usage: node tools/survey/survey.mjs [<target|prefix>...] [--out=<dir>] [--with-player] [--list] [--dry-run] [--timeout=<s>]';
const WRAPPER = 'res://dev/survey/survey.tscn';
export const WEBP_MAX_BYTES = 1.5 * 1024 * 1024;
const TABLES = { bosses: 'bosses', arena: 'arena', district: 'city_district', prologue: 'prologue_stage', places: 'places',
  ccCity: 'collect_call_city', ccPlaces: 'collect_call_places' };

export function parseArgv(argv) {
  const o = { names: [], out: null, withPlayer: false, list: false, dryRun: false, timeout: 900 };
  for (const a of argv) {
    let m;
    if (a === '--with-player') o.withPlayer = true;
    else if (a === '--list') o.list = true;
    else if (a === '--dry-run') o.dryRun = true;
    else if ((m = /^--out=(.+)$/.exec(a))) o.out = m[1];
    else if ((m = /^--timeout=([1-9]\d*)$/.exec(a))) o.timeout = Number(m[1]);
    else if (!a.startsWith('-')) o.names.push(a);
    else return { error: `survey: bad argument ${a}` };
  }
  return o;
}

/** The tables of the tree at `root`, parsed. */
export function readTables(root = ROOT) {
  return Object.fromEntries(Object.entries(TABLES).map(([k, f]) => [k, JSON.parse(readFileSync(join(root, 'project', 'data', 'tables', `${f}.json`), 'utf8'))]));
}

/** The targets the names pick (exact name or prefix), in table order; {error} names one that picks nothing. */
export function pick(all, names) {
  if (!names.length) return all;
  for (const n of names) if (!all.some((t) => t.name === n || t.name.startsWith(n))) return { error: `survey: no target ${n} (--list shows them)` };
  return all.filter((t) => names.some((n) => t.name === n || t.name.startsWith(n)));
}

const r2 = (v) => Number(v.toFixed(2));
const stamp = (d) => d.toISOString().slice(0, 19).replace(/[-:]/g, '').replace('T', '-');
const gitHead = (root) => { try { return execFileSync('git', ['-C', root, 'rev-parse', '--short=9', 'HEAD'], { encoding: 'utf8' }).trim(); } catch { return 'unknown'; } };

/** The Godot arguments of one run: the wrapper scene, a square window, a fixed step; the scene's flags after --. */
export const launchArgs = (run) => ['--resolution', `${VIEW_PX}x${VIEW_PX}`, '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy',
  WRAPPER, '--', ...run.flags, '--view=top'];

export async function main(argv, { out = console.log, err = console.error, runner = runGodot, root = ROOT, now = () => new Date() } = {}) {
  const o = parseArgv(argv);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const chosen = pick(targets(readTables(root)), o.names);
  if (chosen.error) { err(chosen.error); return 2; }
  if (o.list) {
    for (const t of chosen) out(`${t.name.padEnd(24)} ${t.kind.padEnd(5)} ${String(t.ppm).padStart(2)} px/m  ${t.bounds ? `${r2(t.bounds.w)} x ${r2(t.bounds.h)} m at ${r2(t.bounds.x)},${r2(t.bounds.y)}` : `${t.size.join(' x ')} m round ${t.anchor.place}`}  ${t.note}`);
    return 0;
  }
  const dir = resolvePath(o.out ?? join(root, 'build', 'survey', stamp(now())));
  const runs = runsOf(chosen);
  for (const run of runs.filter((r) => r.scene)) {
    const r = resolveEntry(run.scene, ['--', ...run.flags], { projectDir: join(root, 'project') });
    if (!r.ok || r.problems.length) { err(`survey: ${run.scene} refuses ${r.ok ? r.problems.map((p) => p.arg).join(' ') : r.error}`); return 2; }
  }
  out(`survey: ${chosen.length} target(s) in ${runs.length} run(s) -> ${dir}`);
  if (o.dryRun) { for (const run of runs) out(`survey: godot --path project ${launchArgs(run).join(' ')}  (${run.targets.map((t) => t.name).join(', ')})`); return 0; }
  mkdirSync(dir, { recursive: true });
  const meta = { capturedAt: now().toISOString(), commit: gitHead(root) };
  const items = [];
  const failed = [];
  for (const [i, run] of runs.entries()) {
    const jobs = run.targets.map((t) => jobOf(t, dir));
    const jobFile = join(dir, `job-${i}.json`);
    const resultFile = join(dir, `result-${i}.json`);
    writeFileSync(jobFile, canonicalJson({ schema: 'gtai.survey-job/1', scene: run.scene, view: VIEW_PX, quality: WEBP_QUALITY, max_bytes: WEBP_MAX_BYTES,
      with_player: o.withPlayer, result: resultFile.replace(/\\/g, '/'), targets: jobs }));
    const t0 = Date.now();
    const res = await runner(launchArgs(run), { cwd: root, headless: false, timeoutMs: o.timeout * 1000, name: 'survey', stopOn: SCRIPT_ERROR,
      env: { ...process.env, GTAI_SURVEY_JOB: jobFile.replace(/\\/g, '/') } });
    writeFileSync(join(dir, `run-${i}.log`), res.out ?? '');
    let results = {};
    try { results = JSON.parse(readFileSync(resultFile, 'utf8')).targets ?? {}; } catch { /* the run wrote none */ }
    const scriptErr = (res.out ?? '').split(/\r?\n/).find((l) => SCRIPT_ERROR.test(l));
    for (const [k, t] of run.targets.entries()) {
      const got = results[t.name];
      const webp = join(dir, `${t.name}.webp`);
      if (!got?.ok || scriptErr || !existsSync(webp)) {
        failed.push({ name: t.name, why: scriptErr?.trim().slice(0, 160) ?? got?.error ?? `no result (${describe(res)})` });
        continue;
      }
      const bytes = statSync(webp).size;
      if (bytes > WEBP_MAX_BYTES) failed.push({ name: t.name, why: `webp ${bytes} bytes is over ${WEBP_MAX_BYTES}` });
      items.push(itemOf(t, jobs[k], got, bytes, meta));
    }
    out(`survey: run ${i + 1}/${runs.length} (${run.scene || 'city'}) ${((Date.now() - t0) / 1000).toFixed(1)} s: ${run.targets.map((t) => `${t.name} ${results[t.name]?.ok ? 'ok' : 'FAIL'}`).join(', ')}`);
  }
  writeFileSync(join(dir, 'survey.json'), canonicalJson({ schema: 'gtai.survey/1', ...meta, items, failed }));
  for (const f of failed) out(`survey: FAIL ${f.name}: ${f.why}`);
  out(`survey: ${failed.length ? 'FAIL' : 'OK'}: ${items.length} capture(s), ${failed.length} failed; ${join(dir, 'survey.json')}`);
  return failed.length ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
