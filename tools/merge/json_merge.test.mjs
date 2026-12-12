// The key-wise three-way merge of data tables (n39). Run: node --test tools/merge/json_merge.test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import { isTable, merge3, mergeTexts } from './json_merge.mjs';

const row = (lane) => ({ default: 'off', flag: `--${lane}`, lane, values: ['off', 'on'] });
const base = { flags: { alpha: row('a'), omega: row('z') }, schema: 'gtai.flags/1' };

test('two lanes each add a row (git conflicts on the same gap): both rows are in, nothing else moves', () => {
  const ours = { ...base, flags: { ...base.flags, gfx_rim: row('gfx') } };
  const theirs = { ...base, flags: { ...base.flags, foes_shield: row('foes') } };
  const r = merge3(base, ours, theirs);
  assert.deepEqual(r.conflicts, []);
  assert.deepEqual(Object.keys(r.value.flags).sort(), ['alpha', 'foes_shield', 'gfx_rim', 'omega']);
  assert.deepEqual(r.value.flags.alpha, base.flags.alpha);
  assert.equal(r.value.schema, 'gtai.flags/1');
});

test('one side edits a row, the other another field of it or removes another row: both changes are kept', () => {
  const ours = { ...base, flags: { ...base.flags, alpha: { ...row('a'), default: 'on' } } };
  const theirs = { schema: base.schema, flags: { alpha: { ...row('a'), note: 'said' } } };
  const r = merge3(base, ours, theirs);
  assert.deepEqual(r.conflicts, []);
  assert.deepEqual(r.value.flags, { alpha: { ...row('a'), default: 'on', note: 'said' } });
});

test('a real conflict is named by its path and nothing is guessed: same field two ways, edit against removal, same new row two ways, an array', () => {
  const two = merge3(base, { ...base, flags: { ...base.flags, alpha: { ...row('a'), default: 'on' } } }, { ...base, flags: { ...base.flags, alpha: { ...row('a'), default: 'auto' } } });
  assert.deepEqual(two.conflicts, ['flags.alpha.default']);
  const gone = merge3(base, { ...base, flags: { omega: row('z') } }, { ...base, flags: { ...base.flags, alpha: { ...row('a'), default: 'on' } } });
  assert.deepEqual(gone.conflicts, ['flags.alpha']);
  const twice = merge3(base, { ...base, flags: { ...base.flags, n39: row('x') } }, { ...base, flags: { ...base.flags, n39: row('y') } });
  assert.deepEqual(twice.conflicts.sort(), ['flags.n39.flag', 'flags.n39.lane']);
  const list = merge3(base, { ...base, flags: { ...base.flags, alpha: { ...row('a'), values: ['off', 'on', 'stop'] } } }, { ...base, flags: { ...base.flags, alpha: { ...row('a'), values: ['off', 'on', 'auto'] } } });
  assert.deepEqual(list.conflicts, ['flags.alpha.values'], 'an array is one value');
  assert.deepEqual(merge3(base, { ...base, schema: 'a/2' }, { ...base, schema: 'b/2' }).conflicts, ['schema']);
});

test('the same change on both sides is no conflict; a file new on both sides merges without a base', () => {
  const both = { ...base, flags: { ...base.flags, n39: row('n39') } };
  assert.deepEqual(merge3(base, both, structuredClone(both)), { value: both, conflicts: [] });
  const r = merge3(undefined, { rows: { a: 1 } }, { rows: { b: 2 } });
  assert.deepEqual(r, { value: { rows: { a: 1, b: 2 } }, conflicts: [] });
  assert.deepEqual(merge3(undefined, { rows: { a: 1 } }, { rows: { a: 2 } }).conflicts, ['rows.a']);
});

test('mergeTexts writes canonical JSON (sorted keys, 2 spaces, LF, trailing newline) and refuses a side that is not JSON', () => {
  const text = (v) => `${JSON.stringify(v)}\n`;
  const r = mergeTexts(text(base), text({ ...base, flags: { zed: row('zed'), ...base.flags } }), text({ ...base, flags: { ...base.flags, beta: row('b') } }));
  assert.deepEqual(r.conflicts, []);
  assert.ok(r.text.endsWith('}\n') && !r.text.includes('\r'));
  assert.deepEqual(Object.keys(JSON.parse(r.text).flags), ['alpha', 'beta', 'omega', 'zed']);
  assert.match(r.text, /^\{\n  "flags": \{\n    "alpha": \{\n      "default": "off",/);
  assert.match(mergeTexts(text(base), '<<<<<<< ours\n{}', text(base)).error, /^a side is not JSON/);
  assert.deepEqual(mergeTexts(null, text({ a: 1 }), text({ b: 2 })).text, '{\n  "a": 1,\n  "b": 2\n}\n');
});

test('isTable: the game\'s data tables only', () => {
  assert.equal(isTable('project/data/tables/launch_flags.json'), true);
  for (const p of ['project/data/tables/sub/x.json', 'project/data/schemas/a.schema.json', 'tools/debt/baseline.json', 'project/data/tables/a.gd']) assert.equal(isTable(p), false, p);
});
