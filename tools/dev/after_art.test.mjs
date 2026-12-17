import assert from 'node:assert/strict';
import { test } from 'node:test';
import { artPath, collect, scan, sets } from './after_art.mjs';

const briefs = sets.flatMap(({ id }) => Array.from({ length: 10 }, (_, n) => ({
  id: id + String(n + 1).padStart(2, '0'), name: 'Frame', approach: 'Framing', prompt: 'Scene',
})));

function image(key, width = 1536, height = 864) {
  const b = Buffer.from('89504e470d0a1a0a0000000d494844520000000000000000', 'hex');
  b.writeUInt32BE(width, 16);
  b.writeUInt32BE(height, 20);
  return Buffer.concat([b, Buffer.from(key)]);
}

test('Each setting has exactly ten distinct frames and every republish checks their hashes', () => {
  const entries = collect(briefs, image);
  assert.equal(entries.length, 40);
  assert.equal(entries.at(-1).file, 'build/after/art/L10.png');
  assert.deepEqual(collect(entries, image), entries);
  assert.throws(() => collect(entries, f => image(f + '!')), /Changed artwork/);
  assert.throws(() => collect(briefs.slice(1), image), /Expected ten/);
  assert.throws(() => collect(briefs.concat(briefs[0]), image), /Invalid concept/);
  assert.throws(() => collect(briefs, () => image('same')), /Duplicate/);
});

test('Drafts tolerate missing frames but prevent publication until the originals return', () => {
  const read = f => f.endsWith('A04.png') ? null : image(f);
  assert.equal(collect(briefs, read, true).length, 39);
  assert.throws(() => collect(briefs, read), /Restore.*A04/);
});

test('Only known IDs, wide PNGs and review-sized originals are accepted', () => {
  for (const id of ['M00', 'F11', 'M-1', 'A10.png', '../L01', 'B09']) assert.throws(() => artPath(id));
  assert.throws(() => scan(Buffer.from('no')), /Expected PNG/);
  assert.throws(() => scan(image('a', 450, 900)), /wide/);
  assert.throws(() => scan(image('b', 720, 480)), /wide/);
  assert.equal(scan(image('c')).height, 864);
});
