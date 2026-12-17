import test from 'node:test';
import assert from 'node:assert/strict';
import { lights, pair, matchWide, matchPrint, bonusTick, checkFrame } from './lighting.mjs';
import { timeline } from './pick.mjs';
import { directions } from './field.mjs';

const plain = {
  schema: 'gtai.field_run/1', ticks: 4100, px: '(1280.0, 800.0)',
  outcome: 'win', frames: [1, 200], mission: { place: 2, impacts: [10, 80] },
};

test('lighting: film, stills and live results must represent the same route', () => {
  const film = { ...plain, frames: [] };
  assert.equal(pair(plain, film), film);
  assert.throws(() => pair(plain, film, [1]), /Unpaired/);
  assert.throws(() => pair(plain, plain, [1, 1.2]), /Unpaired/);
  assert.throws(() => pair(plain, { ...plain, frames: [5000] }, [5000]), /Unpaired/);
  for (const edit of [{ ticks: 4101 }, { outcome: 'loss' }, { px: '(640, 400)' },
    { mission: { place: 2, impacts: [10, 81] } }]) {
    const changed = { ...plain, ...edit };
    assert.throws(() => pair(plain, changed), /mismatch/);
    assert.throws(() => pair(changed, plain), /mismatch/);
  }
  assert.throws(() => pair(null, null), /mismatch/);
});

test('lighting: original-speed highlights give each playable route twenty seconds', () => {
  const counts = { '01': 5322, '10': 3947, '04': 4257 };
  const rows = lights.map(r => ({ ...r, movie: r.id + '.mp4', pick: directions[r.id], ticks: counts[r.id] }));
  const parts = timeline(rows);
  assert.deepEqual(rows.map(r => r.pick), ['M09', 'A02', 'L05']);
  for (const row of rows) {
    const frames = row.shots.map(s => s[0]);
    assert.deepEqual([...new Set(frames)].sort((a,b) => a - b), frames);
    assert.ok(frames.every(n => n > 0 && n <= row.ticks));
    const shots = parts.filter(p => p.film === row.movie);
    assert.equal(shots.reduce((t,p) => t + p.length * 60, 0), 1200);
    assert.ok(shots.every(p => Number.isFinite(p.db) && (p.at + p.length) * 60 <= row.ticks + .01));
  }
});

test('lighting: clean plates require the same mission at the full physical viewport', () => {
  const hd = { ...plain, px: '(1920.0, 1080.0)', pixels: '(1920, 1080)', clean: true };
  matchWide(plain, hd, [200]);
  assert.throws(() => matchWide(plain, { ...hd, ticks: 4101 }), /mismatch/);
  assert.throws(() => matchWide(plain, { ...hd, clean: false }), /HUD-free/);
  assert.throws(() => matchWide(plain, { ...hd, px: '(1422.0, 800.0)' }), /HUD-free/);
  assert.throws(() => matchWide(plain, { ...hd, pixels: '(1280, 800)' }), /HUD-free/);
  assert.throws(() => matchWide(plain, hd, [204]), /Unpaired/);
});

test('lighting: check physical picture dimensions independently of the run log', () => {
  const head = Buffer.from('89504e470d0a1a0a0000000d494844520000078000000438', 'hex');
  checkFrame(head, [1920, 1080]);
  assert.throws(() => checkFrame(head, [1280, 800]), /PNG/);
  assert.throws(() => checkFrame(head.subarray(0, 17), [1920, 1080]), /PNG/);
  head[3] = 0;
  assert.throws(() => checkFrame(head, [1920, 1080]), /PNG/);
});

test('lighting: poster and movie passes have separate size and tick checks', () => {
  const image = { ...plain, px: '(3840.0, 2160.0)', pixels: '(3840, 2160)', clean: true };
  matchPrint(plain, image, [1, 200]);
  assert.throws(() => matchWide(plain, image), /HUD-free/);
  assert.throws(() => matchPrint(plain, { ...image, px: '(1920.0, 1080.0)' }, [1]), /HUD-free/);
  assert.throws(() => matchPrint(plain, { ...image, pixels: '(1920, 1080)' }, [1]), /HUD-free/);
  assert.throws(() => matchPrint(plain, image, [150]), /Unpaired/);
});

test('lighting: current-only 4K links do not change the required split-view pairs', () => {
  const shot = { ...plain, frames: [140], px: '(3840.0, 2160.0)', pixels: '(3840, 2160)', clean: true };
  assert.ok(bonusTick(plain, shot, 140));
  assert.ok(!bonusTick(plain, shot, 200));
  assert.throws(() => bonusTick(plain, shot, 4101), /Invalid bonus/);
  assert.throws(() => bonusTick(plain, { ...shot, ticks: 4101 }, 140), /mismatch/);
  assert.throws(() => matchPrint(plain, shot, [140]), /Unpaired/);
});
