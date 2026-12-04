import { isAbsolute, join, resolve } from 'node:path';
import { parseArgs as parseOptions } from 'node:util';
import { MAX_SEED, PROFILES } from './contract.mjs';

const textFlags = ['seeds', 'seed0', 'salt', 'profile', 'pick', 'pick-filter', 'waves', 'jobs', 'out', 'runner', 'controls', 'from', 'entry',
  'entry-flags', 'pause', 'bot-style'];
// wk 04 AI-11: the bot's play style (project/features/gauntlet/bot/bot_style.gd); brawl writes no flag.
export const BOT_STYLES = ['brawl', 'kite', 'rush', 'camp', 'duel'];

function integer(name, value, min, max = Number.MAX_SAFE_INTEGER) {
  const n = Number(value);
  if (!/^\d+$/.test(value) || !Number.isSafeInteger(n) || n < min || n > max)
    throw new Error('--' + name + ' must be an integer in ' + min + '..' + max);
  return n;
}

// Flags the batch itself writes for every job; an arm may not override them.
const OWNED = ['seed', 'bot', 'pick', 'pick-filter', 'bot-salt', 'controls', 'waves', 'result', 'profile', 'bot-style'];

/** Split `--entry-flags="--a=1 --b"` into checked tokens, in order. */
export function entryFlags(text) {
  if (text === undefined) return [];
  const tokens = text.trim().split(/\s+/).filter(Boolean);
  if (!tokens.length) throw new Error('--entry-flags must name at least one --flag[=value]');
  for (const token of tokens) {
    const m = /^--([a-z0-9][a-z0-9-]*)(?:=(\S*))?$/.exec(token);
    if (!m) throw new Error('--entry-flags token "' + token + '" must match --name[=value]');
    if (OWNED.includes(m[1])) throw new Error('--entry-flags may not set --' + m[1] + '; the batch writes it');
  }
  return tokens;
}

function choice(name, value, allowed) {
  if (!allowed.includes(value)) throw new Error('--' + name + ' must be ' + allowed.join('|'));
  return value;
}

export function parseArgs(argv) {
  const options = Object.fromEntries(textFlags.map((name) => [name, { type: 'string' }]));
  options['dry-run'] = { type: 'boolean' };
  const { values: v } = parseOptions({ args: argv, options });
  const profile = choice('profile', v.profile, [...PROFILES, 'all']);
  const pick = choice('pick', v.pick, ['random', 'greedy', 'scout']);
  const family = choice('runner', v.runner ?? 'gauntlet', ['gauntlet', 'pit']);
  if (family === 'pit' && v.entry) throw new Error('--entry selects a wave arena and cannot be used with --runner=pit');
  const runner = family === 'pit' ? family : choice('entry', v.entry ?? 'gauntlet', ['gauntlet', 'survival']);
  const defaultControls = runner === 'pit' ? 'legacy' : 'wheel';
  const controls = v.from && !v.controls ? null : choice('controls', v.controls ?? defaultControls, ['wheel', 'legacy']);
  if (runner === 'pit' && controls === 'wheel') throw new Error('the pit probe supports --controls=legacy only');
  const jobs = integer('jobs', v.jobs ?? '1', 1);
  if (jobs > 2) throw new Error('--jobs maximum is 2; the machine is shared by four lanes');
  if (!v.from && !v.seeds) throw new Error('--seeds=N is required for a live batch');
  const seeds = v.seeds === undefined ? null : integer('seeds', v.seeds, 1);
  const seed0 = integer('seed0', v.seed0 ?? '1', 0, MAX_SEED);
  const salt = integer('salt', v.salt ?? '0', 0, MAX_SEED);
  const pickFilter = v['pick-filter'];
  if (pickFilter !== undefined && (!pickFilter || runner === 'pit' || pick !== 'greedy'))
    throw new Error('--pick-filter requires a nonempty prefix and the greedy gauntlet picker');
  if (salt && runner === 'pit') throw new Error('nonzero --salt requires the gauntlet runner');
  if (seeds !== null && seeds - 1 > MAX_SEED - seed0) throw new Error('last seed exceeds uint32');
  if (v.from && v['dry-run']) throw new Error('--from and --dry-run select different input modes');
  if (v.from && v.seed0 !== undefined && seeds === null) throw new Error('--seed0 needs --seeds in offline mode');
  const flags = entryFlags(v['entry-flags']);
  const botStyle = choice('bot-style', v['bot-style'] ?? 'brawl', BOT_STYLES);
  if (botStyle !== 'brawl' && runner === 'pit') throw new Error('--bot-style needs the gauntlet or survival runner');
  if (v.pause !== undefined && !isAbsolute(v.pause)) throw new Error('--pause must be an absolute file path');
  return { profile, pick, runner, controls, jobs, seeds, seed0, salt,
    ...(pickFilter && { pickFilter }), ...(flags.length && { entryFlags: flags }),
    ...(botStyle !== 'brawl' && { botStyle }),
    ...(v.pause !== undefined && { pause: v.pause }),
    waves: v.waves === undefined ? null : integer('waves', v.waves, 1),
    out: resolve(v.out ?? (runner === 'survival' ? 'build/survival/batch' : 'build/gauntlet/batch')), from: v.from ? resolve(v.from) : null,
    dryRun: v['dry-run'] ?? false };
}

/** Exact dev entry arguments for running or replaying one seed. */
export function entryArgs({ runner, profile, seed, pick, controls, waves, salt = 0, pickFilter, botStyle,
  entryFlags: extra = [] }, result) {
  const args = runner === 'pit' ? ['bot_pit_probe', '--profile=' + profile, '--seed=' + seed]
    : [runner ?? 'gauntlet', '--seed=' + seed];
  if (runner !== 'pit') {
    if (profile !== 'human') args.push('--bot=' + profile, '--pick=' + pick);
    if (salt && profile !== 'human') args.push('--bot-salt=' + salt);
    if (pickFilter && profile !== 'human') args.push('--pick-filter=' + pickFilter);
    if (botStyle && profile !== 'human') args.push('--bot-style=' + botStyle);
    args.push('--controls=' + controls);
  }
  if (waves != null) args.push('--waves=' + waves);
  args.push(...extra);
  if (result) args.push('--result=' + result);
  return args;
}

export function* plan(args) {
  const profiles = args.profile === 'all' ? PROFILES : [args.profile];
  for (const profile of profiles) {
    for (let seed = args.seed0; seed < args.seed0 + args.seeds; seed++) {
      const file = join(args.out, 'runs', profile + '-' + seed + '.json');
      yield { profile, seed, file, argv: entryArgs({ ...args, profile, seed }, file) };
    }
  }
}

// Single quotes also preserve spaces and literal dollar signs in the lane's PowerShell.
export function nodeCommand(argv) {
  const quote = (arg) => /^[\w./:=\\-]+$/.test(arg) ? arg : "'" + arg.replaceAll("'", "''") + "'";
  return ['node', ...argv].map(quote).join(' ');
}

export const commandLine = (argv) => nodeCommand(['tools/dev/run.mjs', ...argv]);
