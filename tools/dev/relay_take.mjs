#!/usr/bin/env node
// The full run takes the shortest line. This second nine-second take empties the reel twice.
import { mkdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { runGodot } from '../lib/godot.mjs';
import { ROOT, readJson } from '../lib/repo.mjs';
import { encode } from './boss3d_movie.mjs';
import { probe } from './studio_reel.mjs';

export function validPadTake(log) {
  return log?.schema === 'gtai.relay_pad_take/1' && log.id === '02' && log.ticks === 540 &&
    log.button_errors === 0 && log.stick === true && log.mission?.rewinds === 1 &&
    [log.early, log.rewind, log.shield, log.impact].every(Number.isInteger) &&
    log.early > 0 && log.early < log.rewind && log.rewind < log.shield &&
    log.shield < log.impact && log.impact <= log.ticks;
}

async function main() {
  if (process.argv.length !== 2) throw Error('Usage: node tools/dev/relay_take.mjs');
  const dir = join(ROOT, 'build/round/02');
  mkdirSync(dir, { recursive: true });
  const start = Date.now();
  function fresh(file) {
    const path = join(dir, file);
    const stat = statSync(path);
    if (!stat.size || stat.mtimeMs < start - 1000) throw Error('Stale capture ' + path);
    return path;
  }
  const flags = ['--fixed-fps', '60', '--write-movie', join(dir, 'rewind.avi'),
    'res://dev/field/relay/pad_take.tscn'];
  const fail = /^(?:SCRIPT |SHADER )?ERROR:/m;
  const result = await runGodot(flags, { name: 'relay-pad', headless: false, timeoutMs: 600000, stopOn: fail });
  if (result.status !== 0 || fail.test(result.out)) throw Error(result.out.slice(-1800));
  const take = readJson(fresh('rewind.json'));
  console.log(take);
  if (!validPadTake(take)) throw Error('Check the input tape and shield contact');
  encode(fresh('rewind.avi'), true);
  const video = probe(fresh('rewind.mp4'));
  if (Number(video.nb_frames) !== take.ticks) throw Error('Check the pad take duration');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch(error => { console.error(error.message); process.exitCode = 1; });
}
