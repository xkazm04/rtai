#!/usr/bin/env node
// What every lane of a night left for the morning page, gathered and checked in one pass: its REPORT,
// its commits, the flags it added, and the takes in its masters folder (frames.json, best first). The
// director opened ten folders and ten reports by hand to find the lane that forgot its frames.json.
//   node tools/night/night.mjs collect --night=n39 [--masters=<dir>] [--base=<ref>] [--out=<file.md>] [--json]
// --masters defaults to `gtai-masters/<night>` beside the main checkout; each lane's folder there is its
// lane name. --base defaults to the commit all the lanes grew from (their common ancestor). Checked per lane: a committed REPORT.md, a frames.json that parses, every file it names
// exists, the folder is under the 3 GB a lane may keep. Reads only (it writes --out, nothing else).
// Exit: 0 every lane left a report and a complete frames.json, 1 something is missing (named), 2 usage.
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { git, nightTrees, parseFlags, reportOf, table } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs collect --night=<name> [--masters=<dir>] [--base=<ref>] [--out=<file.md>] [--json]';
const SPEC = { night: 'value', masters: 'value', base: 'value', out: 'value', json: 'switch' };
export const CAP_MB = 3000;

/** Bytes of every file under `dir`. */
function sizeOf(dir) {
  let bytes = 0;
  for (const e of existsSync(dir) ? readdirSync(dir, { withFileTypes: true }) : []) {
    const p = join(dir, e.name);
    try { bytes += e.isDirectory() ? sizeOf(p) : statSync(p).size; } catch { /* vanished */ }
  }
  return bytes;
}

/** A lane's masters folder: {dir, exists, mb, frames: [{file, title, kind, what, missing}], problem}. */
export function mastersOf(dir) {
  if (!existsSync(dir)) return { dir, exists: false, mb: 0, frames: [], problem: 'no masters folder' };
  const mb = Math.round(sizeOf(dir) / 1048576);
  const file = join(dir, 'frames.json');
  if (!existsSync(file)) return { dir, exists: true, mb, frames: [], problem: 'no frames.json' };
  let rows;
  try { rows = JSON.parse(readFileSync(file, 'utf8')); } catch (e) { return { dir, exists: true, mb, frames: [], problem: `frames.json does not parse (${e.message.slice(0, 60)})` }; }
  // The brief asks for a list; a lane that wrapped it ({"frames": [...]}) still left its takes.
  if (!Array.isArray(rows)) rows = Array.isArray(rows?.frames) ? rows.frames : Array.isArray(rows?.takes) ? rows.takes : null;
  if (!rows) return { dir, exists: true, mb, frames: [], problem: 'frames.json is neither a list nor {"frames": [...]}' };
  const frames = rows.filter((r) => r && typeof r.file === 'string').map((r) => ({ file: r.file, title: r.title ?? '', kind: r.kind ?? '',
    what: r.what ?? r.note ?? r.shows ?? r.line ?? r.caption ?? r.description ?? '', missing: !existsSync(join(dir, r.file)) }));
  const gone = frames.filter((f) => f.missing).map((f) => f.file);
  return { dir, exists: true, mb, frames, problem: gone.length ? `frames.json names ${gone.length} file(s) that are not there: ${gone.slice(0, 4).join(', ')}` : mb > CAP_MB ? `${mb} MB of takes (the cap is ${CAP_MB})` : null };
}

/** The live flag rows a lane's tree holds for its own branch: ['--flag (default off)']. */
export function flagsOf(tree, branch) {
  try {
    const rows = Object.values(JSON.parse(readFileSync(join(tree, 'project/data/tables/launch_flags.json'), 'utf8')).flags ?? {});
    return rows.filter((r) => r.lane === branch).map((r) => `${r.flag}${r.default !== undefined ? ` (default ${r.default})` : ''}`).sort();
  } catch { return []; }
}

/** Everything one lane left. */
export function laneLeft(w, base, mastersRoot, run = git) {
  const report = reportOf(w.path, w.branch);
  const rel = report ? relative(w.path, report).replace(/\\/g, '/') : null;
  const committed = rel ? run(w.path, ['ls-files', '--error-unmatch', rel]).ok && !run(w.path, ['status', '--porcelain', '--', rel]).stdout : false;
  const commits = run(w.path, ['log', '--format=%h %s', `${base}..${w.branch}`]).stdout.split('\n').filter(Boolean);
  const masters = mastersOf(join(mastersRoot, w.lane));
  const problems = [!report ? 'no REPORT.md' : !committed ? 'REPORT.md is not committed' : null, masters.problem].filter(Boolean);
  return { lane: w.lane, branch: w.branch, path: w.path, report: report ? resolve(report) : null, report_committed: committed, commits, flags: flagsOf(w.path, w.branch), masters, problems };
}

/** The markdown page: a table, then per lane its flags, commits and takes (best first, as its frames.json orders them). */
export function page(night, base, lanes) {
  const out = [`# ${night}: what the lanes left`, '', ...table(['lane', 'commits', 'report', 'takes', 'MB', 'problems'],
    lanes.map((l) => [l.lane, l.commits.length, l.report ? (l.report_committed ? 'yes' : 'uncommitted') : 'NO', l.masters.frames.length, l.masters.mb, l.problems.join('; ') || '-'])).map((r) => `    ${r}`), ''];
  for (const l of lanes) {
    out.push(`## ${l.lane} (\`${l.branch}\`, ${l.commits.length} commit(s) past ${String(base).slice(0, 9)})`, '');
    if (l.problems.length) out.push(`**Missing:** ${l.problems.join('; ')}`, '');
    out.push(`- report: ${l.report ? `\`${l.report}\`` : 'none'}`, `- flags: ${l.flags.length ? l.flags.map((f) => `\`${f}\``).join(', ') : 'none'}`, `- masters: \`${l.masters.dir}\` (${l.masters.mb} MB)`, '');
    for (const c of l.commits) out.push(`    ${c}`);
    if (l.masters.frames.length) out.push('', '| take | kind | what it shows |', '|---|---|---|');
    for (const f of l.masters.frames) out.push(`| ${f.missing ? '**MISSING** ' : ''}\`${f.file}\`${f.title ? ` ${f.title.replace(/\|/g, '/')}` : ''} | ${f.kind} | ${f.what.replace(/\|/g, '/')} |`);
    out.push('');
  }
  return `${out.join('\n')}\n`;
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git } = {}) {
  const p = parseFlags(argv, SPEC, 'collect');
  const f = p.flags ?? {};
  if (p.error || !f.night) { err(`${p.error ?? 'collect: --night=<name> is required'}\n${USAGE}`); return 2; }
  const trees = nightTrees(here, f.night, run);
  if (!trees.lanes.length) { err(`collect: no worktree is on a ${f.night}-* branch (git worktree list)`); return 2; }
  const known = (ref) => run(here, ['rev-parse', '--verify', '-q', `${ref}^{commit}`]).ok;
  // Commits are counted from where the night started: the commit every lane grew from.
  const fork = trees.lanes.length > 1 ? run(here, ['merge-base', '--octopus', ...trees.lanes.map((w) => w.branch)]).stdout : '';
  const base = f.base ?? (fork || 'main');
  if (!known(base)) { err(`collect: git does not know the base ${base}\n${USAGE}`); return 2; }
  const mastersRoot = resolve(f.masters ?? join(dirname(trees.all[0].path), 'gtai-masters', f.night));
  const lanes = trees.lanes.map((w) => laneLeft(w, base, mastersRoot, run));
  if (f.out) { mkdirSync(dirname(resolve(f.out)), { recursive: true }); writeFileSync(resolve(f.out), page(f.night, base, lanes)); }
  if (f.json) out(JSON.stringify({ schema: 'gtai.night-collect/1', night: f.night, base, masters: mastersRoot, lanes }, null, 1));
  else {
    for (const l of table(['lane', 'commits', 'report', 'flags', 'takes', 'MB', 'problems'], lanes.map((l) => [l.lane, l.commits.length, l.report ? (l.report_committed ? 'yes' : 'uncommitted') : 'NO',
      l.flags.length, l.masters.frames.length, l.masters.mb, l.problems.join('; ') || '-']))) out(l);
  }
  const bad = lanes.filter((l) => l.problems.length);
  (f.json ? err : out)(`collect: ${bad.length ? 'INCOMPLETE' : 'OK'}: ${f.night}: ${lanes.length} lane(s), ${lanes.filter((l) => l.report_committed).length} report(s) committed, `
    + `${lanes.filter((l) => l.masters.frames.length).length} with takes listed (${lanes.reduce((a, l) => a + l.masters.frames.length, 0)} takes, ${lanes.reduce((a, l) => a + l.masters.mb, 0)} MB)`
    + `${bad.length ? `; missing: ${bad.map((l) => `${l.lane} (${l.problems.join('; ')})`).join(', ')}` : ''}${f.out ? `; the page is ${resolve(f.out)}` : ''}`);
  return bad.length ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
