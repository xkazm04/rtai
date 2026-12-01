import assert from 'node:assert/strict';
import { test } from 'node:test';
import { countsOf, nextBaseline, parseArgs, regressions } from './check.mjs';

const DOC = {
  wall_ms: [600, 500, 16, 16, 16, 16],
  tick: [0, 30, 60, 61, 62, 63],
  draw_calls: [10, 10, 300, 310, 320, 900],
  pipelines: [5, 3, 0, 1, 0, 0],
  tex_mb_end: 512.34,
  strips: { cold: 2, late: 0 },
  counts: { nodes_max: 1000, nodes_end: 900, objects_end: 5000, orphans_end: 3 },
};

test('counts skip the first second and read the strip and node counts', () => {
  const c = countsOf(DOC);
  assert.equal(c.pipelines_after_warm, 1);
  assert.equal(c.draws_max, 900);
  assert.equal(c.draws_p50, 320);
  assert.equal(c.tex_mb_end, 512.3);
  assert.equal(c.cold, 2);
  assert.equal(c.nodes_max, 1000);
});

test('tolerances: draws +8 % or +30, nodes +10 %, texture +32 MB, any rise of the rest', () => {
  const base = { draws_p50: 300, nodes_max: 1000, tex_mb_end: 500, cold: 0, orphans_end: 3 };
  assert.deepEqual(regressions(base, { draws_p50: 330, nodes_max: 1100, tex_mb_end: 532, cold: 0, orphans_end: 3 }), []);
  const r = regressions(base, { draws_p50: 331, nodes_max: 1101, tex_mb_end: 533, cold: 1, orphans_end: 4 });
  assert.deepEqual(r.map((x) => x.metric), ['draws_p50', 'nodes_max', 'tex_mb_end', 'cold', 'orphans_end']);
});

test('the planted faults each name their metric', () => {
  const base = countsOf(DOC);
  const coldKill = { ...base, cold: base.cold + 1 };
  const leak = { ...base, nodes_end: base.nodes_end + 20 * 10, orphans_end: base.orphans_end + 1 };
  assert.deepEqual(regressions(base, coldKill).map((x) => x.metric), ['cold']);
  assert.ok(regressions(base, leak).some((x) => x.metric === 'nodes_end'));
});

test('update only tightens; a rise lands only with a reason, recorded', () => {
  const b0 = { scenes: { city: { cold: 2, draws_p50: 300 } }, accepted: [] };
  const t = nextBaseline(b0, 'city', { cold: 1, draws_p50: 320 });
  assert.equal(t.scenes.city.cold, 1);
  assert.equal(t.scenes.city.draws_p50, 300, 'a rise does not land on --update');
  const a = nextBaseline(b0, 'city', { cold: 1, draws_p50: 320 }, { accept: 'kill feed', lane: 'wk-03', date: 'd' });
  assert.equal(a.scenes.city.draws_p50, 320);
  assert.deepEqual(a.accepted, [{ date: 'd', lane: 'wk-03', reason: 'kill feed', scene: 'city' }]);
});

test('arguments', () => {
  assert.deepEqual(parseArgs(['--scenes=city']).scenes, ['city']);
  assert.throws(() => parseArgs(['--scenes=moon']), /unknown scene/);
  assert.throws(() => parseArgs(['--bogus']), /unknown argument/);
});
