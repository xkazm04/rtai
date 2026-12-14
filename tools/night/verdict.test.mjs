// night verdict (spark game-cockpit WP-R, 2026-12-14): the page's calls joined with the owner's answers from PoF
// into VERDICT.md; on temp folders, no git.
// Run: node --test tools/night/verdict.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import test from 'node:test';
import { findPage, mainCheckout, main } from './verdict.mjs';
import { callsOf, join as joinAnswers, readAnswers, tally, verdictMarkdown } from './verdict_lib.mjs';
import { main as night } from './night.mjs';

const PAGE = {
  schema: 'gtai.night-page/1', night: 'n7', title: 'Night n7',
  shared_calls: [['More parked cars per street?', 'Yes, as a vehicles row change.']],
  lanes: [
    { id: 'duel', name: 'Duel', calls: [['Should the shove punish harder?', 'Keep it mild.'], ['Is the tell readable?', 'Play it.']] },
    { id: 'gfx', name: 'Gfx', calls: [] },
  ],
};
const answers = (calls) => ({ schema: 'gtai.night-verdicts/1', night: 'n7', at: '2026-12-14T08:00:00.000Z', calls });
const ALL = [
  { key: 'shared#0', question: 'More parked cars per street?', choice: 'yes' },
  { key: 'duel#0', question: 'Should the shove punish harder?', choice: 'no', note: 'Shorten the cooldown instead.' },
  { key: 'duel#1', question: 'Is the tell readable?', choice: 'play-first' },
];
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

function pageDir(t, verdicts) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-verdict-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const page = join(dir, 'page');
  mkdirSync(page);
  writeFileSync(join(page, 'lanes.json'), JSON.stringify(PAGE));
  if (verdicts) writeFileSync(join(page, 'verdicts.json'), JSON.stringify(verdicts));
  return { dir, page, tree: join(dir, 'tree') };
}

test('callsOf: shared first, then each lane, keys 0-based as PoF writes them', () => {
  assert.deepEqual(callsOf(PAGE).map((c) => c.key), ['shared#0', 'duel#0', 'duel#1']);
  assert.equal(callsOf(PAGE)[1].recommendation, 'Keep it mild.');
});

test('readAnswers refuses another schema or night and names a bad choice', () => {
  assert.match(readAnswers({ schema: 'x', night: 'n7' }, 'n7').error, /not gtai.night-verdicts\/1/);
  assert.match(readAnswers(answers([]), 'n8').error, /answers n7, not n8/);
  const r = readAnswers(answers([{ key: 'duel#0', choice: 'maybe' }, { choice: 'yes' }]), 'n7');
  assert.equal(r.answers.size, 0);
  assert.equal(r.problems.length, 2);
});

test('join: open calls, an edited question and a stray answer are each told apart', () => {
  const { answers: a } = readAnswers(answers([{ key: 'shared#0', question: 'Fewer parked cars?', choice: 'yes' }, { key: 'gone#3', question: 'x', choice: 'no' }]), 'n7');
  const { rows, stray } = joinAnswers(callsOf(PAGE), a);
  assert.deepEqual(stray, ['gone#3']);
  assert.equal(rows[0].changed, true);
  assert.deepEqual(tally(rows), { calls: 3, yes: 1, no: 0, playFirst: 0, open: 2, changed: 1 });
});

test('verdictMarkdown writes the director\'s format: sections per lane, the answer under each call', () => {
  const { answers: a } = readAnswers(answers(ALL), 'n7');
  const md = verdictMarkdown(PAGE, joinAnswers(callsOf(PAGE), a).rows, { date: '2026-12-14' });
  assert.match(md, /^# Night n7: the owner's verdict \(2026-12-14\)/);
  assert.match(md, /## Calls for the whole night\n\n1\. More parked cars per street\?\n {3}\*\*Approved:\*\* Yes, as a vehicles row change\./);
  assert.match(md, /## Duel \(`n7-duel`\)/);
  assert.match(md, /\*\*No\.\*\* The owner's note: Shorten the cooldown instead\./);
  assert.match(md, /2\. Is the tell readable\?\n {3}\*\*Play first:\*\*/);
  assert.match(md, /## Waiting for the owner's hand\n\n- Duel: Is the tell readable\?/);
  assert.doesNotMatch(md, /Gfx/, 'a lane with no call has no section');
  assert.doesNotMatch(md, /every recommended choice/);
});

test('every call approved reads as such', () => {
  const yes = ALL.map((c) => ({ ...c, choice: 'yes', note: undefined }));
  const { answers: a } = readAnswers(answers(yes), 'n7');
  assert.match(verdictMarkdown(PAGE, joinAnswers(callsOf(PAGE), a).rows, { date: 'd' }), /approved \*\*every recommended choice\*\*/);
});

test('main: no verdicts.json yet is exit 1 and writes nothing', (t) => {
  const { page, tree } = pageDir(t, null);
  const s = say();
  assert.equal(main(['--night=n7', `--page=${page}`], { ...s, here: tree }), 1);
  assert.match(s.lines.at(-1), /no answers yet/);
});

test('main: an open call stops it unless --partial', (t) => {
  const { page, tree } = pageDir(t, answers(ALL.slice(0, 2)));
  const s = say();
  assert.equal(main(['--night=n7', `--page=${page}`, '--date=2026-12-14'], { ...s, here: tree }), 1);
  assert.match(s.lines.join('\n'), /open: duel#1/);
  assert.equal(existsSync(join(tree, 'docs', 'night', '2026-12-14', 'VERDICT.md')), false);
  assert.equal(main(['--night=n7', `--page=${page}`, '--date=2026-12-14', '--partial'], { ...say(), here: tree }), 0);
  assert.match(readFileSync(join(tree, 'docs', 'night', '2026-12-14', 'VERDICT.md'), 'utf8'), /## Still open\n\n- `duel#1`/);
});

test('main: writes VERDICT.md once; a second run needs --force', (t) => {
  const { page, tree } = pageDir(t, answers(ALL));
  const s = say();
  assert.equal(main(['--night=n7', `--page=${page}`, '--date=2026-12-14'], { ...s, here: tree }), 0);
  assert.match(s.lines.at(-1), /wrote docs\/night\/2026-12-14\/VERDICT\.md: 3 call\(s\): 1 approved, 1 no, 1 play first/);
  const again = say();
  assert.equal(main(['--night=n7', `--page=${page}`, '--date=2026-12-14'], { ...again, here: tree }), 1);
  assert.match(again.lines.at(-1), /already there/);
  assert.equal(main(['--night=n7', `--page=${page}`, '--date=2026-12-14', '--force'], { ...say(), here: tree }), 0);
});

test('main: --dry-run prints and writes nothing; a page of another night is refused', (t) => {
  const { page, tree } = pageDir(t, answers(ALL));
  const s = say();
  assert.equal(main(['--night=n7', `--page=${page}`, '--dry-run'], { ...s, here: tree }), 0);
  assert.match(s.lines.at(-1), /DRY RUN/);
  assert.equal(existsSync(join(tree, 'docs')), false);
  assert.equal(main(['--night=n8', `--page=${page}`], { ...say(), here: tree }), 2);
});

test('findPage tries page/ then page-draft/ beside the main checkout', () => {
  const main = join('C:', 'k', 'gtai');
  const has = (want) => (f) => f === join('C:', 'k', 'gtai-n7', want, 'lanes.json');
  assert.equal(findPage(main, 'n7', has('page-draft')), join('C:', 'k', 'gtai-n7', 'page-draft'));
  assert.equal(findPage(main, 'n7', has('page')), join('C:', 'k', 'gtai-n7', 'page'));
  assert.equal(findPage(main, 'n7', () => false), null);
  assert.equal(mainCheckout('/x/wt', () => ({ ok: true, stdout: '/x/gtai/.git' })), resolve('/x/gtai'));
});

test('the front door knows the command', async () => {
  const s = say();
  assert.equal(await night(['help'], s), 0);
  assert.match(s.lines.join('\n'), /verdict/);
});
