import assert from 'node:assert/strict';
import test from 'node:test';
import { readFileSync } from 'node:fs';
import { validate } from '../lib/mini_schema.mjs';
import { arenaArgs, parseArgs } from './numbers.mjs';

const read = path => JSON.parse(readFileSync(new URL('../../project/' + path, import.meta.url), 'utf8'));

test('the sparring study uses the real boss contract outside the shipped list', () => {
  const table = read('dev/n38_spar/spar.json');
  assert.deepEqual(validate(read('data/schemas/bosses.schema.json'), table), []);
  assert.equal(table.aim_lock_at_windup, false);
  assert.deepEqual(Object.keys(table.bosses), ['latch']);
  assert.ok(!read('data/tables/bosses.json').bosses.latch);
});

test('spar uses the dev scene and real reads, with pressure confined to this scene', () => {
  const opts = parseArgs(['--boss=spar', '--bots=humanduel,sparpress,sparroll']);
  const args = bot => arenaArgs(opts, 2, bot, 'run.json');
  const human = args('humanduel');
  assert.equal(human[0], 'res://dev/n38_spar/spar.tscn');
  assert.ok(!human.some(a => a.startsWith('--boss=')));
  for (const flag of ['--bot=boss', '--bot-human', '--bot-style=duel']) assert.ok(human.includes(flag));
  for (const bot of ['sparpress', 'sparroll']) {
    assert.ok(args(bot).includes('--bot=' + bot));
    assert.throws(() => parseArgs(['--boss=torque', '--bots=' + bot]), /unknown bot/);
  }
});
