#!/usr/bin/env node
// The Node tooling's own tests, every one of them, in two tiers (09 CH-05b).
//   node tools/tests/run_tools.mjs [--fast | --slow | --all] [--changed] [--list] [--times]
// Every tools/**/*.test.mjs is gated: the ones in tools/tests/tool_tiers.json `slow` (a reason each:
// spawns Godot or a process tree, waits on timers, takes more than 2 s) run with --slow/--all; the rest
// is fast. `quarantine` lists rotted files with a reason and an owner area: they run in no tier.
// --changed: only the test files in a tools/<dir> the working tree changes (vs the merge-base with main).
// The FAST tier runs in ONE node process when it can (`--test-isolation=none`, n39 round 2): 193 files spent
// more time starting node than testing (measured: 64.7 s a process a file under load, 44 s idle, 35 s in one
// process, the same 1595 tests). One process shares globals, so a red run there proves nothing by itself: the
// tier is run again the old way, a process per file, and THAT verdict counts. The slow tier (process trees,
// timers, real git) always runs a process per file. --times prints the slowest files of the run.
// The env drops git's GIT_* variables (lint's withoutGitEnv: a tool test inside the commit hook must not
// commit into this repo). Under the resource governor (GTAI_CAP_STATUS) files run one at a time.
import { execFileSync, spawnSync } from 'node:child_process';
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export const TIERS = 'tools/tests/tool_tiers.json';

/** Every tools/**\/*.test.mjs, repo-relative, sorted (fixtures and node_modules skipped). */
export function toolTests(root = ROOT) {
  const out = [];
  const walk = (d) => {
    for (const e of readdirSync(join(root, d), { withFileTypes: true })) {
      const r = `${d}/${e.name}`;
      if (e.isDirectory()) { if (!['node_modules', 'fixtures'].includes(e.name)) walk(r); } else if (e.name.endsWith('.test.mjs')) out.push(r);
    }
  };
  walk('tools');
  return out.sort();
}

export const readTiers = (root = ROOT) => JSON.parse(readFileSync(join(root, TIERS), 'utf8'));

/** {fast, slow, quarantined} file lists. */
export function split(files, tiers) {
  const slow = new Set(Object.keys(tiers.slow ?? {}));
  const q = new Set(Object.keys(tiers.quarantine ?? {}));
  return { fast: files.filter((f) => !slow.has(f) && !q.has(f)), slow: files.filter((f) => slow.has(f)), quarantined: files.filter((f) => q.has(f)) };
}

/** The tools/<dir> dirs the tree changes vs `base`. */
function changedDirs(root) {
  const git = (...a) => {
    try {
      return execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).split('\n').filter(Boolean);
    } catch { return []; }
  };
  const base = git('merge-base', 'HEAD', 'main')[0] ?? 'HEAD';
  const paths = [...git('diff', '--name-only', base), ...git('ls-files', '--others', '--exclude-standard', 'tools')];
  return new Set(paths.filter((p) => p.startsWith('tools/')).map((p) => dirname(p)));
}

export const withoutGitEnv = (env = process.env) => Object.fromEntries(Object.entries(env).filter(([k]) => !/^GIT_/i.test(k)));

/** The flag that runs every test file in one process, when this node has it ([] otherwise: v22.8 named it
 *  --experimental-test-isolation, older ones have none). */
export const oneProcess = (flags = process.allowedNodeEnvironmentFlags) => (flags.has('--test-isolation') ? ['--test-isolation=none'] : []);

/** Runs `files` with node --test; returns {status, out}. `together`: in one process first (the fast tier); a
 *  red run there is run again a process per file and that result is the one returned. */
export function runFiles(files, { root = ROOT, reporter = 'spec', together = false, spawner = spawnSync, env = withoutGitEnv() } = {}) {
  if (!files.length) return { status: 0, out: 'run_tools: no test files selected\n' };
  const conc = process.env.GTAI_CAP_STATUS ? ['--test-concurrency=1'] : [];
  const go = (flags) => {
    const r = spawner(process.execPath, ['--test', `--test-reporter=${reporter}`, ...flags, ...files], { cwd: root, env, encoding: 'utf8', maxBuffer: 1 << 28 });
    return { status: r.status ?? 1, out: `${r.stdout ?? ''}${r.stderr ?? ''}` };
  };
  const one = together ? oneProcess() : [];
  if (one.length) {
    const first = go(one);
    if (first.status === 0) return first;
    const again = go(conc);
    return { status: again.status, out: `${again.out}run_tools: ${again.status === 0 ? 'green a process per file; the one-process run was red (shared state between files): ' : 'red both in one process and a process per file: '}${files.length} file(s)\n` };
  }
  return go(conc);
}

/** The slowest files of a run, from each file's own wall time: [{file, ms}] (one process per file, one at a time). */
export function timeFiles(files, { root = ROOT, spawner = spawnSync, now = Date.now } = {}) {
  return files.map((file) => {
    const t0 = now();
    const r = spawner(process.execPath, ['--test', '--test-reporter=dot', file], { cwd: root, env: withoutGitEnv(), encoding: 'utf8', maxBuffer: 1 << 26 });
    return { file, ms: now() - t0, status: r.status ?? 1 };
  }).sort((a, b) => b.ms - a.ms);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const argv = process.argv.slice(2);
  const tier = argv.includes('--slow') ? 'slow' : argv.includes('--all') ? 'all' : 'fast';
  const s = split(toolTests(), readTiers());
  let files = tier === 'all' ? [...s.fast, ...s.slow] : s[tier];
  if (argv.includes('--changed')) {
    const dirs = changedDirs(ROOT);
    files = files.filter((f) => dirs.has(dirname(f)));
  }
  if (argv.includes('--list')) {
    for (const f of files) console.log(f);
    process.exit(0);
  }
  const t0 = Date.now();
  if (argv.includes('--times')) {
    const rows = timeFiles(files);
    const slowSet = new Set(s.slow);
    for (const r of rows.slice(0, 20)) console.log(`${String(r.ms).padStart(7)} ms  ${slowSet.has(r.file) ? 'slow' : 'fast'}  ${r.file}${r.status === 0 ? '' : '  RED'}`);
    const sum = (list) => Math.round(list.reduce((a, r) => a + r.ms, 0) / 1000);
    console.log(`run_tools: --times: ${rows.length} file(s) one at a time, ${sum(rows)} s (fast ${sum(rows.filter((r) => !slowSet.has(r.file)))} s, slow ${sum(rows.filter((r) => slowSet.has(r.file)))} s); the 20 slowest are ${sum(rows.slice(0, 20))} s; red: ${rows.filter((r) => r.status !== 0).length}`);
    process.exit(rows.some((r) => r.status !== 0) ? 1 : 0);
  }
  // The fast files together in one process, the slow ones a process each.
  const fast = files.filter((f) => s.fast.includes(f));
  const slow = files.filter((f) => !s.fast.includes(f));
  const parts = [fast.length ? runFiles(fast, { together: true }) : null, slow.length ? runFiles(slow) : null].filter(Boolean);
  const r = parts.length ? { status: parts.some((x) => x.status !== 0) ? 1 : 0, out: parts.map((x) => x.out).join('') } : runFiles([]);
  process.stdout.write(r.out);
  console.log(`run_tools: ${tier}${argv.includes('--changed') ? ' --changed' : ''}: ${files.length} file(s), ${s.quarantined.length} quarantined, exit ${r.status}, ${Math.round((Date.now() - t0) / 1000)} s`);
  process.exit(r.status);
}
