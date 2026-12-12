#!/usr/bin/env node
// One headless boss group, sequential. Same options as numbers.mjs, always zones off.
// node tools/bosses/attention.mjs --boss=king --bots=humanduel,kite,orbit --seeds=1-3 \
//   --game-flag=--boss-track=on --out=build/track/on/king --label=n38-react
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { arenaArgs, parseArgs, runRow, summarize } from './numbers.mjs';
import { feelSummary } from './feel.mjs';

export function stats(samples) {
  const sums = {};
  for (const sample of samples) {
    for (const [k, v] of Object.entries(sample)) sums[k] = (sums[k] ?? 0) + v;
  }
  const n = (k) => sums[k] ?? 0;
  const ratio = (x, y, scale = 1) => y ? +(scale * x / y).toFixed(2) : null;
  const pct = (x, y) => ratio(n(x), n(y), 100);
  return {
    still_pct: ratio(n('idle_still') + n('recovery_still'), n('idle') + n('recovery'), 100),
    idle_still_pct: pct('idle_still', 'idle'), recovery_still_pct: pct('recovery_still', 'recovery'),
    early_pct: pct('early', 'locks'), outside_pct: pct('outside', 'active'),
    empty_pct: pct('empty', 'active'), lost_whiff_pct: pct('lost_whiff', 'active'),
    prompt_pct: pct('prompt', 'departures'), answer_ticks: ratio(n('answer_ticks'), n('answered')),
    return_pct: pct('returns', 'departures'), return_ticks: ratio(n('return_ticks'), n('returns')),
    counts: sums,
  };
}

async function run(opt, seed, bot) {
  const stem = join(opt.out, `${bot}-s${seed}`);
  const tel = stem.replaceAll('\\', '/') + '.json';
  rmSync(tel, { force: true });
  const args = arenaArgs(opt, seed, bot, tel);
  args[0] = 'res://dev/boss_attention/attention.tscn';
  const env = { ...process.env, GTAI_TRACK_TICKS: String(opt.quit) };
  const res = await runGodot(args, { env, name: 'boss-attention', timeoutMs: 900000, stopOn: SCRIPT_ERROR });
  writeFileSync(stem + '.log', res.out);
  console.log(opt.boss, bot, seed, describe(res));
  if (res.status || res.timedOut || SCRIPT_ERROR.test(res.out)) throw Error(res.out.slice(-1400));
  const data = JSON.parse(readFileSync(tel, 'utf8'));
  const meter = Object.values(data).find((v) => v?.schema === 'gtai.attention/1');
  if (!meter || !data.boss_fight?.brain?.on) throw Error('missing attention readings');
  return { ...runRow(seed, data, res.out), attention: meter.counts };
}

async function main(argv) {
  const opt = parseArgs(argv);
  if (opt.jobs !== 1 || !Number.isInteger(opt.quit) || opt.quit < 1) throw Error('need one job and positive ticks');
  opt.gameFlags.push('--boss-brain=on', '--duel-kit=on', '--stance=on', '--tell-zones=off');
  mkdirSync(opt.out, { recursive: true });
  const rows = {};
  for (const seed of opt.seeds) for (const bot of opt.bots) {
    (rows[bot] ??= []).push(await run(opt, seed, bot));
  }
  const result = feelSummary({ ...opt, summary: summarize(rows) });
  for (const [bot, runs] of Object.entries(rows)) {
    const s = stats(runs.map((r) => r.attention));
    console.log(bot, JSON.stringify(s));
    result.bots[bot].attention = s;
  }
  writeFileSync(join(opt.out, 'attention.json'), JSON.stringify(result, null, 2) + '\n');
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  main(process.argv.slice(2)).catch((e) => { console.error(e); process.exitCode = 1; });
}
