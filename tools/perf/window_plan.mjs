#!/usr/bin/env node
// Everything area 08 still owes from a QUIET perf window, in one command (the director runs it once
// the builders are done). Each step holds its own perf-window reservation (tools/lib/reservation.mjs,
// 60 min cap, so other lanes' Godot runs wait) and runs as a child with the reservation's token.
//   node tools/perf/window_plan.mjs [--dry-run] [--only=<step,...>] [--skip=<step,...>] [--rounds=6]
// Steps, in order (about 4 h in all on this machine):
//   pf01-arena   PF-01/PF-04: fight_gate city + horde, base and its A/A twin, exports windows-perf (~45 min)
//   pf01-street  PF-01: fight_gate street, survival, range, base + A/A (~45 min)
//   bench        PF-01/PF-15: the WLD-08 bench, one run (~15 min)
//   boot         PF-01: boot to first frame, 5 rounds exe vs editor (tools/perf/boot.sh, ~3 min)
//   pf06-ab      PF-06: --warm-kills off/on on city and street, paired with an A/A (~50 min)
//   pf06-films   PF-06 / protocol M4: 1,200 Movie Maker frames warm off, off again, on; city and street
//                (tools/perf/pixel_ab.mjs; not a timing, needs 20 GB free; ~30 min)
//   pf08-census  PF-08: release street + survival 10 waves, vsync on and off, hitch logs by cause (~50 min)
//   pf07-repro   PF-07: 10 release city runs, the stall census (tools/perf/stalls.mjs) (~15 min)
//   pf07-bisect  PF-07: the env and engine-argument arms, 5 rounds each (~45 min)
// Writes build/perf/window/<stamp>/plan.json (gtai.perf-window/1: each step's command, exit, minutes)
// and ledger.md (LEDGER rows for the fight_gate steps, protocol M5). Before each step it waits (at
// most 15 min) for the governor's status.json to read cpu under 40 %, and records the reading.
// Exit 0 when every step exited 0 (fight_gate's 3 = VOID counts as ran), else 1.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { release, reserve } from '../lib/reservation.mjs';
import { ledgerRows, verdict } from './nightly.mjs';

const GATE = 'tools/perf/fight_gate.mjs';
const QUIET = ['--quiet=1.5', '--quiet-wait=900', '--wait=0'];
const SDL_OFF = '^SDL_JOYSTICK_WGI=0^SDL_JOYSTICK_RAWINPUT=0^SDL_JOYSTICK_HIDAPI=0^SDL_XINPUT_ENABLED=0';
export const CPU_QUIET = 40;

/** The steps for `dir` with `rounds`: [{id, minutes, why, cmd: [file, ...args]}]. */
export function steps(dir, rounds = 6) {
  const gate = (id, ...a) => [process.execPath, GATE, `--rounds=${rounds}`, ...QUIET, `--out=${join(dir, id)}`, ...a];
  return [
    { id: 'pf01-arena', minutes: 45, why: 'PF-01 baseline + PF-04 quiet A/A (city, horde)', cmd: gate('pf01-arena', '--scenes=city,horde') },
    { id: 'pf01-street', minutes: 45, why: 'PF-01 baseline (street, survival, range)', cmd: gate('pf01-street', '--scenes=street,survival,range', '--no-export') },
    { id: 'bench', minutes: 15, why: 'PF-01 / PF-15 WLD-08 bench', cmd: [process.execPath, 'tools/bench/run.mjs', '--runs=1', '--wait=0'] },
    { id: 'boot', minutes: 3, why: 'PF-01 boot to first frame', cmd: ['bash', 'tools/perf/boot.sh', '5'] },
    { id: 'pf06-ab', minutes: 50, why: 'PF-06 warm off/on timing', cmd: gate('pf06-ab', '--scenes=city,street', '--no-export', '--arms=off:--warm-kills=off,on:--warm-kills=on') },
    { id: 'pf06-films', minutes: 30, why: 'PF-06 pixel identity (M4)', cmd: [process.execPath, 'tools/perf/pixel_ab.mjs', '--scene=city', '--a=--warm-kills=off', '--b=--warm-kills=on', `--out=${join(dir, 'pf06-films-city')}`],
      then: [process.execPath, 'tools/perf/pixel_ab.mjs', '--scene=street', '--a=--warm-kills=off', '--b=--warm-kills=on', `--out=${join(dir, 'pf06-films-street')}`] },
    { id: 'pf08-census', minutes: 50, why: 'PF-08 idle stall census (release, vsync on and off, hitch logs)', cmd: [process.execPath, 'tools/perf/census.mjs', '--waves=10', `--out=${join(dir, 'pf08-census')}`] },
    { id: 'pf07-repro', minutes: 15, why: 'PF-07 stall reproduction (10 release runs)', cmd: [process.execPath, GATE, '--rounds=5', ...QUIET, `--out=${join(dir, 'pf07-repro')}`, '--scenes=city', '--no-export'],
      census: join(dir, 'pf07-repro') },
    { id: 'pf07-bisect', minutes: 45, why: 'PF-07 env/argument bisect', cmd: [process.execPath, GATE, '--rounds=5', ...QUIET, `--out=${join(dir, 'pf07-bisect')}`, '--scenes=city', '--no-export', '--no-gpu',
      `--arms=base:,audio:+--audio-driver +Dummy,sdl:${SDL_OFF},vulkan:+--rendering-driver +vulkan +--gpu-index +0`], census: join(dir, 'pf07-bisect') },
  ];
}

export function select(all, only = [], skip = []) {
  for (const id of [...only, ...skip]) if (!all.some((s) => s.id === id)) throw new Error(`window_plan: unknown step ${id} (${all.map((s) => s.id)})`);
  return all.filter((s) => (!only.length || only.includes(s.id)) && !skip.includes(s.id));
}

function cpuNow() {
  try { return JSON.parse(readFileSync(process.env.GTAI_CAP_STATUS || 'C:/Users/kazda/kiro/gtai-cap/gov/status.json', 'utf8')).cpu; } catch { return NaN; }
}

async function waitQuiet(maxMs = 15 * 60000) {
  const t0 = Date.now();
  let cpu = cpuNow();
  while (cpu >= CPU_QUIET && Date.now() - t0 < maxMs) {
    await new Promise((r) => setTimeout(r, 10000));
    cpu = cpuNow();
  }
  return { cpu, waitedS: Math.round((Date.now() - t0) / 1000) };
}

const run = (cmd, env) => new Promise((done) => {
  const c = spawn(cmd[0], cmd.slice(1), { cwd: ROOT, stdio: 'inherit', env });
  c.on('close', (code) => done(code ?? 1));
});

async function main(argv) {
  const list = (k) => (argv.find((a) => a.startsWith(`--${k}=`)) || '').split('=').slice(1).join('=').split(',').filter(Boolean);
  const rounds = Number(list('rounds')[0] || 6);
  const dir = join(ROOT, 'build', 'perf', 'window', new Date().toISOString().replace(/[:.]/g, '-'));
  let todo;
  try { todo = select(steps(dir, rounds), list('only'), list('skip')); } catch (e) { console.error(e.message); return 2; }
  const total = todo.reduce((s, x) => s + x.minutes, 0);
  console.log(`window_plan: ${todo.length} step(s), about ${Math.round(total / 6) / 10} h; output ${dir}`);
  for (const s of todo) {
    console.log(`  ${s.id.padEnd(12)} ~${String(s.minutes).padStart(2)} min  ${s.why}`);
    console.log(`               ${s.cmd.map((a) => (a === process.execPath ? 'node' : a)).join(' ')}`);
    if (s.then) console.log(`               then ${s.then.map((a) => (a === process.execPath ? 'node' : a)).join(' ')}`);
    if (s.census) console.log(`               then node tools/perf/stalls.mjs ${s.census}`);
  }
  if (argv.includes('--dry-run')) return 0;
  mkdirSync(dir, { recursive: true });
  const done = [];
  for (const s of todo) {
    const quiet = await waitQuiet();
    const r = reserve({ minutes: Math.min(60, s.minutes + 15), reason: `08 window_plan ${s.id}` });
    if (r.error) { console.error(r.error); done.push({ id: s.id, exit: 'reservation refused', quiet }); continue; }
    const env = { ...process.env, GTAI_RESERVATION: r.token };
    const t0 = Date.now();
    let exit;
    try {
      exit = await run(s.cmd, env);
      if (s.then) exit = Math.max(exit, await run(s.then, env));
      if (s.census) await run([process.execPath, 'tools/perf/stalls.mjs', s.census], env);
    } finally { release(); }
    done.push({ id: s.id, exit, minutes: Math.round((Date.now() - t0) / 6000) / 10, quiet, cmd: s.cmd.join(' ') });
  }
  const ledger = [];
  for (const id of ['pf01-arena', 'pf01-street', 'pf06-ab']) {
    const f = join(dir, id, 'gate.json');
    if (!existsSync(f)) continue;
    const gate = JSON.parse(readFileSync(f, 'utf8'));
    const scenes = Object.fromEntries(Object.entries(gate.scenes).map(([k, v]) => [k, { summary: v.summary, verdict: verdict(v.summary) }]));
    ledger.push(ledgerRows({ date: id, head: process.env.GIT_HEAD ?? 'see plan.json', machine: `window_plan ${id}`, command: `node tools/perf/window_plan.mjs --only=${id}`, bench: { ran: false, why: 'separate step' }, scenes }));
  }
  writeFileSync(join(dir, 'plan.json'), JSON.stringify({ schema: 'gtai.perf-window/1', steps: done }, null, 1));
  writeFileSync(join(dir, 'ledger.md'), `${ledger.join('\n\n')}\n`);
  console.log(`window_plan: ${join(dir, 'plan.json')}`);
  return done.every((d) => d.exit === 0 || (d.exit === 3 && d.id !== 'bench')) ? 0 : 1;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
