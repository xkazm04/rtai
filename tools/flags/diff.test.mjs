import assert from 'node:assert/strict';
import test from 'node:test';
import { buildReach, reachOf } from '../tests/reach_index.mjs';
import { changedFlags } from './diff.mjs';

const table = (rows) => JSON.stringify({ schema: 'gtai.launch_flags/1', flags: rows });
const row = (flag, extra = {}) => ({ area: '03', flag, kind: 'arm', sim: false, status: 'live', ...extra });

test('changedFlags: added, removed and edited rows; a broken side is null', () => {
  const a = table({ riot_tell: row('--riot-tell'), gore: row('--gore'), old: row('--old') });
  const b = table({ riot_tell: row('--riot-tell', { default: 'on' }), gore: row('--gore'), fresh: row('--fresh') });
  assert.deepEqual(changedFlags(a, b), ['--fresh', '--old', '--riot-tell']);
  assert.deepEqual(changedFlags(a, a), []);
  assert.deepEqual(changedFlags(null, a), ['--gore', '--old', '--riot-tell'], 'a new table: every row');
  assert.equal(changedFlags(a, '{ not json'), null);
});

test('a registry diff maps to the registry tests and the tests naming a changed flag, not to every FlagRegistry user', () => {
  const sources = {
    'core/flags/flag_registry.gd': 'class_name FlagRegistry\nconst TABLE = "res://data/tables/launch_flags.json"\n',
    'boot/launch_args.gd': 'func f():\n\tFlagRegistry.shared()\n',
  };
  const tests = {
    'tests/unit/test_flag_registry.gd': 'FlagRegistry.parse()',
    'tests/unit/test_launch_args.gd': 'LaunchArgs.known()',
    'tests/unit/test_riot.gd': 'LaunchArgs.parse(["--riot-tell=off"])',
    'tests/unit/test_gore.gd': 'LaunchArgs.parse(["--gore"])',
    'tests/unit/test_other.gd': 'FlagRegistry.shared()',
  };
  const reach = buildReach({ sources, autoloads: { LaunchArgs: 'boot/launch_args.gd' } });
  const index = { tests, classNames: () => [], reach, changedFlags: ['--riot-tell'] };
  const r = reachOf(['project/data/tables/launch_flags.json'], index);
  assert.equal(r.full, null);
  assert.deepEqual(Object.keys(r.reached), ['tests/unit/test_flag_registry.gd', 'tests/unit/test_launch_args.gd', 'tests/unit/test_riot.gd']);
  const unknown = reachOf(['project/data/tables/launch_flags.json'], { ...index, changedFlags: null });
  assert.ok(Object.keys(unknown.reached).includes('tests/unit/test_other.gd'), 'unknown rows: the ordinary one-hop map');
});
