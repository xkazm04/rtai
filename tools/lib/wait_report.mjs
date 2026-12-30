// Reads the wait log of mem_budget.mjs (GTAI_WAIT_LOG): how long launches waited for an engine, by tree and
// by reason, the median, the longest ten, and what share of a builder's time that was.
//   node tools/lib/wait_report.mjs <file> [--builder-min=45]
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { WAIT_SCHEMA } from './mem_budget.mjs';

/** -> { rows, bad }; a line that is not a wait is counted, never fatal. */
export function parse(text) {
  const rows = [];
  let bad = 0;
  for (const line of text.split('\n')) {
    if (!line.trim()) continue;
    try {
      const r = JSON.parse(line);
      if (r.schema === WAIT_SCHEMA && Number.isFinite(r.s) && Number.isFinite(Date.parse(r.at))) rows.push(r);
      else bad++;
    } catch {
      bad++;
    }
  }
  return { rows, bad };
}

export function median(values) {
  if (!values.length) return 0;
  const v = [...values].sort((a, b) => a - b);
  const mid = v.length >> 1;
  return v.length % 2 ? v[mid] : (v[mid - 1] + v[mid]) / 2;
}

/** Seconds of the clock with at least one of these launches waiting (two at once count once). */
export function wallS(rows) {
  const spans = rows.map((r) => [Date.parse(r.at) - r.s * 1000, Date.parse(r.at)]).sort((a, b) => a[0] - b[0]);
  let total = 0;
  let end = -Infinity;
  for (const [from, to] of spans) {
    total += Math.max(0, to - Math.max(from, end));
    end = Math.max(end, to);
  }
  return total / 1000;
}

const sum = (rows) => rows.reduce((a, r) => a + r.s, 0);
const f = (s) => s.toFixed(1);

function byTree(rows, builderMin) {
  const trees = Map.groupBy(rows, (r) => r.tree);
  return [...trees].map(([tree, mine]) => ({ tree, n: mine.length, sum: sum(mine), wall: wallS(mine) }))
    .sort((a, b) => b.wall - a.wall)
    .map((t) => `  ${t.tree}: ${t.n} waits, ${f(t.sum)} s, ${f(t.wall)} s of the clock, `
      + `${f((100 * t.wall) / (builderMin * 60))} % of ${builderMin} min`);
}

function byReason(rows) {
  const out = {};
  for (const r of rows) {
    for (const [why, s] of Object.entries(r.split ?? { [r.why]: r.s })) out[why] = (out[why] ?? 0) + s;
  }
  const all = Object.values(out).reduce((a, b) => a + b, 0) || 1;
  return Object.entries(out).sort((a, b) => b[1] - a[1])
    .map(([why, s]) => `  ${why}: ${f(s)} s (${f((100 * s) / all)} %)`);
}

export function report({ rows, bad }, builderMin = 45) {
  const skipped = bad ? [`${bad} lines unreadable, skipped`] : [];
  if (!rows.length) return ['no waits logged', ...skipped].join('\n');
  const longest = [...rows].sort((a, b) => b.s - a.s).slice(0, 10)
    .map((r) => `  ${f(r.s)} s  ${r.why}  ${r.for}  ${r.tree}  ${r.at.slice(11, 19)}Z`);
  return [`${rows.length} waits, ${f(sum(rows))} s in all, median ${f(median(rows.map((r) => r.s)))} s`, ...skipped,
    'by tree (share: seconds of the clock against one builder\'s time):', ...byTree(rows, builderMin),
    'by reason:', ...byReason(rows), 'longest:', ...longest].join('\n');
}

export function main(argv, log = console.log) {
  const file = argv.find((a) => !a.startsWith('--'));
  const min = Number(argv.find((a) => a.startsWith('--builder-min='))?.split('=')[1] ?? 45);
  if (!file || !(min > 0)) {
    log('usage: node tools/lib/wait_report.mjs <file> [--builder-min=45]');
    return 2;
  }
  let text;
  try {
    text = readFileSync(file, 'utf8');
  } catch (e) {
    log(`wait_report: cannot read ${file} (${e.code ?? e.message})`);
    return 2;
  }
  log(report(parse(text), min));
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main(process.argv.slice(2));
