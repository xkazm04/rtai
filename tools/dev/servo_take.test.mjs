import assert from 'node:assert/strict';
import test from 'node:test';
import { inspect, plan, passFlags } from './servo_take.mjs';

test('bench always times the three kits and never captures individual frames', () => {
  const request = plan(['bench'], '5,120');
  assert.deepEqual(request.ids, ['pistol', 'machine_gun', 'sword']);
  assert.deepEqual(request.ticks, []);
  assert.throws(() => plan(['bench', 'sword']));
});

test('one-based steps include the intro and freezes', () => {
  assert.deepEqual(plan(['review','pistol'], '90,1'), { mode: 'review', ids: ['pistol'], ticks: [1,90] });
  for (const ticks of ['1,01', '0', '-1', '1.5', '10801', 'a', '5,']) {
    assert.throws(() => plan(['review'], ticks), /unique/);
  }
  assert.throws(() => plan(['film', '../weapon']));
  assert.throws(() => plan(['check', 'pistol', 'sword']));
  assert.throws(() => plan(['replay']));
});

test('reject mismatched loadouts, missed frames, empty attacks and pose failures', () => {
  const row = { schema: 'gtai.servo_take/1', style: 'express', kit: 'sword', outcome: 'win', frames: [1,20],
    ticks: 64, clamp_drift: 0, hand_offscreen: 0, helmet_offscreen: 0, edge_min: .06,
    mission: { hull: 0, impacts: 3, shots: 3 }, contacts: [[6, 'Hub'], [24, 'Hub'], [43, 'Claw']] };
  const check = changes => inspect({ ...row, ...changes }, 'sword', [1,20]);
  assert.equal(check({}), row.mission);
  for (const patch of [{ kit: 'pistol' }, { style: 'night' }, { frames: [1] }, { mission: { impacts: 0 } },
    { contacts: [] }, { ticks: -1 }, { outcome: 'loss' }, { edge_min: -.1 }, { clamp_drift: 1 }, { hand_offscreen: 1 },
    { helmet_offscreen: 1 }, { helmet_offscreen: undefined }, { edge_min: null },
    { mission: { shots: 3, impacts: 3 } }, { mission: { shots: 3, impacts: 4, hull: 0 } },
    { contacts: [[6, 'Hub'], [24, 'Hub'], [24, 'Hub']] }, { contacts: [[6, ''], [24, 'Hub'], [43, 'Claw']] }]) {
    assert.throws(() => check(patch));
  }
});

test('every ranged contact has a usable muzzle-to-impact ray', () => {
  const shot = { schema: 'gtai.servo_take/1', style: 'express', kit: 'pistol', outcome: 'win', frames: [],
    ticks: 64, clamp_drift: 0, hand_offscreen: 0, helmet_offscreen: 0, edge_min: 0,
    mission: { hull: 0, impacts: 1, shots: 1 }, traces: [[24, .047, 8.63]] };
  assert.equal(inspect(shot, 'pistol', []), shot.mission);
  for (const traces of [[], [[24, .2, 8.63]], [[24, .05, 0]], [[65, .05, 8.63]], [[24, null, 8.6]]]) {
    assert.throws(() => inspect({ ...shot, traces }, 'pistol', []), /release axis/);
  }
});

test('use the same 60 Hz live window and vsync settings as the side missions', () => {
  const scene = 'res://dev/boss3d/duel_gear_3d.tscn';
  assert.deepEqual(passFlags('bench'), ['--max-fps', '60', '--windowed', '--disable-vsync', scene]);
  for (const mode of ['check','review']) assert.deepEqual(passFlags(mode), ['--fixed-fps','60',scene]);
});
