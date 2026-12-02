import assert from 'node:assert/strict';
import { test } from 'node:test';
import { argsOf, RUNS, standing } from './census.mjs';

test('the census runs both scenes with vsync as shipped and off, each with its own hitch log', () => {
  assert.equal(RUNS.length, 4);
  const a = argsOf(RUNS[0], 10, 'x.jsonl');
  assert.ok(!a.includes('--disable-vsync'));
  assert.ok(argsOf(RUNS[2], 10, 'y').includes('--disable-vsync'));
  assert.ok(a.includes('--hitch-log=x.jsonl') && a.includes('--waves=10') && a.includes('--open=street'));
});

test('only outside or pump frames over 50 ms count against the host', () => {
  const text = [
    JSON.stringify({ kind: 'session', session: 's' }),
    JSON.stringify({ session: 's', frame: 1, wall_ms: 60, cause: 'outside' }),
    JSON.stringify({ session: 's', frame: 2, wall_ms: 45, cause: 'pump' }),
    JSON.stringify({ session: 's', frame: 3, wall_ms: 90, cause: 'script' }),
  ].join('\n');
  assert.deepEqual(standing(text).map((r) => r.frame), [1]);
});
