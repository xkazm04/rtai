import assert from 'node:assert/strict';
import test from 'node:test';
import { live } from './field.mjs';
import { pairList } from './round_pairs.mjs';
import { pacing } from './boss3d.mjs';
import { weaponCues, timeline, clips, excerpt, selected, missions, weapons, sameKit, sameRoute, verifyLength, verifyAlternate } from './round_evidence.mjs';

const interval = [16666, 16667, 16665, 29000];
const px = '(1280.0, 800.0)';

test('same mission and outcome in all four independent field passes', () => {
  const check = { schema: 'gtai.field_run/1', outcome: 'win', ticks: 4100, mission: { pumps: 2 } };
  const bench = { ...structuredClone(check), intervals: interval, px };
  const logs = { check, bench, film: check, review: check, pace: live(bench) };
  assert.equal(sameRoute('08', logs).stats.over_25, 1);
  bench.mission.pumps = 1;
  assert.throws(() => sameRoute('08', logs), /different route/);
  bench.mission.pumps = 2;
  logs.pace.ms_peak = 16.7;
  assert.throws(() => sameRoute('08', logs), /stale timing/);
});

test('reject a stale benchmark or a swapped duel recording', () => {
  const check = { outcome: 'win', ticks: 1014, kit: 'pistol', style: 'express', mission: { shots: 31 } };
  const bench = { px, schema: 'gtai.boss3d_intervals/1', ticks: { 'servo-pistol': check.ticks },
    usec: Object.fromEntries(weapons.map(id => ['servo-' + id, interval])) };
  const film = { kit: 'pistol', style: 'express', fps: 60, frames: 1100 };
  const logs = { check, battle: structuredClone(check), bench, review: check, film, pace: pacing(bench, [{ id: 'servo' }], weapons) };
  assert.equal(sameKit('pistol', logs).stats.ms_peak, 29);
  logs.battle.mission.shots--;
  assert.throws(() => sameKit('pistol', logs), /live duel/);
  logs.battle.mission.shots++;
  logs.pace['servo-pistol'].over_25 = 0;
  assert.throws(() => sameKit('pistol', logs), /timing/);
  film.kit = 'sword';
  assert.throws(() => sameKit('pistol', logs), /film/);
});

test('the 20 s highlight retains one-based frame links at both boundaries', () => {
  const notes = { frames: [[300, 'A'], [301, 'B'], [1500, 'C'], [1501, 'D']],
    controls: 'play', description: 'info', score: 'won', hero: 300, changes: ['bridge'], limits: [], start: 5 };
  assert.throws(() => selected([300, 1500], notes, '10'), /still/);
  const run = { ...selected([300, 301, 1500, 1501], notes, '10'), ticks: 3600 };
  const edit = excerpt(run, 5, 20);
  assert.deepEqual(edit.frames.map(f => f.tick), [1, 1200]);
  assert.equal(edit.poster, '10/301.png');
  assert.throws(() => excerpt(run, 41, 20), /highlight/);
});

test('one minute covers the seven revisions, the glove catch and all three weapons', () => {
  const names = [...missions, ...weapons, 'rewind'];
  const runs = Object.fromEntries(names.map(id => [id, { video: id + '/play.mp4', ticks: 5500, start: 8 }]));
  runs.rewind.ticks = 540;
  const shots = clips(runs);
  assert.deepEqual(new Set(shots.map(s => s.source)), new Set(names));
  let frames = 0;
  for (const shot of shots) {
    assert.equal(shot.offset, frames / 60);
    frames += Math.round(shot.length * 60);
  }
  assert.equal(frames, 3600);
  runs.pistol.ticks = 510;
  assert.throws(() => clips(runs), /outside gameplay/);
});

test('verify the different result holds in field and workshop movies', () => {
  verifyLength('01', 5609, 5518, {});
  verifyLength('pistol', 1659, 1340, { frames: 1659 });
  assert.throws(() => verifyLength('01', 5608, 5518, {}));
  assert.throws(() => verifyLength('pistol', 1658, 1340, { frames: 1659 }));
  assert.throws(() => verifyLength('sword', 2222, 1340, { frames: 2222 }));
});

test('each alternate recording has its own gameplay conditions', () => {
  const flank = { ticks: 960, waypoints: 4, events: [[0, 'melee', '', 6]],
    errors: 0, mission: { orders: 5, emp: 1 } };
  verifyAlternate('flank', flank, 961);
  assert.throws(() => verifyAlternate('flank', { ...flank, waypoints: 0 }, 961));
  assert.throws(() => verifyAlternate('vault', flank, 961));
  const vault = { id: '09', mission: { vault: 3, dealer: 18 }, outcome: 'win',
    ticks: 2000, video: { nb_frames: '2090' } };
  verifyAlternate('vault', vault, 2090);
  vault.mission.dealer = 0;
  assert.throws(() => verifyAlternate('vault', vault, 2090));
});

test('live samples use elapsed time and count a slow frame once across a second boundary', () => {
  const times = [...Array(49).fill(20000), 25000, 17500, 15600, 31450];
  assert.deepEqual(timeline(times), [
    { second: 0, frames: 50, typical: 20, peak: 25, late: 1 },
    { second: 1, frames: 3, typical: 17.5, peak: 31.45, late: 1 },
  ]);
  assert.equal(times.at(-3), 17500);
  assert.throws(() => timeline([16000, 0]), /interval/);
  assert.throws(() => timeline([]), /interval/);
});

test('attack explorer matches release receipts and groups a burst across hit and block events', () => {
  const events = [[32, 1, 'salvo', 2, ['spray','hit'], 4.2], [36, 1, 'salvo', 2, ['spray','clang'], 4.3],
    [90, 1, 'salvo', 2, ['spray','hit'], 7]];
  const check = { events, ticks: 110, mission: { shots: 3 } };
  const review = { events: structuredClone(events), traces: [[32], [36], [90]] };
  assert.deepEqual(weaponCues('machine_gun', check, review), [
    { name: 'Burst', marks: [{ tick: 32, gap: 4.2 }, { tick: 90, gap: 7 }] },
    { name: 'Deflection', marks: [{ tick: 36, gap: 4.3 }] },
  ]);
  review.traces[2] = [91];
  assert.throws(() => weaponCues('machine_gun', check, review), /Unmeasured/);
  review.events[0][0]++;
  assert.throws(() => weaponCues('machine_gun', check, review), /mismatch/);
});

test('motion pairs select the correct weapon by name and reserve the concept for Dockstrike', () => {
  function rows(prefix) {
    return [...missions, 'servo'].map(id => ({
      id, badge: id, name: id, concept: id + '.png',
      runs: (id === 'servo' ? ['Pistol','Machine gun','Sword'] : ['Main']).map(label => ({
        label, stats: {}, video: prefix + '/' + id + '/' + label, ticks: 4100,
      })),
    }));
  }
  const before = rows('old'), now = rows('new');
  before.find(r => r.id === '08').runs = [];
  now.at(-1).runs.reverse();
  const pairs = pairList(before, now);
  assert.equal(pairs.length, 10);
  assert.deepEqual(pairs.filter(p => p.still).map(p => p.previous), ['08.png']);
  assert.deepEqual(pairs.slice(-3).map(p => p.current), [
    'new/servo/Sword', 'new/servo/Pistol', 'new/servo/Machine gun',
  ]);
  before[0].runs = [];
  assert.throws(() => pairList(before, now), /Short pair 01/);
});
