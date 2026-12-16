#!/usr/bin/env node
// RTAI boss workshop. The CLI only writes data and English copy when explicitly asked to create a boss.
import { mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { runGodot } from '../lib/godot.mjs';
import { validate } from '../lib/mini_schema.mjs';
import { PROJECT, ROOT, readJson } from '../lib/repo.mjs';
import { encode } from './boss3d_movie.mjs';
import { writeStudy } from './boss3d_study.mjs';
import { writeReview } from './boss3d_review.mjs';

const table = join(PROJECT, 'data/tables/boss3d.json');
const english = join(PROJECT, 'data/loc/en.po');
const schema = readJson(join(PROJECT, 'data/schemas/boss3d.schema.json'));
const fields = schema.properties.bosses.items.properties;
const labels = ['BOSS', 'TITLE', 'DETAIL', 'START', 'CATCH', 'RUSH', 'DROP', 'OPEN', 'PHASE',
  'EXPRESS', 'PHASE2', 'RETURN', 'RETURNED', 'WIN'];
const help = 'Usage: node tools/dev/boss3d.mjs [play | check | study | review | training | bench | film <boss> [style] | new <id> <style> [source-boss] [--dry-run]]';

// Mirror DuelThreat3D lock_time and last. The runtime validates these limits independently.
const limits = {
  drop: ['servo', 30, 0], sweep: ['servo', 34, 30], sort: ['servo', 38, 40],
  pulse: ['kiln', 30, 74], rush: ['kiln', 30, 18], clamp: ['kiln', 34, 16], vent: ['kiln', 40, 38],
};

export function check(data, po) {
  const issues = validate(schema, data);
  if (issues.length) throw Error(issues.join('\n'));
  const unique = new Set();
  const keys = new Set(Array.from(po.matchAll(/^msgid "([^"]+)"/gm), m => m[1]));
  for (const boss of data.bosses) {
    const { id, steps, phase_one, phase_two, loc_prefix } = boss;
    if (unique.has(id)) throw Error('Duplicate boss ' + id);
    unique.add(id);
    const moves = new Set(steps.map(s => s.id));
    if (moves.size !== steps.length) throw Error(id + ' repeats a move definition');
    for (const name of [...phase_one, ...phase_two]) {
      if (!moves.has(name)) throw Error(id + ' needs a move definition for ' + name);
    }
    for (const pool of [phase_one, phase_two]) {
      if (new Set(pool).size !== pool.length) throw Error(id + ' repeats a phase choice');
    }
    for (const move of steps) {
      const [rig, lock, last] = limits[move.id];
      if (boss.rig !== rig) throw Error(id + ' cannot animate ' + move.id + ' on ' + boss.rig);
      if (move.tell - boss.tell_reduction <= lock || move.recovery - boss.recovery_reduction <= Math.max(last, 18)) {
        throw Error(id + ' cuts off target lock or contact on ' + move.id);
      }
    }
    for (const suffix of labels) {
      const key = loc_prefix + '__' + suffix;
      if (!keys.has(key)) throw Error('Missing English key ' + key);
    }
  }
  return data;
}

// Produce a working starting point without copying a rig, stage, scene, shader or input script.
export function draft(data, po, id, style, source = 'kiln') {
  if (!/^[a-z][a-z0-9_]{0,11}$/.test(id ?? '')) throw Error('Use a lowercase id of 1–12 characters');
  if (!fields.style.enum.includes(style)) throw Error('Choose a style from ' + fields.style.enum.join(', '));
  const template = data.bosses.find(b => b.id === source);
  if (!template) throw Error('Unknown source boss ' + source);
  if (data.bosses.some(b => b.id === id)) throw Error('Duplicate boss ' + id);
  const title = id.replaceAll('_', ' ').toUpperCase();
  const prefix = 'BOSS3D_' + id.toUpperCase();
  if (po.includes('msgid "' + prefix + '__')) throw Error('Existing English prefix ' + prefix);
  const row = { ...structuredClone(template), id, style, loc_prefix: prefix };
  const names = { BOSS: title, TITLE: title, START: title, WIN: title + ' DOWN' };
  const lines = labels.map(key => {
    const start = 'msgid "' + template.loc_prefix + '__' + key + '"\nmsgstr ';
    const value = po.replaceAll('\r', '').split(start)[1]?.split('\n')[0];
    if (!value?.startsWith('"')) throw Error('Expected single-line copy for ' + key);
    return 'msgid "' + prefix + '__' + key + '"\nmsgstr ' + (names[key] ? JSON.stringify(names[key]) : value);
  });
  const nextPo = po.trimEnd() + '\n\n' + lines.join('\n\n') + '\n';
  const next = { ...data, bosses: [...data.bosses, row] };
  return { data: check(next, nextPo), po: nextPo, row };
}

export function take(data, [id, style, ...extra]) {
  const boss = data.bosses.find(b => b.id === id);
  if (!boss || extra.length) throw Error('Expected film <boss> [style]');
  const art = style ?? boss.style;
  if (!fields.style.enum.includes(art)) throw Error('Choose a style from ' + fields.style.enum.join(', '));
  return { id, art, output: join(ROOT, 'build/boss3d', id + '-' + art + '.avi') };
}

async function launch(flags, place, env = process.env) {
  const result = await runGodot(flags, { headless: false, name: 'boss-workshop', place, env,
    timeoutMs: place ? 900000 : 86400000, onLine: line => console.log(line) });
  if (result.status !== 0 || /^(?:SCRIPT |SHADER )?ERROR:/m.test(result.out)) {
    throw Error('Boss workshop failed\n' + result.out.slice(-1400));
  }
}

export function pacing({ schema, usec, px }, bosses, styles) {
  if (schema !== 'gtai.boss3d_intervals/1') throw Error('Bad interval data');
  const output = {};
  for (const { id } of bosses) {
    for (const art of styles) {
      const key = id + '-' + art;
      const values = usec[key];
      if (!Array.isArray(values) || !values.length || values.some(v => !(Number.isInteger(v) && v > 0))) {
        throw Error('Missing or invalid frame intervals for ' + key);
      }
      const times = [...values].sort((a, b) => a - b);
      const n = times.length;
      const ms = q => times[Math.ceil(n * q) - 1] / 1000;
      const fps = 1e6 * n / times.reduce((a, b) => a + b, 0);
      output[key] = { px, frames: n, mean_fps: Number(fps.toFixed(3)), ms_50: ms(.5), ms_95: ms(.95),
        ms_99: ms(.99), ms_peak: ms(1), over_25: times.filter(t => t >= 25000).length };
    }
  }
  return output;
}

async function main([mode = 'play', ...args]) {
  const po = readFileSync(english, 'utf8');
  const data = check(readJson(table), po);
  if (mode === 'study' && !args.length) {
    const dir = join(ROOT, 'build/boss3d');
    mkdirSync(dir, { recursive: true });
    const output = join(dir, 'study.json');
    const start = Date.now();
    const flags = ['--fixed-fps', '60', 'res://dev/boss3d/duel_study_3d.tscn'];
    const result = await runGodot(flags, { headless: true, name: 'boss-study', timeoutMs: 240000 });
    if (result.status !== 0 || /^(?:SCRIPT )?ERROR:/m.test(result.out) || statSync(output).mtimeMs < start - 1000) {
      throw Error('Study failed\n' + result.out.slice(-1400));
    }
    const log = readJson(output);
    const page = writeStudy(dir, log, data.bosses);
    console.table(log.rows.map(({ boss, profile, hp, hull, steps, repeats, moves }) =>
      ({ boss, profile, hp, hull, steps, repeats, moves: moves.join(' ') })));
    console.log(output);
    console.log(page);
    return;
  }
  if (mode === 'bench' && !args.length) {
    const dir = join(ROOT, 'build/boss3d');
    mkdirSync(dir, { recursive: true });
    await launch(['--max-fps', '60', 'res://dev/boss3d/duel_bench_3d.tscn'], true);
    const result = pacing(readJson(join(dir, 'intervals.json')), data.bosses, fields.style.enum);
    console.table(result);
    writeFileSync(join(dir, 'pacing.json'), JSON.stringify(result, null, 2) + '\n');
    return;
  }
  if (mode === 'film') {
    const { id, art, output } = take(data, args);
    mkdirSync(join(ROOT, 'build/boss3d'), { recursive: true });
    const start = Date.now();
    const flags = ['--fixed-fps', '60', '--write-movie', output, 'res://dev/boss3d/duel_take_3d.tscn'];
    await launch(flags, true, { ...process.env, RTAI_DUEL_BOSS: id, RTAI_DUEL_STYLE: art });
    const info = statSync(output);
    if (!info.size || info.mtimeMs < start - 1000) throw Error('Movie was not written');
    console.log(output);
    encode(output, true);
    return;
  }
  if (mode === 'new') {
    const dry = args.at(-1) === '--dry-run';
    if (dry) args.pop();
    if (args.length < 2 || args.length > 3) throw Error(help);
    const next = draft(data, po, ...args);
    if (dry) return console.log(canonicalJson(next.row));
    writeFileSync(english, next.po);
    try {
      writeFileSync(table, canonicalJson(next.data));
    } catch (error) {
      writeFileSync(english, po);
      throw error;
    }
    console.log('Added ' + next.row.id + ' using ' + next.row.rig + ' in ' + next.row.style);
    console.log('Edit ' + table + ' and ' + english + ', then run node tools/dev/boss3d.mjs review');
    return;
  }
  if (args.length || !['play', 'check', 'review', 'training'].includes(mode)) throw Error(help);
  if (mode === 'check') {
    for (const boss of data.bosses) console.log([boss.id, boss.rig, boss.style].join(' / '));
    return;
  }
  const review = mode === 'review' || mode === 'training';
  const flags = review ? ['--fixed-fps', '60', 'res://dev/boss3d/duel_review_3d.tscn']
    : ['--max-fps', '60', 'res://dev/servo3d/last_delivery.tscn'];
  await launch(flags, review, { ...process.env, RTAI_DUEL_TRAINING: mode === 'training' ? '1' : '0' });
  if (review) {
    const folder = join(ROOT, 'build/boss3d', mode);
    console.log(writeReview(folder, data.bosses, fields.style.enum));
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch(error => { console.error(error.message); process.exitCode = 1; });
}
