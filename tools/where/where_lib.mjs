// The pure half of tools/where/where.mjs: the facts it gathered, as WHERE.md. Every line is a fact read from a
// named source (git, the night page and its answers, the VERDICT.md files, GitHub's CI runs, launch_flags.json);
// a source that could not be read says so on its line, never a guess. Nothing here reads or writes a file.
// Facts (`gtai.where/1`):
//   { schema, at, main: {sha, subject, date, ahead, behind} | {error},
//     work: [{branch, path}],                                   every worktree but the main checkout
//     night: {night, page, title, calls, answered, open} | {error} | null,   the newest ../gtai-n* root with a page
//     verdict: {night, file, title} | null,                     the newest docs/night/<date>/VERDICT.md
//     ci: [{workflow, status, conclusion, sha, title, at, url}] | {error} | {skipped},
//     flags: {total, live, retired, liveByKind: {<kind>: n}} | {error} }

export const SCHEMA = 'gtai.where/1';

const short = (sha) => String(sha ?? '').slice(0, 9);

/** The work in flight, grouped: night (`n40-*`) and day (`d40-*`) lanes, integration branches, Studio threads, the rest. */
export function groupWork(work) {
  const groups = new Map();
  const add = (k, b) => { if (!groups.has(k)) groups.set(k, []); groups.get(k).push(b); };
  for (const w of work) {
    const b = w.branch ?? '(detached)';
    const m = /^([nd])(\d+)-/.exec(b);
    if (m) add(`${m[1] === 'n' ? 'night' : 'day'} ${m[1]}${m[2]} lanes`, b.slice(m[1].length + m[2].length + 1));
    else if (b.startsWith('int-')) add('integration', b);
    else if (b.startsWith('studio/')) add('Studio threads (PoF)', b.slice(7));
    else add('other', b);
  }
  return [...groups.entries()];
}

function ciLine(ci, mainSha) {
  if (ci?.skipped) return '- CI: not asked (--no-ci)';
  if (ci?.error) return `- CI: unknown (${ci.error})`;
  if (!ci?.length) return '- CI: no run on main yet';
  const done = ci.find((r) => r.status === 'completed');
  const live = ci.find((r) => r.status !== 'completed');
  const out = [];
  if (live) out.push(`- CI: ${live.status.replace(/_/g, ' ')} on \`${short(live.sha)}\`${live.sha === mainSha ? ' (main)' : ''} (${live.workflow}) ${live.url}`);
  if (done) out.push(`- CI last finished: **${done.conclusion || 'unknown'}** on \`${short(done.sha)}\`${done.sha === mainSha ? ' (main)' : ''} "${done.title}" (${done.at}) ${done.url}`);
  const reds = [];
  for (const r of ci.filter((x) => x.status === 'completed')) { if (r.conclusion !== 'failure') break; reds.push(r); }
  if (reds.length > 1) out.push(`- CI has been red ${reds.length} finished runs in a row`);
  return out.join('\n');
}

/** WHERE.md from the facts. */
export function whereMarkdown(f) {
  const out = ['# Where RTAI stands', '', `Generated ${f.at} by \`node tools/where/where.mjs\` (not committed: run it again for now). Every line names what it was read from.`, '', '## Main'];
  if (f.main?.error) out.push(`- main: unknown (${f.main.error})`);
  else {
    out.push(`- main is \`${short(f.main.sha)}\` "${f.main.subject}" (${f.main.date})`);
    const sync = f.main.ahead == null ? 'origin/main unknown' : f.main.ahead === 0 && f.main.behind === 0 ? 'same as origin/main (as last fetched)'
      : `${f.main.ahead} ahead, ${f.main.behind} behind origin/main (as last fetched)`;
    out.push(`- ${sync}`);
  }
  out.push(ciLine(f.ci, f.main?.sha));
  out.push('', '## The last night');
  if (f.night?.error) out.push(`- night page: unreadable (${f.night.error})`);
  else if (!f.night) out.push('- no night root with a page beside the main checkout (`../gtai-n*/page/lanes.json`, or `page-draft/`)');
  else {
    out.push(`- ${f.night.night}: "${f.night.title}" (\`${f.night.page}\`)`);
    const judged = f.verdict?.night === f.night.night;
    out.push(f.night.answered == null ? `- ${f.night.calls} call(s) for the owner, ${judged ? 'judged outside PoF (no verdicts.json; its VERDICT.md is below)' : 'none answered in PoF yet (no verdicts.json)'}`
      : `- ${f.night.calls} call(s) for the owner: ${f.night.answered} answered in PoF, ${f.night.open} open`);
  }
  if (f.verdict) out.push(`- last verdict written: ${f.verdict.night ?? '?'} \`${f.verdict.file}\` ("${f.verdict.title}")`);
  if (f.night && !f.night.error && f.verdict?.night !== f.night.night) out.push(`- ${f.night.night} has no VERDICT.md yet: \`node tools/night/night.mjs verdict --night=${f.night.night}\` once every call is answered`);
  out.push('', '## Work in flight');
  const groups = groupWork(f.work ?? []);
  if (!groups.length) out.push('- no worktree besides the main checkout');
  for (const [k, list] of groups) out.push(`- ${k}: ${list.join(', ')}`);
  out.push('', '## Flags');
  if (f.flags?.error) out.push(`- launch flags: unreadable (${f.flags.error})`);
  else {
    const kinds = Object.entries(f.flags.liveByKind).sort((a, b) => b[1] - a[1]).map(([k, n]) => `${n} ${k}`).join(', ');
    out.push(`- ${f.flags.live} live launch flags (${kinds}), ${f.flags.retired} retired (\`project/data/tables/launch_flags.json\`)`);
  }
  out.push('', 'The owner\'s view of the same contracts is PoF\'s Cockpit (`/?g=gtai`): the night page with its calls, art rounds, decisions.');
  return `${out.join('\n')}\n`;
}
