// Lint plug-in (09 CH-05 contract): the condition of an `assert` may only look, never do.
//   assert(sheet.decompress() == OK)     a release build drops the whole line: nothing is decompressed there
//   var err: Error = sheet.decompress()  the work is done in both builds,
//   assert(err == OK)                    and only the question is dropped
// So the editor's build and the one a player gets run different code, and no test sees it (n45 release-look).
// A call in the condition passes when it is a plain read: an engine read listed in READS or named is_/has_/get_...,
// a type's constructor, or a function of our own whose every definition of that name is one `return` of plain
// reads. Everything else is named. `dev/` and `tests/` are not judged: they are no part of the shipped game.
import { existsSync, readFileSync } from 'node:fs';
import { join, relative, sep } from 'node:path';
import { walk } from '../../lib/repo.mjs';
import { bare } from './const-packed-read.mjs';

export const name = 'assert-effects';
/** Engine functions and methods that only look (names without is_/has_/get_/can_/begins_/ends_). */
export const READS = new Set(('abs absf absi all any approx ceil ceili clamp clampf clampi contains count cross deg_to_rad distance_squared_to '
  + 'distance_to dot duplicate encloses filter find find_key floor floori fmod fposmod front back get has hash intersects is_empty join keys left length '
  + 'length_squared lerp lerpf map match max maxf maxi min minf mini near path_join posmod pow rad_to_deg range reduce rfind '
  + 'right round roundi sign signf signi size slice snapped snappedf split sqrt str strip_edges substr to_float to_int to_lower to_upper '
  + 'type_string typeof values file_exists dir_exists dir_exists_absolute file_exists_at_path').split(' '));
const PREFIX = /^(is|has|get|can|begins|ends)_/;
/** Words that stand before a bracket and call nothing. */
const WORDS = new Set(['and', 'or', 'not', 'in', 'is', 'as', 'if', 'else', 'return', 'func', 'await']);

/** The text between the bracket at `open` and its partner. */
function inside(code, open) {
  let depth = 0;
  for (let i = open; i < code.length; i++) {
    if ('([{'.includes(code[i])) depth++;
    else if (')]}'.includes(code[i]) && --depth === 0) return code.slice(open + 1, i);
  }
  return code.slice(open + 1);
}

/** The first argument: what stands before the comma that is in no bracket. */
export function condition(args) {
  let depth = 0;
  for (let i = 0; i < args.length; i++) {
    if ('([{'.includes(args[i])) depth++;
    else if (')]}'.includes(args[i])) depth--;
    else if (args[i] === ',' && depth === 0) return args.slice(0, i);
  }
  return args;
}

/** The names called in `code` ('await' too: it waits in one build and not in the other). */
export function calls(code) {
  const out = [...code.matchAll(/(?<![\w])([A-Za-z_]\w*)\s*\(/g)].map((m) => m[1]).filter((n) => !WORDS.has(n));
  return /\bawait\b/.test(code) ? ['await', ...out] : out;
}

/** {name: [body]} of every function in the scripts (`body`: its code, its own line left out). */
export function functions(codes) {
  const out = new Map();
  for (const code of codes) {
    for (const m of code.matchAll(/^([ \t]*)(?:static\s+)?func\s+(\w+)\s*\(/gm)) {
      const open = m.index + m[0].length - 1;
      const head = open + inside(code, open).length + 2;
      const from = code.indexOf(':', head + (/^\s*->\s*[\w.[\], ]+/.exec(code.slice(head))?.[0].length ?? 0)) + 1;
      const end = new RegExp(`\\n(?![ \\t]*(?:\\n|$))(?!${m[1]}[ \\t])`, 'g');
      end.lastIndex = from;
      out.set(m[2], [...(out.get(m[2]) ?? []), code.slice(from, end.exec(code)?.index ?? code.length).trim()]);
    }
  }
  return out;
}

/** One `return`, nothing before it, nothing set in it. */
const looks = (body) => /^return\b/.test(body) && !/\n\s*(?:return|var|if|for|while)\b/.test(body);

/** A judge of names over `own` functions: true when a call of that name does nothing but look. */
export function reader(own) {
  const known = new Map();
  const plain = (n) => {
    if (known.has(n)) return known.get(n);
    known.set(n, true); // a function that calls itself is judged by the rest of it
    const bodies = READS.has(n) ? null : own.get(n);
    const ok = bodies ? bodies.every((b) => looks(b) && calls(b).every(plain)) : READS.has(n) || PREFIX.test(n) || /^[A-Z]/.test(n);
    known.set(n, ok);
    return ok;
  };
  return plain;
}

/** Issues over {path: text}; only the files `judged` says yes to are read for asserts, all of them for functions. */
export function find(files, judged = () => true) {
  const all = Object.entries(files).map(([path, text]) => ({ path, code: bare(text) }));
  const plain = reader(functions(all.map((f) => f.code)));
  const out = [];
  for (const { path, code } of all.filter((f) => judged(f.path))) {
    for (const m of code.matchAll(/(?<![\w.])assert\s*\(/g)) {
      const does = [...new Set(calls(condition(inside(code, m.index + m[0].length - 1))).filter((n) => !plain(n)))];
      if (!does.length) continue;
      const what = does.map((n) => (n === 'await' ? 'await' : `${n}()`)).join(', ');
      out.push(`${path}:${code.slice(0, m.index).split('\n').length}: assert calls ${what}: a release build drops the line with the call in it; `
        + 'do the work before it (`var err: Error = ...`) and assert the result, or name a plain read in READS (tools/lint/checks/assert_effects.mjs)');
    }
  }
  return out;
}

const SHIPPED = (path) => !/^project\/(dev|tests)\//.test(path);

export function check({ root }) {
  const project = join(root, 'project');
  if (!existsSync(project)) return { name, ok: true, issues: [], warnings: [] };
  const files = Object.fromEntries(walk(project, (n) => n.endsWith('.gd'), ['.godot', 'addons', 'tests'])
    .map((abs) => [relative(root, abs).split(sep).join('/'), readFileSync(abs, 'utf8')]));
  const issues = find(files, SHIPPED);
  return { name, ok: !issues.length, issues, warnings: [] };
}
