// The split behind `--parts=<n>` / `--part=<i>/<n>` of run_unit.mjs and run_scenarios.mjs: which file
// goes to which part, by how long it took last time, and which assigned file never reported.
//
//   times: tools/tests/part_times.json   committed seed (gtai.part-times/1): wall seconds per file
//          build/test-results/part-times.json   this checkout's last parts runs, over the seed
// `--part=<i>/<n>` reads the COMMITTED file only: separate machines (GitHub jobs) must split the same
// way, or a file falls between two parts and no one notices.
//
// What clashes side by side (looked for 2026-12-30): every user:// path, which a private user:// per
// part removes (engines.mjs); no test writes res:// or a fixed OS temp path, the one TCPServer takes
// an ephemeral port. tools/tests/part_together.json lists what still has to share a part, with why.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, readJson } from '../lib/repo.mjs';

export const SEED = join(ROOT, 'tools', 'tests', 'part_times.json');
export const TOGETHER = join(ROOT, 'tools', 'tests', 'part_together.json');
export const LOCAL_NAME = 'part-times.json';
const SCHEMA = 'gtai.part-times/1';

/** "3" -> 3, or null when it is not a whole number from 1 to 16. */
export const parseParts = (v) => (/^\d+$/.test(v ?? '') && Number(v) >= 1 && Number(v) <= 16 ? Number(v) : null);

/** "2/3" -> {i: 2, n: 3}, or null. */
export function parsePart(v) {
  const m = /^(\d+)\/(\d+)$/.exec(v ?? '');
  const n = m ? parseParts(m[2]) : null;
  return n && Number(m[1]) >= 1 && Number(m[1]) <= n ? { i: Number(m[1]), n } : null;
}

const median = (xs) => (xs.length ? [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)] : 1);
const byName = (a, b) => (a < b ? -1 : a > b ? 1 : 0); // not localeCompare: the same order on every machine

/** n lists of files, evenly by time: the longest first, each to the lightest part. A file with no
 *  time takes the median of the known ones. `together` = [{files: [...], why}] stay in one part.
 *  Deterministic for the same input; every file is in exactly one list; each list is sorted. */
export function partition(files, times, n, together = []) {
  const guess = median(files.map((f) => times[f]).filter((t) => t !== undefined));
  const weight = (f) => times[f] ?? guess;
  const taken = new Set();
  const units = [];
  for (const g of together) {
    const members = g.files.filter((f) => files.includes(f) && !taken.has(f));
    members.forEach((f) => taken.add(f));
    if (members.length) units.push(members);
  }
  for (const f of files) if (!taken.has(f)) units.push([f]);
  const sized = units.map((u) => ({ u, w: u.reduce((a, f) => a + weight(f), 0) }))
    .sort((a, b) => b.w - a.w || byName(a.u[0], b.u[0]));
  const parts = Array.from({ length: n }, () => ({ files: [], load: 0 }));
  for (const { u, w } of sized) {
    const light = parts.reduce((best, p) => (p.load < best.load ? p : best));
    light.files.push(...u);
    light.load += w;
  }
  return parts.map((p) => p.files.sort(byName));
}

/** The assigned names that are not in `reported`, in order. */
export const unaccounted = (assigned, reported) => {
  const seen = new Set(reported);
  return assigned.filter((f) => !seen.has(f));
};

/** `part 2/3: 14 file(s) never reported: a, b, c and 11 more` */
export function missingText(label, missing, what = 'file', shown = 3) {
  const more = missing.length > shown ? ` and ${missing.length - shown} more` : '';
  return `${label}: ${missing.length} ${what}(s) never reported: ${missing.slice(0, shown).join(', ')}${more}`;
}

const attrSum = (xmls, name) => xmls.reduce((a, x) => a + Number(new RegExp(`<testsuites[^>]*\\b${name}="(\\d+)"`).exec(x)?.[1] ?? 0), 0);

/** One GUT JUnit report from the parts' reports: the suites in part order, the header's sums. */
export function mergeJunit(xmls) {
  const suites = xmls.flatMap((x) => x.match(/^[ \t]*<testsuite [\s\S]*?<\/testsuite>[ \t]*$/gm) ?? []);
  return `<?xml version="1.0" encoding="UTF-8"?>\n<testsuites name="GutTests" failures="${attrSum(xmls, 'failures')}" tests="${attrSum(xmls, 'tests')}">\n${suites.join('\n')}\n</testsuites>`;
}

const readTimes = (path, kind) => {
  try { return existsSync(path) ? readJson(path)[kind] ?? {} : {}; } catch { return {}; }
};

export const together = (kind, path = TOGETHER) => (existsSync(path) ? readJson(path)[kind] ?? [] : []);

/** {name: seconds}. committedOnly: what `--part` splits by. `older` (e.g. the last JUnit's test times)
 *  only fills names neither file knows. */
export function loadTimes(kind, outDir, { committedOnly = false, older = {}, seed = SEED } = {}) {
  if (committedOnly) return readTimes(seed, kind);
  return { ...older, ...readTimes(seed, kind), ...readTimes(join(outDir, LOCAL_NAME), kind) };
}

export function saveTimes(kind, measured, outDir) {
  const path = join(outDir, LOCAL_NAME);
  const all = { schema: SCHEMA, unit: readTimes(path, 'unit'), scenarios: readTimes(path, 'scenarios') };
  for (const [k, v] of Object.entries(measured)) all[kind][k] = Math.round(v * 100) / 100;
  mkdirSync(outDir, { recursive: true });
  writeFileSync(path, `${JSON.stringify(all, null, 1)}\n`, 'utf8');
}
