// LaunchArgs (project/boot/launch_args.gd) keeps only the live rows of the flag registry
// (project/data/tables/launch_flags.json, 09 CH-01; before it, a KNOWN_FLAGS const), so
// `LaunchArgs.value("--x")` for a flag missing there is "" on every run and `has()` is false: a dev
// before-flag read that way never fires, and nothing says so (n15 combat FRICTION, 2026-11-11: a
// before/after came out byte-identical). This check names every such read at commit time.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT, ownGdFiles, rel } from '../lib/repo.mjs';
import { TABLE_REL, isKnown, readRegistry } from '../flags/registry.mjs';

export const NAME = 'launch-flags';
export const LAUNCH_ARGS = 'project/boot/launch_args.gd';

/** The string literals inside `const KNOWN_FLAGS ... = [ ... ]` (comments dropped). */
export function knownFlags(src) {
  const m = /const KNOWN_FLAGS[^=]*=\s*\[([\s\S]*?)\n\]/.exec(src);
  if (!m) return null;
  const body = m[1].split('\n').map((l) => l.replace(/#.*$/, '')).join('\n');
  return new Set([...body.matchAll(/"([^"]+)"/g)].map((x) => x[1]));
}

/** Each `LaunchArgs.value|has(<arg>)` in `src` as {line, call, flag}; a bare NAME argument is
 *  resolved through a `const NAME ... = "--x"` in the same file (unresolved ones are skipped). */
export function flagReads(src) {
  const consts = new Map([...src.matchAll(/^\s*const\s+([A-Z][A-Z0-9_]*)\b[^=\n]*=\s*"([^"]*)"/gm)].map((x) => [x[1], x[2]]));
  const reads = [];
  src.split('\n').forEach((text, i) => {
    const code = text.replace(/#.*$/, '');
    for (const m of code.matchAll(/LaunchArgs\.(value|has)\(\s*(?:"([^"]*)"|([A-Z][A-Z0-9_]*))\s*\)/g)) {
      const flag = m[2] ?? consts.get(m[3]);
      if (flag !== undefined) reads.push({ line: i + 1, call: m[1], flag });
    }
  });
  return reads;
}

/** Issues for reads of flags not known; `known` is a Set of flags or a predicate. `files` is
 *  [{path, src}]. Tests are skipped: they may re-parse LaunchArgs with made-up args on purpose. */
export function unknownReads(files, known) {
  const has = typeof known === 'function' ? known : (f) => known.has(f);
  const issues = [];
  for (const { path, src } of files) {
    if (path.startsWith('project/tests/')) continue;
    for (const r of flagReads(src)) {
      if (has(r.flag)) continue;
      issues.push(`${path}:${r.line}: LaunchArgs.${r.call}("${r.flag}") reads a flag with no live row in ${TABLE_REL}: it is "" on every run; add a row (tools/flags/README.md FP-2)`);
    }
  }
  return issues;
}

const LITERAL = /"(--[a-z0-9][a-z0-9-]*)(?:=([^"\\]*))?"/g;

/** FP-9 + exact values (09 CH-01c): a retired flag's literal anywhere in project code fails (it would be
 *  an unknown arg); an exact `"--x=v"` literal in shipped code whose row lists `values` without v fails
 *  (a typo such as `"--x=offf"` never matches). Tests are skipped: they plant bad args on purpose. */
export function literalIssues(files, reg) {
  const issues = [];
  const byFlag = new Map(Object.values(reg.rows).map((r) => [r.flag, r]));
  for (const { path, src } of files) {
    if (path.startsWith('project/tests/')) continue;
    src.split('\n').forEach((text, i) => {
      for (const m of text.replace(/#.*$/, '').matchAll(LITERAL)) {
        const row = byFlag.get(m[1]);
        if (!row) {
          // CH-01c: every flag literal in shipped code has a row (or a family covering it)
          if (/^project\/(boot|core|features|quests)\//.test(path) && !isKnown(reg, m[1])) {
            issues.push(`${path}:${i + 1}: "${m[1]}" has no row in ${TABLE_REL} (FP-1: add one, FP-2 fields)`);
          }
          continue;
        }
        if (row.status === 'retired') {
          issues.push(`${path}:${i + 1}: "${m[1]}" was retired ${row.retired} (before = ${row.before_commit}); drop the literal (FP-9)`);
        } else if (m[2] && Array.isArray(row.values) && row.values.length && !row.values.includes(m[2])
          && /^project\/(boot|core|features|quests)\//.test(path)) {
          issues.push(`${path}:${i + 1}: "${m[1]}=${m[2]}": ${m[1]} takes ${row.values.map((v) => v || '(bare)').join('|')}`);
        }
      }
    });
  }
  return issues;
}

export function launchFlagsCheck(
  read = () => ownGdFiles().map((f) => ({ path: rel(f), src: readFileSync(f, 'utf8') })),
  reg = readRegistry(PROJECT),
) {
  if (reg.error) return { name: NAME, ok: false, issues: [reg.error] };
  const leftover = knownFlags(readFileSync(join(PROJECT, 'boot', 'launch_args.gd'), 'utf8'));
  const issues = leftover ? [`${LAUNCH_ARGS}: a KNOWN_FLAGS const is back (a merge?): run node tools/flags/migrate.mjs --adopt`] : [];
  const files = read();
  issues.push(...unknownReads(files, (f) => isKnown(reg, f)), ...literalIssues(files, reg));
  return { name: NAME, ok: !issues.length, issues };
}
