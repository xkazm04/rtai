// Lint plug-in (09 CH-05 contract): a typed const that holds packed arrays may not be read by a variable key.
//   const FINE: Dictionary[String, PackedInt32Array] = {"p70": [0, 1, 2]}
//   FINE[art]            the engine reads foreign memory (Godot 4.7.2)
// The const keeps the plain Array of the literal, the compiler takes it for the packed array of its type and
// reads whatever lies there. Numbers come back wrong and differ from launch to launch, a String falls over at
// once (exit 3221225477), numbers now and then: that was the crash of 30 December 2026 (n45 crash-trace: the
// smallest case in docs/night/2026-12-30/n45-crash-trace/). No warning, no script error. Safe: `.get(key)`,
// a literal key, a `static var` in place of the const, or elements that are packed consts by name ([STOCK, GRIP]).
import { existsSync, readFileSync } from 'node:fs';
import { join, relative, sep } from 'node:path';
import { walk } from '../../lib/repo.mjs';
import { codeOf } from './main-script-autoload.mjs';

export const name = 'const-packed-read';
const DECL = /^[ \t]*const[ \t]+(\w+)\s*:\s*(Dictionary\[[^\]=]*\bPacked\w+Array\s*\]|Array\[\s*Packed\w+Array\s*\])\s*=/gm;

/** Text without comments and string contents, line for line. */
export const bare = (text) => String(text).replace(/\r\n/g, '\n').split('\n').map(codeOf).join('\n');

/** The bracketed value that begins at or after `from`. */
function valueAt(code, from) {
  const start = code.slice(from).search(/[[{]/) + from;
  let depth = 0;
  for (let i = start; i < code.length; i++) {
    if ('[{('.includes(code[i])) depth++;
    else if (']})'.includes(code[i]) && --depth === 0) return code.slice(start + 1, i);
  }
  return '';
}

/** The risky consts of a script: [{name, array}] (`array`: an Array, whose loop reads the same wrong way). */
export function risky(code) {
  return [...code.matchAll(DECL)].filter((m) => valueAt(code, m.index + m[0].length).includes('['))
    .map((m) => ({ name: m[1], array: m[2].startsWith('Array') }));
}

/** [{line, read}] for each read of `consts` by a key that is no literal; `prefix` is '' or 'Class.'. */
export function reads(code, consts, prefix = '') {
  const out = [];
  for (const c of consts) {
    const own = `${prefix ? '(?<![\\w.])' : '(?<![\\w.]|const )'}${prefix.replace('.', '\\.')}${c.name}`;
    const by = new RegExp(`${own}\\[(?!\\s*(?:[&^]?["']|-?\\d+\\s*\\]))`, 'g');
    const loop = c.array ? new RegExp(`\\bfor\\s+\\w+(?:\\s*:\\s*\\w+)?\\s+in\\s+${own}\\s*:`, 'g') : null;
    for (const re of [by, loop].filter(Boolean)) {
      for (const m of code.matchAll(re)) out.push({ line: code.slice(0, m.index).split('\n').length, read: m[0].trim() });
    }
  }
  return out.sort((a, b) => a.line - b.line);
}

/** Issues over {path: text}: a const read in its own file, or as Class.CONST anywhere. */
export function find(files) {
  const all = Object.entries(files).map(([path, text]) => ({ path, code: bare(text) }));
  const shared = [];
  const hits = [];
  for (const f of all) {
    f.own = risky(f.code);
    const cls = /^class_name\s+(\w+)/m.exec(f.code)?.[1];
    if (cls && f.own.length) shared.push({ cls, consts: f.own });
  }
  for (const f of all) {
    hits.push(...reads(f.code, f.own).map((h) => ({ path: f.path, ...h })));
    for (const s of shared) if (f.code.includes(`${s.cls}.`)) hits.push(...reads(f.code, s.consts, `${s.cls}.`).map((h) => ({ path: f.path, ...h })));
  }
  return hits.map((h) => `${h.path}:${h.line}: \`${h.read}\`: a typed const of packed arrays read by a variable key: the engine reads foreign memory `
    + '(wrong numbers or a crash, Godot 4.7.2); use `.get(key)` or make it a `static var`');
}

export function check({ root }) {
  const project = join(root, 'project');
  if (!existsSync(project)) return { name, ok: true, issues: [], warnings: [] };
  const files = Object.fromEntries(walk(project, (n) => n.endsWith('.gd'), ['.godot', 'addons'])
    .map((abs) => [relative(root, abs).split(sep).join('/'), readFileSync(abs, 'utf8')]));
  const issues = find(files);
  return { name, ok: !issues.length, issues, warnings: [] };
}
