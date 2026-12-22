#!/usr/bin/env node
// n43 conductor: the beat of group fights in numbers, from the logs of
// project/dev/squad_beat/beat_gauge.tscn
// (gtai.n43-beats/1). `node tools/squad/beats.mjs <file.json>...` prints one row over all files.
//   per_min     attacks that arrived while Rivet stood in them, per minute of fight
//   overlap     share of them another one made unanswerable: closer than REARM ticks to the one
//               before it, unless one raised guard takes both (JOIN ticks, one arc)
//   after_parry ticks from a parry to the next attack that arrives in reach (median, quartile)
//   on_him      share of the ticks with foes about in which one's body overlaps Rivet's; on_him_idle:
//               one that is not winding up (both need a log made with --beat-trace)
//   longest_unhurt_s the longest stretch of a fight in which nobody lost health, either side
//   salvos_per_min   bursts fired, by weapon, near him or not; hooks: throws and catches of the winches
//   rests       rests the phrases promised, and those in which a heavy round or a blow landed
//   quiet       share of the fight with no attack told, under way or in the air
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export const REARM = 20;
export const JOIN = 6;
export const ARC = 60;
const COL = { kind: 0, id: 1, start: 2, promised: 3, end: 4, arrived: 5, near: 6, deg: 7 };

export const apart = (a, b) => Math.abs(((a - b + 540) % 360) - 180);
export const quantile = (list, q) => {
  if (!list.length) return null;
  const s = [...list].sort((a, b) => a - b);
  return s[Math.min(s.length - 1, Math.floor(q * s.length))];
};

/** The attacks (and heavy rounds) that reached Rivet's ground, in order of arrival. */
export function arrivals(log) {
  const blows = log.attacks
    .filter((a) => a[COL.arrived] && a[COL.near])
    .map((a) => ({ tick: a[COL.end], deg: a[COL.deg], kind: a[COL.kind], id: a[COL.id], told: a[COL.start] }));
  const heavy = [];
  let last = -Infinity;
  for (const r of log.rounds.filter((x) => x[3])) {
    // A burst of shells is one attack: he answers its first.
    if (r[0] - last >= REARM) heavy.push({ tick: r[0], deg: r[2], kind: r[1], id: -1 });
    last = r[0];
  }
  return [...blows, ...heavy].sort((a, b) => a.tick - b.tick);
}

export const unanswerable = (a, b) =>
  b.tick - a.tick < REARM && !(b.tick - a.tick <= JOIN && apart(a.deg, b.deg) <= ARC);

/** Ticks of the fight in which nothing was told, swinging or landing within the last second. */
export function quietShare(log) {
  const busy = new Set();
  for (const a of log.attacks) for (let t = a[COL.start]; t <= a[COL.end]; t++) busy.add(t);
  for (const r of log.rounds) for (let t = r[0] - 20; t <= r[0]; t++) busy.add(t);
  let quiet = 0;
  let all = 0;
  let run = 0;
  let longest = 0;
  for (const [from, to] of log.fight) {
    run = 0;
    for (let t = from; t <= to; t++) {
      all += 1;
      run = busy.has(t) ? 0 : run + 1;
      quiet += busy.has(t) ? 0 : 1;
      longest = Math.max(longest, run);
    }
  }
  return { quiet, all, longest };
}

/** Body radii of the sim, in metres: Rivet's, a robot's, a person's. */
const RIVET_M = 0.6;
const PEOPLE = ['patrol_cop', 'riot_cop', 'swat', 'contractor', 'rocket_trooper', 'sergeant_mulroney'];
const T = { tick: 0, kind: 2, x: 3, y: 4, tell: 6 };

/** Ticks of the trace with a foe's body over Rivet's: all, by any foe, by one that is not striking. */
export function onHim(log) {
  const all = new Set();
  const any = new Set();
  const idle = new Set();
  for (const r of log.trace ?? []) {
    all.add(r[T.tick]);
    const body = (PEOPLE.includes(r[T.kind]) ? 0.35 : 0.5) + RIVET_M;
    if (Math.hypot(r[T.x], r[T.y]) >= body) continue;
    any.add(r[T.tick]);
    if (r[T.tell] <= 0) idle.add(r[T.tick]);
  }
  return { all: all.size, any: any.size, idle: idle.size };
}

/** The longest run of fight ticks in which nobody lost health, on either side. */
export function longestUnhurt(log) {
  const hurt = [...log.hits.map((h) => h[0]), ...(log.foe_hits ?? [])].sort((a, b) => a - b);
  let longest = 0;
  for (const [from, to] of log.fight) {
    let last = from;
    for (const t of hurt.filter((x) => x >= from && x <= to)) {
      longest = Math.max(longest, t - last);
      last = t;
    }
    longest = Math.max(longest, to - last);
  }
  return longest;
}

/** The rests the phrases promised, and in how many of them a shell or a blow landed all the same. */
export function rests(log) {
  const out = { promised: 0, shelled: 0, struck: 0 };
  const list = arrivals(log);
  for (const [from, to] of log.rests ?? []) {
    const inside = list.filter((a) => a.tick > from + JOIN && a.tick < to - JOIN);
    out.promised += 1;
    out.shelled += inside.some((a) => a.id < 0) ? 1 : 0;
    out.struck += inside.some((a) => a.id >= 0) ? 1 : 0;
  }
  return out;
}

const add = (into, from) => {
  for (const k of Object.keys(from ?? {})) into[k] = (into[k] ?? 0) + from[k];
};

export function measure(logs) {
  const salvos = {};
  const hooks = {};
  const rest = {};
  let unhurt = 0;
  const out = { files: logs.length, minutes: 0, arrived: 0, broken_off: 0, overlaps: 0, rounds: 0, parries: 0, hits: 0, hp: 0 };
  const after = [];
  const roundsAfter = [];
  const slip = [];
  const gaps = [];
  let quiet = 0;
  let fight = 0;
  let longest = 0;
  for (const log of logs) {
    const list = arrivals(log);
    const q = quietShare(log);
    add(salvos, log.salvos);
    add(hooks, log.hooks);
    add(rest, rests(log));
    unhurt = Math.max(unhurt, longestUnhurt(log));
    quiet += q.quiet;
    fight += q.all;
    longest = Math.max(longest, q.longest);
    out.arrived += list.length;
    out.broken_off += log.attacks.filter((a) => !a[COL.arrived]).length;
    out.rounds += log.rounds.filter((r) => !r[3]).length;
    out.hits += log.hits.length;
    out.hp += log.hits.reduce((n, h) => n + h[2], 0);
    for (let i = 1; i < list.length; i++) {
      out.overlaps += unanswerable(list[i - 1], list[i]) ? 1 : 0;
      const gap = list[i].tick - list[i - 1].tick;
      if (gap < 600) gaps.push(gap);
    }
    for (const a of log.attacks) if (a[COL.arrived]) slip.push(Math.abs(a[COL.end] - a[COL.promised]));
    const parries = [...new Set([...log.parries, ...log.blocks])].sort((a, b) => a - b);
    out.parries += parries.length;
    for (const p of parries) {
      const next = list.find((a) => a.tick > p);
      if (next && next.tick - p < 900) after.push(next.tick - p);
      const shot = log.rounds.find((r) => r[0] > p);
      if (shot && shot[0] - p < 900) roundsAfter.push(shot[0] - p);
    }
  }
  out.minutes = fight / 3600;
  const body = logs.map(onHim).reduce((a, b) => ({ all: a.all + b.all, any: a.any + b.any, idle: a.idle + b.idle }));
  const n = (v, d = 1) => (v === null ? null : Number(v.toFixed(d)));
  return {
    ...out,
    minutes: n(out.minutes),
    hp: n(out.hp),
    per_min: n(out.arrived / out.minutes),
    rounds_per_min: n(out.rounds / out.minutes),
    overlap: n(out.overlaps / Math.max(1, out.arrived), 3),
    gap_p10_p50: [quantile(gaps, 0.1), quantile(gaps, 0.5)],
    after_parry_p25_p50: [quantile(after, 0.25), quantile(after, 0.5)],
    round_after_parry_p50: quantile(roundsAfter, 0.5),
    slip_p50_p90: [quantile(slip, 0.5), quantile(slip, 0.9)],
    quiet: n(quiet / Math.max(1, fight), 3),
    longest_quiet: longest,
    longest_unhurt_s: n(unhurt / 60),
    salvos_per_min: Object.fromEntries(Object.entries(salvos).map(([k, v]) => [k, n(v / out.minutes)])),
    hooks,
    rests: rest,
    on_him: body.all ? n(body.any / body.all, 3) : null,
    on_him_idle: body.all ? n(body.idle / body.all, 3) : null,
  };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const files = process.argv.slice(2);
  if (!files.length) {
    console.error('usage: node tools/squad/beats.mjs <beats.json>...');
    process.exit(2);
  }
  console.log(JSON.stringify(measure(files.map((f) => JSON.parse(readFileSync(f, 'utf8')))), null, 1).replace(/\n\s+/g, ' '));
}
