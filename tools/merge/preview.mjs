#!/usr/bin/env node
// What the morning merge will meet, without a worktree: the lanes merged onto the base in the order
// given (`git merge-tree --write-tree`, each result kept as a dangling commit so the next lane merges
// onto it), each lane's conflicts split into what morning.mjs resolves by itself (the root JOURNAL and
// REPORT, the debt baseline) and the code files it stops on, then every lane pair's code conflicts, so a
// builder sees "my change conflicts with that lane" before committing (n15 tools: a quest1_clip.gd
// flag line conflicted with combat's and was found only by a hand-run merge-tree).
// Writes git objects only: no ref, index, worktree or config is touched.
//   node tools/merge/preview.mjs --lanes=<a,b,c> [--base=main]
// Exit: 0 morning would merge every lane on its own, 1 it would stop on code, 2 usage or a git error.
import { spawnSync } from 'node:child_process';
import { rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { BASELINE, DOCS } from './morning.mjs';
import { isTable, mergeTexts } from './json_merge.mjs';

const USAGE = 'usage: node tools/merge/preview.mjs --lanes=<a,b,c> [--base=main]';
const ID = ['-c', 'user.name=merge-preview', '-c', 'user.email=merge-preview@example.invalid'];

/** True for a conflict morning.mjs settles without a person. */
export const autoResolved = (file) => DOCS.includes(file) || file === BASELINE;

/** A git runner: {status, stdout, stderr}. */
export const gitIn = (cwd) => (args, opts = {}) => {
  const r = spawnSync('git', ['-C', cwd, ...ID, ...args], { encoding: 'utf8', windowsHide: true, maxBuffer: 1 << 26, ...opts });
  return { status: r.status, stdout: r.stdout ?? '', stderr: r.stderr ?? '' };
};

/** One `merge-tree --write-tree --name-only` of a and b: {tree, files} or {error}. */
export function mergeTree(git, a, b) {
  const r = git(['merge-tree', '--write-tree', '--name-only', a, b]);
  if (r.status !== 0 && r.status !== 1) return { error: `git merge-tree ${a} ${b}: ${r.stderr.trim().slice(0, 300)}` };
  const lines = r.stdout.split(/\r?\n/);
  const end = lines.indexOf('', 1);
  const files = r.status === 1 ? lines.slice(1, end < 0 ? undefined : end).filter(Boolean) : [];
  return { tree: lines[0].trim(), files: [...new Set(files)] };
}

/** A conflicted data table judged as morning.mjs will merge it (key by key, tools/merge/json_merge.mjs):
 *  [{file, text}] for one that merges, [{file, why}] for one that stops. Reads objects only. */
export function tableVerdicts(git, a, b, tables) {
  if (!tables.length) return [];
  const info = git(['merge-tree', '--write-tree', a, b]).stdout.split(/\r?\n/);
  const stages = new Map();
  for (const l of info.slice(1, Math.max(1, info.indexOf('', 1)))) {
    const m = /^\d+ ([0-9a-f]+) ([123])\t(.+)$/.exec(l);
    if (m) stages.set(`${m[3]}|${m[2]}`, m[1]);
  }
  return tables.map((file) => {
    const side = (n) => { const oid = stages.get(`${file}|${n}`); return oid ? git(['cat-file', '-p', oid]).stdout : null; };
    const [base, ours, theirs] = [side(1), side(2), side(3)];
    if (ours === null || theirs === null) return { file, why: 'one side deleted it' };
    const m = mergeTexts(base, ours, theirs);
    if (m.error) return { file, why: m.error };
    return m.conflicts.length ? { file, why: `both sides changed ${m.conflicts.slice(0, 4).join(', ')}${m.conflicts.length > 4 ? ` and ${m.conflicts.length - 4} more` : ''}` } : { file, text: m.text };
  });
}

/** `tree` with each merged table's text in place: a new tree object, built in a throwaway index file. */
export function treeWith(git, tree, merged) {
  if (!merged.length) return tree;
  const index = join(tmpdir(), `gtai-preview-index-${process.pid}-${Date.now()}`);
  const env = { ...process.env, GIT_INDEX_FILE: index };
  try {
    if (git(['read-tree', tree], { env }).status !== 0) return tree;
    for (const m of merged) {
      const blob = git(['hash-object', '-w', '--stdin'], { input: m.text }).stdout.trim();
      if (!blob || git(['update-index', '--add', '--cacheinfo', `100644,${blob},${m.file}`], { env }).status !== 0) return tree;
    }
    return git(['write-tree'], { env }).stdout.trim() || tree;
  } finally { rmSync(index, { force: true }); rmSync(`${index}.lock`, { force: true }); }
}

const stopText = (v) => `${v.file} (${v.why})`;

/** The morning order: [{lane, auto, tables, code}] or {error}. */
export function sequence(git, base, lanes) {
  const commit = (ref) => { const r = git(['rev-parse', '--verify', '--quiet', `${ref}^{commit}`]); return r.status === 0 ? r.stdout.trim() : ''; };
  const unknown = [base, ...lanes].filter((ref) => !commit(ref));
  if (unknown.length) return { error: `no such commit: ${unknown.join(', ')}` };
  let acc = commit(base);
  const steps = [];
  for (const lane of lanes) {
    const m = mergeTree(git, acc, lane);
    if (m.error) return m;
    const verdicts = tableVerdicts(git, acc, lane, m.files.filter(isTable));
    const merged = verdicts.filter((v) => v.text !== undefined);
    const other = m.files.filter((f) => !autoResolved(f) && !isTable(f));
    // As morning does: tables are merged row by row only when nothing but tables, lane docs and the baseline conflict.
    const rows = other.length ? [] : merged;
    steps.push({ lane, auto: m.files.filter(autoResolved), tables: rows.map((v) => v.file),
      code: [...other, ...verdicts.filter((v) => !rows.includes(v)).map((v) => (v.why ? stopText(v) : v.file))] });
    const c = git(['commit-tree', treeWith(git, m.tree, rows), '-p', acc, '-p', lane, '-m', `merge-preview: ${lane}`]);
    acc = c.stdout.trim();
    if (c.status !== 0 || !acc) return { error: `git commit-tree for ${lane}: ${c.stderr.trim().slice(0, 300)}` };
  }
  return { steps };
}

/** Every lane pair whose merge conflicts on code: [{a, b, code}] or {error}. */
export function pairs(git, lanes) {
  const out = [];
  for (let i = 0; i < lanes.length; i++) {
    for (let j = i + 1; j < lanes.length; j++) {
      const m = mergeTree(git, lanes[i], lanes[j]);
      if (m.error) return m;
      const verdicts = tableVerdicts(git, lanes[i], lanes[j], m.files.filter(isTable));
      const code = [...m.files.filter((f) => !autoResolved(f) && !isTable(f)), ...verdicts.filter((v) => v.why).map(stopText)];
      if (code.length) out.push({ a: lanes[i], b: lanes[j], code });
    }
  }
  return out;
}

/** The report lines and the exit code for one preview. */
export function report(base, steps, conflictsByPair) {
  const lines = [`preview: ${base} + ${steps.map((s) => s.lane).join(', ')} (the morning order)`];
  for (const s of steps) {
    const auto = [s.auto.length ? `morning resolves ${s.auto.join(', ')}` : '', s.tables?.length ? `merges ${s.tables.join(', ')} row by row` : ''].filter(Boolean).join('; ');
    const stop = s.code.length ? `STOP on ${s.code.join(', ')}` : '';
    lines.push(`preview: + ${s.lane}: ${[stop, auto].filter(Boolean).join('; ') || 'clean'}`);
  }
  for (const p of conflictsByPair) lines.push(`preview: ${p.a} x ${p.b} conflict on code: ${p.code.join(', ')}`);
  const first = steps.find((s) => s.code.length);
  lines.push(first ? `preview: morning would STOP at ${first.lane} (${first.code.length} code file(s)); resolve, commit, --resume`
    : `preview: morning merges all ${steps.length} lane(s) without a person`);
  return { lines, code: first ? 1 : 0 };
}

export function main(argv, { git = gitIn(ROOT), out = console.log, err = console.error } = {}) {
  const lanesArg = argv.find((a) => a.startsWith('--lanes='));
  const baseArg = argv.find((a) => a.startsWith('--base='));
  const bad = argv.find((a) => !/^--(lanes|base)=.+$/.test(a));
  if (!lanesArg || bad) { err(`${bad ? `preview: bad argument ${bad}\n` : ''}${USAGE}`); return 2; }
  const lanes = lanesArg.slice('--lanes='.length).split(',').filter(Boolean);
  const base = baseArg ? baseArg.slice('--base='.length) : 'main';
  const seq = sequence(git, base, lanes);
  if (seq.error) { err(`preview: ${seq.error}`); return 2; }
  const pr = pairs(git, lanes);
  if (pr.error) { err(`preview: ${pr.error}`); return 2; }
  const r = report(base, seq.steps, pr);
  for (const l of r.lines) out(l);
  return r.code;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
