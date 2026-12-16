// After two 490-frame runs of finale_cases.mjs, with and without --body-only:
// node tools/film/finale_audit.mjs build/isolated build/composite build/coverage.csv
// One staged cell per row, plus both films. These checks cover gameplay events and
// submitted drawings. They cannot establish occlusion, live reachability or recognition.
import { readFileSync, statSync, writeFileSync } from 'node:fs';
import { basename, dirname, join, relative } from 'node:path';
import { pathToFileURL } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { batches, checkTrace } from './finale_cases.mjs';

const HIT = 36;
const at = (records, i, j) => records[i].actors[j];
const owns = actor => !!actor.holder || !!actor.fx;

function checkStart(row, prev, last, tick) {
  const d = Math.hypot(last.x - prev.x, last.y - prev.y);
  if (row.start === 'scanning')
    return d < 0.1 && Math.hypot(last.face[0] - prev.face[0], last.face[1] - prev.face[1]) > 0.001;
  if (row.start === 'moving') return d > 0.5;
  if (row.start === 'committed') return Math.max(last.swing, last.tell) > 0;
  return row.start === 'interrupted' && last.hurt === tick - 5 && !last.swing && !last.tell;
}

function routing(request) {
  if (request.proposed_action === 'burn') return 'ground_patch_default';
  if (request.proposed_action === 'molotov') return 'remembered_fire';
  if (request.proposed_action === 'assault_rifle') return 'game_id_alias';
  if (request.shutdown) return request.secondary === 'primed' ? 'primed_shutdown' : 'direct_shutdown';
  return 'direct';
}

export function inspect(row, records, j) {
  const pre = at(records, HIT - 1, j);
  const event = at(records, HIT, j);
  const { tick } = records[HIT];
  const issues = new Set();
  if (!checkStart(row, at(records, HIT - 2, j), pre, tick)) issues.add('wrong_start');
  const request = event.request;
  if (!request.weapon || !request.resolved || (!event.sig && !event.fx)) issues.add('missing_source');
  if (request.proposed_action !== row.proposed_action) issues.add('wrong_action');
  if (!pre.source || pre.card < 0) issues.add('missing_last_pose');
  if (!event.variant) issues.add('fallback');
  const body = event.finale;
  if (body && (body.sheet !== pre.source?.split('/').at(-1) || body.cell !== pre.card))
    issues.add('changed_pose');
  let first = null, last = null, cleanup = null;
  for (let i = HIT; i < records.length; ++i) {
    const actor = at(records, i, j);
    if (actor.rig || actor.card >= 0) issues.add('live_return');
    if (!owns(actor)) {
      cleanup ??= records[i].tick;
      if (actor.finale) issues.add('orphan');
      continue;
    }
    if (cleanup != null) issues.add('owner_return');
    if (actor.holder !== event.holder || actor.fx !== event.fx) issues.add('owner_change');
    if (actor.finale?.visible !== 1) issues.add('drawing_count');
    else {
      first ??= i;
      last = i;
    }
    if (actor.finale?.clipped) issues.add('landing');
  }
  if (first !== HIT) issues.add('missing_handoff');
  if (cleanup == null || ![72, 432].includes(cleanup - tick)) issues.add('lifetime');
  return {
    ...row, anchor_x_px: Math.round(event.x), anchor_y_px: Math.round(event.y),
    tick, frame: HIT, id: event.id, facing_deg: +(Math.atan2(pre.face[1], pre.face[0]) * 180 / Math.PI).toFixed(2),
    pose_sheet: pre.source, pose_cell: pre.card, tell: pre.tell, swing: pre.swing, last_hurt_tick: pre.hurt,
    event_id: request.weapon, resolved: request.resolved, damage: request.damage, secondary: request.secondary || '',
    routing: routing(request), shutdown: request.shutdown, reaction: event.sig || event.fx || 'generic',
    owner: event.holder ? 'signature' : event.fx ? 'machine' : 'generic',
    variant: event.variant || '', first_visible: first, last_visible: last, cleanup_tick: cleanup,
    status: issues.size ? 'check' : 'staged_verified', reason: [...issues].join(' '),
  };
}

function read(dir, name, rows, isolated) {
  const file = join(dir, name);
  const spec = JSON.parse(readFileSync(file + '.json', 'utf8'));
  if (spec.body_only !== isolated || !isDeepStrictEqual(spec.rows, rows) || spec.frames < 470)
    throw Error('mismatched fixture or missing cleanup window in ' + file);
  const records = readFileSync(file + '.jsonl', 'utf8').trim().split('\n').map(JSON.parse);
  checkTrace(records, rows, spec.frames);
  if (!statSync(file + '.mp4').size) throw Error('empty movie ' + file);
  return { spec, records: records.slice(0, spec.frames), clip: file + '.mp4' };
}

export function pair(name, rows, isolated, composite, out) {
  const { spec, records } = isolated;
  if (!isDeepStrictEqual({ ...spec, body_only: false }, composite.spec))
    throw Error('different builds, seeds or flags in ' + name);
  // Ignore independent canvas decoration, but require identical body poses,
  // mirror, location, lifecycle and arena timing in the two exposures.
  for (const [i, frame] of records.entries()) {
    const other = composite.records[i];
    if (frame.tick !== other.tick) throw Error('different tick in ' + name + ' frame ' + i);
    for (const [j, actor] of frame.actors.entries()) {
      if (!isDeepStrictEqual(actor.finale, other.actors[j].finale))
        throw Error('different body in ' + rows[j].case_id + ' frame ' + i);
    }
  }
  const path = file => relative(dirname(out), file).replaceAll('\\', '/');
  return rows.map((row, j) => {
    const a = inspect(row, records, j);
    const b = inspect(row, composite.records, j);
    if (!isDeepStrictEqual(a, b)) throw Error('different performance in ' + row.case_id);
    return {
      ...a, frames: spec.frames, build: spec.revision, seed: spec.seed, flags: spec.flags.join(' '),
      evidence: 'staged_damage_boundary', effects: 'normal and isolated', actor_index: j,
      isolated: path(isolated.clip), composite: path(composite.clip),
    };
  });
}

function csv(value) {
  const s = String(value ?? '');
  return /[",\r\n]/.test(s) ? '"' + s.replaceAll('"', '""') + '"' : s;
}

export function audit(left, right, out) {
  if (!left || !right || !out) throw Error('pass <isolated> <composite> <output.csv>');
  const all = [];
  for (const [name, rows] of batches()) {
    const first = read(left, name, rows, true);
    const second = read(right, name, rows, false);
    all.push(...pair(name, rows, first, second, out));
  }
  if (new Set(all.map(r => r.build)).size !== 1) throw Error('mixed builds');
  const keys = Object.keys(all[0]);
  all.sort((a, b) => a.case_id.localeCompare(b.case_id));
  writeFileSync(out, [keys.join(','), ...all.map(r => keys.map(k => csv(r[k])).join(','))].join('\n') + '\n');
  const problems = all.filter(r => r.status === 'check');
  console.log(basename(out), all.length, 'paired cells,', new Set(all.map(r => r.variant)).size, 'tracks,', problems.length, 'open');
  if (problems.length) throw Error(problems.slice(0, 8).map(r => r.case_id + ' ' + r.reason).join(', '));
  return all;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href)
  audit(...process.argv.slice(2));
