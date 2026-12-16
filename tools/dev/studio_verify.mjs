#!/usr/bin/env node
// Read-only handoff check. No Godot run or footage regeneration.
import { readFileSync, realpathSync } from 'node:fs';
import { isAbsolute, join, relative, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { order, firstPass } from './studio_notes.mjs';
import { plan, alternatePlan, bossPlan, timelines, editList, probe } from './studio_reel.mjs';

export function verifyRanges(edits, count) {
  const sources = new Map();
  let shots = 0;
  for (const [file, parts] of edits) {
    let length = 0;
    for (const { film, at, length: seconds } of parts) {
      if (!sources.has(film)) sources.set(film, count(film));
      const first = Math.round(at * 60);
      const n = Math.round(seconds * 60);
      if (!(n > 0 && first >= 0 && first + n <= sources.get(film))) throw Error('Overruns ' + film);
      length += n;
      shots++;
    }
    if (count(file) !== length) throw Error('Wrong frame count in ' + file);
  }
  return { sources: sources.size, shots, edits: edits.length };
}

export function verify(phase) {
  if (!['01', '02'].includes(phase)) throw Error('Choose a recorded hour, 01 or 02');
  const root = realpathSync(join(ROOT, 'build'));
  const dir = join(root, 'studio');
  const gallery = readJson(join(dir, 'hour-' + phase + '.json'));
  const { rows, sheet, reel, combat } = gallery;
  // The original first-hour gallery predates shot lists. It is an immutable
  // baseline, so validate its recordings and frame links without rewriting it.
  const legacy = phase === '01' && !Object.hasOwn(gallery, 'sheet');
  if (gallery.phase !== phase || (!legacy && sheet !== 'edits-' + phase + '.csv') ||
      rows.map(row => row.id).join() !== (phase === '02' ? order : firstPass).join()) {
    throw Error('Rebuild the gallery and shot list');
  }
  function asset(file) {
    if (!file || !/^[a-zA-Z0-9_./-]+$/.test(file)) throw Error('Missing or invalid gallery link');
    const path = realpathSync(join(dir, file));
    const local = relative(root, path);
    if (isAbsolute(local) || local.startsWith('..' + sep)) throw Error('Outside build folder');
    return path;
  }
  const args = [phase, rows, plan(phase, rows), alternatePlan(rows), combat ? bossPlan() : []];
  const edits = timelines(...args);
  const links = [reel, ...(combat ? [combat] : [])];
  for (const row of rows) {
    links.push(row.clip);
    if (row.alternateFilm && Number.isFinite(row.alternateStart)) links.push(row.alternateClip);
    for (const item of [row.now, row.before, row.concept]) if (item) asset(item);
    for (const frame of [...row.frames, ...row.alternate]) {
      asset(frame.file);
      if (frame.aid) asset(frame.aid);
    }
  }
  if (links.length !== edits.length || !edits.every(([file]) => links.includes(file)) ||
      (!legacy && readFileSync(asset(sheet), 'utf8') !== editList(...args))) {
    throw Error('Shot list or links disagree with the gallery');
  }
  return { ...verifyRanges(edits, file => Number(probe(asset(file)).nb_frames)), sheet: !legacy };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  console.log(verify(process.argv[2]));
}
