// The assert-effects lint check (n45 release-look). Run: node --test tools/lint/checks/assert_effects.test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import { ROOT } from '../../lib/repo.mjs';
import { calls, check, condition, find } from './assert_effects.mjs';

const lines = (files) => find(files).map((i) => /^(.*?:\d+): assert calls (.*?): /.exec(i).slice(1).join(' '));
const one = (body) => lines({ 'a.gd': `func f() -> void:\n${body.split('\n').map((l) => `\t${l}\n`).join('')}` });

test('the line it was written for is named, with its file, line and call', () => {
  assert.deepEqual(one('if sheet.is_compressed():\n\tassert(sheet.decompress() == OK)'), ['a.gd:3 decompress()']);
  assert.match(find({ 'a.gd': 'func f() -> void:\n\tassert(sheet.decompress() == OK)\n' })[0], /a release build drops the line .*`var err: Error = \.\.\.`/);
});

test('work in any shape is named: a connect, an erase, a pop in a longer condition, a lambda, an await, over lines', () => {
  assert.deepEqual(one('assert(a.connect(b) == OK)\nassert(d.erase(k), "gone")\nassert(n > 0 and list.pop_back() != null)'), ['a.gd:2 connect()', 'a.gd:3 erase()', 'a.gd:4 pop_back()']);
  assert.deepEqual(one('assert(errs.all(func(e: Error) -> bool: return drop(e)))\nassert(await done)'), ['a.gd:2 drop()', 'a.gd:3 await']);
  assert.deepEqual(one('assert(\n\timg.resize(\n\t\t2, 2) == OK,\n\t"no"\n)'), ['a.gd:2 resize()']);
});

test('plain reads pass: a result kept before, sizes, is_ and has_, a constructor, a lambda that compares, the message', () => {
  assert.deepEqual(one('var err: Error = img.decompress()\nassert(err == OK)\nassert(a.size() == 2 and not b.is_empty(), "x")\nassert(a.has(Vector2i(1, 2)))'), []);
  assert.deepEqual(one('assert(errs.all(func(e: Error) -> bool: return e == OK))\nassert(done, "why: %s" % explain())\n# assert(a.connect(b) == OK)'), []);
  assert.deepEqual(one('gut.assert(a.pop_back())\nmy_assert(a.pop_back())\nassert_ok(a.pop_back())\nvar s: String = "assert(a.pop_back())"'), []);
});

test('a function of our own passes only when each of that name is one return of plain reads', () => {
  const call = 'func f() -> void:\n\tassert(t.ready_now(), "no")\n';
  const reads = 'class_name T\nfunc ready_now() -> bool:\n\treturn _errors.is_empty() and fits()\n\n\nfunc fits() -> bool:\n\treturn _n < 3\n';
  assert.deepEqual(lines({ 'a.gd': call, 't.gd': reads }), []);
  assert.deepEqual(lines({ 'a.gd': call, 't.gd': reads.replace('return _n < 3', '_n += 1\n\treturn _n < 3') }), ['a.gd:2 ready_now()']);
  assert.deepEqual(lines({ 'a.gd': call, 't.gd': reads, 'u.gd': 'func ready_now() -> bool:\n\treturn _q.pop_back() != null\n' }), ['a.gd:2 ready_now()']);
  assert.deepEqual(lines({ 'a.gd': 'static func get_sheet() -> Image:\n\t_sheet = make()\n\treturn _sheet\nfunc f() -> void:\n\tassert(get_sheet() != null)\n' }), ['a.gd:5 get_sheet()']);
});

test('the parts: the condition ends at its own comma, words before a bracket call nothing', () => {
  assert.equal(condition('f(a, b) == [1, 2], "said"'), 'f(a, b) == [1, 2]');
  assert.deepEqual(calls('not (a) and (b or c.d(e)) in (f)'), ['d']);
});

test('the guard: no assert of the shipped scripts does work', () => {
  assert.deepEqual(check({ scope: null, root: ROOT }).issues, []);
});
