import assert from 'node:assert/strict';
import test from 'node:test';
import { buildReach } from './reach_index.mjs';
import { parseArgs } from './run_scenarios.mjs';
import { SMOKE, mapScenarios } from './scenario_map.mjs';

const sources = {
  'features/combat/fx.gd': 'class_name ShotFx\n',
  'features/combat/arena.gd': 'func f():\n\tShotFx.new()\n',
  'features/hud/lonely.gd': 'class_name Lonely\n',
  'boot/game.gd': 'extends Node\n',
};
const index = {
  tests: {
    'tests/scenarios/scenario_gunplay_fight.gd': 'ShotFx.new()',
    'tests/scenarios/scenario_city_chase.gd': 'func run(): pass',
    'tests/scenarios/scenario_replay_60s.gd': 'func run(): pass',
  },
  classNames: (p) => [...(sources[p] ?? '').matchAll(/^class_name\s+(\w+)/gm)].map((m) => m[1]),
  reach: buildReach({ sources, autoloads: { Game: 'boot/game.gd' } }),
};

test('a reached file selects the scenarios naming its class; a changed scenario selects itself', () => {
  assert.deepEqual(mapScenarios(['project/features/combat/fx.gd'], index).names, ['gunplay_fight']);
  assert.deepEqual(mapScenarios(['project/tests/scenarios/scenario_city_chase.gd'], index).names, ['city_chase']);
});

test('an autoload is FULL; an unreached file runs the smoke set, not everything', () => {
  assert.match(mapScenarios(['project/boot/game.gd'], index).full, /autoload Game/);
  const r = mapScenarios(['project/features/hud/lonely.gd'], index);
  assert.equal(r.full, null);
  assert.deepEqual(r.names, [...SMOKE].sort());
});

test('run_scenarios takes --changed and --changed=<ref>', () => {
  assert.equal(parseArgs(['--changed']).changed, true);
  assert.equal(parseArgs(['--changed=main']).changed, 'main');
});
