// The debt ratchet's acceptance ledger (09 CH-06): tools/debt/accepted.jsonl, one JSON line per accepted
// regression {date, metric, file, from, to, reason, branch}. It is union-merged (.gitattributes), so two
// lanes that each accept a regression never conflict, and lanes never rewrite tools/debt/baseline.json
// (numbers only, gtai.debt-baseline/2; folded by `debt.mjs --update` at the merge step).
// A line excuses (metric, file) while the measured value is at or under its `to`; once the baseline
// reaches `to` the line is spent and changes nothing. Legacy lines (`legacy: true`, `file: null`) are
// the v1 baseline's `accepted` strings, kept for the record; they excuse nothing.
import { appendFileSync, existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

export const LEDGER = fileURLToPath(new URL('./accepted.jsonl', import.meta.url));
export const SCHEMA_V1 = 'gtai.debt-baseline/1';
export const SCHEMA_V2 = 'gtai.debt-baseline/2';

/** The ledger's lines, oldest first (a malformed line is skipped: the union merge never breaks it). */
export function readLedger(path = LEDGER) {
  if (!existsSync(path)) return [];
  const out = [];
  for (const line of readFileSync(path, 'utf8').split('\n')) {
    if (!line.trim()) continue;
    try {
      const o = JSON.parse(line);
      if (o && typeof o.metric === 'string') out.push(o);
    } catch {
      // a half-merged line: skipped
    }
  }
  return out;
}

/** One canonical line (sorted keys) per entry. */
export const ledgerLine = (e) => JSON.stringify(Object.fromEntries(Object.entries(e).sort(([a], [b]) => (a < b ? -1 : 1))));

/** Appends the entries not already in the ledger; returns how many were new. */
export function appendLedger(entries, path = LEDGER) {
  const have = new Set(readLedger(path).map(ledgerLine));
  const fresh = [...new Set(entries.map(ledgerLine))].filter((l) => !have.has(l));
  if (fresh.length) {
    const text = existsSync(path) ? readFileSync(path, 'utf8') : '';
    appendFileSync(path, `${text && !text.endsWith('\n') ? '\n' : ''}${fresh.join('\n')}\n`, 'utf8');
  }
  return fresh.length;
}

/** True when a ledger line accepts `metric`/`file` at `value`. */
export const excused = (ledger, metric, file, value) => ledger.some((e) => !e.legacy && e.metric === metric && e.file === file && Number(e.to) >= value);

const LEGACY = /^(\d{4}-\d{2}-\d{2}): ([\s\S]*?)(?: \((\w+) (\d+) -> (\d+)\))?$/;

/** A v1 `accepted` string as a legacy ledger line. */
export function legacyLine(metric, text) {
  const m = LEGACY.exec(text);
  return {
    branch: 'legacy', date: m?.[1] ?? 'unknown', file: null, from: m?.[4] ? Number(m[4]) : null, legacy: true,
    metric, reason: m ? m[2] : text, to: m?.[5] ? Number(m[5]) : null,
  };
}

/** {baseline (v2: numbers only), legacy: [ledger lines]} from a v1 or v2 baseline object. */
export function toV2(baseline) {
  const metrics = {};
  const legacy = [];
  for (const [name, m] of Object.entries(baseline?.metrics ?? {})) {
    for (const a of m.accepted ?? []) legacy.push(legacyLine(name, a));
    metrics[name] = { files: m.files ?? {}, total: m.total };
  }
  return { baseline: { metrics, schema: SCHEMA_V2 }, legacy };
}
