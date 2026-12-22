import { test } from 'node:test';
import assert from 'node:assert/strict';
import { main, overlay, playArgs, rowsOf, scriptErrors, sight, summarise, table } from './fuzz.mjs';

const RUN = { mode: 'survival', seed: 7, waves: 0, controls: 'wheel', profile: 'fuzz', wave_timeout_s: 0, breather: false, loadout: '' };
const TAPE = { schema: 'gtai.replay/1', run: RUN, flags: ['--n42=on'], fault: { tick: 900 } };

test('a killed hunt loses only its half line', () => {
  assert.equal(rowsOf('{"seed":1}\n{"seed":2}\n{"se').length, 2);
});

test('faults are counted by rule and subject, and the cut tape joins its rule', () => {
  const fault = { rule: 'in_wall', subject: 'swat', tick: 40, detail: 'deep' };
  const s = summarise([
    { seed: 1, ticks: 100, wave: 3, case: { start_wave: 2 }, faults: [fault] },
    { seed: 2, ticks: 50, wave: 2, case: { start_wave: 2 }, faults: [fault], replay: 'tick 50/49' },
    { found: 'in_wall:swat', seed: 2, tick: 40, detail: 'deep', tape: 'x.json', tape_ticks: 120, reproduced: true },
  ]);
  assert.deepEqual([s.cases, s.ticks, s.waves, s.faults.length], [2, 150, 3, 1]);
  assert.deepEqual([s.faults[0].times, s.faults[0].seeds], [2, [1, 2]]);
  assert.match(table(s), /2x in_wall:swat .*2\.0 s tape/);
  assert.match(table(s), /REPLAY seed 2: tick 50\/49/);
});

test('a tape opens in its own scene with its own flags', () => {
  const p = playArgs(TAPE, 'C:/t.json', { windowed: true });
  assert.equal(p.args[0], 'res://dev/fuzz/tape_survival.tscn');
  for (const a of ['--play-tape=C:/t.json', '--seed=7', '--n42=on', '--bot=average', '--breather=off', '--controls=wheel', '--from-tick=540']) assert.ok(p.args.includes(a), a);
});

test('a tape of a person keeps the person\'s trigger, and another tape is refused', () => {
  assert.ok(!playArgs({ ...TAPE, run: { ...RUN, profile: 'human' } }, 't').args.includes('--bot=average'));
  assert.ok(playArgs({ schema: 'gtai.replay/1' }, 't').error);
});

test('script errors are counted by the first script line they name', () => {
  const log = 'x\nSCRIPT ERROR: Bad call\n   at: draw (res://a/b.gd:12)\n   GDScript backtrace\nERROR: engine thing\n   at: foo (core/x.cpp:3)\nSCRIPT ERROR: Bad call\n   at: draw (res://a/b.gd:12)\n';
  assert.deepEqual(scriptErrors(log), { 'a/b.gd:12 SCRIPT ERROR: Bad call': 2, 'engine ERROR: engine thing': 1 });
});

test('a flag given to check replaces the tape\'s own', () => {
  assert.deepEqual(overlay(['--n42=on', '--hunt-n43=off'], ['--hunt-n43=on']), ['--n42=on', '--hunt-n43=on']);
});

test('usage errors exit 2 and launch nothing', async () => {
  const runner = () => assert.fail('launched');
  for (const argv of [[], ['table'], ['play'], ['play', 'no-such.json'], ['check'], ['hunt', '--minutes=x']]) assert.equal(await main(argv, { runner, out: () => {} }), 2);
});

test('a rule that had nothing to look at is not covered, not quiet', () => {
  const row = (looks) => ({ seed: 1, ticks: 10, wave: 1, faults: [], looks });
  const text = table(summarise([row({ no_tell: 0, in_wall: 5 }), row({ no_tell: 0, in_wall: 0 })]));
  assert.match(text, /NOT COVERED .*: no_tell$/m);
  assert.doesNotMatch(table(summarise([row({ no_tell: 2 })])), /NOT COVERED/);
});

test('a view that drew nothing is told from one without errors', () => {
  assert.deepEqual(sight('[INFO] sight: 12 of 30 canvas items drawn: ArenaView Label\n'), { drawn: 12, items: 30, kinds: ['ArenaView', 'Label'] });
  assert.equal(sight('[INFO] tape: identical').drawn, 0);
});
