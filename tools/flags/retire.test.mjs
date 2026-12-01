import assert from 'node:assert/strict';
import test from 'node:test';
import { sites, verdict } from './retire.mjs';

test('sites: literal reads of a flag, marked when they name a before value; comments skipped', () => {
  const s = sites([{ path: 'project/features/a.gd', src: 'var on = not args.has("--pullback=off")\n# "--pullback=off" in a comment\nLaunchArgs.value("--pullback")\n' }], '--pullback', ['off']);
  assert.deepEqual(s.map((x) => [x.line, x.before]), [[1, true], [3, false]]);
});

test('verdict: FP-7 blockers are named; a cold arm with no users is ready', () => {
  const base = { row: { kind: 'arm', sim: false, status: 'live' }, users: [], recheck: [], hot: [] };
  assert.deepEqual(verdict(base), { ready: true, reasons: [] });
  const r = verdict({ ...base, row: { kind: 'arm', sim: true }, users: [1], recheck: ['x'], hot: ['f.gd'] });
  assert.equal(r.ready, false);
  assert.equal(r.reasons.length, 4);
  assert.match(verdict({ ...base, row: { kind: 'setting' } }).reasons[0], /only arms retire/);
});
