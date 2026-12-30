// Where a night's new worktrees go (laneRoot): n45 made one in the temp folder, beside a builder's measuring copy.
import test from 'node:test';
import assert from 'node:assert/strict';
import { join, resolve } from 'node:path';
import { laneRoot } from './setup.mjs';

const HOME = resolve('/work');
const TMP = resolve('/users/me/temp');
const tree = (path, branch = null) => ({ path, branch, main: false });
const main = { path: join(HOME, 'gtai'), branch: 'main', main: true };
const copy = tree(join(TMP, 'gtai-before-0be7'));

test('a copy under the temp folder never draws a new lane to it', () => {
  assert.equal(laneRoot([main, copy, tree(join(HOME, 'gtai-wt', 'n45-int'), 'int-n45')], 'n45', TMP), join(HOME, 'gtai-wt'));
  assert.equal(laneRoot([main, copy], 'n45', TMP), join(HOME, 'gtai-wt'));
});

test("the night's own worktrees come first, then a folder called gtai-wt, then any other", () => {
  const other = tree(join(HOME, 'old', 'x'), 'x');
  const wt = tree(join(HOME, 'gtai-wt', 'n43-int'), 'int-n44');
  assert.equal(laneRoot([main, other, wt, tree(join(HOME, 'lanes', 'a'), 'n45-a')], 'n45', TMP), join(HOME, 'lanes'));
  assert.equal(laneRoot([main, other, wt], 'n45', TMP), join(HOME, 'gtai-wt'));
  assert.equal(laneRoot([main, other], 'n45', TMP), join(HOME, 'old'));
});

test('a clone that lies in the temp folder itself (a test) keeps its lanes beside each other', () => {
  const inTmp = { ...main, path: join(TMP, 'repo') };
  assert.equal(laneRoot([inTmp, tree(join(TMP, 'lanes', 'a'), 'n1-a')], 'n1', TMP), join(TMP, 'lanes'));
});
