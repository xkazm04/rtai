#!/usr/bin/env node
// The owner's verdict as a file: the night page's calls (lanes.json) joined with the answers the owner gave in PoF's
// Night room (verdicts.json beside it) into the director's docs/night/<date>/VERDICT.md, the file the day's work
// is done from. Before PoF the owner ticked the page and pasted the copy-verdict text; the director typed VERDICT.md.
//   node tools/night/night.mjs verdict --night=n40 [--page=<dir>] [--date=<yyyy-mm-dd>] [--out=<file.md>] [--partial] [--force] [--dry-run]
// --page: the folder holding lanes.json and verdicts.json. Default: the night root beside the main checkout
//   (`../gtai-<night>`), its `page/` or else its `page-draft/` (the first that holds a lanes.json).
// --out: default docs/night/<date>/VERDICT.md in the tree this runs from (--date default today).
// A call nobody answered stops it (exit 1, each named) unless --partial: then VERDICT.md lists them as open.
// An existing VERDICT.md is never written over without --force (the director may have added the day's follow-ups).
// --dry-run prints the file and writes nothing. Nothing is committed: the director reads it, adds the follow-ups,
// commits it. Pure half: verdict_lib.mjs.
// Exit: 0 written (or printed), 1 open calls / no answers yet / would overwrite, 2 usage or an unreadable file.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { git, parseFlags } from './lib.mjs';
import { callsOf, checkPage, join as joinAnswers, readAnswers, tally, verdictMarkdown } from './verdict_lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs verdict --night=<name> [--page=<dir>] [--date=<yyyy-mm-dd>] [--out=<file.md>] [--partial] [--force] [--dry-run]';
const SPEC = { night: 'value', page: 'value', date: 'value', out: 'value', partial: 'switch', force: 'switch', 'dry-run': 'switch' };
/** The page folders a night root may hold, in the order they are tried (n39 wrote page-draft/, n40 page/). */
export const PAGE_DIRS = ['page', 'page-draft'];

const today = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

/** The main checkout of the repo `here` belongs to (night roots sit beside it), or `here` when git cannot say. */
export function mainCheckout(here, run = git) {
  const r = run(here, ['rev-parse', '--path-format=absolute', '--git-common-dir']);
  return r.ok && r.stdout ? dirname(resolve(r.stdout)) : here;
}

/** The page folder of `night`: the first of PAGE_DIRS under `../gtai-<night>` that holds a lanes.json, or null. */
export function findPage(main, night, exists = existsSync) {
  const root = join(dirname(main), `gtai-${night}`);
  const dir = PAGE_DIRS.map((d) => join(root, d)).find((d) => exists(join(d, 'lanes.json')));
  return dir ?? null;
}

const readJson = (file) => { try { return { doc: JSON.parse(readFileSync(file, 'utf8')) }; } catch (e) { return { error: `${file}: ${e.code === 'ENOENT' ? 'not there' : e.message}` }; } };

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, now = new Date() } = {}) {
  const p = parseFlags(argv, SPEC, 'verdict');
  const f = p.flags ?? {};
  const bad = p.error ?? (!f.night ? 'verdict: --night=<name> is required' : f.date && !/^\d{4}-\d{2}-\d{2}$/.test(f.date) ? 'verdict: --date is yyyy-mm-dd' : null);
  if (bad) { err(`${bad}\n${USAGE}`); return 2; }
  const page = f.page ? resolve(f.page) : findPage(mainCheckout(here, run), f.night);
  if (!page) { err(`verdict: no page for ${f.night}: none of ${PAGE_DIRS.map((d) => `../gtai-${f.night}/${d}/lanes.json`).join(', ')} is there; name it with --page=<dir>`); return 2; }
  const lanes = readJson(join(page, 'lanes.json'));
  const checked = lanes.error ? lanes : checkPage(lanes.doc, f.night);
  if (checked.error) { err(`verdict: ${checked.error}`); return 2; }
  const answersFile = join(page, 'verdicts.json');
  if (!existsSync(answersFile)) { out(`verdict: no answers yet: ${answersFile} is not there (the owner answers in PoF's Night room); nothing written`); return 1; }
  const doc = readJson(answersFile);
  const read = doc.error ? doc : readAnswers(doc.doc, f.night);
  if (read.error) { err(`verdict: ${read.error}`); return 2; }
  for (const pr of read.problems) out(`verdict: note: ${pr}`);
  const { rows, stray } = joinAnswers(callsOf(checked.page), read.answers);
  for (const k of stray) out(`verdict: note: an answer for ${k} matches no call on the page (the page lost or renumbered it after it was judged)`);
  const t = tally(rows);
  const open = rows.filter((r) => r.choice === 'open');
  if (open.length && !f.partial) {
    for (const r of open) out(`verdict:   open: ${r.key}: ${r.question.slice(0, 100)}`);
    out(`verdict: ${open.length} of ${t.calls} call(s) have no answer yet; nothing written (--partial writes them as open)`);
    return 1;
  }
  const date = f.date ?? today(now);
  const file = f.out ? resolve(f.out) : join(here, 'docs', 'night', date, 'VERDICT.md');
  const md = verdictMarkdown(checked.page, rows, { date, at: read.at, source: { page: join(page, 'lanes.json'), answers: answersFile } });
  const counts = `${t.calls} call(s): ${t.yes} approved, ${t.no} no, ${t.playFirst} play first${t.open ? `, ${t.open} open` : ''}${t.changed ? `, ${t.changed} answered before an edit` : ''}`;
  if (f['dry-run']) { out(md); out(`verdict: DRY RUN: ${counts}; would write ${file}`); return 0; }
  if (existsSync(file) && !f.force) { out(`verdict: ${file} is already there (the director may have added to it); nothing written (--force writes over it)`); return 1; }
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, md);
  const shown = relative(here, file);
  out(`verdict: wrote ${shown.startsWith('..') ? file : shown.replace(/\\/g, '/')}: ${counts}; nothing committed (add the day's follow-ups, then commit it)`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
