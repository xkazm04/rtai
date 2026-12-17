import assert from 'node:assert/strict';
import { test } from 'node:test';
import { join } from 'node:path';
import { ROOT, readJson } from '../lib/repo.mjs';
import { check, confirm } from './field_tape.mjs';

const load = id => readJson(join(ROOT, 'tools/dev/field_tapes', id + '.json'));
test('scene ids, actions and one-based tick stamps are closed sets', () => {
  const d = check(load('09'));
  assert.equal(check(load('03')).id, '03');
  assert.equal(check({ ...d, id: '08' }).id, '08');
  for (const id of ['00', '../03', '99']) assert.throws(() => check({ ...d, id }));
  for (const k of ['0', '01', '-1', '1e3', '2536', '1/2', '1.0']) {
    assert.throws(() => check({ ...d, taps: { [k]: 'ui_left' } }));
  }
  assert.throws(() => check({ ...d, taps: { 3: 'quit' } }));
  assert.throws(() => check({ ...d, expect: {} }));
});

test('same outcome with the wrong consequences or duration is still a failure', () => {
  const d = load('09');
  const result = { id: d.id, ticks: d.ticks, schema: 'gtai.field_result/1',
    outcome: 'win', mission: { ...d.expect, plays: 9 } };
  confirm(d, result);
  assert.throws(() => confirm(d, { ...result, ticks: d.ticks + 1 }));
  assert.throws(() => confirm(d, { ...result, mission: { ...d.expect, dealer: 0 } }));
});
