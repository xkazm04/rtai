#!/usr/bin/env node
// The play-pass: the bots play each fight the soak plays (the gauntlet, each boss, survival, quest 1, the city, the
// lanes' fight scenes), windowed, the night ON, for --frames (default 90 s), and a short report lists what a
// player would notice, run by run and then one line a lane:
//   - a foe idle with Rivet in reach, a foe standing still out of reach or at a wall, 10 s of nothing
//     (`--play-watch`, dev/play_watch: the arena, the gauntlet and survival; other entries have no watch);
//   - error lines (their lane by git blame, else the case's), frames over 25 ms after the warm-up (the hitch log).
//   node tools/night/play_pass.mjs [--tree=<worktree>|--rev=<ref>|--night=<name>] [--only=<id,...>] [--frames=<n>]
//     [--cases=<file.json>] [--report=<file.md>] [--out=<dir>] [--list]
// --recheck-off plays every case that showed an anomaly again with the night OFF (smoke.json's off arm) and marks
// each anomaly the off run shows too: not the night's.
// --spans adds NodeSpans (`--spans=<json>`, per-node cost; it costs a little itself) to every run, and a stutter is
// then told with the nodes behind its worst frames and sent to the lane of the costliest one's folder.
// --cases adds scenes the table does not know (a lane's new showcase tonight): [{id, entry, flags[], title?}], played
// with the night on beside the soak's cases (or alone with --only).
// --night=<name> plays what the night's merge would produce now (smoke.mjs mergedTree: every lane's committed
// head merged onto int-<name> in a throwaway worktree, removed at the end). One Godot at a time, through the one
// launcher (governor, run ledger, tree-kill timeout). Exit: 0 every run ended, 1 a run failed, 2 usage.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve as resolvePath } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { runGodot } from '../lib/godot.mjs';
import { ROOT } from '../lib/repo.mjs';
import { screenState } from '../lib/screen_state.mjs';
import { ensureSnapshot } from '../lib/snapshot.mjs';
import { eachValues } from '../play/play.mjs';
import { parseFlags } from './lib.mjs';
import { anomalies, line, markBase, offCase, report } from './play_pass_lib.mjs';
import { blameSubject, mergedTree, runCase } from './smoke.mjs';
import { forNight, ownerOf, plan, presentLine } from './smoke_lib.mjs';

const USAGE = 'usage: node tools/night/play_pass.mjs [--tree=<worktree>|--rev=<ref>|--night=<name>] [--only=<id,...>] [--frames=<n>] [--cases=<file.json>] [--recheck-off] [--spans] [--report=<file.md>] [--out=<dir>] [--list]';
const SPEC = { tree: 'value', rev: 'value', night: 'value', only: 'value', frames: 'value', cases: 'value', 'recheck-off': 'switch', spans: 'switch', report: 'value', out: 'value', list: 'switch' };
const here = (name) => fileURLToPath(new URL(name, import.meta.url));
const stamp = (d) => d.toISOString().replace(/[:.]/g, '-').slice(0, 19);

/** The runs: the soak's cases (smoke.json `soak`), the night on, with the soak's swaps and a watch file each. */
export function cases({ smoke, tree, only = null, outDir, extra = [], spans = false }) {
  const { modes } = JSON.parse(readFileSync(here('../play/modes.json'), 'utf8'));
  const soak = smoke.soak;
  const added = extra.map((e) => ({ arms: ['on'], flags: [], title: e.id, ...e }));
  const cfg = { ...smoke, dev: [...(smoke.dev ?? []), ...added] };
  return plan({ modes, cfg, eachValues: (each) => eachValues(tree, each), only: only ?? [...soak.only, ...added.map((e) => e.id)], arms: soak.arms })
    .filter((c) => !c.scene.startsWith('res://') || existsSync(join(tree, 'project', c.scene.slice(6)))) // a lane's scene not in this tree
    .map((c) => {
      const base = join(outDir, c.key.replace(/[:@+]/g, '_'));
      const watch = `${base}.watch.json`;
      const span = spans ? `${base}.spans.json` : null;
      return { ...c, watch, span, flags: [...c.flags.map((f) => soak.swap?.[f] ?? f), `--play-watch=${watch.replace(/\\/g, '/')}`, ...(span ? [`--spans=${span.replace(/\\/g, '/')}`] : [])] };
    });
}

export async function main(argv, deps = {}) {
  const { out = console.log, err = console.error, runner = runGodot, root = ROOT, now = () => new Date(), merged = mergedTree, snapshot = ensureSnapshot, screen = screenState } = deps;
  const { flags, error } = parseFlags(argv, SPEC, 'play-pass');
  if (error || [flags.tree, flags.rev, flags.night].filter(Boolean).length > 1) { err(`${error ?? 'play-pass: one of --tree, --rev, --night'}\n${USAGE}`); return 2; }
  const smoke = forNight(JSON.parse(readFileSync(here('./smoke.json'), 'utf8')), flags.night);
  const cfg = JSON.parse(readFileSync(here('./play_pass.json'), 'utf8'));
  const frames = Number(flags.frames ?? cfg.frames);
  if (!(frames > 0)) { err(`play-pass: --frames takes a count\n${USAGE}`); return 2; }
  let tree = resolvePath(flags.tree ?? root);
  let covers = [];
  let cleanup = () => {};
  if (flags.night && !flags.list) {
    const m = merged({ night: flags.night, root });
    if (m.error) { err(`play-pass: --night=${flags.night}: ${m.error}`); return 2; }
    ({ tree, covers } = m);
    cleanup = m.remove;
    for (const c of covers) err(`play-pass: ${c}`);
  } else if (flags.rev && !flags.list) {
    const snap = snapshot({ root, rev: flags.rev, kind: 'play-pass' });
    tree = snap.path;
    err(`play-pass: ${snap.created ? 'made' : 'reusing'} the snapshot of ${flags.rev} (${snap.sha.slice(0, 9)}) at ${tree}`);
  }
  try { return await play({ flags, smoke, cfg, frames, tree, covers, out, err, runner, now, screen }); } finally { cleanup(); }
}

/** A script's lane by its folder (smoke.json owners), found by its file name under project/ (NodeSpans names a
 *  node by its script's file name). */
function laneByFile(tree, owners) {
  const paths = new Map();
  const walk = (dir, rel) => {
    for (const e of readdirSync(dir, { withFileTypes: true })) {
      if (e.name.startsWith('.') || e.name === 'addons') continue;
      if (e.isDirectory()) walk(join(dir, e.name), `${rel}/${e.name}`);
      else if (e.name.endsWith('.gd') && !paths.has(e.name)) paths.set(e.name, `${rel}/${e.name}`);
    }
  };
  let scanned = false;
  return (file) => {
    if (!scanned) { scanned = true; try { walk(join(tree, 'project'), 'project'); } catch { /* no project: no lane */ } }
    const path = paths.get(file);
    return path ? owners.find(([re]) => new RegExp(re).test(path))?.[1] ?? null : null;
  };
}

async function play({ flags, smoke, cfg, frames, tree, covers, out, err, runner, now, screen }) {
  if (!existsSync(join(tree, 'project', 'project.godot'))) { err(`play-pass: no project at ${tree}\n${USAGE}`); return 2; }
  const t0 = now();
  const screens = flags.list ? null : screen(); // what the screens did: a throttled present names it
  const outDir = resolvePath(flags.out ?? join(tree, 'build', 'night', 'play-pass', stamp(t0)));
  let extra = [];
  try { extra = flags.cases ? JSON.parse(readFileSync(flags.cases, 'utf8')) : []; } catch (e) { err(`play-pass: --cases: ${e.message.split('\n')[0]}`); return 2; }
  const list = cases({ smoke, tree, only: flags.only?.split(',').filter(Boolean) ?? null, outDir, extra, spans: Boolean(flags.spans) });
  const nodeLane = laneByFile(tree, smoke.owners);
  if (!list.length) { err(`play-pass: nothing matches --only=${flags.only}`); return 2; }
  if (flags.list) { for (const c of list) out(`${c.key.padEnd(28)} ${c.scene} -- ${c.flags.filter((f) => !f.startsWith('--play-watch')).join(' ')}`); out(`play-pass: ${list.length} run(s) planned, nothing launched`); return 0; }
  mkdirSync(outDir, { recursive: true });
  const owner = (at) => (at ? ownerOf(at, { owners: smoke.owners, night: smoke.night, blame: (file, ln) => blameSubject(tree, file, ln) }) : null);
  const play1 = async (c) => {
    const r = await runCase(c, { tree, outDir, frames, timeoutMs: smoke.soak.timeout_s * 1000, windowed: true, warmup: smoke.warmup_frames, runner });
    const read = (file) => { try { return file && existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : null; } catch { return null; } };
    const watch = read(c.watch);
    return { ...r, watch, anomalies: anomalies(r, watch, { foeLanes: cfg.foe_lanes, modeLanes: cfg.mode_lanes, owner, spans: read(c.span), nodeLane }) };
  };
  const rows = [];
  for (const c of list) {
    const row = await play1(c);
    rows.push(row);
    err(`play-pass: ${String(rows.length).padStart(2)}/${list.length} ${row.key.padEnd(28)} ${row.state} (${row.seconds} s): ${row.anomalies.length} anomal${row.anomalies.length === 1 ? 'y' : 'ies'}`);
  }
  // --recheck-off: a case with anomalies plays again with the night OFF (the shipped line before it); an anomaly the
  // off run shows too is marked `also off` (not the night's).
  const again = flags['recheck-off'] ? rows.filter((r) => r.anomalies.some((a) => a.lane !== 'base')) : []; // an older line is the base's already
  for (const [i, r] of again.entries()) {
    const c = list.find((x) => x.key === r.key);
    const watch = c.watch.replace(/\.watch\.json$/, '.off.watch.json');
    const span = c.span ? c.span.replace(/\.spans\.json$/, '.off.spans.json') : null;
    const flags1 = offCase(c, smoke).flags.filter((f) => !f.startsWith('--play-watch=') && !f.startsWith('--spans='));
    const off = await play1({ ...offCase(c, smoke), watch, span, flags: [...flags1, `--play-watch=${watch.replace(/\\/g, '/')}`, ...(span ? [`--spans=${span.replace(/\\/g, '/')}`] : [])] });
    markBase(r, off);
    err(`play-pass: off ${i + 1}/${again.length} ${off.key.padEnd(24)} ${off.state} (${off.seconds} s): ${r.anomalies.filter((a) => a.alsoOff).length} of ${r.anomalies.length} also with the night off`);
  }
  let sha = flags.rev ?? 'tree';
  try { sha = execFileSync('git', ['-C', tree, 'rev-parse', '--short', 'HEAD'], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { /* not a git tree */ }
  const head = { when: `${t0.toTimeString().slice(0, 5)}, ${t0.toISOString().slice(0, 10)}`, tree, sha, flags: `\`--${smoke.night}=on\``, frames, seconds: Math.round((now() - t0) / 1000) };
  writeFileSync(join(outDir, 'play-pass.json'), `${JSON.stringify({ schema: 'gtai.night-play-pass-result/1', head, covers, rows: rows.map(({ watch, ...r }) => ({ ...r, episodes: watch?.episodes?.length ?? null })) }, null, 1)}\n`);
  const text = report({ rows, head, covers: [...covers, screens.line, presentLine(rows, frames, smoke.warmup_frames)] });
  if (flags.report) { mkdirSync(dirname(resolvePath(flags.report)), { recursive: true }); writeFileSync(flags.report, text); err(`play-pass: report ${resolvePath(flags.report)}`); }
  err(`play-pass: logs ${outDir}`);
  const verdict = line(rows);
  out(verdict);
  return verdict.startsWith('play-pass: FAIL') ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
