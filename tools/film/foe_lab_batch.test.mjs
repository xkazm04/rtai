import assert from 'node:assert/strict';
import test from 'node:test';
import { labArgs, parse, summarize, table } from './foe_lab_batch.mjs';

test('parse: seeds as a range or a list, the default flags, unknown configs refused', () => {
  const a = parse(['--out=build/x.jsonl', '--seeds=3-5', '--waves=4']);
  assert.deepEqual([a.seeds, a.waves, a.configs], [[3, 4, 5], 4, ['off', 'ignore', 'reader']]);
  assert.deepEqual(a.flags, ['--n39=on', '--stance=on', '--bot=average']);
  assert.deepEqual(parse(['--out=x.jsonl', '--seeds=7,9', '--', '--new-foes=on']).flags, ['--new-foes=on']);
  assert.throws(() => parse(['--seeds=1-2']));
  assert.throws(() => parse(['--out=x.jsonl', '--configs=off,nope']));
  assert.throws(() => parse(['--out=x.jsonl', '--waves=40']));
});

test('labArgs: the game\'s waves to the asked wave, the config\'s answer, off turns the kinds off', () => {
  const a = parse(['--out=x.jsonl', '--waves=6']);
  assert.deepEqual(labArgs(a, 'off', 4), ['--lab=wave', '--lab-wave=6', '--lab-s=900', '--seed=4', '--answer=bot', '--new-foes=off', '--n39=on', '--stance=on', '--bot=average']);
  assert.ok(labArgs(a, 'parry', 1).includes('--answer=reader-parry'));
  assert.ok(labArgs(a, 'reflex', 1).includes('--answer=reader-reflex'));
});

test('summarize: survivors, deaths by wave, the hp the new kinds\' own blows took, the reader\'s cues', () => {
  const rows = [
    { config: 'ignore', seed: 1, hp_lost: 100, rivet_alive: false, wave: 3, kills: 1, by: { pounce: 36, haul_punch: 24, pistol: 40 } },
    { config: 'ignore', seed: 2, hp_lost: 60, rivet_alive: true, wave: 7, kills: 5, by: { lob: 4, snap_catch: 6, baton: 50 } },
    { config: 'reader', seed: 1, hp_lost: 30, rivet_alive: true, wave: 7, kills: 6, by: { pistol: 30 }, reader: { seen: 10, answered: 8, missed: 2 } },
  ];
  const s = summarize(rows);
  assert.deepEqual([s.ignore.runs, s.ignore.survived, s.ignore.died_in_wave], [2, 1, { 3: 1 }]);
  assert.deepEqual([s.ignore.hp_lost_median, s.ignore.hp_to_new_kinds_mean, s.ignore.new_kills_mean], [80, 35, 3]);
  assert.deepEqual([s.reader.cues_seen, s.reader.cues_answered, s.reader.cues_missed], [10, 8, 2]);
  const lines = table(s).split('\n');
  assert.equal(lines.length, 4);
  assert.match(lines[2], /^\| ignore \| 2 \| 1 \| w3 x1 \| 80 \| 80 \| 35 \| 3 \| - \|$/);
});
