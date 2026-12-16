import { existsSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { isDeepStrictEqual } from 'node:util';
import { clip } from './field_cues.mjs';
import { readJson } from '../lib/repo.mjs';

const stories = {
  drop: 'Watch the loaded rack rise and the courier pitch toward the parcel’s landing point.',
  sort: 'The couriers split and hold their positions. Each one dips just before its own drop.',
  sweep: 'The high rotor counterbalances the low one. Watch the planted foot and follow the low arm through its arc.',
  pulse: 'Both hammers rise together. The shock front starts on the slam and crosses the floor at the collision speed.',
  vent: 'Kiln braces to vent. The outlets set the direction before the heat streams out.',
  clamp: 'Follow the extended arms. Kiln spreads the presses, then brings them together.',
  rush: 'Kiln leans away and loads the boosters before committing to a straight dash.',
};
const responses = {
  drop: ['One parcel', 'Counter as it lands to send it back. A late sidestep also clears the drop.'],
  sort: ['Three staggered drops', 'Move off the line or dodge past one landing. These parcels cannot be returned.'],
  sweep: ['Low sweep', 'Jump over the low disc. Close in for an airborne strike.'],
  pulse: ['Expanding wave', 'Watch the wave reach Rivet. Jump over it or dodge inward through the front.'],
  clamp: ['Closing presses', 'Back out of the gap or dodge through a moving press.'],
  vent: ['Heat jet', 'Leave the lane and hit an exposed side. The jet keeps burning after a short dodge.'],
  rush: ['Forward charge', 'Step across the line of travel or counter as the body arrives.'],
};
const casts = { servo: ['drop', 'sort', 'sweep'], kiln: ['pulse', 'clamp', 'vent', 'rush'] };
const safe = (dir, url) => existsSync(join(dir, url));
const when = (dir, url) => statSync(join(dir, url), { throwIfNoEntry: false })?.mtimeMs ?? 0;

// The presentation may change. The pilot run, contact order and end state must agree.
export function compare(normal, guides) {
  if (!guides || normal.finish !== guides.finish || normal.hp !== guides.hp ||
    normal.returns !== guides.returns || !isDeepStrictEqual(normal.frames, guides.frames)) {
    throw Error('Training changed the ' + normal.boss + ' / ' + normal.art + ' pilot');
  }
}

export function tellFrames(dir) {
  const root = '../boss3d/';
  const plain = root + 'review/runs.json';
  const aids = root + 'training/runs.json';
  if (!safe(dir, plain) || !safe(dir, aids)) return;
  const runs = readJson(join(dir, plain)).runs;
  const training = readJson(join(dir, aids)).runs;
  const old = 'boss-previous/review/';
  const prior = safe(dir, old + 'runs.json') ? readJson(join(dir, old, 'runs.json')).runs : [];
  const find = (rows, boss, art) => rows.find(r => r.boss === boss && r.art === art);
  const frames = [];
  const skins = { servo: 'express', kiln: 'night' };
  const names = { servo: 'Servo', kiln: 'Kiln' };
  for (const [boss, art] of Object.entries(skins)) {
    const row = find(runs, boss, art);
    if (!row) return;
    const history = find(prior, boss, art);
    const video = root + boss + '-' + art + '.mp4';
    const filmed = when(dir, video) > when(dir, plain);
    for (const move of casts[boss]) {
      for (const suffix of ['_tell', '']) {
        const name = move + suffix;
        const tick = row.frames[name];
        const src = boss + '/' + art + '/' + name + '.png';
        const url = root + 'review/' + src;
        const guide = root + 'training/' + src;
        if (!tick || !safe(dir, url) || !safe(dir, guide)) continue;
        const before = history?.frames[name] === tick && safe(dir, old + src) ? old + src : null;
        const label = move[0].toUpperCase() + move.slice(1) + (suffix ? ' 1' : ' 2');
        const text = names[boss] + '  /  ' + (suffix ? 'Wind-up' : 'Release') + '  ·  Frame ' + tick;
        const drill = suffix ? clip(dir, filmed && video, boss, move, tick) : {};
        frames.push({ boss, move, answer: responses[move][0], response: responses[move][1],
          ...drill, label, url, guide, before, tick, text, note: stories[move], film: filmed ? video : null });
      }
    }
  }
  for (const row of runs) compare(row, find(training, row.boss, row.art));
  if (frames.length !== 14) throw Error('Seven wind-ups and seven releases required');
  return { ready: true, frames, art: frames[0].before, checked: runs.length };
}
