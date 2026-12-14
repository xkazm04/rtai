// tools/where (spark game-cockpit WP-R, 2026-12-14): the facts read from their sources and WHERE.md written from
// them; temp folders, a fake git and a fake gh.
// Run: node --test tools/where/where.test.mjs
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { ciFacts, flagFacts, main, nightFacts, verdictFacts } from './where.mjs';
import { groupWork, whereMarkdown } from './where_lib.mjs';

const write = (file, text) => { mkdirSync(dirname(file), { recursive: true }); writeFileSync(file, typeof text === 'string' ? text : JSON.stringify(text)); };
const PAGE = { schema: 'gtai.night-page/1', night: 'n7', title: 'Night n7', shared_calls: [['Q0?', 'R0']], lanes: [{ id: 'duel', calls: [['Q1?', 'R1'], ['Q2?', 'R2']] }] };
const SHA = 'a'.repeat(40);

/** kiro/ with gtai (the main checkout), gtai-n6 (a page), gtai-n7 (a page with answers), gtai-n8 (no page). */
function kiro(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-where-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const tree = join(dir, 'gtai');
  write(join(tree, 'project', 'data', 'tables', 'launch_flags.json'), { flags: { a: { status: 'live', kind: 'dev' }, b: { status: 'live', kind: 'arm' }, c: { status: 'live', kind: 'dev' }, d: { status: 'retired', kind: 'dev' } } });
  write(join(tree, 'docs', 'night', '2026-12-10', 'VERDICT.md'), '# Night n6: the owner\'s verdict (2026-12-10)\n');
  write(join(dir, 'gtai-n6', 'page-draft', 'lanes.json'), { ...PAGE, night: 'n6' });
  write(join(dir, 'gtai-n7', 'page', 'lanes.json'), PAGE);
  write(join(dir, 'gtai-n7', 'page', 'verdicts.json'), { schema: 'gtai.night-verdicts/1', night: 'n7', calls: [{ key: 'shared#0', question: 'Q0?', choice: 'yes' }] });
  mkdirSync(join(dir, 'gtai-n8', 'prev'), { recursive: true });
  return { dir, tree };
}

/** git as the facts need it: the common dir, main, ahead/behind, the worktree list. */
const fakeGit = (tree) => (cwd, args) => {
  const a = args.join(' ');
  if (a.startsWith('rev-parse')) return { ok: true, stdout: join(tree, '.git') };
  if (a.startsWith('log -1')) return { ok: true, stdout: `${SHA}\tfeat: a thing\t2026-12-14T09:00:00+01:00` };
  if (a.startsWith('rev-list')) return { ok: true, stdout: '0\t2' };
  if (a.startsWith('worktree list')) return { ok: true, stdout: `worktree ${tree}\nHEAD ${SHA}\nbranch refs/heads/main\n\nworktree ${tree}-wt/a\nHEAD ${SHA}\nbranch refs/heads/n9-duel\n\nworktree ${tree}-wt/b\nHEAD ${SHA}\nbranch refs/heads/studio/boss-king\n` };
  return { ok: false, stdout: '' };
};

test('nightFacts: the newest root WITH a page, its calls and how many are answered', (t) => {
  const { tree } = kiro(t);
  const n = nightFacts(tree);
  assert.equal(n.night, 'n7', 'n8 has no page, so n7 is the last night');
  assert.deepEqual([n.calls, n.answered, n.open], [3, 1, 2]);
});

test('verdictFacts and flagFacts read their files; a missing flags table is named', (t) => {
  const { tree, dir } = kiro(t);
  assert.deepEqual(verdictFacts(tree), { night: 'n6', file: 'docs/night/2026-12-10/VERDICT.md', title: 'Night n6: the owner\'s verdict (2026-12-10)' });
  assert.deepEqual(flagFacts(tree), { total: 4, live: 3, retired: 1, liveByKind: { dev: 2, arm: 1 } });
  assert.match(flagFacts(join(dir, 'nowhere')).error, /launch_flags.json is not there/);
});

test('ciFacts: gh missing or failing is a reason, never a verdict', () => {
  assert.deepEqual(ciFacts('.', () => ({ error: { code: 'ENOENT' } })), { error: 'gh is not on PATH' });
  assert.match(ciFacts('.', () => ({ status: 1, stderr: 'HTTP 401\nmore' })).error, /^gh: HTTP 401$/);
  const runs = ciFacts('.', () => ({ status: 0, stdout: JSON.stringify([{ workflowName: 'ci', status: 'completed', conclusion: 'success', headSha: SHA, displayTitle: 't', createdAt: 'x', url: 'u' }]) }));
  assert.equal(runs[0].conclusion, 'success');
});

test('groupWork: night and day lanes by night, integration, Studio threads, the rest', () => {
  const g = groupWork([{ branch: 'n40-gfx' }, { branch: 'n40-duel' }, { branch: 'd40-frames' }, { branch: 'int-n40' }, { branch: 'studio/boss-king' }, { branch: null }]);
  assert.deepEqual(g, [['night n40 lanes', ['gfx', 'duel']], ['day d40 lanes', ['frames']], ['integration', ['int-n40']], ['Studio threads (PoF)', ['boss-king']], ['other', ['(detached)']]]);
});

test('whereMarkdown: red CI in a row, open calls, a night without its VERDICT.md', () => {
  const md = whereMarkdown({ at: 'now', main: { sha: SHA, subject: 's', date: 'd', ahead: 0, behind: 2 }, work: [],
    night: { night: 'n7', page: 'p', title: 'Night n7', calls: 3, answered: 1, open: 2 }, verdict: { night: 'n6', file: 'f', title: 't' },
    ci: [{ status: 'completed', conclusion: 'failure', sha: SHA, title: 'a', workflow: 'ci', at: 'x', url: 'u' }, { status: 'completed', conclusion: 'failure', sha: 'b', title: 'b', workflow: 'ci', at: 'x', url: 'u' }],
    flags: { live: 3, retired: 1, liveByKind: { dev: 2, arm: 1 } } });
  assert.match(md, /0 ahead, 2 behind origin\/main/);
  assert.match(md, /CI last finished: \*\*failure\*\* on `aaaaaaaaa` \(main\)/);
  assert.match(md, /red 2 finished runs in a row/);
  assert.match(md, /3 call\(s\) for the owner: 1 answered in PoF, 2 open/);
  assert.match(md, /n7 has no VERDICT\.md yet: `node tools\/night\/night\.mjs verdict --night=n7`/);
  assert.match(md, /no worktree besides the main checkout/);
  assert.match(md, /3 live launch flags \(2 dev, 1 arm\), 1 retired/);
});

test('main writes WHERE.md in the tree; --json prints the facts; a bad flag is usage', (t) => {
  const { tree } = kiro(t);
  const lines = [];
  const io = { out: (l) => lines.push(l), err: (l) => lines.push(l), here: tree, deps: { run: fakeGit(tree), ci: () => [] } };
  assert.equal(main([], io), 0);
  assert.match(lines.at(-1), /^where: wrote WHERE\.md \(main aaaaaaaaa; n7: 2 call\(s\) open\)$/);
  const md = readFileSync(join(tree, 'WHERE.md'), 'utf8');
  assert.match(md, /night n9 lanes: duel/);
  assert.match(md, /Studio threads \(PoF\): boss-king/);
  assert.match(md, /CI: no run on main yet/);
  assert.equal(main(['--json', '--no-ci'], io), 0);
  const facts = JSON.parse(lines.at(-1));
  assert.equal(facts.schema, 'gtai.where/1');
  assert.deepEqual(facts.ci, { skipped: true });
  assert.equal(main(['--bogus'], io), 2);
});
