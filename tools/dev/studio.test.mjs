import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readFileSync } from 'node:fs';
import { firstBoard as jobs } from './field.mjs';
import { nearest, embed } from './studio.mjs';
import { plan, filters, bossPlan, alternatePlan, editList, checkStreams, gain } from './studio_reel.mjs';
import { verifyRanges } from './studio_verify.mjs';
import { order, shots, firstPass } from './studio_notes.mjs';

function fixtures(ids) {
  return ids.map(id => ({ id, film: id + '.mp4', time: 76, start: shots[id].start }));
}

test('the studio only proposes checked-in missions and the two animated rigs', () => {
  assert.deepEqual(order.toSorted(), [...jobs.map(j => j[0]), 'servo', 'kiln'].sort());
  assert.equal(new Set(order).size, order.length);
  assert.ok(order.every(id => shots[id].marks.length >= 5));
  assert.ok(!order.includes('08'));
});

test('both review cuts are sixty seconds and keep game samples paired', () => {
  for (const [phase, ids] of [['01', firstPass], ['02', order]]) {
    const edits = plan(phase, fixtures(ids));
    const graph = filters(edits);
    const count = pattern => [...graph.matchAll(pattern)].reduce((sum, m) => sum + Number(m[1]), 0);
    assert.equal(count(/end_frame=(\d+)/g), 3600);
    assert.equal(count(/end_sample=(\d+)/g), 2880000);
    assert.deepEqual(new Set(edits.map(e => e.id)), new Set(ids));
    assert.equal(graph.includes('drawtext'), false);
  }
});

test('a missing or overlong shot blocks publication', () => {
  const full = fixtures(order);
  assert.throws(() => plan('02', full.slice(1)), /every run/);
  full[0].start = 75;
  assert.throws(() => plan('02', full), /outside gameplay/);
  full[0].start = 1;
  full[1].film = null;
  assert.throws(() => plan('02', full), /outside gameplay/);
});

test('no fabricated frames and safe offline embedding', () => {
  assert.equal(nearest([10, 30, 55], 43), 55);
  assert.equal(nearest([10, 30], 20), 10);
  assert.throws(() => nearest([], 1), /no stills/);
  const hostile = { name: '</script><img src=x>' };
  const bytes = embed(hostile);
  assert(!bytes.includes('<'));
  assert.deepEqual(JSON.parse(bytes), hostile);
  const template = readFileSync(new URL('./studio.html', import.meta.url), 'utf8');
  assert.equal(template.split('/* STUDIO_DATA */').length, 2);
  assert(!/https?:\/\//i.test(template));
});

test('workshop edit keeps both bosses on screen for 1800 frames each', () => {
  const rows = bossPlan();
  assert.equal(new Set(rows.map(r => r.film)).size, 8);
  for (const id of ['servo', 'kiln']) {
    const shots = rows.filter(r => r.id === id);
    assert.equal(shots.reduce((sum, p) => sum + Math.round(p.length * 60), 0), 1800);
    for (const [i, shot] of shots.entries()) {
      if (!i || (id === 'servo' && i === 4)) continue;
      const prev = shots[i - 1];
      assert.equal(Math.round((prev.at + prev.length) * 60), Math.round(shot.at * 60));
    }
  }
});

test('alternate selects include a reviewed action and a matching recording', () => {
  for (const id of ['03', '09']) {
    const tape = JSON.parse(readFileSync(new URL('./field_tapes/' + id + '.json', import.meta.url), 'utf8'));
    const alternate = Object.keys(tape.steps).map(Number).map(tick => ({ tick }));
    const row = { ...shots[id], id, alternate };
    assert.deepEqual(alternatePlan([row]), []);
    const recorded = { ...row, alternateFilm: 'alternate.mp4' };
    const [part] = alternatePlan([recorded]);
    assert(part.length === 6 && (part.at + part.length) * 60 <= tape.ticks);
    assert.throws(() => alternatePlan([{ ...recorded, alternate: [] }]), /misses/);
  }
});

test('shot list uses zero-based 60 Hz boundaries and resets time for each output', () => {
  const rows = fixtures(order).map(row => ({ ...row, name: row.id }));
  const main = plan('02', rows);
  const branch = { id: '03', film: 'test.mp4', at: 14.9, length: 6 };
  const csv = editList('02', rows, main, [branch], bossPlan());
  const lines = csv.trim().split('\r\n').slice(1).map(line => line.split(',').slice(3).map(Number));
  assert.equal(lines.length, 39);
  assert.deepEqual(lines.at(-1), [894, 1254, 0, 360, 360, 60]);
  assert.equal(lines[0][2], 0);
  assert.equal(lines[10][3], 3600);
  assert.equal(lines[11][2], 0);
  assert.equal(lines[26][3], 3600);
  assert.throws(() => editList('02', rows, main, [{ ...branch, at: -1 }], []), /Invalid edit/);
});

test('studio preflight checks audio, source limits and total frames of each independent edit', () => {
  const video = { codec_type: 'video', width: 1280, height: 800, r_frame_rate: '60/1', duration: '6', nb_frames: '360' };
  const audio = { codec_type: 'audio', sample_rate: '48000', channels: 2, duration: '6.02' };
  assert.equal(checkStreams([audio, video], 'take'), video);
  assert.throws(() => checkStreams([video], 'mute'), /format/);
  assert.throws(() => checkStreams([video, { ...audio, duration: '5.88' }], 'short'), /duration/);
  assert.throws(() => checkStreams([{ ...video, nb_frames: '358' }, audio], 'lost'), /duration/);
  const part = { film: 'source', at: 2, length: 6 };
  const edits = [['mix', [part, part]], ['cut', [part]]];
  const sizes = { source: 480, mix: 720, cut: 360 };
  const check = () => verifyRanges(edits, file => sizes[file]);
  assert.deepEqual(check(), { sources: 1, shots: 3, edits: 2 });
  sizes.cut--;
  assert.throws(check, /Wrong frame count/);
  sizes.source--;
  assert.throws(check, /Overruns/);
});

test('the combat montage begins with the playable turn and audio trims stay local to the edit', () => {
  assert.equal(bossPlan()[0].at * 60, 96);
  assert.equal(gain('cuts/02/05/play.mp4'), 12);
  assert.equal(gain('cuts/01/05/play.mp4'), 0);
  assert.equal(gain('cuts/02/03/alternate.mp4'), -4);
  assert.equal(gain('../boss3d/servo-express.mp4'), 0);
});
