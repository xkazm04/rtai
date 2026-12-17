// Validate a round's independent pilot, rendering, recording and live timing evidence.
import { isDeepStrictEqual } from 'node:util';
import { valid, live } from './field.mjs';
import { pacing } from './boss3d.mjs';
import { validPadTake } from './relay_take.mjs';

export const missions = ['01', '02', '04', '06', '08', '09', '10'];
export const weapons = ['pistol', 'sword', 'machine_gun'];
export const partNames = { pistol: 'Pistol', machine_gun: 'Machine gun', sword: 'Sword' };

// Group render intervals by the elapsed second in which each one began.
// A slow render can span more than one physics tick. Never label an interval
// with a movie frame number, since the capture ran separately.
export function timeline(intervals) {
  const values = new Map();
  let elapsed = 0;
  if (!intervals?.length) throw Error('No render intervals');
  for (const us of intervals) {
    if (!Number.isSafeInteger(us) || us <= 0) throw Error('Bad render interval');
    const second = Math.floor(elapsed / 1e6);
    if (!values.has(second)) values.set(second, []);
    values.get(second).push(us);
    elapsed += us;
  }
  return Array.from(values, ([second, times]) => {
    times.sort((a, b) => a - b);
    const median = times[Math.ceil(times.length / 2) - 1];
    return { second, frames: times.length, typical: median / 1000, peak: times.at(-1) / 1000,
      late: times.filter(t => t >= 25000).length };
  });
}

export function sameRoute(id, logs) {
  const { check, review, film, bench, pace } = logs;
  for (const [mode, run] of Object.entries({ check, review, film, bench })) {
    if (!valid(run) || run.ticks !== check.ticks || !run.mission ||
        !isDeepStrictEqual(run.mission, check.mission)) throw Error(id + ' different route in ' + mode);
  }
  if (!isDeepStrictEqual(live(bench), pace)) throw Error(id + ' stale timing');
  return { ticks: check.ticks, mission: check.mission, stats: pace, trace: timeline(bench.intervals) };
}

export function sameKit(kit, logs) {
  const { check, review, film, bench, pace } = logs;
  for (const run of [check, review]) {
    if (run?.outcome !== 'win' || !Number.isInteger(run.ticks) || run.ticks !== check.ticks ||
        run.kit !== kit || run.style !== 'express' || !run.mission?.shots ||
        !isDeepStrictEqual(run.mission, check.mission)) throw Error('Wrong duel for ' + kit);
  }
  if (film?.kit !== kit || film.style !== 'express' || film.fps !== 60 ||
      !(film.frames >= check.ticks)) throw Error('Wrong film for ' + kit);
  const key = 'servo-' + kit;
  if (bench.ticks?.[key] !== check.ticks || logs.battle?.kit !== kit || logs.battle.ticks !== check.ticks ||
      !isDeepStrictEqual(logs.battle.mission, check.mission)) throw Error('Different live duel ' + kit);
  const stats = pacing(bench, [{ id: 'servo' }], weapons)[key];
  if (!stats || !isDeepStrictEqual(stats, pace[key])) throw Error('Stale timing for ' + kit);
  return { ticks: check.ticks, mission: check.mission, stats, trace: timeline(bench.usec[key]) };
}

export function verifyLength(name, count, ticks, film) {
  // Field results have a 91 frame tail. The workshop uses its own longer
  // victory animation, whose frame count is part of the recorder receipt.
  const length = weapons.includes(name) ? film?.frames : ticks + 91;
  if (!Number.isInteger(count) || count !== length || count < ticks || count > ticks + 360) {
    throw Error('Check recording length ' + name);
  }
}

export function verifyAlternate(name, log, ticks) {
  if (name === 'rewind' && validPadTake(log) && ticks === log.ticks && !log.mismatch.length) return;
  if (name === 'vault' && log.id === '09' && log.outcome === 'win' && log.mission?.vault === 3 &&
      log.mission.dealer > 0 && ticks === log.ticks + 90 && Number(log.video?.nb_frames) === ticks) return;
  if (name === 'flank' && !log.errors && log.events?.[0]?.[3] === 6 && log.waypoints === 4 &&
      log.mission?.orders === 5 && log.mission.emp === 1 && log.ticks === 960 && ticks === log.ticks + 1) return;
  throw Error('Invalid alternate take ' + name);
}

export function selected(frames, notes, dir) {
  const shots = notes.frames.map(([tick, label]) => {
    if (!Number.isInteger(tick) || tick <= 0 || !frames.includes(tick) || !label?.trim()) {
      throw Error('Unverified still at ' + dir + '/' + tick);
    }
    return { tick, label, image: dir + '/' + tick + '.png' };
  });
  const poster = shots.find(f => f.tick === notes.hero)?.image;
  if (!poster || !notes.controls || !notes.description || !notes.changes?.length || !notes.score ||
      !Array.isArray(notes.limits) || !Number.isFinite(notes.start)) throw Error('Missing notes for ' + dir);
  return { frames: shots, poster, controls: notes.controls, score: notes.score, start: notes.start };
}

// Edit on a 60 Hz timeline. Each game and each kit gets six seconds. The
// extra controller take in Relay shows both the toss and the powered shot.
export function clips(runs, gain = {}) {
  const reel = [];
  let cursor = 0;
  function cut(name, at, length, db = gain[name] ?? 0) {
    const run = runs[name];
    const start = Math.round(at * 60), n = Math.round(length * 60);
    if (!run?.video || !Number.isInteger(start) || !(start >= 0 && start + n <= run.ticks)) {
      throw Error('Shot outside gameplay in ' + name);
    }
    reel.push({ id: weapons.includes(name) ? 'servo' : name === 'rewind' ? '02' : name,
      source: name, film: run.video, at: start / 60, length: n / 60,
      offset: cursor / 60, db });
    cursor += n;
  }
  cut('01', 2.64, 2.4, gain.opening);
  cut('01', runs['01'].start, 3.6);
  cut('02', runs['02']?.start, 3);
  cut('rewind', 5.95, 3);
  for (const id of [...missions.slice(2), 'sword', 'pistol', 'machine_gun']) {
    cut(id, runs[id]?.start, 6);
  }
  if (cursor !== 3600) throw Error('Incomplete reel');
  return reel;
}

export function excerpt(run, seconds, length) {
  const first = Math.round(seconds * 60), ticks = length * 60;
  if (!Number.isInteger(first) || first < 0 || first + ticks > run.ticks) throw Error('Invalid highlight');
  const frames = run.frames.filter(f => f.tick > first && f.tick <= first + ticks)
    .map(f => ({ ...f, tick: f.tick - first }));
  if (!frames.length) throw Error('No stills for highlight');
  const poster = frames.some(f => f.image === run.poster) ? run.poster : frames[0].image;
  return { frames, poster, ticks, first };
}

// The pilot samples positions and cues before saving each frame. Group the
// rotary gun by bursts, and leave the actual release count on the receipt.
export function weaponCues(kit, check, review) {
  const events = review.events;
  if (!events?.length || !isDeepStrictEqual(events, check.events)) throw Error('Cue mismatch ' + kit);
  const primary = { pistol: 'fire', machine_gun: 'spray', sword: 'slash' }[kit];
  const shots = events.filter(e => e[4]?.includes(primary));
  const measured = kit === 'sword' ? review.contacts : review.traces;
  if (shots.length !== check.mission.shots || !isDeepStrictEqual(shots.map(e => e[0]), measured?.map(e => e[0]))) {
    throw Error('Unmeasured weapon cues ' + kit);
  }
  const names = { slash: 'Blade contact', fire: 'Shot', spray: 'Burst', clang: 'Deflection',
    pierce: 'Pierce', lock: 'Servo locks on', counter: 'Counter', cocked: 'Reload' };
  const cues = [];
  for (const kind of [primary, 'clang', 'pierce', 'counter', 'lock', ...(kit === 'sword' ? [] : ['cocked'])]) {
    const matches = events.filter(e => e[4].includes(kind));
    const sequence = matches.filter((e, i) => kind !== 'spray' || !i || e[0] - matches[i - 1][0] > 10);
    if (!sequence.length) continue;
    const marks = sequence.map(([tick, , , , , gap]) => {
      if (!Number.isInteger(tick) || tick < 1 || tick > check.ticks || !Number.isFinite(gap) || gap < 0) {
        throw Error('Invalid cue in ' + kit);
      }
      return { tick, gap };
    });
    cues.push({ name: names[kind], marks });
  }
  return cues;
}
