#!/usr/bin/env node
// The Node tooling's own tests, every one of them, in two tiers (09 CH-05b).
//   node tools/tests/run_tools.mjs [--fast | --slow | --all] [--changed] [--list]
// Every tools/**/*.test.mjs is gated: the ones in tools/tests/tool_tiers.json `slow` (a reason each:
// spawns Godot or a process tree, waits on timers, takes more than 2 s) run with --slow/--all; the rest
// is fast. `quarantine` lists rotted files with a reason and an owner area: they run in no tier.
// --changed: only the test files in a tools/<dir> the working tree changes (vs the merge-base with main).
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

/** Runs `files` with node --test; returns {status, out}. */
export function runFiles(files, { root = ROOT, reporter = 'spec' } = {}) {
  if (!files.length) return { status: 0, out: 'run_tools: no test files selected\n' };
  const conc = process.env.GTAI_CAP_STATUS ? ['--test-concurrency=1'] : [];
  const r = spawnSync(process.execPath, ['--test', `--test-reporter=${reporter}`, ...conc, ...files], { cwd: root, env: withoutGitEnv(), encoding: 'utf8', maxBuffer: 1 << 28 });
  return { status: r.status ?? 1, out: `${r.stdout ?? ''}${r.stderr ?? ''}` };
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
  const r = runFiles(files);
  process.stdout.write(r.out);
  console.log(`run_tools: ${tier}${argv.includes('--changed') ? ' --changed' : ''}: ${files.length} file(s), ${s.quarantined.length} quarantined, exit ${r.status}, ${Math.round((Date.now() - t0) / 1000)} s`);
  process.exit(r.status);
}
