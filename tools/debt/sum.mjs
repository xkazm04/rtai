// Two pieces that add to the same place (n45 debt-sum): on an integration branch (`int-*`) the rises that
// different branches signed for one metric and file count as a SUM of what each added to what it started from.
// The ledger's lines alone cannot say that: `from` is the baseline, not where the branch started (a branch that
// already holds another's lines would count them twice), and no line says that its lines have since gone. The
// integration branch's history says both, so it is walked, first parent, from the last commit that changed
// baseline.json: every rise of the metric must have arrived with a signature that covers it.
//   a step (one commit, or the merge in progress) that raises the metric is covered by the new lines it brings:
//   per branch, its highest `to` minus the value where that branch stood when it signed;
//   what no new line covers is unsigned, and only a later shrink or a line for exactly that total pays it off;
//   a shrink never leaves room behind for later.
// No history, no baseline commit, a lane's own branch: no sum, and only the ledger's `to` accepts (ledger.mjs).
import { execFileSync } from 'node:child_process';
import { ledgerLine } from './ledger.mjs';
import { FILE_SOFT_LINES } from '../style/check_gd.mjs';
import { NEAR_CAP_LINES } from './metrics.mjs';

export const SUM_METRICS = ['dev_loc', 'files_near_cap', 'files_past_soft_cap'];
const BASELINE_REL = 'tools/debt/baseline.json';
const LEDGER_REL = 'tools/debt/accepted.jsonl';
/** The most a file that is not listed can measure: what it starts from at the fold. */
const UNLISTED = { dev_loc: 0, files_near_cap: NEAR_CAP_LINES - 1, files_past_soft_cap: FILE_SOFT_LINES };
const EMPTY_TREE = '4b825dc642cb6eb9a060e54bf8d69288fbee4904';
/** The patch parseSteps reads, whatever the user's git config says about colour, prefixes or renames. */
const PATCH = ['-p', '-U0', '--no-color', '--no-renames', '--no-ext-diff', '--no-textconv', '--src-prefix=a/', '--dst-prefix=b/', '--format=%x01%H%x09%P'];

export const isIntegration = (branch) => /^int-./.test(branch ?? '');

export const gitText = (cwd, args) => {
  try {
    return execFileSync('git', ['-C', cwd, '-c', 'core.quotepath=false', ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 28 }).trim();
  } catch {
    return null;
  }
};

const parse = (text) => {
  try {
    const o = JSON.parse(text);
    return o && typeof o.metric === 'string' ? o : null;
  } catch {
    return null;
  }
};

/** `git log -p -U0 --format=%x01%H%x09%P` as [{rev, parents, delta (.gd lines), lines (ledger lines added)}]. */
export function parseSteps(patch) {
  const steps = [];
  let path = '';
  let body = false;
  for (const l of patch.split('\n')) {
    const step = steps[steps.length - 1];
    if (l.startsWith('\x01')) {
      const [rev, parents = ''] = l.slice(1).split('\t');
      steps.push({ rev, parents: parents.split(' ').filter(Boolean), delta: 0, lines: [] });
    } else if (l.startsWith('diff --git ')) {
      body = false;
      path = l.slice(l.lastIndexOf(' b/') + 3);
    } else if (l.startsWith('@@')) body = true;
    else if (!body || !step) continue;
    else if (path === LEDGER_REL) {
      const e = l.startsWith('+') ? parse(l.slice(1)) : null;
      if (e) step.lines.push(e);
    } else if (path.endsWith('.gd')) step.delta += l.startsWith('+') ? 1 : l.startsWith('-') ? -1 : 0;
  }
  return steps;
}

/** The .gd lines at `rev` under `file` (a file or a folder). */
function valueAt(run, rev, file) {
  const stat = run(['diff', '--numstat', '--no-renames', EMPTY_TREE, rev, '--', file]);
  if (stat === null) throw new Error(`git cannot measure ${file} at ${rev}`);
  return stat.split('\n').filter((l) => l.endsWith('.gd')).reduce((n, l) => n + Number(l.split('\t')[0]), 0);
}

/** What the step's new lines sign: per branch, its highest `to` minus the value where it stood when it signed
 *  (the integration commit under the commit that wrote the line; for a commit on int itself, the value before). */
function credit(run, step, before, file) {
  const [ours, theirs] = step.parents;
  const written = theirs ? parseSteps(run(['log', '--reverse', ...PATCH, `${ours}..${theirs}`, '--', LEDGER_REL]) ?? '') : [];
  const latest = new Map();
  for (const e of step.lines) if (!(latest.get(e.branch)?.to >= e.to)) latest.set(e.branch, e);
  let sum = 0;
  for (const e of latest.values()) {
    let from = before;
    if (theirs) {
      const at = written.find((c) => c.lines.some((l) => ledgerLine(l) === ledgerLine(e)))?.rev ?? theirs;
      const base = run(['merge-base', ours, at]);
      if (!base) continue;
      from = valueAt(run, base, file);
    }
    sum += Math.max(0, Number(e.to) - from);
  }
  return sum;
}

/** The uncommitted step: the tree being judged against HEAD, with the lines HEAD does not have (a merge not yet
 *  committed included). `head` other than HEAD asks about a past commit and has no such step. */
function pending(run, head, delta, ledger) {
  if (head !== 'HEAD') return null;
  const had = new Set((run(['show', `HEAD:${LEDGER_REL}`]) ?? '').split('\n').map(parse).filter(Boolean).map(ledgerLine));
  const merging = run(['rev-parse', '-q', '--verify', 'MERGE_HEAD']);
  return { delta, lines: ledger.filter((e) => !had.has(ledgerLine(e))), parents: merging ? ['HEAD', merging] : ['HEAD'] };
}

/** What of `value` no signature covers. `listed` is the baseline's number for the file, or undefined. */
function unsigned(run, { metric, file, listed, value }, ledger, head) {
  const fold = run(['log', '-1', '--first-parent', '--format=%H', head, '--', BASELINE_REL]);
  if (!fold) return Infinity;
  const patch = run(['log', '--reverse', '--first-parent', '--diff-merges=first-parent', ...PATCH, `${fold}..${head}`, '--', file, LEDGER_REL]);
  if (patch === null) return Infinity;
  const mine = ledger.filter((e) => !e.legacy && e.metric === metric && e.file === file);
  const kept = new Set(mine.map(ledgerLine));
  const last = pending(run, head, value - valueAt(run, head, file), mine);
  let v = valueAt(run, fold, file);
  let open = Math.max(0, v - (listed ?? UNLISTED[metric]));
  for (const step of [...parseSteps(patch), ...(last ? [last] : [])]) {
    const before = v;
    v += step.delta;
    const lines = step.lines.filter((e) => kept.has(ledgerLine(e)));
    if (lines.some((e) => Number(e.to) === v)) open = 0; // exactly this tree: a bigger, older total forgives nothing
    else if (step.delta > 0) open += Math.max(0, step.delta - (lines.length ? credit(run, { ...step, lines }, before, file) : 0));
    else open = Math.max(0, open + step.delta);
  }
  return open;
}

/** `({metric, file, listed, value}) => bool`: is this rise covered by the sum of what merged branches signed?
 *  Always false off an integration branch or where git cannot tell. */
export function sumOfSigned({ worktree, ledger, head = 'HEAD', branch = null }) {
  const run = (args) => gitText(worktree, args);
  if (!isIntegration(branch ?? run(['rev-parse', '--abbrev-ref', 'HEAD']))) return () => false;
  return (rise) => {
    if (!SUM_METRICS.includes(rise.metric)) return false;
    try {
      return unsigned(run, rise, ledger, head) === 0;
    } catch {
      return false;
    }
  };
}
