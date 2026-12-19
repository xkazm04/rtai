import assert from 'node:assert/strict';
import { test } from 'node:test';
import { inspect, pair } from './finale_audit.mjs';

const row = { case_id: 'N42-005', proposed_action: 'burn', start: 'interrupted' };

function fixture(isolated) {
  const spec = { revision: 'abc', flags: ['--finales-n42=on'], seed: 0, body_only: isolated };
  const records = Array.from({ length: 490 }, (_, frame) => {
    const live = frame < 36;
    const owner = !live && frame < 468;
    const actor = {
      x: 1, y: 1, id: 7, face: [0, -1], rig: live, card: live ? 4 : -1,
      source: 'res://card.png', hurt: 32, tell: 0, swing: 0, holder: owner,
      request: { proposed_action: 'burn', weapon: 'burn', resolved: 'molotov', damage: 'burned' },
    };
    if (owner) {
      actor.variant = 'human_fire_plant';
      actor.sig = 'molotov_torch';
      actor.finale = { visible: 1, cell: 4, sheet: 'card.png', x: 5 };
    }
    return { frame, tick: frame + 1, actors: [actor] };
  });
  return { spec, records, clip: isolated ? 'iso/a.mp4' : 'full/a.mp4' };
}

test('count a pair once and keep the original action, event, patch and signature apart', () => {
  const result = pair('burn', [row], fixture(true), fixture(false), 'coverage.csv');
  assert.equal(result.length, 1);
  const a = result[0];
  assert.equal(a.event_id, 'burn');
  assert.equal(a.resolved, 'molotov');
  assert.equal(a.routing, 'ground_patch_default');
  assert.equal(a.reaction, 'molotov_torch');
  assert.deepEqual([a.first_visible, a.last_visible, a.cleanup_tick], [36, 467, 469]);
  assert.equal(a.status, 'staged_verified');
  assert.equal(a.facing_deg, -90);
});

test('reject a comparison if either exposure has a different drawing, clock or seed', () => {
  const a = fixture(true), b = fixture(false);
  const check = () => pair('burn', [row], a, b, 'coverage.csv');
  b.records[94].actors[0].finale.x++;
  assert.throws(check, /different body.*94/);
  b.records[44].tick++;
  assert.throws(check, /different tick/);
  b.spec.seed++;
  assert.throws(check, /different builds/);
});

test('name missing starts, gaps, reappearing rigs, double drawings and late cleanup', () => {
  const { records } = fixture(true);
  records[35].actors[0].hurt = -1;
  records[36].actors[0].finale.cell++;
  records[37].actors[0].finale.visible = 2;
  records[41].actors[0].rig = true;
  records[51].actors[0].holder = false;
  const r = inspect(row, records, 0);
  assert.equal(r.status, 'check');
  for (const issue of ['wrong_start', 'changed_pose', 'live_return', 'drawing_count', 'owner_return', 'lifetime'])
    assert.ok(r.reason.includes(issue), issue);
});
