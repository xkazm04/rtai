#!/usr/bin/env node
// PF-14: hold the perf window. While held, every other lane's runGodot (non-perf kinds) waits.
//   node tools/perf/reserve.mjs --minutes=<n> --reason=<text> -- <command...>   hold while the command runs
//   node tools/perf/reserve.mjs --minutes=<n> --reason=<text> --hold            hold until the time is up or Ctrl-C
//   node tools/perf/reserve.mjs --status | --release
// The holder is this process: when it dies the reservation is void. Children get GTAI_RESERVATION
// so the command's own Godot runs never wait. Hard cap 60 min (tools/lib/reservation.mjs).
// Exit: the command's exit code; 0 ok; 2 usage; 3 held by someone else.
import { spawn } from 'node:child_process';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { current, release, reserve } from '../lib/reservation.mjs';

export function parse(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const o = { command: dash >= 0 ? argv.slice(dash + 1) : [], hold: false, status: false, release: false, minutes: 0, reason: '' };
  for (const a of own) {
    const [k, ...v] = a.replace(/^--/, '').split('=');
    if (k === 'minutes') o.minutes = Number(v.join('='));
    else if (k === 'reason') o.reason = v.join('=');
    else if (k === 'hold' || k === 'status' || k === 'release') o[k] = true;
    else return { error: `reserve: unknown argument ${a}` };
  }
  if (!o.status && !o.release && !o.hold && !o.command.length) return { error: 'reserve: give -- <command>, --hold, --status or --release' };
  return o;
}

async function main(argv) {
  const o = parse(argv);
  if (o.error) {
    console.error(o.error);
    return 2;
  }
  if (o.status) {
    const r = current();
    console.log(r ? `reserved by pid ${r.pid} (${r.branch}): ${r.reason}; ${Math.ceil((r.until - Date.now()) / 60000)} min left` : 'no reservation');
    return 0;
  }
  if (o.release) {
    console.log(release() ? 'released' : 'not held by this process (a holder releases by exiting)');
    return 0;
  }
  const r = reserve({ minutes: o.minutes, reason: o.reason });
  if (r.error) {
    console.error(r.error);
    return r.error.includes('held by') ? 3 : 2;
  }
  console.log(`reserve: held until ${new Date(r.until).toISOString()}${r.capped ? ' (capped at 60 min)' : ''}: ${r.reason}`);
  process.on('SIGINT', () => {
    release();
    process.exit(130);
  });
  if (o.hold) {
    await new Promise((res) => setTimeout(res, r.until - Date.now()));
    release();
    return 0;
  }
  const child = spawn(o.command[0], o.command.slice(1), { stdio: 'inherit', shell: process.platform === 'win32', env: { ...process.env, GTAI_RESERVATION: r.token } });
  const code = await new Promise((res) => child.on('close', (c) => res(c ?? 1)));
  release();
  return code;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
