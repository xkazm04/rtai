#!/usr/bin/env node
// Where RTAI stands, as one generated page (spark game-cockpit WP-R, 2026-12-14): main and its sync with origin,
// CI on main, the last night's page and how many of its calls the owner has answered in PoF, the last VERDICT.md,
// the worktrees in flight, the launch flags. It replaces the hand-kept STATE.md (PoF games/gtai/history/) with a
// page nobody has to keep: every line is read from its source when it runs.
//   node tools/where/where.mjs [--out=<file.md>] [--stdout] [--json] [--no-ci]
// --out: default WHERE.md in the tree this runs from (git-ignored: a committed copy would be stale by its own
// commit). --stdout prints the page instead of writing it; --json prints the facts (`gtai.where/1`, where_lib.mjs).
// --no-ci does not ask GitHub (`gh run list`); without gh, or offline, the CI line says unknown and why.
// git is only read (no fetch): ahead/behind is against origin/main as last fetched.
// Exit: 0 written or printed, 2 usage.
import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { git, parseFlags, worktrees } from '../night/lib.mjs';
import { findPage, mainCheckout } from '../night/verdict.mjs';
import { callsOf, readAnswers } from '../night/verdict_lib.mjs';
import { SCHEMA, whereMarkdown } from './where_lib.mjs';

const USAGE = 'usage: node tools/where/where.mjs [--out=<file.md>] [--stdout] [--json] [--no-ci]';
const SPEC = { out: 'value', stdout: 'switch', json: 'switch', 'no-ci': 'switch' };
const FLAGS = join('project', 'data', 'tables', 'launch_flags.json');

const readJson = (file) => JSON.parse(readFileSync(file, 'utf8'));

export function mainFacts(here, run = git) {
  const r = run(here, ['log', '-1', '--format=%H%x09%s%x09%cI', 'main']);
  if (!r.ok || !r.stdout) return { error: 'git cannot read main' };
  const [sha, subject, date] = r.stdout.split('\t');
  const c = run(here, ['rev-list', '--left-right', '--count', 'main...origin/main']);
  const [ahead, behind] = c.ok ? c.stdout.split(/\s+/).map(Number) : [null, null];
  return { sha, subject, date, ahead, behind };
}

/** The newest night root beside the main checkout that holds a page, with its calls and answers; null if none. */
export function nightFacts(main) {
  const parent = dirname(main);
  let names = [];
  try { names = readdirSync(parent); } catch { return null; }
  const nights = names.map((n) => /^gtai-(n\d{1,4})$/.exec(n)?.[1]).filter(Boolean).sort((a, b) => Number(b.slice(1)) - Number(a.slice(1)));
  for (const night of nights) {
    const page = findPage(main, night);
    if (!page) continue;
    try {
      const doc = readJson(join(page, 'lanes.json'));
      const calls = callsOf(doc);
      const base = { night, page: join(page, 'lanes.json'), title: doc.title ?? night, calls: calls.length };
      if (!existsSync(join(page, 'verdicts.json'))) return base;
      const a = readAnswers(readJson(join(page, 'verdicts.json')), night);
      if (a.error) return { error: a.error };
      const answered = calls.filter((c) => a.answers.has(c.key)).length;
      return { ...base, answered, open: calls.length - answered };
    } catch (e) { return { error: `${page}: ${e.message}` }; }
  }
  return null;
}

/** The newest docs/night/<date>/VERDICT.md in `here`: {night, file, title} or null. */
export function verdictFacts(here) {
  const dir = join(here, 'docs', 'night');
  const dates = existsSync(dir) ? readdirSync(dir).filter((d) => /^\d{4}-\d{2}-\d{2}$/.test(d)).sort().reverse() : [];
  for (const d of dates) {
    const file = join(dir, d, 'VERDICT.md');
    if (!existsSync(file)) continue;
    const title = readFileSync(file, 'utf8').split(/\r?\n/)[0].replace(/^#\s*/, '');
    return { night: /\b(n\d{1,4})\b/.exec(title)?.[1] ?? null, file: `docs/night/${d}/VERDICT.md`, title };
  }
  return null;
}

export function flagFacts(here) {
  try {
    const flags = Object.values(readJson(join(here, FLAGS)).flags ?? {});
    const live = flags.filter((f) => f.status === 'live');
    const liveByKind = {};
    for (const f of live) liveByKind[f.kind ?? 'unkinded'] = (liveByKind[f.kind ?? 'unkinded'] ?? 0) + 1;
    return { total: flags.length, live: live.length, retired: flags.filter((f) => f.status === 'retired').length, liveByKind };
  } catch (e) { return { error: e.code === 'ENOENT' ? `${FLAGS} is not there` : e.message }; }
}

/** The last runs on main from GitHub (`gh`), newest first. */
export function ciFacts(here, spawn = spawnSync) {
  const r = spawn('gh', ['run', 'list', '--branch', 'main', '--limit', '5', '--json', 'workflowName,status,conclusion,headSha,displayTitle,createdAt,url'],
    { cwd: here, encoding: 'utf8', windowsHide: true, timeout: 20000 });
  if (r.error) return { error: r.error.code === 'ENOENT' ? 'gh is not on PATH' : r.error.message };
  if (r.status !== 0) return { error: `gh: ${String(r.stderr || r.stdout).trim().split('\n')[0]}` };
  try {
    return JSON.parse(r.stdout).map((x) => ({ workflow: x.workflowName, status: x.status, conclusion: x.conclusion, sha: x.headSha, title: x.displayTitle, at: x.createdAt, url: x.url }));
  } catch { return { error: 'gh printed no JSON' }; }
}

export function gather(here, { run = git, ci = ciFacts, noCi = false, now = new Date() } = {}) {
  const main = mainCheckout(here, run);
  const work = worktrees(here, run).filter((w) => !w.main).map((w) => ({ branch: w.branch, path: w.path }));
  return { schema: SCHEMA, at: now.toISOString(), main: mainFacts(here, run), work, night: nightFacts(main), verdict: verdictFacts(here),
    ci: noCi ? { skipped: true } : ci(here), flags: flagFacts(here) };
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), deps = {} } = {}) {
  const p = parseFlags(argv, SPEC, 'where');
  if (p.error) { err(`${p.error}\n${USAGE}`); return 2; }
  const f = p.flags;
  const facts = gather(here, { ...deps, noCi: !!f['no-ci'] });
  if (f.json) { out(JSON.stringify(facts, null, 1)); return 0; }
  const md = whereMarkdown(facts);
  if (f.stdout) { out(md); return 0; }
  const file = f.out ? resolve(f.out) : join(here, 'WHERE.md');
  writeFileSync(file, md);
  const shown = relative(here, file).replace(/\\/g, '/');
  const n = facts.night && !facts.night.error ? `; ${facts.night.night}: ${facts.night.open ?? facts.night.calls} call(s) open` : '';
  out(`where: wrote ${shown.startsWith('..') ? file : shown}${facts.main.sha ? ` (main ${facts.main.sha.slice(0, 9)}${n})` : ''}`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
