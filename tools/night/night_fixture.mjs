// The night commands' test fixtures (n40: shared by night.test.mjs and night_merge.test.mjs, so the two files
// run side by side where run_tools runs files in parallel): throwaway repos, lanes, a scripted runner.
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';

export const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();

export const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };

export const commit = (root, rel, text, msg) => { write(root, rel, text); git(root, 'add', rel); git(root, 'commit', '-q', '-m', msg); };

export const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

/** {dir, main}: a repo on `main` with one commit, inside a folder the test removes. Worktrees go beside it. */
export function repo(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-night-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const main = join(dir, 'gtai');
  mkdirSync(main);
  git(main, 'init', '-q', '-b', 'main');
  git(main, 'config', 'user.email', 't@t'); git(main, 'config', 'user.name', 't'); git(main, 'config', 'commit.gpgsign', 'false');
  write(main, '.gitignore', '/build/\n');
  write(main, 'project/project.godot', '');
  write(main, 'native/SConstruct', '');
  git(main, 'add', '.'); git(main, 'commit', '-q', '-m', 'base');
  return { dir, main };
}

export const lane = (r, night_, name, from = 'main') => { const path = join(r.dir, `${night_}-${name}`); git(r.main, 'worktree', 'add', '-q', '-b', `${night_}-${name}`, path, from); return path; };

/** A night with an int worktree and lanes whose commits are given as {file: text}. */
export function nightRepo(t, lanes) {
  const r = repo(t);
  const int = join(r.dir, 'n3-int');
  git(r.main, 'worktree', 'add', '-q', '-b', 'int-n3', int);
  for (const [name, files] of Object.entries(lanes)) {
    const path = lane(r, 'n3', name);
    for (const [f, text] of Object.entries(files)) commit(path, f, text, `n3(${name}): ${f}`);
  }
  return { ...r, int };
}

export const runner = (script) => { const seen = []; const fn = (name, cmd, args) => { seen.push([name, ...args].join(' ')); return { status: 0, out: '', log: `${name}.log`, ...(script[name] ?? {}) }; }; fn.seen = seen; return fn; };

export const registryText = (rows) => `${JSON.stringify({ flags: Object.fromEntries(Object.keys(rows).sort().map((k) => [k, rows[k]])), schema: 'gtai.launch-flags/1' }, null, 2)}\n`;

export const flagRow = (lane, extra = {}) => ({ default: 'off', flag: `--${lane}`, lane, ...extra });
