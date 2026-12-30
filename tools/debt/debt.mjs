// Debt ratchet CLI + lint check.
//   node tools/debt/debt.mjs [--check | --accept-regression="why" [--all] | --update [--accept-regression="why"]]
// Debt can only go down: a metric worse than tools/debt/baseline.json fails, unless a line of the
// acceptance ledger tools/debt/accepted.jsonl covers that metric and file (09 CH-06, ledger.mjs).
// --accept-regression alone APPENDS ledger lines (what a lane runs; it never writes baseline.json);
// --update tightens and folds the ledger into baseline.json (the merge step's job, not a lane's).
// A lane answers for its OWN debt (n39 round 2). On a lane branch of a night (`<night>-<lane>`, with an
// `int-<night>` branch) a rise in a file the lane has not changed since it left the integration branch is
// INHERITED: it came with the base the lane stands on, the check names it and does not fail, and
// --accept-regression does not sign for it (--all does). The merge's own check, on the integration branch, is
// as strict as ever: the fold answers for what nobody accepted. Before this, one open line in a merge
// (arena_squad.gd 203 -> 211) made the commit hook refuse the first commit of all ten lanes standing on it.
// On the integration branch (only) the rises merged branches signed also count as a sum (sum.mjs).
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { execFileSync } from 'node:child_process';
import { SPLIT_FROM, SPLIT_MAX_DROP, METRICS, computeMetrics, total } from './metrics.mjs';
import { LEDGER, SCHEMA_V2, appendLedger, excused, readLedger, toV2 } from './ledger.mjs';
import { gitText, sumOfSigned } from './sum.mjs';

export const ROOT = fileURLToPath(new URL('../..', import.meta.url)).replace(/[\/]$/, '');
export const BASELINE = fileURLToPath(new URL('./baseline.json', import.meta.url));
export const SCHEMA = SCHEMA_V2;
const TIGHTEN = 'tighten: run node tools/debt/debt.mjs --update';
const unit = { dev_loc: 'lines', direct_cmdline_reads: 'reads', files_near_cap: 'lines', files_past_soft_cap: 'lines' };

export function loadBaseline(path = BASELINE) {
  if (!existsSync(path)) return null;
  return JSON.parse(readFileSync(path, 'utf8'));
}

/** Per-metric diff of current vs baseline files: regressions name metric + file + old -> new; a file
 *  the ledger accepts (at its current value, or as the sum of merged branches' lines) is listed in `accepted`
 *  instead. `over` holds the unexcused
 *  {metric, file, from, to} (what --accept-regression records). */
export function compare(baseline, cur, names = METRICS, ledger = [], isOwn = () => true, summed = () => false) {
  const regressions = [];
  const tighten = [];
  const warnings = [];
  const accepted = [];
  const inherited = [];
  const over = [];
  for (const name of names) {
    const base = baseline?.metrics?.[name];
    if (!base) {
      regressions.push(`${name}: no baseline entry (run node tools/debt/debt.mjs --update)`);
      continue;
    }
    const [bf, cf] = [base.files ?? {}, cur[name].files];
    const sumB = total({ files: bf }, name);
    const sumC = total(cur[name], name);
    const lines = [];
    for (const [p, v] of Object.entries(cf)) {
      if (p in bf && v <= bf[p]) continue;
      const why = cur[name].why?.[p] ?? cur[name].names?.[p];
      const line = !(p in bf) ? `  NEW ${p}${name.startsWith('files_') ? ` (${v} lines)` : ` (${v})`}${why ? ` [${why}]` : ''}`
        : `  ${p} grew from ${bf[p]} to ${v} ${unit[name] ?? ''}`.trimEnd();
      if (excused(ledger, name, p, v)) accepted.push(`${name}:${line} (accepted in tools/debt/accepted.jsonl)`);
      else if (summed({ metric: name, file: p, listed: bf[p], value: v })) accepted.push(`${name}:${line} (accepted as the sum of what merged branches signed; holds on int-* only, --update folds it)`);
      else if (!isOwn(p)) inherited.push(`${name}:${line}`);
      else {
        lines.push(line);
        over.push({ metric: name, file: p, from: bf[p] ?? 0, to: v });
      }
    }
    if (lines.length) regressions.push(`${name}: ${sumB} -> ${sumC}`, ...lines);
    const better = Object.keys(bf).some((p) => !(p in cf) || cf[p] < bf[p]);
    if (!lines.length && (better || sumC < sumB)) tighten.push(name);
  }
  for (const [p, old] of Object.entries(baseline?.metrics?.files_near_cap?.files ?? {})) {
    const now = cur._lines[p];
    if (old >= SPLIT_FROM && now !== undefined && now < 300 && old - now > 0 && old - now < SPLIT_MAX_DROP) {
      warnings.push(`split-to-the-cap? ${p} went ${old} -> ${now} (freed ${old - now} < ${SPLIT_MAX_DROP}): split for real, not to just under 300`);
    }
  }
  return { regressions, tighten, warnings, accepted, inherited, over };
}

/** The paths this lane changed since it left its night's integration branch, uncommitted work included, as a
 *  predicate over a metric's key (a file, or a folder for dev_loc): `(p) => bool`. null when this is not a
 *  lane of a night (no `<night>-<lane>` branch, or no `int-<night>`): then every rise is its own. */
export function ownChanges(worktree, run = gitText) {
  const branch = run(worktree, ['rev-parse', '--abbrev-ref', 'HEAD']);
  const night = /^([a-z]+\d+)-./.exec(branch ?? '')?.[1];
  if (!night || run(worktree, ['show-ref', '--verify', `refs/heads/int-${night}`]) === null) return null;
  const base = run(worktree, ['merge-base', 'HEAD', `int-${night}`]);
  const changed = base ? run(worktree, ['diff', '--name-only', '--no-renames', base]) : null;
  const untracked = run(worktree, ['ls-files', '--others', '--exclude-standard']);
  if (changed === null || untracked === null) return null;
  const own = new Set();
  for (const p of `${changed}\n${untracked}`.split('\n').map((l) => l.trim()).filter(Boolean)) {
    const parts = p.split('/');
    for (let i = 1; i <= parts.length; i++) own.add(parts.slice(0, i).join('/'));
  }
  return (p) => own.has(p);
}

/** The lint-shaped check: {name, ok, issues, warnings, notes}. */
export function check({ root = ROOT, baselinePath = BASELINE, ledgerPath = LEDGER, worktree = process.env.GTAI_DEBT_WORKTREE ?? root,
  own = ownChanges(worktree), head = 'HEAD', branch = null } = {}) {
  const baseline = loadBaseline(baselinePath);
  if (!baseline) return { name: 'debt-ratchet', ok: false, issues: ['tools/debt/baseline.json missing: run node tools/debt/debt.mjs --update'], warnings: [], notes: [] };
  const ledger = readLedger(ledgerPath);
  const r = compare(baseline, computeMetrics(root), METRICS, ledger, own ?? undefined, sumOfSigned({ worktree, ledger, head, branch }));
  const issues = r.regressions.length ? [...r.regressions, 'record a deliberate rise: node tools/debt/debt.mjs --accept-regression="<why>" (appends tools/debt/accepted.jsonl)'] : [];
  const left = r.inherited.map((l) => `inherited, not this lane's (it has not changed that file since the integration branch; the merge's fold answers for it): ${l.replace(/\s+/g, ' ')}`);
  const notes = [...(r.tighten.length ? [`${TIGHTEN} (${r.tighten.join(', ')} improved; the merge step runs it)`] : []), ...left, ...r.accepted];
  return { name: 'debt-ratchet', ok: !r.regressions.length, issues, warnings: r.warnings, notes,
    ...(left.length ? { note: `${left.length} inherited rise(s) left for the merge: ${r.inherited[0].replace(/\s+/g, ' ').slice(0, 110)}` } : {}) };
}

const branchName = (root) => {
  try {
    return execFileSync('git', ['-C', root, 'rev-parse', '--abbrev-ref', 'HEAD'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();
  } catch {
    return 'unknown';
  }
};

/** Appends one ledger line per unexcused regression; never writes baseline.json. {ok, added, issues}. */
export function acceptRegression({ root = ROOT, baselinePath = BASELINE, ledgerPath = LEDGER, reason, now = today(), branch = null, all = false, own = all ? null : ownChanges(root) } = {}) {
  if (!reason) return { ok: false, added: 0, issues: ['--accept-regression needs a reason: --accept-regression="<why>"'] };
  const baseline = loadBaseline(baselinePath);
  if (!baseline) return { ok: false, added: 0, issues: ['tools/debt/baseline.json missing'] };
  // A lane signs for its own rises; one it inherited is left for the merge (or --all).
  const ledger = readLedger(ledgerPath);
  const r = compare(baseline, computeMetrics(root), METRICS, ledger, own ?? undefined, sumOfSigned({ worktree: root, ledger }));
  const who = branch ?? branchName(root);
  const added = appendLedger(r.over.map((o) => ({ ...o, branch: who, date: now, reason })), ledgerPath);
  return { ok: true, added, issues: [...r.over.map((o) => `accepted: ${o.metric} ${o.file} ${o.from} -> ${o.to}`),
    ...r.inherited.map((l) => `not accepted, inherited (--all signs for it too): ${l.replace(/\s+/g, ' ')}`)] };
}

const today = () => new Date().toISOString().slice(0, 10);

/** Builds the next baseline; refuses to raise a metric without `accept`. Returns {ok, baseline?, issues}. */
/** Builds the next baseline (v2, numbers only): it may rise only where the ledger (or `accept`, which
 *  appends ledger lines) covers it. A v1 baseline's `accepted` strings move to the ledger as legacy
 *  lines. Returns {ok, baseline?, issues}. Writes the ledger, never the baseline (the caller does). */
export function update({ root = ROOT, baselinePath = BASELINE, ledgerPath = LEDGER, accept = null, now = today(), branch = null } = {}) {
  const loaded = loadBaseline(baselinePath);
  const { baseline: old, legacy } = toV2(loaded);
  if (legacy.length) appendLedger(legacy, ledgerPath);
  const cur = computeMetrics(root);
  const ledger = readLedger(ledgerPath);
  const r = loaded ? compare(old, cur, METRICS.filter((n) => old.metrics[n]), ledger, undefined, sumOfSigned({ worktree: root, ledger })) : { over: [], regressions: [] };
  if (r.over.length && !accept) return { ok: false, issues: ['refusing to raise debt; fix it, or record it with --accept-regression="<reason>":', ...r.regressions] };
  if (r.over.length) appendLedger(r.over.map((o) => ({ ...o, branch: branch ?? branchName(root), date: now, reason: accept })), ledgerPath);
  const metrics = {};
  for (const name of METRICS) metrics[name] = { files: cur[name].files, total: total(cur[name], name) };
  return { ok: true, baseline: { schema: SCHEMA, metrics }, issues: [] };
}

export function report(root = ROOT) {
  const cur = computeMetrics(root);
  const out = [];
  for (const name of METRICS) {
    out.push(`${name}: ${total(cur[name], name)}${cur[name].detail ? ` (${cur[name].detail})` : ''}`);
    const top = Object.entries(cur[name].files).sort((a, b) => b[1] - a[1]).slice(0, 5);
    for (const [p, v] of top) out.push(`  ${p}  ${v}`);
    const more = Object.keys(cur[name].files).length - top.length;
    if (more > 0) out.push(`  ... ${more} more`);
  }
  return out;
}

function main(argv) {
  const arg = (k) => argv.find((a) => a.startsWith(`--${k}=`))?.slice(k.length + 3) ?? null;
  if (!argv.includes('--update') && arg('accept-regression') !== null) {
    const res = acceptRegression({ reason: arg('accept-regression'), all: argv.includes('--all') });
    for (const i of res.issues) console.log(i);
    if (res.ok) console.log(`debt: ${res.added} line(s) appended to tools/debt/accepted.jsonl (baseline.json untouched)`);
    return res.ok ? 0 : 1;
  }
  if (argv.includes('--update')) {
    const res = update({ accept: arg('accept-regression') });
    if (!res.ok) {
      for (const i of res.issues) console.log(i);
      return 1;
    }
    writeFileSync(BASELINE, canonicalJson(res.baseline));
    console.log(`debt baseline written (${METRICS.map((m) => `${m}=${res.baseline.metrics[m].total}`).join(', ')})`);
    return 0;
  }
  if (argv.includes('--check')) {
    const c = check();
    for (const i of c.issues) console.log(i);
    for (const w of c.warnings) console.log(`warning: ${w}`);
    for (const n of c.notes) console.log(n);
    console.log(c.ok ? 'debt-ratchet: ok' : 'debt-ratchet: FAIL (debt went up; see tools/debt/README.md)');
    return c.ok ? 0 : 1;
  }
  for (const l of report()) console.log(l);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(main(process.argv.slice(2)));
