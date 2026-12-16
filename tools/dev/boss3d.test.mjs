import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { PROJECT, readJson } from '../lib/repo.mjs';
import { check, draft, take, pacing } from './boss3d.mjs';

const book = readJson(PROJECT + '/data/tables/boss3d.json');
const english = readFileSync(PROJECT + '/data/loc/en.po', 'utf8');

test('boss3d: draft reuses the requested rig and owns its route and English copy', () => {
  for (const style of ['express', 'night', 'edition', 'carbon']) {
    const { data, po, row } = draft(book, english, 'new_foe', style);
    assert.equal(row.style, style);
    assert.equal(row.rig, 'kiln');
    assert.equal(data.bosses.length, book.bosses.length + 1);
    assert.ok(po.includes('msgid "BOSS3D_NEW_FOE__START"'));
    row.phase_one[0] = 'drop';
    assert.throws(() => check(data, po), /needs a move definition/);
    check(book, english);
  }
  assert.equal(draft(book, english, 'valve', 'night', 'servo').row.rig, 'servo');
});

test('boss3d: reject unknown or duplicate inputs and missing copy before writing', () => {
  for (const id of ['servo', '', '../bad', 'A', 'a\n"']) {
    assert.throws(() => draft(book, english, id, 'express'));
  }
  assert.throws(() => draft(book, english, 'valve', 'lost'), /Choose a style/);
  assert.throws(() => draft(book, english, 'valve', 'edition', 'wrong'), /Unknown source/);
  assert.throws(() => check(book, english.replace('KILN__WIN', 'MISSING')), /KILN__WIN/);
  const broken = structuredClone(book);
  broken.bosses[0].tell_reduction = 54;
  assert.throws(() => check(broken, english), /cuts off/);
});

test('boss3d: record the default style or override it with an existing style', () => {
  assert.equal(take(book, ['servo']).art, 'express');
  assert.equal(take(book, ['kiln']).art, 'night');
  assert.ok(take(book, ['kiln', 'edition']).output.endsWith('kiln-edition.avi'));
  for (const spec of [[], ['../x'], ['servo', '../x'], ['servo', 'night', 'more']]) {
    assert.throws(() => take(book, spec));
  }
});

test('boss3d: live pacing uses elapsed time, nearest rank and the inclusive 25 ms boundary', () => {
  const values = Array(19).fill(15000).concat(25000);
  const data = { schema: 'gtai.boss3d_intervals/1', px: 'test', usec: { 'servo-express': values } };
  const measure = () => pacing(data, [{ id: 'servo' }], ['express'])['servo-express'];
  assert.equal(measure().ms_95, 15);
  assert.equal(measure().ms_peak, 25);
  assert.equal(measure().over_25, 1);
  assert.equal(measure().mean_fps, 64.516);
  assert.throws(() => pacing(data, book.bosses, ['express']), /kiln/);
  values[0] = 0;
  assert.throws(measure, /invalid/);
});
