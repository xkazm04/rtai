import assert from 'node:assert/strict';
import { test } from 'node:test';
import { again, byTick, longFrames, parse } from './long_frames.mjs';

const LOG = ['Loading resource: res://boot/main.tscn', '[INFO] bench: tick 99', '[INFO] bench: tick 100', '[INFO] bench: first cruiser sent, tick 100',
  'Loading resource: res://.godot/imported/cop.png-0123456789abcdef0123456789abcdef.ctex remapped: x', '[INFO] bench: tick 101'].join('\r\n');

test('what is loaded or happens is laid to the tick before it in the log', () => {
  const rows = byTick(LOG);
  assert.deepEqual([...rows.keys()], [99, 100, 101]);
  assert.deepEqual(rows.get(100), { loads: ['cop.png'], firsts: ['cruiser sent'] });
  assert.deepEqual(rows.get(99).loads, []);
});

test('a long frame names its dearest phase, its cause and what was read', () => {
  const frames = { wall_ms: [500, 5, 747], tick: [1, 100, 101], process_ms: [1, 1, 20], draw_ms: [1, 1, 700], flush_ms: [0, 0, 2], pump_ms: [0, 0, 19000],
    strips: { misses: [{ kind: 'late', path: 'res://a/cop.png', ms: 30, tick: 101 }, { kind: 'cold', path: 'b.png', ms: 9, tick: 50 }] } };
  const [f, ...rest] = longFrames(frames, byTick(LOG), new Map([[101, 'present']]), 100);
  assert.equal(rest.length, 0); // tick 1 is the load's own
  assert.deepEqual(f, { tick: 101, wall: 747, phase: 'draw', phaseMs: 700, cause: 'present', loads: ['cop.png'], firsts: ['cruiser sent'], strips: ['late cop.png 30 ms'] });
});

test('only a tick that is long in two rounds comes again', () => {
  const at = (...ticks) => ticks.map((tick) => ({ tick, wall: 200 }));
  assert.deepEqual(again([at(300, 1741), at(301, 900), at()]), [{ tick: 300, rounds: 2, walls: [200, 200] }]);
  assert.deepEqual(again([at(300, 301), at()]), []); // twice in one round is one round
});

test('an unknown argument or a missing folder is refused', () => {
  assert.throws(() => parse(['list']), /--out/);
  assert.throws(() => parse(['run', '--out=x', '--sed=2']), /unknown argument/);
});
