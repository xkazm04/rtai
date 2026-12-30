// Where an engine that fell over leaves its trace. Every runGodot call ends here: when the engine died
// (an access violation, a signal, Godot's own crash handler) one line goes to crashes.jsonl and the whole
// output beside it, in one folder of the machine and not of the worktree: a night's worktrees are removed
// after the merge, and the log of the crash of 30 December 2026 went with one (n45 crash-trace).
//
//   dir:  $GTAI_CRASH_DIR, else <the run ledger's folder>/../crashes (%LOCALAPPDATA%/gtai/crashes)
//   line: gtai.engine-crash/1 {at, exit, code, kind, scene, seed, tick, script, headless, sec, worktree, branch, args, tail, log}
//   node tools/lib/crash_log.mjs [--all]    the last ten (or all), newest first
import { appendFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { randomBytes } from 'node:crypto';
import { pathToFileURL } from 'node:url';
import { branchOf, ledgerDir } from './run_ledger.mjs';

export const CRASH_SCHEMA = 'gtai.engine-crash/1';
export const TAIL_LINES = 25;
const HANDLER = /CrashHandlerException|Program crashed with signal|handle_crash:/;
const NOISE = /no debug info in PE\/COFF|^=+$|^\s*$/; // seventy lines of addresses say nothing in a tail
const CODES = {
  0xC0000005: 'access violation', 0xC000001D: 'illegal instruction', 0xC0000094: 'division by zero', 0xC00000FD: 'stack overflow',
  0xC0000374: 'heap corruption', 0xC0000409: 'stack buffer overrun', 0xC0000017: 'out of memory', 0xC0000135: 'a DLL is missing',
};
const CLOSED = [0xC000013A, 0xC0000142]; // Ctrl-C, a session that ends: somebody closed it

export const crashDir = (env = process.env) => env.GTAI_CRASH_DIR || join(dirname(ledgerDir(env)), 'crashes');

/** What an exit code says about a crash: {code, kind}, or null for an ordinary end. */
export function crashCode(status) {
  if (!Number.isInteger(status) || status === -1) return null;
  const code = status >>> 0;
  if (code >= 0xC0000000 && !CLOSED.includes(code)) return { code: `0x${code.toString(16).toUpperCase()}`, kind: CODES[code] ?? 'NTSTATUS' };
  return [132, 134, 135, 136, 139].includes(status) ? { code: `signal ${status - 128}`, kind: 'signal' } : null;
}

/** The engine died by itself: not a timeout, not a run we stopped, not a test that failed. */
export function engineCrash(res) {
  if (res.timedOut || res.stopped) return null;
  return crashCode(res.status) ?? (HANDLER.test(res.out ?? '') ? { code: String(res.status), kind: 'crash handler' } : null);
}

const last = (text, re) => [...text.matchAll(re)].pop()?.[1] ?? null;
const number = (v) => (v === null ? null : Number(v));

/** The line for one crash. `args` as given to runGodot; the tick is the last one the output names. */
export function crashEntry(res, { args = [], cwd, headless = true, at = new Date(), found = engineCrash(res) } = {}) {
  const out = String(res.out ?? '');
  const lines = out.split(/\r?\n/).filter((l) => !NOISE.test(l));
  const script = /GDScript backtrace[^\n]*\n\s*\[0\] ([^\n]+)/.exec(out)?.[1]?.trim() ?? null;
  const s = args.indexOf('-s');
  return {
    schema: CRASH_SCHEMA, at: at.toISOString(), exit: res.status, ...found,
    scene: (s >= 0 ? args[s + 1] : args.find((a) => /\.tscn$/.test(a))) ?? res.name ?? null,
    seed: number(last(args.join(' '), /--seed=(\d+)/g)), tick: number(last(out, /\btick\W{0,3}(\d+)/gi)),
    script, headless, sec: Math.round((res.durationMs ?? 0) / 100) / 10, worktree: cwd, branch: branchOf(cwd), args,
    tail: lines.slice(-TAIL_LINES),
  };
}

/** Keeps the trace of `res` when the engine died; returns the line, or null. Never throws: a full disk
 *  must not turn a crash into another error. */
export function keepCrash(res, { env = process.env, say = console.error, ...about } = {}) {
  const found = engineCrash(res);
  if (!found) return null;
  try {
    const dir = crashDir(env);
    mkdirSync(dir, { recursive: true });
    const entry = crashEntry(res, { ...about, found });
    entry.log = join(dir, `${entry.at.replace(/[:.]/g, '-')}-${randomBytes(2).toString('hex')}.log`);
    writeFileSync(entry.log, String(res.out ?? ''));
    appendFileSync(join(dir, 'crashes.jsonl'), `${JSON.stringify(entry)}\n`);
    say(`godot: THE ENGINE CRASHED: ${brief(entry)}; kept in ${entry.log}`);
    return entry;
  } catch (e) {
    say(`godot: the engine crashed (exit ${res.status}) and its trace could not be kept: ${e.message}`);
    return null;
  }
}

export const brief = (e) => [`${e.code} ${e.kind}`, e.scene, e.seed === null ? null : `seed ${e.seed}`, e.tick === null ? null : `tick ${e.tick}`,
  `${e.sec} s`, e.headless ? 'headless' : 'windowed', e.script && `in ${e.script}`].filter(Boolean).join(', ');

/** Every kept crash, oldest first; a torn line is left out. */
export function readCrashes(env = process.env) {
  let text = '';
  try { text = readFileSync(join(crashDir(env), 'crashes.jsonl'), 'utf8'); } catch { return []; }
  return text.split('\n').flatMap((l) => { try { return [JSON.parse(l)]; } catch { return []; } }).filter((e) => e.schema === CRASH_SCHEMA);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const all = readCrashes().reverse();
  console.log(`${all.length} engine crash(es) in ${crashDir()}`);
  for (const e of process.argv.includes('--all') ? all : all.slice(0, 10)) console.log(`${e.at} ${e.branch}: ${brief(e)}\n  ${e.log}`);
}
