import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from '../lib/repo.mjs';
import { PROBE_DEPS } from './rev_tree.mjs';

test('PROBE_DEPS: swing_log, dodge_pilot and ring_ticks with their uids, all present', () => {
  assert.deepEqual(PROBE_DEPS, [
    'project/dev/foes_n33/swing_log.gd',
    'project/dev/foes_n33/swing_log.gd.uid',
    'project/dev/foes_n33/dodge_pilot.gd',
    'project/dev/foes_n33/dodge_pilot.gd.uid',
    'project/dev/foes_n33/ring_ticks.gd',
    'project/dev/foes_n33/ring_ticks.gd.uid',
    'project/dev/foes_n33/ring_ticks.tscn',
  ]);
  for (const d of PROBE_DEPS) assert.ok(existsSync(join(ROOT, d)), d);
});
