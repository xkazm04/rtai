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
