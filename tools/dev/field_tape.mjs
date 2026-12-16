#!/usr/bin/env node
// Compare observable mission receipts from discrete, pre-recorded button presses.
import { deepStrictEqual, ok } from 'node:assert';
import { mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { validate } from '../lib/mini_schema.mjs';
import { runGodot } from '../lib/godot.mjs';
import { encode } from './boss3d_movie.mjs';
import { jobs } from './field.mjs';

const library = join(ROOT, 'tools/dev/field_tapes');
const schema = readJson(join(library, 'tape.schema.json'));
const known = id => jobs.some(j => j[0] === id);

export function check(tape) {
  const errors = validate(schema, tape);
  if (errors.length) throw Error(errors.join('\n'));
  if (!known(tape.id)) throw Error('Unknown field adapter');
  for (const section of [tape.taps, tape.steps]) {
    const keys = Object.keys(section);
    if (!keys.length || keys.some(k => !/^[1-9][0-9]*$/.test(k) || +k > tape.ticks)) {
      throw Error('Expected canonical positive ticks inside the run');
    }
  }
  if (!Object.keys(tape.expect).length) throw Error('Name at least one mission consequence');
  return tape;
}

export function confirm(tape, result) {
  deepStrictEqual(result.schema, 'gtai.field_result/1');
  for (const key of ['id', 'outcome', 'ticks']) deepStrictEqual(result[key], tape[key], key);
  for (const [k, v] of Object.entries(tape.expect)) deepStrictEqual(result.mission[k], v, k);
}

export async function play(id, mode = '--check') {
  if (!known(id) || !['--check', '--stills', '--film'].includes(mode)) {
    throw Error('Usage: node tools/dev/field_tape.mjs <id> [--check | --stills | --film]');
  }
  const tape = check(readJson(join(library, id + '.json')));
  if (tape.id !== id) throw Error('Tape belongs to another job');
  const dir = join(ROOT, 'build/studio/alternate', id);
  mkdirSync(dir, { recursive: true });
  const master = join(dir, 'alternate.avi');
  const film = mode === '--film';
  const ticks = Object.keys(tape.steps).map(Number);
  const frames = mode === '--check' ? [] : ticks;
  const packet = { id, ticks: tape.ticks, taps: tape.taps, frames, film };
  const args = ['--fixed-fps', '60', '--resolution', '1280x800'];
  if (film) args.push('--write-movie', master);
  args.push('res://dev/field/tape.tscn');
  const start = Date.now() - 1000;
  const result = await runGodot(args, {
    name: 'field-tape-' + id, headless: mode === '--check', timeoutMs: 480000,
    env: { ...process.env, RTAI_FIELD_TAPE: JSON.stringify(packet) },
    stopOn: /^(?:SCRIPT |SHADER )?ERROR:/,
  });
  if (result.status !== 0 || /^(?:SCRIPT |SHADER )?ERROR:/m.test(result.out)) throw Error(result.out.slice(-1800));
  const recent = file => {
    const stat = statSync(file);
    ok(stat.size && stat.mtimeMs >= start, 'Missing new output ' + file);
  };
  const path = join(dir, 'receipt.json');
  recent(path);
  const receipt = readJson(path);
  console.log(id, receipt.outcome, receipt.ticks, receipt.mission);
  confirm(tape, receipt);
  if (frames.length) {
    const index = frames.map(tick => ({ tick, file: 'device-' + tick + '.png', action: tape.steps[tick] }));
    for (const row of index) recent(join(dir, row.file));
    writeFileSync(join(dir, 'index.json'), JSON.stringify(index, null, 2) + '\n');
  }
  if (film) {
    recent(master);
    encode(master, true);
    recent(join(dir, 'alternate.mp4'));
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  play(...process.argv.slice(2)).catch(error => {
    console.error(error);
    process.exitCode = 1;
  });
}
