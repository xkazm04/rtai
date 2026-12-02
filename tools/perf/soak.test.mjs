import assert from 'node:assert/strict';
import { test } from 'node:test';
import { growth, parseArgs, perWave, waveTicks } from './soak.mjs';

const LOG = '[INFO] gauntlet: wave 2 tick 100 block 2, 1 alive\n[INFO] gauntlet: wave 2 tick 150 block 3\n[INFO] gauntlet: wave 3 tick 300 block 1';
const DOC = {
  tick: [0, 100, 150, 300, 400],
  tex_mb: [500, 510, 512, 600, 601],
  nodes: [1000, 1000, 1001, 1040, 1041],
  objects: [5000, 5000, 5000, 5100, 5100],
  strips: { misses: [{ kind: 'cold', tick: 120 }, { kind: 'cold', tick: 310 }, { kind: 'late', tick: 310 }] },
};

test('a wave starts at its first log line; rows read the first frame at or past it', () => {
  assert.deepEqual(waveTicks(LOG), { 2: 100, 3: 300 });
  const rows = perWave(DOC, { 1: 0, 2: 100, 3: 300 });
  assert.deepEqual(rows.map((r) => [r.wave, r.tex_mb, r.nodes, r.cold]), [[1, 500, 1000, 0], [2, 510, 1000, 1], [3, 600, 1040, 1]]);
});

test('the bar: nodes and objects at the last wave within 5 % of wave 2', () => {
  assert.equal(growth([{ wave: 2, nodes: 1000, objects: 5000 }, { wave: 20, nodes: 1049, objects: 5200 }]).ok, true);
  const bad = growth([{ wave: 2, nodes: 1000, objects: 5000 }, { wave: 20, nodes: 1100, objects: 5000 }]);
  assert.equal(bad.ok, false);
  assert.match(bad.why, /nodes 10.0 %/);
  assert.equal(growth([{ wave: 2, nodes: 1, objects: 1 }]).ok, false);
});

test('arguments', () => {
  assert.equal(parseArgs(['--scene=survival', '--', '--warm-kills=on']).extra[0], '--warm-kills=on');
  assert.throws(() => parseArgs(['--scene=moon']), /unknown scene/);
});
