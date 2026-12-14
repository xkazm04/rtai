// The pure half of tools/night/verdict.mjs: the night page's calls (lanes.json, `gtai.night-page/1`), the owner's
// answers to them (verdicts.json beside it, `gtai.night-verdicts/1`, written by PoF's Night room) and the director's
// VERDICT.md built from the two. Nothing here reads or writes a file.
//
// The answers' contract (PoF src/lib/games/nights/nightTypes.ts owns the writer):
//   { "schema": "gtai.night-verdicts/1", "night": "n40", "at": "<ISO>",
//     "calls": [{ "key": "shared#0" | "<lane id>#<i>", "question": "...", "choice": "yes" | "no" | "play-first", "note"?: "..." }] }
// A key is the call's place on the page, 0-based: `shared#<i>` in shared_calls, `<lane id>#<i>` in that lane's calls.
// The choices are page_lib.mjs OPTIONS in order (0 'Yes / as recommended', 1 'No', 2 'Play first').
// The question is kept with the answer: a page edited after it was judged shows up as a changed question.

export const VERDICTS_SCHEMA = 'gtai.night-verdicts/1';
export const PAGE_SCHEMA = 'gtai.night-page/1';
export const CHOICES = ['yes', 'no', 'play-first'];

const str = (v) => (typeof v === 'string' ? v : '');
const pair = (c) => (Array.isArray(c) ? [str(c[0]), str(c[1])] : [str(c?.question ?? c?.q), str(c?.recommendation ?? c?.rec)]);

/** Every call on the page in page order (shared first): [{key, lane (id, null for shared), question, recommendation}]. */
export function callsOf(page) {
  const out = [];
  (page?.shared_calls ?? []).forEach((c, i) => { const [question, recommendation] = pair(c); out.push({ key: `shared#${i}`, lane: null, question, recommendation }); });
  for (const l of page?.lanes ?? []) {
    (l?.calls ?? []).forEach((c, i) => { const [question, recommendation] = pair(c); out.push({ key: `${l.id}#${i}`, lane: l.id, question, recommendation }); });
  }
  return out.filter((c) => c.question.trim());
}

/** The page as read: {page} or {error}. */
export function checkPage(page, night) {
  if (!page || typeof page !== 'object') return { error: 'lanes.json is not an object' };
  if (page.schema !== PAGE_SCHEMA) return { error: `lanes.json is ${page.schema ?? 'unversioned'}, not ${PAGE_SCHEMA}` };
  if (night && page.night !== night) return { error: `lanes.json is the page of ${page.night}, not ${night}` };
  return { page };
}

/** The owner's answers as read: {answers: Map key -> {choice, question, note?}, at, problems[]} or {error}.
 *  An answer with an unknown choice or no key is a problem named, never a silent skip. */
export function readAnswers(doc, night) {
  if (!doc || typeof doc !== 'object') return { error: 'verdicts.json is not an object' };
  if (doc.schema !== VERDICTS_SCHEMA) return { error: `verdicts.json is ${doc.schema ?? 'unversioned'}, not ${VERDICTS_SCHEMA}` };
  if (night && doc.night !== night) return { error: `verdicts.json answers ${doc.night}, not ${night}` };
  const answers = new Map();
  const problems = [];
  (Array.isArray(doc.calls) ? doc.calls : []).forEach((c, i) => {
    const key = str(c?.key);
    if (!key) { problems.push(`answer ${i} has no key`); return; }
    if (!CHOICES.includes(c.choice)) { problems.push(`${key}: choice ${JSON.stringify(c.choice)} is not one of ${CHOICES.join(', ')}`); return; }
    answers.set(key, { choice: c.choice, question: str(c.question), ...(str(c.note).trim() ? { note: str(c.note).trim() } : {}) });
  });
  return { answers, at: str(doc.at), problems };
}

const norm = (t) => t.replace(/\s+/g, ' ').trim();

/** Each call joined with its answer: [{...call, choice ('open' when unanswered), note?, changed}] plus the answers
 *  that match no call on the page (`stray`: the page lost or renumbered a call after it was judged). */
export function join(calls, answers) {
  const keys = new Set(calls.map((c) => c.key));
  const rows = calls.map((c) => {
    const a = answers.get(c.key);
    if (!a) return { ...c, choice: 'open', changed: false };
    return { ...c, choice: a.choice, ...(a.note ? { note: a.note } : {}), changed: !!a.question && norm(a.question) !== norm(c.question) };
  });
  const stray = [...answers.keys()].filter((k) => !keys.has(k));
  return { rows, stray };
}

/** Counts: {calls, yes, no, playFirst, open, changed}. */
export function tally(rows) {
  const n = (ch) => rows.filter((r) => r.choice === ch).length;
  return { calls: rows.length, yes: n('yes'), no: n('no'), playFirst: n('play-first'), open: n('open'), changed: rows.filter((r) => r.changed).length };
}

const indent = (t) => t.split(/\r?\n/).join('\n   ');

/** One call as VERDICT.md writes it: the question, then the answer under it. */
function callLines(r, i) {
  const rec = r.recommendation.trim();
  const note = r.note ? ` The owner's note: ${r.note}` : '';
  const answer = r.choice === 'yes' ? `**Approved:** ${rec || 'yes.'}${note}`
    : r.choice === 'no' ? `**No.**${note || ' Do not do it.'}${rec ? ` (The recommendation was: ${rec})` : ''}`
      : r.choice === 'play-first' ? `**Play first:** nothing changes until the owner has played it.${rec ? ` The recommendation stands for then: ${rec}` : ''}${note}`
        : '**Open:** no answer yet.';
  const flag = r.changed ? ' *(the question was edited after it was answered: read the answer against the page)*' : '';
  return [`${i + 1}. ${indent(r.question.trim())}`, `   ${answer}${flag}`];
}

/** VERDICT.md from the page and the joined rows. `source`: where the page and the answers were read. */
export function verdictMarkdown(page, rows, { date, source = {}, at = '' } = {}) {
  const night = page.night;
  const t = tally(rows);
  const all = t.open === 0 && t.no === 0 && t.playFirst === 0;
  const where = [source.page && `built from \`${source.page}\``, source.answers && `answers in \`${source.answers}\`${at ? `, ${at}` : ''}`].filter(Boolean).join('; ');
  const out = [`# Night ${night}: the owner's verdict (${date})`, '',
    `The owner ${all ? 'approved **every recommended choice**' : `answered ${t.calls - t.open} of ${t.calls} calls`} on the ${night} page in PoF's Night room${where ? ` (${where})` : ''}.`
      + ` ${t.yes} approved, ${t.no} no, ${t.playFirst} play first${t.open ? `, ${t.open} open` : ''}.`,
    '"Approved" below means: do what the recommendation says. "No" means: do not do it; the owner\'s note says what instead, if anything. "Play first" means: nothing changes until the owner has played it; do not tune it.'];
  if (t.changed) out.push('', `**${t.changed} answer(s) were given to a question that has since been edited** (marked below): read each against the page before acting on it.`);
  const section = (title, list) => { if (list.length) out.push('', `## ${title}`, '', ...list.flatMap(callLines)); };
  section('Calls for the whole night', rows.filter((r) => r.lane === null));
  for (const l of page.lanes ?? []) section(`${l.name || l.id} (\`${night}-${l.id}\`)`, rows.filter((r) => r.lane === l.id));
  const laneName = (id) => { const l = (page.lanes ?? []).find((x) => x.id === id); return id === null ? 'the whole night' : l?.name || id; };
  const wait = rows.filter((r) => r.choice === 'play-first');
  if (wait.length) out.push('', '## Waiting for the owner\'s hand', '', ...wait.map((r) => `- ${laneName(r.lane)}: ${r.question.trim().split(/(?<=[.?!])\s/)[0]}`));
  const open = rows.filter((r) => r.choice === 'open');
  if (open.length) out.push('', '## Still open', '', ...open.map((r) => `- \`${r.key}\` (${laneName(r.lane)}): ${r.question.trim().split(/(?<=[.?!])\s/)[0]}`));
  return `${out.join('\n')}\n`;
}
