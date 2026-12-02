import assert from 'node:assert/strict';
import test from 'node:test';
import { byScript, parseLeaks } from './leaks.mjs';

test('LEAK lines parse per script, once per pair, other lines ignored', () => {
  const log = [
    'res://tests/unit/test_a.gd',
    'LEAK: res://tests/integration/test_cast_prologue_tracks.gd InputMap action radio_next added',
    '  LEAK: res://tests/unit/test_b.gd ViewMode top -> tilt\r',
    'LEAK: res://tests/integration/test_cast_prologue_tracks.gd InputMap action radio_next added',
    'LEAK without a script',
  ].join('\n');
  const leaks = parseLeaks(log);
  assert.deepEqual(leaks, [
    { script: 'res://tests/integration/test_cast_prologue_tracks.gd', what: 'InputMap action radio_next added' },
    { script: 'res://tests/unit/test_b.gd', what: 'ViewMode top -> tilt' },
  ]);
  assert.deepEqual(Object.keys(byScript(leaks)), ['res://tests/integration/test_cast_prologue_tracks.gd', 'res://tests/unit/test_b.gd']);
});

test('newLeakers: only scripts the allowlist does not name', async () => {
  const { newLeakers } = await import('./leaks.mjs');
  const leaks = [{ script: 'res://a.gd', what: 'x' }, { script: 'res://b.gd', what: 'y' }, { script: 'res://a.gd', what: 'z' }];
  assert.deepEqual(newLeakers(leaks, { scripts: { 'res://a.gd': { area: '02' } } }), ['res://b.gd']);
  assert.deepEqual(newLeakers([], { scripts: {} }), []);
});

test('the shipped allowlist is owned, line by line', async () => {
  const { ALLOW } = await import('./leaks.mjs');
  const { readFileSync } = await import('node:fs');
  const allow = JSON.parse(readFileSync(ALLOW, 'utf8'));
  for (const [s, row] of Object.entries(allow.scripts)) assert.match(row.area, /^(0[1-9]|10)$/, s);
});
