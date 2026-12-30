// judge.mjs --merge on a made-up night: into the base only, the three checks there, a red one named, the refusals.
import assert from 'node:assert/strict';
import { rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { main } from './judge.mjs';
import { git, nightRepo, say, write } from './night_fixture.mjs';

const noTool = async () => { throw new Error('no tool may run'); };
const judge = async (r, args, { env = { GTAI_CAP_STATUS: 'x' }, tool = noTool } = {}) => {
  const s = say();
  const code = await main([...args, '--night=n3', `--out=${join(r.dir, 'out')}`], { ...s, here: r.main, env, tool, gapMs: 0 });
  return { code, text: s.lines.join('\n'), last: s.lines.at(-1), lines: s.lines };
};

test('it merges into the base only, runs lint and the near tests there, and the lane can be judged after', async (t) => {
  const r = nightRepo(t, { two: { 'project/features/a/two.gd': 'class_name Two\n', 'project/tests/unit/test_two.gd': 'var t: Two\n' } });
  const main0 = git(r.main, 'rev-parse', 'main');
  const seen = [];
  const tool = async ({ cwd, args, started }) => { seen.push([cwd.replace(/\\/g, '/'), ...args].join(' ')); started(); return { status: 0, out: 'unit-tests: said\n' }; };
  const a = await judge(r, ['two', '--merge', '--message=merge n3-two: two'], { tool });
  assert.equal(a.code, 0, a.text);
  assert.match(a.last, /^judge: MERGED n3-two as \w+, lint, unit/);
  assert.equal(git(r.int, 'log', '-1', '--format=%an %s'), 't merge n3-two: two');
  assert.ok(seen.every((l) => /n3-int tools\//.test(l)), seen.join('\n'));
  assert.ok(seen.some((l) => /lint\.mjs --no-tool-tests/.test(l)) && seen.some((l) => /run_unit\.mjs --select=test_two/.test(l)), seen.join('\n'));
  assert.equal(git(r.main, 'rev-parse', 'main'), main0);
  const again = await judge(r, ['two', '--no-pictures']);
  assert.match(again.lines[0], /already in int-n3 by \w+: judged against its first parent/);
  assert.match(again.text, /project\/features\/a\/: 1 file/);
  assert.match((await judge(r, ['two', '--merge', '--message=x'])).last, /REFUSED.*holds it already/);
});

test('a red check: the merge stands, the last line names it; debt alone is the round\'s to fold', async (t) => {
  const r = nightRepo(t, { one: { 'project/features/a/one.gd': 'class_name One\n', 'project/tests/unit/test_one.gd': 'var o: One\n' } });
  const tool = async ({ args }) => (args[0].includes('lint') ? { status: 1, out: 'FAIL debt-ratchet\n     x\n' } : { status: 1, out: 'unit-tests: 1 failed\n' });
  const a = await judge(r, ['one', '--merge', '--message=m'], { tool });
  assert.equal(a.code, 1);
  assert.match(a.last, /^judge: RED after merging n3-one as \w+: unit, scenarios \(.*the merge stands in int-n3; the debt ratchet waits/);
  assert.equal(git(r.int, 'log', '-1', '--format=%s'), 'm');
});

test('refused: no governor, a gate that runs, no message, main, a dirty base; nothing is changed', async (t) => {
  const r = nightRepo(t, { good: { 'a.txt': 'x\n' } });
  const before = git(r.int, 'rev-parse', 'HEAD');
  const args = ['good', '--merge', '--message=m'];
  const busy = join(r.dir, 'busy');
  writeFileSync(busy, '');
  assert.match((await judge(r, args, { env: {} })).last, /REFUSED.*GTAI_CAP_STATUS/);
  assert.match((await judge(r, [...args, `--busy=${busy}`])).last, /REFUSED.*a gate runs there/);
  assert.match((await judge(r, args.slice(0, 2))).last, /REFUSED.*--message/);
  assert.match((await judge(r, [...args, '--base=main'])).last, /REFUSED.*never into main/);
  write(r.int, 'loose.txt', 'x');
  assert.match((await judge(r, args)).last, /REFUSED.*not clean/);
  rmSync(join(r.int, 'loose.txt'));
  assert.equal(git(r.int, 'rev-parse', 'HEAD'), before);
});
