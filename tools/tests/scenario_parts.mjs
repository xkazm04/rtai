// The scenario pass of run_scenarios.mjs split into parts: one engine per part with its own list
// (--only), its own user:// and contention file, and every name accounted for.
// Each part counts the others as running, so a wall-clock budget missed beside them is CONTENDED and
// re-judged alone afterwards, like a miss beside another worktree's run; the run ledger cannot say
// that here (all parts belong to this one process).
import { readdirSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../lib/repo.mjs';
import { privateUsers, sideBySide } from './engines.mjs';
import { loadTimes, missingText, partition, saveTimes, together, unaccounted } from './parts.mjs';

const DONE = /^run_scenarios: \[\d+\/\d+\] (\S+) (ok|FAIL), ([\d.]+) s/;

/** The names run_scenarios.gd would run, as it shortens them. */
export const scenarioNames = (dir = join(PROJECT, 'tests', 'scenarios')) => readdirSync(dir)
  .filter((f) => /^scenario_.*\.gd$/.test(f)).map((f) => f.slice('scenario_'.length, -'.gd'.length)).sort();

/** The parts to run: [{i, n, names}]; `--part` keeps one, an empty part is dropped. */
export function planScenarioParts(names, o, outDir) {
  const n = o.part ? o.part.n : o.parts;
  const times = loadTimes('scenarios', outDir, { committedOnly: Boolean(o.part) });
  return partition(names, times, n, together('scenarios')).map((list, k) => ({ i: k + 1, n, names: list }))
    .filter((p) => p.names.length && (!o.part || p.i === o.part.i));
}

/** `only` may hold "scenario_x.gd" as well as "x"; an unknown name stays, so Godot refuses it. */
const shortName = (s) => s.replace(/^scenario_/, '').replace(/\.gd$/, '');

/** `pass(opts)` is run_scenarios' one Godot pass, `tally(out)` its count. -> {res, first, problems,
 *  header, notes}: what a single pass gives, added up. */
export async function scenarioParts({ outDir, o, pass, tally, progress }) {
  const names = o.only ? [...new Set(o.only.map(shortName))] : scenarioNames();
  const parts = planScenarioParts(names, o, outDir);
  const user = privateUsers();
  let live = 0;
  const t0 = Date.now();
  let done;
  try {
    done = await sideBySide(parts.map((part) => async (started) => {
      const reported = new Map(); // name -> seconds, from whole lines as they arrive
      const onLine = (l) => {
        started();
        const m = DONE.exec(l);
        if (m) reported.set(m[1], Number(m[3]));
        progress(l, `[part ${part.i}/${part.n}] `);
      };
      live += 1;
      try {
        const res = await pass({ only: part.names, tag: `-${part.i}`, env: user.env(part.i), onLine,
          siblings: () => live - 1, launched: parts.length - 1 });
        return { ...part, res, reported, ...tally(res.out) };
      } finally { live -= 1; }
    }));
  } finally { user.remove(); }
  saveTimes('scenarios', Object.fromEntries(done.flatMap((p) => [...p.reported])), outDir);
  return { ...combinedScenarios(done, Date.now() - t0), empty: Boolean(o.part) && !parts.length };
}

/** Sums the parts; a part that ended without its count line or left a name unreported is a problem. */
export function combinedScenarios(done, wallMs) {
  const problems = [];
  const notes = [];
  for (const p of done) {
    const label = `part ${p.i}/${p.n}`;
    const missing = unaccounted(p.names, [...p.reported.keys()]);
    if (missing.length) {
      problems.push(missingText(label, missing, 'scenario'));
      notes.push(...missing.map((m) => `${label}: MISSING ${m}`));
    }
    if (p.res.timedOut) problems.push(`${label} timed out after ${Math.round(p.res.durationMs / 1000)} s`);
    else if (p.res.status !== 0 && !p.failed) problems.push(`${label} exit ${p.res.status}`);
    notes.push(`${label}: ${p.names.length} scenario(s), ${p.ran} ran, ${p.failed} failed, ${(p.res.durationMs / 1000).toFixed(1)} s`);
  }
  const bad = done.find((p) => p.res.status !== 0 || p.res.timedOut);
  const res = { status: bad ? bad.res.status || 1 : 0, timedOut: done.some((p) => p.res.timedOut),
    notFound: done.some((p) => p.res.notFound), durationMs: wallMs,
    initial: Math.max(0, ...done.map((p) => p.res.initial)), out: done.map((p) => p.res.out).join('\n') };
  // a part that died printed no count line: what it did report before that still counts
  const first = { ran: done.reduce((a, p) => a + (p.ran || p.reported.size), 0),
    failed: done.reduce((a, p) => a + (p.ran ? p.failed : p.fails.length), 0), fails: done.flatMap((p) => p.fails) };
  const header = done.map((p) => `===== scenarios part ${p.i}/${p.n}: ${p.names.join(',')}`).join('\n');
  return { res, first, problems, notes, header };
}
