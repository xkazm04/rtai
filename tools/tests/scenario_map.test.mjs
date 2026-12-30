import assert from 'node:assert/strict';
import test from 'node:test';
import { buildReach } from './reach_index.mjs';
import { PROJECT, rel, walk } from '../lib/repo.mjs';
import { parseArgs } from './run_scenarios.mjs';
import { SMOKE, mapScenarios, scenarioIndex, watchesOf } from './scenario_map.mjs';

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

test('a scenario is run for the paths its Watches lines name, beside the smoke set or a reached one', () => {
  const tests = { ...index.tests, 'tests/scenarios/scenario_wave.gd': '## Watches: features/hud/ data/tables/wave\n## Watches: tests/scenarios/kit.gd\n' };
  const map = (p) => mapScenarios([p], { ...index, tests }).names;
  assert.deepEqual(map('project/features/hud/lonely.gd'), [...SMOKE, 'wave'].sort());
  assert.deepEqual(map('project/features/combat/fx.gd'), ['gunplay_fight']);
  assert.deepEqual(map('project/tests/scenarios/kit.gd'), ['wave']);
  assert.ok(!map('project/features/hud/notes.md').includes('wave'));
});

test('the squads, the gauntlet and Torque run the scenarios that watch their mends; no Watches entry is stale', () => {
  const real = scenarioIndex();
  const names = (p) => mapScenarios([p], real).names;
  assert.ok(names('project/features/combat/squad/squad_walk_in.gd').includes('street_wave'));
  assert.ok(names('project/features/gauntlet/gauntlet_waves.gd').includes('street_wave'));
  assert.ok(names('project/features/bosses/torque/torque_way.gd').includes('torque_duel'));
  const files = walk(PROJECT, () => true).map((f) => rel(f).slice('project/'.length));
  for (const [t, text] of Object.entries(real.tests)) {
    for (const w of watchesOf(text)) assert.ok(files.some((f) => f.startsWith(w)), `${t} watches ${w}, which is not there`);
  }
});
