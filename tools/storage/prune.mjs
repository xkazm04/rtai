#!/usr/bin/env node
// Retention for local output git does not keep (owner, 2026-12-20, after the GitHub LFS quota: 7 days for runs,
// 14 for evidence media). Dry run by default; `node tools/night/night.mjs clean --apply` runs it after a night.
//   node tools/storage/prune.mjs [--apply] [--build-days=7] [--media-days=14]
// build  each build/<name>/ folder whose NEWEST file is older than --build-days goes whole. Never build/evidence/
//        (PoF reads it), build/export/ (the release build) or build/lint-cache/ (a few KB that spare a full re-lint),
//        nor a folder holding a .keep, a link or a tracked file.
// media  untracked png/jpg/webp/mp4/wav/ogg under evidence/ older than --media-days, unless a tracked text file
//        names it or a folder above it (`evidence/...` anywhere; a Markdown link or src relative to its .md), or a
//        .keep sits in its folder or above it (up to evidence/).
// Never removed: a tracked file, a symlink or junction (never followed either), anything resolving outside the
// repo. Exit: 0 (the last line is the verdict), 2 usage or not a repo.
import { spawnSync } from 'node:child_process';
import { existsSync, lstatSync, readdirSync, readFileSync, realpathSync, rmSync } from 'node:fs';
import { join, posix, relative, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export const MEDIA = /\.(png|jpe?g|webp|mp4|wav|ogg)$/i;
export const PROTECTED_BUILD = new Set(['evidence', 'export', 'lint-cache']);
const DAY = 86400000;
const SHOWN = 25;
const USAGE = 'usage: node tools/storage/prune.mjs [--apply] [--build-days=<days, 1 or more>] [--media-days=<days, 1 or more>]';
const mb = (bytes) => Math.round(bytes / 1048576);
const days = (ms) => `${(ms / DAY).toFixed(1)} d`;

export function parseArgs(argv) {
  const o = { apply: false, buildDays: 7, mediaDays: 14 };
  for (const a of argv) {
    let m;
    if (a === '--apply') o.apply = true;
    else if ((m = /^--build-days=([1-9]\d*)$/.exec(a))) o.buildDays = Number(m[1]);
    else if ((m = /^--media-days=([1-9]\d*)$/.exec(a))) o.mediaDays = Number(m[1]);
    else return { error: `prune: bad argument ${a}` };
  }
  return o;
}

/** git in `root`: {ok, stdout}. A failed git (or no match for grep) is ok:false. */
export function gitIn(root, args) {
  const r = spawnSync('git', ['-C', root, ...args], { encoding: 'utf8', maxBuffer: 1 << 28, windowsHide: true });
  return { ok: r.status === 0, stdout: r.stdout ?? '' };
}

const relOf = (root, abs) => relative(root, abs).split(sep).join('/');

/** Files under `dir`, never through a link: {files: [{abs, rel, mtimeMs, bytes}], links: [rel]}. */
export function scan(dir, root) {
  const files = [];
  const links = [];
  const stack = [dir];
  while (stack.length) {
    const d = stack.pop();
    let entries = [];
    try { entries = readdirSync(d); } catch { continue; }
    for (const name of entries) {
      const abs = join(d, name);
      let st;
      try { st = lstatSync(abs); } catch { continue; }
      if (st.isSymbolicLink()) links.push(relOf(root, abs));
      else if (st.isDirectory()) stack.push(abs);
      else if (st.isFile()) files.push({ abs, rel: relOf(root, abs), mtimeMs: st.mtimeMs, bytes: st.size });
    }
  }
  return { files, links };
}

/** Every evidence/ path a tracked text file names: root-relative anywhere, or relative to a Markdown file. */
export function citedPaths(root, run = gitIn) {
  const cited = new Set();
  const add = (p) => { const clean = p.replace(/[.,;:)]+$/, '').replace(/\/+$/, ''); if (clean.startsWith('evidence/')) cited.add(clean); };
  for (const line of run(root, ['grep', '-I', '-h', '-o', '-E', 'evidence/[A-Za-z0-9_.@+=-][A-Za-z0-9_./@+=-]*']).stdout.split('\n')) if (line) add(line);
  for (const md of run(root, ['ls-files', '-z', '--', '*.md']).stdout.split('\0').filter(Boolean)) {
    let text = '';
    try { text = readFileSync(join(root, md), 'utf8'); } catch { continue; }
    for (const m of text.matchAll(/\]\(\s*<?([^)\s>]+)|\bsrc=["']([^"']+)["']/g)) {
      const target = decodeURI((m[1] ?? m[2]).split('#')[0]);
      if (!target || /^[a-z][a-z0-9+.-]*:/i.test(target) || target.startsWith('/')) continue;
      add(posix.normalize(posix.join(posix.dirname(md), target)));
    }
  }
  return cited;
}

/** True when `rel` or a folder above it is in `cited`. */
export function isCited(rel, cited) {
  for (let p = rel; p.includes('/'); p = p.slice(0, p.lastIndexOf('/'))) if (cited.has(p)) return true;
  return false;
}

/** True when a .keep sits in `rel`'s folder or above it, up to and including `top` (a root-relative folder). */
export function isPinned(root, rel, top) {
  for (let p = posix.dirname(rel); ; p = posix.dirname(p)) {
    if (existsSync(join(root, p, '.keep'))) return true;
    if (p === top || p === '.' || !p.startsWith(`${top}/`)) return false;
  }
}

/** The removal guard: inside root/build or root/evidence, at least two levels deep, not a link, resolving inside root. */
export function safeToRemove(root, abs) {
  const rel = relOf(root, abs);
  if (!/^(build|evidence)\/[^/]+/.test(rel) || rel.split('/').some((s) => s === '..')) return false;
  try {
    if (lstatSync(abs).isSymbolicLink()) return false;
    const real = realpathSync(abs);
    return real.toLowerCase().startsWith(realpathSync(root).toLowerCase() + sep);
  } catch { return false; }
}

/** The build folders: [{name, rel, abs, verdict: 'stale'|reason, ageMs, bytes}]. */
export function surveyBuild(root, tracked, now, buildDays) {
  const build = join(root, 'build');
  if (!existsSync(build)) return [];
  const rows = [];
  for (const name of readdirSync(build).sort()) {
    if (PROTECTED_BUILD.has(name)) continue;
    const abs = join(build, name);
    const rel = `build/${name}`;
    let st;
    try { st = lstatSync(abs); } catch { continue; }
    if (st.isSymbolicLink()) { rows.push({ name, rel, abs, verdict: 'kept: a link, never followed', ageMs: 0, bytes: 0 }); continue; }
    if (!st.isDirectory()) continue;
    const { files, links } = scan(abs, root);
    const bytes = files.reduce((s, f) => s + f.bytes, 0);
    const ageMs = now - files.reduce((m, f) => Math.max(m, f.mtimeMs), st.mtimeMs);
    let verdict = 'stale';
    if (links.length) verdict = `kept: holds a link (${links[0]})`;
    else if (files.some((f) => tracked.has(f.rel))) verdict = 'kept: holds a tracked file';
    else if (files.some((f) => f.rel.endsWith('/.keep'))) verdict = 'kept: pinned (.keep)';
    else if (ageMs < buildDays * DAY) verdict = 'kept: young';
    rows.push({ name, rel, abs, verdict, ageMs, bytes });
  }
  return rows;
}

/** Untracked evidence media: [{rel, abs, verdict: 'stale'|'cited'|'pinned'|'young', ageMs, bytes}]. */
export function surveyMedia(root, tracked, cited, now, mediaDays) {
  const evidence = join(root, 'evidence');
  if (!existsSync(evidence)) return [];
  return scan(evidence, root).files.filter((f) => MEDIA.test(f.rel) && !tracked.has(f.rel)).map((f) => {
    const ageMs = now - f.mtimeMs;
    const verdict = isCited(f.rel, cited) ? 'cited' : isPinned(root, f.rel, 'evidence') ? 'pinned' : ageMs < mediaDays * DAY ? 'young' : 'stale';
    return { ...f, verdict, ageMs };
  });
}

export function main(argv, { out = console.log, err = console.error, root = ROOT, now = Date.now(), run = gitIn } = {}) {
  const o = parseArgs(argv);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const top = run(root, ['rev-parse', '--show-toplevel']);
  if (!top.ok) { err(`prune: ${root} is not a git repository\n${USAGE}`); return 2; }
  const tracked = new Set(run(root, ['ls-files', '-z', '--', 'build', 'evidence']).stdout.split('\0').filter(Boolean));
  const remove = (abs, recursive) => {
    if (!safeToRemove(root, abs)) return ' NOT REMOVED (guard)';
    try { rmSync(abs, { recursive, force: false }); return ' REMOVED'; } catch (e) { return ` NOT REMOVED (${e.code ?? e.message})`; }
  };
  let gone = 0;
  let freed = 0;

  const builds = surveyBuild(root, tracked, now, o.buildDays);
  const staleBuilds = builds.filter((b) => b.verdict === 'stale');
  for (const b of builds) {
    const done = o.apply && b.verdict === 'stale' ? remove(b.abs, true) : '';
    if (done === ' REMOVED') { gone++; freed += b.bytes; }
    out(`prune: build  ${b.verdict === 'stale' ? 'stale' : b.verdict}  ${days(b.ageMs)}  ${String(mb(b.bytes)).padStart(6)} MB  ${b.rel}/${done}`);
  }

  const media = surveyMedia(root, tracked, citedPaths(root, run), now, o.mediaDays);
  const staleMedia = media.filter((m) => m.verdict === 'stale');
  staleMedia.forEach((m, i) => {
    const done = o.apply ? remove(m.abs, false) : '';
    if (done === ' REMOVED') { gone++; freed += m.bytes; }
    if (i < SHOWN || (done && done !== ' REMOVED')) out(`prune: media  stale  ${days(m.ageMs)}  ${String(mb(m.bytes)).padStart(6)} MB  ${m.rel}${done}`);
  });
  if (staleMedia.length > SHOWN) out(`prune: media  ... and ${staleMedia.length - SHOWN} more stale file(s)`);

  const count = (v) => media.filter((m) => m.verdict === v).length;
  const sum = (rows) => mb(rows.reduce((s, r) => s + r.bytes, 0));
  out(`prune: ${o.apply ? 'DONE' : 'DRY RUN'}: build ${staleBuilds.length} of ${builds.length} folder(s) older than ${o.buildDays} d, ${sum(staleBuilds)} MB; `
    + `media ${staleMedia.length} of ${media.length} untracked file(s) older than ${o.mediaDays} d, ${sum(staleMedia)} MB `
    + `(kept: ${count('cited')} cited, ${count('pinned')} pinned, ${count('young')} young)`
    + (o.apply ? `; removed ${gone}, ${mb(freed)} MB freed` : '; --apply removes what is stale'));
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
