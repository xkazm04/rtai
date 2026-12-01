#!/usr/bin/env node
// po-lint (LOC-01..06): our reviewed PO files against the code that names their keys.
//   missing    a static key in boot/core/features/dev/test_menu/dev/range code has no msgid in en.po
//   weapon     an id in weapons.json or melee_weapons.json has no WEAPON__<ID> msgid
//   placeholder  a key's {name} and %x sets differ between locales, or a KEY@joke from its KEY
//   plural     a file's Plural-Forms header is not one of the whitelisted exact GNU strings (LOC-03)
//   joke-base  a KEY@joke msgid with no KEY msgid (LOC-06)
//   duplicate  a msgid twice in one file
//   drift      a code fallback (`&"KEY", "English"`) differs from en.po's msgstr for KEY
// Usage: node tools/po_lint/po_lint.mjs [--report] [--fix] [--json]
//   --report lists every issue and exits 0 (the day-1 inventory); default exits 1 on any issue.
//   --fix rewrites each PO with its entries sorted by msgid (header first, comments kept with
//   their entry) and exits as the default does on what remains.
import { readdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export const PLURAL_WHITELIST = new Set([
  'nplurals=1; plural=0;',
  'nplurals=2; plural=(n != 1);',
  'nplurals=2; plural=(n > 1);',
  'nplurals=3; plural=(n==1) ? 0 : (n>=2 && n<=4) ? 1 : 2;',
  'nplurals=3; plural=(n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2);',
  'nplurals=3; plural=(n==1 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2);',
]);
export const CODE_ROOTS = ['boot', 'core', 'features', 'dev/test_menu', 'dev/range'];
const KEY_RE = /&?"([A-Z][A-Z0-9]*__[A-Z0-9_]+)"/g;
const JOKE = '@joke';

/** Unescapes a PO string body ("a\"b\n" -> a"b + newline). */
function unq(s) {
  return s.replace(/\\(.)/g, (_, c) => ({ n: '\n', t: '\t', '"': '"', '\\': '\\' })[c] ?? c);
}

/** {header: {Name: value}, entries: [{id, str, line, block}]}; `block` is the raw text of the
 *  entry with its leading comments, so --fix can move it whole. */
export function parsePo(text) {
  const blocks = text.replace(/\r\n/g, '\n').split(/\n{2,}/).filter((b) => b.trim() !== '');
  const entries = [];
  let header = {};
  let line = 1;
  let offset = 0;
  const src = text.replace(/\r\n/g, '\n');
  for (const block of blocks) {
    const at = src.indexOf(block, offset);
    line = src.slice(0, at).split('\n').length;
    offset = at + block.length;
    const id = field(block, 'msgid');
    const str = field(block, 'msgstr');
    if (id === null) continue;
    if (id === '') {
      header = Object.fromEntries(str.split('\n').filter(Boolean).map((h) => {
        const i = h.indexOf(':');
        return [h.slice(0, i).trim(), h.slice(i + 1).trim()];
      }));
      continue;
    }
    entries.push({ id, str: str ?? '', line, block });
  }
  return { header, entries };
}

function field(block, name) {
  const lines = block.split('\n');
  const start = lines.findIndex((l) => l.startsWith(`${name} "`));
  if (start < 0) return null;
  let out = unq(lines[start].slice(name.length + 2, -1));
  for (let i = start + 1; i < lines.length && lines[i].startsWith('"'); i++) out += unq(lines[i].slice(1, -1));
  return out;
}

/** The placeholder multiset of a message: `{name}` and printf `%d`/`%s`/`%.1f` (not `%%`). */
export function placeholders(s) {
  const named = [...s.matchAll(/\{([a-z_][a-z0-9_]*)\}/gi)].map((m) => `{${m[1]}}`);
  const printf = [...s.replaceAll('%%', '').matchAll(/%[-+ 0#]*\d*(?:\.\d+)?[sdfixX]/g)].map((m) => m[0]);
  return [...named, ...printf].sort().join(' ');
}

/** Code fallbacks: [{key, english, at}] for every `&"KEY", "English"` pair (resolve/_t/_mark). */
export function fallbacks(files) {
  const out = [];
  const re = /&"([A-Z][A-Z0-9]*__[A-Z0-9_]+)",\s*"((?:[^"\\]|\\.)*)"/g;
  for (const { path, src } of files) {
    for (const m of src.matchAll(re)) {
      if (/\belse\s+$/.test(src.slice(Math.max(0, m.index - 8), m.index))) continue; // `&"A" if c else &"B", "a" if c else "b"`
      const line = src.slice(0, m.index).split('\n').length;
      out.push({ key: m[1], english: unq(m[2]), at: `${path}:${line}` });
    }
  }
  return out;
}

/** Static keys named by code: Map key -> ['path:line', ...]. A literal ending `__` is a prefix
 *  built at run time (RANGE__KIND__ + kind) and is skipped. */
export function staticKeys(files) {
  const out = new Map();
  for (const { path, src } of files) {
    src.split('\n').forEach((text, i) => {
      const code = text.replace(/#.*$/, '');
      for (const m of code.matchAll(KEY_RE)) {
        if (m[1].endsWith('_')) continue;
        if (!out.has(m[1])) out.set(m[1], []);
        out.get(m[1]).push(`${path}:${i + 1}`);
      }
    });
  }
  return out;
}

/** WEAPON__<ID> for every weapon and melee row. */
export function weaponKeys(tables) {
  const ids = [];
  for (const t of tables) {
    const rows = t?.weapons ?? {};
    for (const id of Array.isArray(rows) ? rows.map((r) => r.id) : Object.keys(rows)) ids.push(id);
  }
  return ids.map((id) => `WEAPON__${id.toUpperCase().replace(/[^A-Z0-9]+/g, '_')}`);
}

/** Every issue as {cls, file, line, key, msg}. `pos` is [{locale, path, text}], en first. */
export function lint({ pos, codeFiles, tables }) {
  const issues = [];
  const parsed = pos.map((p) => ({ ...p, ...parsePo(p.text) }));
  const en = parsed.find((p) => p.locale === 'en');
  const enIds = new Map((en?.entries ?? []).map((e) => [e.id, e]));
  for (const [key, where] of staticKeys(codeFiles)) {
    if (!enIds.has(key)) issues.push({ cls: 'missing', file: where[0].split(':')[0], line: +where[0].split(':')[1], key, msg: `not in en.po (${where.length} site${where.length > 1 ? 's' : ''})` });
  }
  for (const f of fallbacks(codeFiles)) {
    const e = enIds.get(f.key);
    if (e && e.str !== f.english) issues.push({ cls: 'drift', file: f.at.split(':')[0], line: +f.at.split(':')[1], key: f.key, msg: `code "${f.english}" vs en.po "${e.str}"` });
  }
  for (const key of weaponKeys(tables)) {
    if (!enIds.has(key)) issues.push({ cls: 'weapon', file: en?.path ?? 'en.po', line: 0, key, msg: 'weapon row with no name key' });
  }
  for (const p of parsed) {
    const plural = p.header['Plural-Forms'];
    if (!PLURAL_WHITELIST.has(plural)) issues.push({ cls: 'plural', file: p.path, line: 1, key: '', msg: `Plural-Forms "${plural ?? ''}" is not whitelisted` });
    const seen = new Map();
    for (const e of p.entries) {
      if (seen.has(e.id)) issues.push({ cls: 'duplicate', file: p.path, line: e.line, key: e.id, msg: `also at line ${seen.get(e.id)}` });
      seen.set(e.id, e.line);
    }
    for (const e of p.entries) {
      if (!e.id.endsWith(JOKE)) continue;
      const base = p.entries.find((b) => b.id === e.id.slice(0, -JOKE.length));
      if (!base) issues.push({ cls: 'joke-base', file: p.path, line: e.line, key: e.id, msg: 'no base key' });
      else if (placeholders(base.str) !== placeholders(e.str)) issues.push({ cls: 'placeholder', file: p.path, line: e.line, key: e.id, msg: `{${placeholders(e.str)}} vs base {${placeholders(base.str)}}` });
    }
    if (p === en) continue;
    for (const e of p.entries) {
      const ref = enIds.get(e.id);
      if (ref && e.str !== '' && placeholders(ref.str) !== placeholders(e.str)) issues.push({ cls: 'placeholder', file: p.path, line: e.line, key: e.id, msg: `{${placeholders(e.str)}} vs en {${placeholders(ref.str)}}` });
    }
  }
  return issues;
}

/** The PO text with its entries sorted by msgid; the header block stays first. */
export function sortPo(text) {
  const src = text.replace(/\r\n/g, '\n');
  const blocks = src.split(/\n{2,}/).filter((b) => b.trim() !== '').map((b) => b.replace(/\s+$/, ''));
  const head = blocks.filter((b) => field(b, 'msgid') === '' || field(b, 'msgid') === null);
  const rest = blocks.filter((b) => field(b, 'msgid'));
  rest.sort((a, b) => (field(a, 'msgid') < field(b, 'msgid') ? -1 : field(a, 'msgid') > field(b, 'msgid') ? 1 : 0));
  return `${[...head, ...rest].join('\n\n')}\n`;
}

function walk(dir, out = []) {
  if (!existsSync(dir)) return out;
  for (const d of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, d.name);
    if (d.isDirectory()) walk(p, out);
    else if (d.name.endsWith('.gd')) out.push(p);
  }
  return out;
}

/** Reads the repo: the PO files, the code roots and the two weapon tables. */
export function readRepo(root = ROOT) {
  const proj = join(root, 'project');
  const locDir = join(proj, 'data', 'loc');
  const pos = readdirSync(locDir).filter((f) => f.endsWith('.po')).sort((a, b) => (a === 'en.po' ? -1 : b === 'en.po' ? 1 : a.localeCompare(b)))
    .map((f) => ({ locale: f.slice(0, -3), path: relative(root, join(locDir, f)).replaceAll('\\', '/'), text: readFileSync(join(locDir, f), 'utf8') }));
  const codeFiles = CODE_ROOTS.flatMap((r) => walk(join(proj, r)))
    .map((p) => ({ path: relative(root, p).replaceAll('\\', '/'), src: readFileSync(p, 'utf8') }));
  const tables = ['weapons.json', 'melee_weapons.json'].map((t) => JSON.parse(readFileSync(join(proj, 'data', 'tables', t), 'utf8')));
  return { pos, codeFiles, tables };
}

/** The lint plug-in shape: {name, ok, issues: ['file:line message']}. */
export function poLintCheck(root = ROOT) {
  const issues = lint(readRepo(root)).map((i) => `${i.file}:${i.line} ${i.cls} ${i.key} ${i.msg}`.replace(/  +/g, ' '));
  return { name: 'po-lint', ok: !issues.length, issues };
}

function main(argv) {
  const repo = readRepo();
  if (argv.includes('--fix')) {
    for (const p of repo.pos) {
      const sorted = sortPo(p.text);
      if (sorted !== p.text.replace(/\r\n/g, '\n')) writeFileSync(join(ROOT, p.path), sorted);
      p.text = sorted;
    }
  }
  const issues = lint(repo);
  if (argv.includes('--json')) process.stdout.write(`${JSON.stringify({ schema: 'gtai.po-lint/1', issues }, null, 2)}\n`);
  else {
    for (const i of issues) console.log(`${i.file}:${i.line} ${i.cls} ${i.key} ${i.msg}`);
    const by = Object.entries(issues.reduce((a, i) => ({ ...a, [i.cls]: (a[i.cls] ?? 0) + 1 }), {}));
    console.log(issues.length ? `po-lint: ${issues.length} issue(s): ${by.map(([k, v]) => `${k} ${v}`).join(', ')}` : 'po-lint: ok');
  }
  return argv.includes('--report') || !issues.length ? 0 : 1;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) process.exit(main(process.argv.slice(2)));
