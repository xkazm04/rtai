#!/usr/bin/env node
// Native cadence, no title overlays. Keep the 60 Hz edit list beside the MP4.
import { join } from 'node:path';
import { writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { probe, render } from './studio_reel.mjs';

const root = join(ROOT, 'build/after');
const selects = [
  ['relay', 0, 198, 0],
  ['relay', 477, 639, 0],
  ['cloud', 48, 564, 0],
  ['pistol', 156, 432, -2],
  ['machine_gun', 147, 435, -2],
  ['sword', 132, 492, -2],
];

export function cuts(rows) {
  let total = 0;
  const parts = selects.map(([id, start, end, db]) => {
    const row = rows.find(r => r.id === id);
    if (!row?.movie || !(end <= row.ticks) || !row.frames.some(f => f.tick > start && f.tick <= end)) {
      throw Error('Missing reviewed gameplay for ' + id);
    }
    const offset = total;
    total += end - start;
    return { id, film: row.movie, at: start / 60, length: (end - start) / 60, db, start, end, offset };
  });
  if (total !== 1800) throw Error('Expected exactly 30 seconds');
  return parts;
}

function exportMovie() {
  const { rows } = readJson(join(root, 'play.json'));
  for (const { movie, ticks } of rows) {
    if (!movie || Number(probe(join(root, movie)).nb_frames) < ticks) throw Error('Incomplete run');
  }
  const plan = cuts(rows);
  render(plan, join(root, 'reel.mp4'), root);
  const csv = ['scene,source,in_frame,out_exclusive,output_frame,fps,gain_db'];
  for (const p of plan) csv.push([p.id, p.film, p.start, p.end, p.offset, 60, p.db].join(','));
  writeFileSync(join(root, 'reel.csv'), csv.join('\r\n') + '\r\n');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) exportMovie();
