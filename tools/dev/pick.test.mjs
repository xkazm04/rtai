import assert from 'node:assert/strict';
import test from 'node:test';
import { directions, jobs } from './field.mjs';
import { controls, focus } from './field_page.mjs';
import { evidence, setups, timeline } from './pick.mjs';

test('side missions: each selected concept maps to one distinct playable game', () => {
  assert.deepEqual(setups.map(s => directions[s.id]), ['M09', 'F10', 'A02', 'L05']);
  for (const spec of setups) {
    assert.equal(jobs.filter(job => job[0] === spec.id).length, 1);
    assert.ok(controls[spec.id] && focus[spec.id]);
    assert.equal(spec.moments.length, 8);
    assert.equal(new Set(spec.moments.map(([t]) => t)).size, 8);
  }
  assert.equal(jobs.find(([id]) => id === '10')[2], 'Blackout Overpass');
  assert.match(controls['04'], /horn/);
  assert.match(focus['01'], /Brine/);
  assert.match(focus['07'], /welder/);
});

test('side missions: an old receipt cannot stand in for the new scenario', () => {
  assert.throws(() => evidence('A02', { rings: 24 }), /Wrong mission/);
  assert.throws(() => evidence('L05', { parcels: 24 }), /Wrong mission/);
  assert.throws(() => evidence('M09', {}), /Wrong mission/);
  assert.throws(() => evidence('F10', { rescues: -1.5, swings: 8, hearts: 3 }), /Wrong mission/);
  assert.match(evidence('M09', { records: 3, trials: 3, witness: 2, contract: 'fuse', broadcast: true }), /Tape released/);
  assert.match(evidence('F10', { rescues: 4, swings: 7, hearts: 1 }), /4\/6 saved/);
  assert.match(evidence('A02', { kills: 16, dodged: 9, attacks: 10 }), /9\/10 dodged/);
  assert.match(evidence('L05', { place: 2, crowns: 31, crowd_hits: 3 }), /Place 2/);
});

test('side missions: four equal original-speed cuts end before the result screens', () => {
  const ticks = [5322, 4000, 3947, 4257];
  const rows = setups.map((s, i) => ({ ...s, ticks: ticks[i], pick: directions[s.id], movie: s.id + '.mp4' }));
  const plan = timeline(rows);
  assert.equal(plan.reduce((n, p) => n + p.length * 60, 0), 3600);
  for (const row of rows) {
    const parts = plan.filter(p => p.film === row.movie);
    assert.equal(parts.reduce((n, p) => n + p.length, 0), 15);
    assert.ok(parts.every(p => p.at >= 0 && Math.round((p.at + p.length) * 60) <= row.ticks));
  }
  assert.throws(() => timeline(rows.slice(1)), /Expected/);
  assert.throws(() => timeline([{ ...rows[0], ticks: 3600 }]), /outside/);
});
