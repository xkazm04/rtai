// The same track format, 32 px/m projection, one-second trail and nearby
// partner marks as the enemy evidence pipeline. Require full eight-second lives.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { pickWindows, positionAt, renderWindow } from '../../gauntlet/dot_clips.mjs';
import { KINDS } from './score.mjs';

const read = file => JSON.parse(readFileSync(file, 'utf8'));
const ticks = 480;
const fps = 10;

export function regular(tracks, result) {
  assert.equal(tracks.schema, 'gtai.foes-tracks/1');
  assert.equal(tracks.tick_hz, 60);
  assert.equal(tracks.step, 6);
  assert.equal(tracks.seed, result.seed);
  const cohorts = new Map();
  for (const foe of tracks.foes) {
    if (!cohorts.has(foe.spawn)) cohorts.set(foe.spawn, []);
    cohorts.get(foe.spawn).push(foe);
  }
  const starts = [...cohorts.keys()].sort((a, b) => a - b);
  assert.equal(starts.length, result.waves.length);
  const foes = [];
  for (const [index, time] of starts.entries()) {
    const wave = result.waves[index];
    const group = cohorts.get(time);
    const counts = {};
    for (const actor of group) counts[actor.kind] = (counts[actor.kind] ?? 0) + 1;
    assert.deepEqual(counts, wave.enemies, 'track group does not match wave roster');
    if (wave.n % 5 === 0 || counts.war_machine || counts.sergeant_mulroney) continue;
    for (const actor of group) foes.push({ ...actor, wave: wave.n });
  }
  return { ...tracks, foes };
}

function inView({ tracks, foe, t0 }) {
  // Same fixed centre as dot_clips.renderWindow. Do not lose the player or subject.
  const points = [];
  for (let t = t0; t < t0 + ticks; t += 6) {
    points.push(positionAt(foe.s, t), positionAt(tracks.rivet, t));
  }
  return [0, 1].every(axis => {
    const center = points.reduce((sum, p) => sum + p[axis], 0) / points.length;
    return points.every(p => Math.abs(p[axis] - center) * 32 <= (axis ? 180 : 300));
  });
}

// A firing flash, partner or player motion cannot substitute for subject travel.
// Use the same one-pixel floor for every kind, allowing long intentional holds.
export function moves({ foe, t0 }) {
  const [x0, y0] = positionAt(foe.s, t0);
  for (let t = t0 + 6; t < t0 + ticks; t += 6) {
    const [x, y] = positionAt(foe.s, t);
    if (Math.hypot(x - x0, y - y0) * 32 >= 1) return true;
  }
  return false;
}

export function choose(files) {
  const sources = files.map(file => regular(read(file),
    read(file.replace(/\.tracks\.json$/, '.result.json'))));
  const options = pickWindows(sources, { seed: 4203, perKind: 500, ticks, kinds: KINDS });
  const result = [];
  for (const kind of KINDS) {
    const pool = options.filter(row => row.foe.kind === kind && moves(row) && inView(row));
    const a = pool[0];
    const b = pool.find(x => x.tracks.seed !== a.tracks.seed) ?? pool.find(x => x.foe.uid !== a.foe.uid);
    if (!a || !b) throw Error('Need two complete eight-second paths for ' + kind);
    result.push(a, b);
  }
  return splitEncounters(result);
}

// Each pair is one role. Keep both samples, but avoid showing two views of
// the same fight in a single review. Four roles give just 16 assignments.
export function splitEncounters(pairs) {
  assert.equal(pairs.length, 2 * KINDS.length);
  const overlap = (a, b) => a.tracks.seed === b.tracks.seed && Math.abs(a.t0 - b.t0) < ticks;
  for (let mask = 0; mask < 2 ** KINDS.length; mask++) {
    const order = pairs.slice();
    for (let i = 0; i < order.length; i += 2) {
      if (mask & (1 << (i / 2))) [order[i], order[i + 1]] = [order[i + 1], order[i]];
    }
    if (order.every((row, i) => !order.some((other, j) =>
      i < j && i % 2 === j % 2 && overlap(row, other)))) return order;
  }
  throw Error('Add recordings to separate overlapping encounters in the blind review');
}

export function pathClip({ tracks, foe, t0 }) {
  const frames = renderWindow(tracks, foe, t0, { ticks, partners: true, trail: 1 });
  assert.equal(frames.length, fps * 8);
  return {
    bytes: Buffer.concat(frames), fps,
    source: { seed: tracks.seed, uid: foe.uid, wave: foe.wave, t0, ticks },
  };
}
