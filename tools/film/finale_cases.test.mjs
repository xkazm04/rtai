import assert from 'node:assert/strict';
import { test } from 'node:test';
import { batches, checkTrace } from './finale_cases.mjs';

test('one mark per ordinary kind, start, family and view, plus all action names on both bodies', () => {
  const groups = batches();
  assert.equal(groups.size, 42);
  for (const group of groups.values()) assert.equal(new Set(group.map(r => r.actor_kind)).size, 13);
  const rows = [...groups.values()].flat();
  assert.equal(new Set(rows.map(r => r.case_id)).size, 546);
  assert.equal(new Set(rows.map(r => [r.actor_kind, r.start, r.family, r.pitch_deg].join())).size, 546);
  assert.equal(rows.filter(r => r.group === 'established').length, 378);
  assert.equal(rows.filter(r => r.group === 'in_pipeline').length, 168);
  assert.ok(!rows.some(r => r.actor_kind === 'sentry_turret' && r.start === 'moving'));
  assert.ok(!rows.some(r => ['appliance_warden', 'war_machine', 'sergeant_mulroney'].includes(r.actor_kind)));
  const actions = body => new Set(rows.filter(r => r.body_type === body).map(r => r.proposed_action));
  assert.equal(actions('human').size, 20);
  assert.deepEqual(actions('human'), actions('robot'));
});

test('reject truncated, misaligned, double-owner and duplicate event traces', () => {
  const rows = [{ case_id: 'N42-001' }];
  const records = Array.from({ length: 41 }, (_, frame) => {
    const kills = Number(frame >= 36);
    return { frame, kills, actors: [{ id: 8, events: kills, hp: 1 - kills, request: rows[0], holder: !!kills }] };
  });
  const check = () => checkTrace(records, rows, 40);
  check(); // final unfilmed drain frame is OK
  assert.throws(() => checkTrace(records, rows, 42), /short trace/);
  const a = records[36].actors[0];
  a.fx = 'robot_riddled';
  assert.throws(check, /two owners/);
  a.fx = '';
  a.events++;
  assert.throws(check, /inconsistent/);
  a.events--;
  a.request = rows[1];
  assert.throws(check, /wrong case/);
});
