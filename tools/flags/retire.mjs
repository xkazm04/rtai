#!/usr/bin/env node
// Flag retirement (09 CH-02, protocol FP-7/FP-8 in tools/flags/README.md).
//   node tools/flags/retire.mjs --flag=--x            the dossier: row, code sites, before-only tests, tool/brief
//                                                     users, decision lines (open Re-check), hot/cold, FP-7 verdict
//   node tools/flags/retire.mjs --flag=--x --apply    marks the row retired (status, retired date, before_commit = HEAD)
// Retiring is FP-8: dossier, delete the before branch and the before-only tests, --apply, one DECISION line.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { ROOT, ownGdFiles, rel, walk } from '../lib/repo.mjs';
import { TABLE_REL, idOf } from './registry.mjs';

const git = (root, ...a) => {
  try {
    return execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 28 }).trim();
  } catch {
    return '';
  }
};

/** Literal hits of `flag` in `files` [{path, src}]: [{path, line, text, before}] (before: names a before value). */
export function sites(files, flag, beforeValues) {
  const out = [];
  const re = new RegExp(`"${flag.replace(/[-]/g, '\\-')}(?:=([^"]*))?"`, 'g');
  for (const { path, src } of files) {
    src.split('\n').forEach((text, i) => {
      for (const m of text.replace(/#.*$/, '').replace(/\/\/.*$/, '').matchAll(re)) {
        out.push({ path, line: i + 1, text: text.trim(), before: m[1] !== undefined && beforeValues.includes(m[1]) });
      }
    });
  }
  return out;
}

/** Pure. Tests and dev scripts that set or read a reader's static (`static var NAME ... "--x"` in a
 *  file declaring `class_name C`) as `C.NAME`, without naming the flag: they break when the static goes
 *  (wave 1b: test_throw_sync.gd toggled RigThrow.sync). [{path, line, text, via}] */
export function staticUsers(code, files) {
  const out = [];
  for (const s of code) {
    const m = /^\s*static var (\w+)\b/.exec(s.text);
    const src = files.find((f) => f.path === s.path)?.src ?? '';
    const cls = /^class_name\s+(\w+)/m.exec(src)?.[1];
    if (!m || !cls) continue;
    const via = `${cls}.${m[1]}`;
    for (const { path, src: text } of files) {
      text.split('\n').forEach((l, i) => { if (path !== s.path && l.includes(via)) out.push({ path, line: i + 1, text: l.trim(), via }); });
    }
  }
  return out;
}

/** Pure. {ready, reasons[]} under FP-7, from a dossier. */
export function verdict(d) {
  const reasons = [];
  if (!d.row) reasons.push('no row');
  else if (d.row.status === 'retired') reasons.push('already retired');
  else if (d.row.kind !== 'arm') reasons.push(`kind ${d.row.kind}: only arms retire (FP-7)`);
  if (d.row?.sim) reasons.push('sim: waits for a replay review (FP-7)');
  if (d.users.length) reasons.push(`${d.users.length} tool/brief/dev user(s) pass the before`);
  if (d.recheck.length) reasons.push(`${d.recheck.length} open Re-check line(s) name it`);
  if (d.hot.length) reasons.push(`reading file(s) on an active branch: ${d.hot.join(', ')}`);
  return { ready: !reasons.length, reasons };
}

/** What every dossier reads, loaded once (census --doc builds one for all arms). */
export function context(root = ROOT, branches = null) {
  const toolFiles = [...walk(join(root, 'tools'), (n) => n.endsWith('.mjs') && !n.endsWith('.test.mjs')),
    ...(existsSync(join(root, 'evidence/briefs')) ? walk(join(root, 'evidence/briefs'), () => true) : [])]
    .map((f) => ({ path: rel(f), src: readFileSync(f, 'utf8') }));
  const head = git(root, 'rev-parse', '--abbrev-ref', 'HEAD');
  const active = (branches ?? git(root, 'branch', '--format=%(refname:short)', '--list', 'wk-*').split('\n').filter(Boolean)).filter((b) => b !== head);
  const touched = new Set(active.flatMap((b) => git(root, 'diff', '--name-only', `int-week...${b}`).split('\n').filter(Boolean)));
  return {
    table: JSON.parse(readFileSync(join(root, TABLE_REL), 'utf8')),
    gd: ownGdFiles().map((f) => ({ path: rel(f), src: readFileSync(f, 'utf8') })),
    toolFiles,
    decisions: existsSync(join(root, 'docs/decisions.md')) ? readFileSync(join(root, 'docs/decisions.md'), 'utf8').split('\n') : [],
    touched,
  };
}

export function dossier(flag, root = ROOT, branches = null, ctx = context(root, branches)) {
  const { table, gd, toolFiles, decisions, touched } = ctx;
  const row = table.flags[idOf(flag)] ?? null;
  const befores = row?.before ? row.before.split('|') : ['off'];
  const code = sites(gd.filter((f) => !f.path.startsWith('project/tests/')), flag, befores);
  const tests = sites(gd.filter((f) => f.path.startsWith('project/tests/')), flag, befores);
  const devBefore = code.filter((s) => s.path.startsWith('project/dev/') && s.before);
  const users = [...sites(toolFiles, flag, befores).filter((s) => s.before), ...devBefore];
  const named = decisions.filter((l) => l.includes(flag));
  const recheck = named.filter((l) => /Re-check/i.test(l) && !/Re-check[^.]*\b(done|resolved|closed)\b/i.test(l));
  const readers = [...new Set(code.filter((s) => !s.path.startsWith('project/dev/')).map((s) => s.path))];
  const hot = readers.filter((p) => touched.has(p));
  const last = Object.fromEntries(readers.map((p) => [p, git(root, 'log', '-1', '--format=%cs %h', '--', p)]));
  const statics = staticUsers(code, gd);
  return { flag, row, code, tests, statics, users, decisions: named.length, recheck, readers, last, hot };
}

/** Marks the row retired; a flag read straight from the OS args (no row yet, CH-01c) gets a retired row
 *  so its literal stays recorded (FP-9). `area` is needed then. */
export function apply(flag, root = ROOT, today = new Date().toISOString().slice(0, 10), area = null) {
  const path = join(root, TABLE_REL);
  const table = JSON.parse(readFileSync(path, 'utf8'));
  if (!table.flags[idOf(flag)]) {
    if (!area) throw new Error(`${flag}: no row; pass --area=<NN> to create its retired row`);
    table.flags[idOf(flag)] = { area, before: 'off', default: 'on', flag, kind: 'arm', note: 'read straight from the OS args; no row before its retirement', sim: false };
  }
  const row = table.flags[idOf(flag)];
  Object.assign(row, { before_commit: git(root, 'rev-parse', '--short=9', 'HEAD'), retired: today, status: 'retired' });
  writeFileSync(path, canonicalJson(table));
  return row;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const flag = process.argv.find((a) => a.startsWith('--flag='))?.slice(7);
  if (!flag) {
    console.error('usage: node tools/flags/retire.mjs --flag=--x [--apply]');
    process.exit(2);
  }
  if (process.argv.includes('--apply')) {
    const row = apply(flag, ROOT, undefined, process.argv.find((a) => a.startsWith('--area='))?.slice(7) ?? null);
    console.log(`retire: ${flag} retired ${row.retired}, before = ${row.before_commit}`);
    process.exit(0);
  }
  const d = dossier(flag);
  const v = verdict(d);
  console.log(`${flag}: ${d.row ? `${d.row.kind}, area ${d.row.area}, before ${JSON.stringify(d.row.before ?? null)}, sim ${d.row.sim}` : 'NO ROW'}`);
  for (const s of d.code) console.log(`  code ${s.path}:${s.line}${s.before ? ' [before]' : ''}  ${s.text}`);
  for (const s of d.tests) console.log(`  test ${s.path}:${s.line}${s.before ? ' [before]' : ''}`);
  for (const s of d.statics) console.log(`  static ${s.path}:${s.line} (${s.via})`);
  for (const s of d.users) console.log(`  user ${s.path}:${s.line}`);
  for (const [p, l] of Object.entries(d.last)) console.log(`  last ${p}: ${l}`);
  console.log(`  decisions naming it: ${d.decisions}, open Re-check: ${d.recheck.length}`);
  console.log(`${v.ready ? 'READY' : 'NOT READY'}${v.reasons.length ? `: ${v.reasons.join('; ')}` : ''}`);
}
