#!/usr/bin/env node
// Builds the native sim DLLs from THIS tree's `native/` and stamps them, or says whether the ones here
// are this tree's (n39: stale copies kept three unit tests red in every worktree for a month).
//   node tools/native/build.mjs --check              one line: FRESH / STALE / UNSTAMPED / MISSING
//   node tools/native/build.mjs [--jobs=4] [--targets=template_debug,template_release] [--force] [--dry-run]
// A fresh tree builds nothing. Before scons it waits for the governor (GTAI_CAP_STATUS: cpu and ram
// under 70 %, at most --wait=<min>, default 30). scons is incremental: after the first full godot-cpp
// build (about 20 min at -j4) a rebuild is seconds. Then run `node tools/native/sync.mjs` for the
// other worktrees.
// Exit: 0 fresh or built, 1 stale (--check) or the build failed, 2 usage, 3 unstamped/missing (--check).
import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { BIN, STAMP, TARGETS, dllName, freshLine, freshness, realGit, writeStamp } from './stamp.mjs';

const USAGE = 'usage: node tools/native/build.mjs [--check] [--jobs=<n>] [--targets=<a,b>] [--force] [--wait=<min>] [--tree=<worktree>] [--dry-run]';
export const CHECK_EXIT = { fresh: 0, stale: 1, unstamped: 3, missing: 3 };
const BUSY_PCT = 70;

export function parseArgs(argv) {
  const o = { check: false, jobs: 4, targets: TARGETS, force: false, waitMin: 30, tree: null, dryRun: false };
  for (const a of argv) {
    const m = /^--([a-z-]+)(?:=(.*))?$/.exec(a);
    if (!m) return { error: `native: bad argument ${a}` };
    const [, k, v] = m;
    if (k === 'check' && v === undefined) o.check = true;
    else if (k === 'force' && v === undefined) o.force = true;
    else if (k === 'dry-run' && v === undefined) o.dryRun = true;
    else if (k === 'jobs' && /^[1-9]\d?$/.test(v ?? '')) o.jobs = Number(v);
    else if (k === 'wait' && /^\d+$/.test(v ?? '')) o.waitMin = Number(v);
    else if (k === 'tree' && v) o.tree = resolve(v);
    else if (k === 'targets' && v && v.split(',').every((t) => TARGETS.includes(t))) o.targets = v.split(',');
    else return { error: `native: bad argument ${a}` };
  }
  return o;
}

/** The governor's load, or null when there is no status file (then nothing waits). */
export function load(env = process.env) {
  try {
    const s = JSON.parse(readFileSync(env.GTAI_CAP_STATUS, 'utf8'));
    return { cpu: Number(s.cpu), ram: Number(s.ram) };
  } catch { return null; }
}

/** Waits until cpu and ram are under the line. {waitedS, gaveUp}. */
export function waitForRoom({ waitMin, read = load, sleep = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms), say = () => {}, pollMs = 15000 }) {
  let waited = 0;
  for (;;) {
    const l = read();
    if (!l || (l.cpu < BUSY_PCT && l.ram < BUSY_PCT)) return { waitedS: waited / 1000, gaveUp: false };
    if (waited >= waitMin * 60000) return { waitedS: waited / 1000, gaveUp: true };
    if (waited % 60000 === 0) say(`native: waiting for room (cpu ${l.cpu} %, ram ${l.ram} %; the line is ${BUSY_PCT} %)`);
    sleep(pollMs);
    waited += pollMs;
  }
}

const realScons = (tree, target, jobs) => {
  const r = spawnSync('scons', ['platform=windows', 'arch=x86_64', `target=${target}`, `-j${jobs}`],
    { cwd: join(tree, 'native'), shell: process.platform === 'win32', windowsHide: true, encoding: 'utf8', maxBuffer: 1 << 28 });
  return { status: r.status ?? -1, tail: `${r.stdout ?? ''}${r.stderr ?? ''}`.trim().split('\n').slice(-6).join('\n') };
};

export function main(argv, { out = console.log, err = console.error, git = realGit, scons = realScons, here = filmedRoot(), room = waitForRoom } = {}) {
  const o = parseArgs(argv);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const tree = o.tree ?? here;
  if (!existsSync(join(tree, 'native', 'SConstruct'))) { err(`native: ${tree} has no native/SConstruct\n${USAGE}`); return 2; }
  // Judged on what was asked for: `--targets=template_debug` is done when the debug DLL is this tree's.
  const before = freshness(tree, { git, targets: o.targets });
  if (o.check) { out(freshLine(tree, before)); return CHECK_EXIT[before.state]; }
  if (before.state === 'fresh' && !o.force) { out(`native: FRESH in ${tree}: ${before.why}; nothing to build (--force builds anyway)`); return 0; }
  if (!existsSync(join(tree, 'native/godot-cpp/SConstruct'))) {
    err(`native: ${tree}/native/godot-cpp is empty: node tools/dev/wt_init.mjs copies it from a sibling worktree`);
    return 1;
  }
  out(`native: ${before.state.toUpperCase()}: ${before.why}`);
  if (o.dryRun) {
    for (const t of o.targets) out(`native: would run scons platform=windows arch=x86_64 target=${t} -j${o.jobs} in ${join(tree, 'native')}`);
    out(`native: would write ${STAMP}; DRY RUN, nothing built`);
    return 0;
  }
  const t0 = Date.now();
  for (const t of o.targets) {
    const w = room({ waitMin: o.waitMin, say: out });
    if (w.gaveUp) { err(`native: FAIL the machine stayed over ${BUSY_PCT} % for ${o.waitMin} min; nothing built for ${t} (try again, or --wait=<min>)`); return 1; }
    out(`native: scons target=${t} -j${o.jobs} ...`);
    const r = scons(tree, t, o.jobs);
    if (r.status !== 0 || !existsSync(join(tree, BIN, dllName(t)))) {
      err(`native: FAIL scons target=${t} exit ${r.status}${/LNK1104|cannot open file/i.test(r.tail) ? ' (a running Godot may hold the DLL: stop it and retry)' : ''}\n${r.tail}`);
      return 1;
    }
  }
  const stamp = writeStamp(tree, { git, targets: o.targets });
  const after = freshness(tree, { git, targets: o.targets });
  const secs = Math.round((Date.now() - t0) / 1000);
  out(`native: ${after.state === 'fresh' ? 'BUILT' : 'BUILT BUT ' + after.state.toUpperCase()} ${o.targets.join(', ')} from native/ ${String(stamp.native_tree).slice(0, 8)} in ${secs} s; `
    + `${after.state === 'fresh' ? `stamp ${STAMP}; other worktrees: node tools/native/sync.mjs --dry-run` : after.why}`);
  return after.state === 'fresh' ? 0 : 1;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
