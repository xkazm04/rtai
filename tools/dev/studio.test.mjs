import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readFileSync } from 'node:fs';
import { jobs } from './field.mjs';
import { nearest, embed } from './studio.mjs';
import { plan, filters } from './studio_reel.mjs';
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
