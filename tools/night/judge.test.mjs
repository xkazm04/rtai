// The judge on a made-up night: the page, what stops a lane, the pictures. The merge: judge_merge.test.mjs.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { PAGE_LINES, main, pictures } from './judge.mjs';
import { commit, flagRow, git, nightRepo, registryText, say, write } from './night_fixture.mjs';

const FLAGS = 'project/data/tables/launch_flags.json';
const GUARD = 'project/tests/support/state_guard.gd';
const noTool = async () => { throw new Error('no tool may run'); };
const judge = async (r, args, extra = {}) => {
  const s = say();
  const code = await main([...args, '--night=n3', `--out=${join(r.dir, 'out')}`], { ...s, here: r.main, env: { GTAI_CAP_STATUS: '' }, tool: noTool, ...extra });
  return { code, text: s.lines.join('\n'), last: s.lines.at(-1), lines: s.lines };
};

test('the page: files, switch, smells, tests', async (t) => {
  const r = nightRepo(t, { good: { 'project/features/a/thing.gd': 'class_name Thing\n', 'project/tests/unit/test_thing.gd': 'var t: Thing\n', [FLAGS]: registryText({ good_n3: flagRow('good-n3', { lane: 'n3-good', kind: 'experiment', sim: true }) }),
    'docs/night/2026-01-01/n3-good/REPORT.md': 'x\n' } });
  const first = await judge(r, ['good', '--no-pictures', '--owns=project/features/a/']);
  assert.match(first.last, /^judge: n3-good: CLEAN/);
  assert.equal(first.code, 0);
  assert.ok(first.lines.length <= PAGE_LINES);
  assert.match(first.text, /merges into int-n3: cleanly/);
  assert.match(first.text, /--good-n3: experiment, default off, sim true \(new row\)/);
  assert.match(first.text, /--select=\S*test_thing/);
  assert.match(readFileSync(join(r.dir, 'out', 'judge.txt'), 'utf8'), /CLEAN/);
});

test('a dirty tree, a quest file, a conflict and a missing guard row each stop it; smells have file and line', async (t) => {
  const r = nightRepo(t, { bad: { 'project/quests/a.json': '{}\n', 'project/features/a/x.gd': 'var a: int = 1\nfunc f() -> void:\n\tprint(a)\n' },
    clash: { 'shared.txt': 'lane\n' }, guard: { [GUARD]: 'x\n', [FLAGS]: registryText({ g: flagRow('guard-n3', { lane: 'n3-guard', kind: 'arm', default: 'on', sim: true }) }) } });
  commit(r.int, 'shared.txt', 'int\n', 'int');
  write(join(r.dir, 'n3-bad'), 'left.txt', 'x');
  const bad = await judge(r, ['bad', '--no-pictures']);
  assert.match(bad.last, /STOP: 1 quest file\(s\) touched; 1 uncommitted file\(s\)/);
  assert.match(bad.text, /project\/features\/a\/x\.gd:3 print\(/);
  const clash = await judge(r, ['clash', '--no-pictures']);
  assert.match(clash.text, /CONFLICT: shared\.txt/);
  assert.match((await judge(r, ['guard', '--no-pictures'])).last, /STOP: 1 row\(s\) missing in state_guard/);
  const no = await judge(r, ['clash', '--merge', '--message=x'], { env: { GTAI_CAP_STATUS: 'x' } });
  assert.equal(no.code, 2);
  assert.match(no.last, /REFUSED.*conflicts/);
  assert.equal(git(r.int, 'status', '--porcelain'), '');
  assert.equal((await judge(r, ['nobody'])).code, 2);
});

test('the pictures: a sheet per pair of films, one for the stills, a take of one side named', { skip: spawnSync('ffmpeg', ['-version']).status !== 0 }, async (t) => {
  const r = nightRepo(t, {});
  const dir = join(r.dir, 'takes');
  const out = join(r.dir, 'out');
  mkdirSync(dir); mkdirSync(out);
  const src = (color, s) => ['-v', 'error', '-f', 'lavfi', '-i', `color=${color}:s=64x36:r=10:d=${s}`];
  for (const [f, c, s] of [['a_off.mp4', 'red', 2], ['a_on.mp4', 'blue', 3], ['lone_on.mp4', 'red', 1]]) assert.equal(spawnSync('ffmpeg', [...src(c, s), join(dir, f)]).status, 0);
  for (const f of ['s_before.png', 's_after.png']) assert.equal(spawnSync('ffmpeg', [...src('green', 1), '-frames:v', '1', join(dir, f)]).status, 0);
  const p = await pictures(dir, out);
  assert.equal(p.files.length, 2, p.lines.join('\n'));
  assert.ok(p.files.every(existsSync));
  assert.match(p.lines.join('\n'), /NOT the same length \(2\.0 and 3\.0 s\)/);
  assert.match(p.lines.join('\n'), /one side only: lone_on\.mp4/);
  writeFileSync(join(dir, 'a_on.mp4'), 'broken');
  assert.equal((await pictures(dir, out)).failed, true);
});
