#!/usr/bin/env node
// The hunt: random but plausible gauntlet and survival runs, invariants checked every tick, and each
// broken rule cut down to a short tape (project/dev/fuzz).
//   node tools/fuzz/fuzz.mjs hunt [--minutes=5] [--seed=1] [--out=build/fuzz/<stamp>] [--player=mutant|monkey]
//        [--mode=both|gauntlet|survival] [--waves-from=<n>] [--ticks=7200] [--shrink=<ticks>] [game flags, e.g. --n43=on]
//   node tools/fuzz/fuzz.mjs table <hunt dir>       the distinct faults of a hunt, most often first
//   node tools/fuzz/fuzz.mjs play <tape.json> [--windowed] [--from=<tick>] [--stay] [--dry-run]
//   node tools/fuzz/fuzz.mjs why <tape.json> [--trace=20]      the last ticks in words: Rivet, and the bodies of the broken kind
//   node tools/fuzz/fuzz.mjs check <tape.json>... [--tries=8] [game flags]    is the fault still there? The tape under the rules, then
//        the same street under other hands; a flag given here replaces the tape's own (--hunt-n43=on)
//   node tools/fuzz/fuzz.mjs views <hunt dir> [--limit=<n>]    plays the run_*.json of `hunt --keep=<n>` with the game's
//        views open and undrawn, and lists the script errors: the rules above only see the simulation
// `play` opens the tape's own scene with the tape's own flags. Headless it says whether the run comes out as
// recorded; --windowed shows it, fast up to 6 s before the fault. A person's windowed runs leave their tapes in
// user://tapes (Windows: %APPDATA%\<user dir>\tapes), so a run that went wrong can be played again too.
// Exit: 0 the hunt ran / the tape came out as recorded, 1 it did not, 2 usage.
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { describe, runGodot } from '../lib/godot.mjs';

const USAGE = 'usage: node tools/fuzz/fuzz.mjs hunt [--minutes=<m>] [--seed=<n>] [--out=<dir>] [flags] | table <dir> | play <tape.json> [--windowed] [--from=<tick>] [--stay] [--dry-run] | why <tape.json> [--trace=<ticks>] | check <tape.json>... [--tries=<n>] [game flags] | views <dir> [--limit=<n>]';
const SHRINK_MIN = 15; // minutes the shrinking may take after the hunt's own time
const LEAD_TICKS = 360;
const value = (args, key) => args.find((a) => a.startsWith(`${key}=`))?.slice(key.length + 1) ?? null;
const without = (args, keys) => args.filter((a) => !keys.includes(a.split('=')[0]));

/** The rows of a hunt.jsonl; a half-written last line (a killed hunt) is dropped. */
export function rowsOf(text) {
  return text.split('\n').filter(Boolean).flatMap((l) => { try { return [JSON.parse(l)]; } catch { return []; } });
}

/** {cases, ticks, waves, replayBad, faults: [{signature, times, seeds, tick, detail, tape, tapeTicks, reproduced}]} */
export function summarise(rows) {
  const s = { cases: 0, ticks: 0, waves: 0, replayBad: [], faults: [], looks: {} };
  const by = new Map();
  for (const r of rows) {
    if (r.found) {
      const f = by.get(r.found) ?? { signature: r.found, times: r.times ?? 1, seeds: [] };
      by.set(r.found, { ...f, seed: r.seed, tick: r.tick, detail: r.detail, tape: r.tape, tapeTicks: r.tape_ticks, reproduced: r.reproduced });
      continue;
    }
    s.cases += 1;
    s.ticks += r.ticks ?? 0;
    s.waves += Math.max(0, (r.wave ?? 0) - (r.case?.start_wave ?? 1) + 1);
    for (const [rule, n] of Object.entries(r.looks ?? {})) s.looks[rule] = (s.looks[rule] ?? 0) + n;
    if (r.replay) s.replayBad.push(`seed ${r.seed}: ${r.replay}`);
    for (const f of r.faults ?? []) {
      const signature = `${f.rule}:${f.subject}`;
      const known = by.get(signature) ?? { signature, times: 0, seeds: [], tick: f.tick, detail: f.detail, tape: null };
      known.times += 1;
      if (known.seeds.length < 5) known.seeds.push(r.seed);
      by.set(signature, known);
    }
  }
  s.faults = [...by.values()].sort((a, b) => b.times - a.times || a.signature.localeCompare(b.signature));
  return s;
}

export function table(s) {
  const lines = [`${s.cases} runs, ${s.ticks} ticks (${(s.ticks / 3600).toFixed(1)} min of play), ${s.waves} waves, ${s.faults.length} distinct faults`];
  for (const bad of s.replayBad) lines.push(`  REPLAY ${bad}`);
  for (const f of s.faults) {
    const tape = f.tape ? `${(f.tapeTicks / 60).toFixed(1)} s tape${f.reproduced ? '' : ' (NOT cut: did not fail again)'}` : 'no tape';
    lines.push(`  ${String(f.times).padStart(3)}x ${f.signature}  [seeds ${f.seeds.join(' ')}; ${tape}]`, `       ${f.detail}`);
  }
  const blind = Object.entries(s.looks ?? {}).filter(([, n]) => n === 0).map(([rule]) => rule).sort();
  if (blind.length) lines.push(`  NOT COVERED (the rule had nothing to look at in any run): ${blind.join(', ')}`);
  return lines.join('\n');
}

/** What the views of a headless run drew, from its log: {drawn, items, kinds} (0 when it says nothing). */
export function sight(text) {
  const m = /\] sight: (\d+) of (\d+) canvas items drawn: ?(.*)/.exec(text);
  return { drawn: Number(m?.[1] ?? 0), items: Number(m?.[2] ?? 0), kinds: m?.[3].trim().split(' ').filter(Boolean) ?? [] };
}

/** The scene and arguments that open `tape`, or {error}. */
export function playArgs(tape, file, { windowed = false, from = null, stay = false } = {}) {
  const run = tape?.run;
  if (tape?.schema !== 'gtai.replay/1' || !['gauntlet', 'survival'].includes(run?.mode)) return { error: `${file} is not a tape of a gauntlet or survival run` };
  const at = from ?? Math.max(0, (tape.fault?.tick ?? 0) - LEAD_TICKS);
  const args = [`--play-tape=${file}`, `--seed=${run.seed}`, ...(run.waves > 0 ? [`--waves=${run.waves}`] : []), ...(tape.flags ?? [])];
  if (!args.some((a) => a.startsWith('--controls='))) args.push(`--controls=${run.controls}`);
  if (run.profile !== 'human') args.push('--bot=average');
  if (run.wave_timeout_s > 0) args.push(`--wave-timeout=${run.wave_timeout_s}`);
  if (run.loadout) args.push(`--start-loadout=${run.loadout}`);
  if (run.mode === 'survival' && run.breather === false) args.push('--breather=off');
  if (windowed) args.push('--pick-view', `--from-tick=${at}`);
  if (stay) args.push('--stay');
  return { args: [`res://dev/fuzz/tape_${run.mode}.tscn`, '--', ...args] };
}

// What every headless run with a view prints: no shader compiler, and the engine's own count at exit.
const HEADLESS_NOISE = /custom_samplers|still in use at exit|Pages in use exist|ObjectDB instances leaked/;

/** Script errors of an engine log, {"file.gd:12 what": times}. */
export function scriptErrors(text) {
  const seen = {};
  const lines = text.split('\n');
  lines.forEach((l, i) => {
    if (!/SCRIPT ERROR|^ERROR: /.test(l) || HEADLESS_NOISE.test(l)) return;
    const next = lines.slice(i + 1, i + 8);
    const end = next.findIndex((x) => /ERROR: /.test(x));
    const at = next.slice(0, end < 0 ? next.length : end).map((x) => /\((res:\/\/[^)]+\.gd:\d+)\)/.exec(x)?.[1]).find(Boolean) ?? 'engine';
    const key = `${at.replace('res://', '')} ${l.trim().slice(0, 160)}`;
    seen[key] = (seen[key] ?? 0) + 1;
  });
  return seen;
}

/** `flags` with each of `over` in place of the flag of the same name. */
export function overlay(flags, over) {
  const names = over.map((a) => a.split('=')[0]);
  return [...flags.filter((a) => !names.includes(a.split('=')[0])), ...over];
}

async function check(rest, { runner, out }) {
  const names = rest.filter((a) => !a.startsWith('-'));
  const over = without(rest.filter((a) => a.startsWith('--')), ['--tries']);
  if (!names.length || names.some((n) => !existsSync(n))) { out(names.length ? `fuzz: no tape ${names.find((n) => !existsSync(n))}` : USAGE); return 2; }
  const groups = new Map(); // one launch for the tapes with the same flags
  for (const name of names) {
    const flags = overlay(JSON.parse(readFileSync(name, 'utf8')).flags ?? [], over);
    const key = flags.join(' ');
    groups.set(key, { flags, tapes: [...(groups.get(key)?.tapes ?? []), resolve(name).replace(/\\/g, '/')] });
  }
  let worst = 0;
  for (const { flags, tapes } of groups.values()) {
    const res = await runner(['res://dev/fuzz/check.tscn', '--', `--tapes=${tapes.join(',')}`, `--tries=${value(rest, '--tries') ?? 8}`, ...flags], { name: 'fuzz-check', timeoutMs: 20 * 60000 });
    out(res.out.split('\n').filter((l) => /\] (check|fuzz): |SCRIPT ERROR/.test(l)).map((l) => l.replace('[INFO] check: ', '')).join('\n') || describe(res));
    worst = Math.max(worst, res.status === 0 ? 0 : res.status === 2 ? 2 : 1);
  }
  return worst;
}

async function views(rest, { runner, out }) {
  const dir = rest.find((a) => !a.startsWith('-'));
  const limit = Number(value(rest, '--limit') ?? 20);
  const tapes = dir && existsSync(dir) ? readdirSync(dir).filter((f) => /^run_\d+\.json$/.test(f)).slice(0, limit) : [];
  if (!tapes.length) { out(dir ? `fuzz: no run_*.json in ${dir} (hunt --keep=<n>)` : USAGE); return 2; }
  const all = {};
  const kinds = new Set();
  let bad = 0;
  for (const name of tapes) {
    const file = resolve(dir, name).replace(/\\/g, '/');
    const tape = JSON.parse(readFileSync(file, 'utf8'));
    const p = playArgs(tape, file);
    const res = await runner(['--fixed-fps', '60', ...p.args, '--view'], { name: 'fuzz-views', headless: true, timeoutMs: 10 * 60000 });
    writeFileSync(file.replace(/\.json$/, '.view.log'), res.out);
    const verdict = /\] tape: (.*)/.exec(res.out)?.[1] ?? describe(res);
    const errors = scriptErrors(res.out);
    for (const [k, n] of Object.entries(errors)) (all[k] ??= []).push(`${tape.run.seed} (${n}x)`);
    const seen = sight(res.out);
    seen.kinds.forEach((k) => kinds.add(k));
    bad += Number(verdict.trim() !== 'identical' || Object.keys(errors).length > 0 || seen.drawn === 0);
    out(`  ${name}: ${tape.run.mode} from wave ${tape.run.start_wave}, ${tape.ticks} ticks, ${verdict.trim()}, ${Object.keys(errors).length} kinds of error, ${seen.drawn ? `${seen.drawn} of ${seen.items} canvas items drawn` : 'NOT COVERED: nothing was drawn'}`);
  }
  for (const [k, seeds] of Object.entries(all).sort((a, b) => b[1].length - a[1].length)) out(`  ${k}\n       seeds ${seeds.slice(0, 6).join(' ')}`);
  out(`  drawn at least once: ${[...kinds].sort().join(' ') || 'nothing'}`);
  return bad ? 1 : 0;
}

async function hunt(rest, { runner, out }) {
  const dir = resolve(value(rest, '--out') ?? join(ROOT, 'build', 'fuzz', new Date().toISOString().slice(0, 16).replace(/[:T]/g, '-')));
  mkdirSync(dir, { recursive: true });
  const minutes = Number(value(rest, '--minutes') ?? 5);
  if (!(minutes > 0)) { out(USAGE); return 2; }
  const args = ['res://dev/fuzz/hunt.tscn', '--', `--out=${dir.replace(/\\/g, '/')}`, `--minutes=${minutes}`, ...without(rest, ['--out', '--minutes'])];
  const res = await runner(args, { name: 'fuzz-hunt', timeoutMs: (minutes + SHRINK_MIN) * 60000 });
  writeFileSync(join(dir, 'hunt.log'), res.out);
  const file = join(dir, 'hunt.jsonl');
  if (existsSync(file)) out(table(summarise(rowsOf(readFileSync(file, 'utf8')))));
  out(`hunt: ${describe(res)}; ${dir}`);
  return res.status === 2 ? 2 : res.status === 0 && !res.timedOut ? 0 : 1;
}

async function play(rest, { runner, out, trace = 0 }) {
  const name = rest.find((a) => !a.startsWith('-'));
  if (!name || !existsSync(name)) { out(name ? `fuzz: no tape ${name}` : USAGE); return 2; }
  const windowed = rest.includes('--windowed');
  const from = value(rest, '--from');
  const p = playArgs(JSON.parse(readFileSync(name, 'utf8')), resolve(name).replace(/\\/g, '/'),
    { windowed, from: from === null ? null : Number(from), stay: rest.includes('--stay') });
  if (p.error) { out(`fuzz: ${p.error}`); return 2; }
  if (trace) p.args.push(`--trace=${trace}`);
  out(`godot --path project ${p.args.join(' ')}`);
  if (rest.includes('--dry-run')) return 0;
  const res = await runner(p.args, { name: 'fuzz-play', headless: !windowed, timeoutMs: 10 * 60000 });
  const said = res.out.split('\n').filter((l) => /\] (tape|trace): |SCRIPT ERROR|invalid argument/.test(l)).slice(0, trace ? 400 : 8);
  out(said.join('\n') || describe(res));
  return res.status === 2 ? 2 : res.status === 0 ? 0 : 1;
}

export async function main(argv, { runner = runGodot, out = console.log } = {}) {
  const [command, ...rest] = argv;
  if (command === 'hunt') return hunt(rest, { runner, out });
  if (command === 'play') return play(rest, { runner, out });
  if (command === 'check') return check(rest, { runner, out });
  if (command === 'views') return views(rest, { runner, out });
  if (command === 'why') return play(rest, { runner, out, trace: Number(value(rest, '--trace') ?? 20) });
  const file = rest[0] ? join(rest[0], 'hunt.jsonl') : null;
  if (command !== 'table' || !file || !existsSync(file)) { out(file ? `fuzz: no ${file}` : USAGE); return 2; }
  out(table(summarise(rowsOf(readFileSync(file, 'utf8')))));
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
