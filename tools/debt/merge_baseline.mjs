// A merge conflict in tools/debt/baseline.json, resolved without a person (n15 item 4): the looser of
// both sides, per metric and per file. Since 09 CH-06 the baseline holds numbers only (v2) and the
// reasons live in the union-merged tools/debt/accepted.jsonl; a v1 side (a branch started before CH-06)
// is converted: its `accepted` strings are appended to the ledger as legacy lines. Each side's numbers were
// already accepted on its branch, so the union raises nothing past what one branch had; the debt step
// that follows (`debt.mjs --check`, then `--update`) re-ratchets it to what the merged tree measures.
// By hand, inside a conflicted merge (the morning merge stops when a CODE file conflicts beside it):
//   node tools/debt/merge_baseline.mjs     writes the merged baseline and stages it; exit 0, 1 failed
// The merged tree can still measure above both sides (two lanes grew one file): then the commit's
// debt ratchet names it, and `node tools/debt/debt.mjs --accept-regression="<why>"` records it.
import { spawnSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { total } from './metrics.mjs';
import { LEDGER, appendLedger, toV2 } from './ledger.mjs';

export const BASELINE = 'tools/debt/baseline.json';
export const LEDGER_REL = 'tools/debt/accepted.jsonl';

const looser = (a = {}, b = {}) => {
  const out = { ...a };
  for (const [f, n] of Object.entries(b)) out[f] = Math.max(out[f] ?? n, n);
  return Object.fromEntries(Object.entries(out).sort(([x], [y]) => (x < y ? -1 : x > y ? 1 : 0)));
};

const SCHEMAS = ['gtai.debt-baseline/1', 'gtai.debt-baseline/2'];

/** ours/theirs: parsed baseline.json objects (v1 or v2). {baseline: the merged v2, legacy: the v1
 *  sides' accepted strings as ledger lines}. */
export function mergeSides(ours, theirs) {
  for (const side of [ours, theirs]) if (!SCHEMAS.includes(side?.schema)) throw new Error(`unknown baseline schema ${side?.schema}`);
  const [a2, b2] = [toV2(ours), toV2(theirs)];
  const names = [...new Set([...Object.keys(a2.baseline.metrics), ...Object.keys(b2.baseline.metrics)])].sort();
  const metrics = {};
  for (const name of names) {
    const files = looser(a2.baseline.metrics[name]?.files, b2.baseline.metrics[name]?.files);
    metrics[name] = { files, total: total({ files }, name) };
  }
  return { baseline: { metrics, schema: a2.baseline.schema }, legacy: [...a2.legacy, ...b2.legacy] };
}

/** The merged v2 baseline only (legacy reasons dropped: callers that keep them use mergeSides). */
export const mergeBaselines = (ours, theirs) => mergeSides(ours, theirs).baseline;

/** The file text debt.mjs writes (2-space JSON, trailing newline), so the merge commit is not churn. */
export const baselineText = (obj) => `${JSON.stringify(obj, null, 2)}\n`;

/** Merges index stages 2 (ours) and 3 (theirs) of the baseline in `cwd`, writes and stages it.
 *  Returns a line saying what it did; throws with the reason when it cannot. */
export function resolveConflict(cwd, git = spawnSync) {
  const run = (args) => git('git', args, { cwd, encoding: 'utf8', windowsHide: true, maxBuffer: 64 * 1024 * 1024 });
  const [ours, theirs] = [run(['show', `:2:${BASELINE}`]), run(['show', `:3:${BASELINE}`])];
  if (ours.status !== 0 || theirs.status !== 0) throw new Error(`${BASELINE} is not in conflict here (no index stages 2 and 3)`);
  const { baseline: merged, legacy } = mergeSides(JSON.parse(ours.stdout), JSON.parse(theirs.stdout));
  writeFileSync(join(cwd, BASELINE), baselineText(merged));
  const moved = legacy.length ? appendLedger(legacy, join(cwd, LEDGER_REL)) : 0;
  const added = run(['add', BASELINE, ...(legacy.length ? [LEDGER_REL] : [])]);
  if (added.status !== 0) throw new Error(`git add ${BASELINE} failed: ${String(added.stderr).trim()}`);
  return `merge_baseline: ${BASELINE} = the looser of both sides per metric and file, staged (${Object.keys(merged.metrics).length} metrics${moved ? `; ${moved} v1 reasons moved to ${LEDGER_REL}` : ''})`;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    console.log(resolveConflict(process.cwd()));
  } catch (e) {
    console.error(`merge_baseline: ${e.message}`);
    process.exit(1);
  }
}
