#!/usr/bin/env node
// n36 soften (copy of evidence/n35/types2/waves.mjs with NAMED arms): the paired waves batch, one Godot at a time.
// node evidence/n36/soften/waves.mjs run --out=<abs dir> --seeds=1-20 --to=10 --entry=gauntlet|survival
//      --arms=off:--damage-types=off,n35:--damage-types=on+--light-floor=off,n36:--damage-types=on+--light-floor=on
// An arm is <name>:<flag>[+<flag>...]; each run writes <out>/<entry>-average-<name>-<seed>.json (skipped when present).
// While <out>/pause exists the runner waits before its next run and writes <out>/paused (frees the Godot slot).
// Summarise with: python evidence/n36/soften/waves_table.py <out> <entry> off,n35,n36
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, unlinkSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const opt = Object.fromEntries(process.argv.slice(3).map((a) => a.replace(/^--/, '').split(/=(.*)/s).slice(0, 2)));
const [s0, s1] = (opt.seeds ?? '1-20').split('-').map(Number);
const arms = (opt.arms ?? 'off:--damage-types=off,on:--damage-types=on').split(',').map((a) => {
  const [name, flags] = a.split(/:(.*)/s);
  return { name, flags: flags ? flags.split('+') : [] };
});
const to = Number(opt.to ?? 10);
const entry = opt.entry ?? 'gauntlet';
const file = (arm, seed) => join(opt.out, `${entry}-average-${arm}-${seed}.json`);
const nap = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);

mkdirSync(opt.out, { recursive: true });
for (let seed = s0; seed <= s1; seed++) for (const arm of arms) {
  if (existsSync(file(arm.name, seed))) continue;
  while (existsSync(join(opt.out, 'pause'))) { writeFileSync(join(opt.out, 'paused'), new Date().toISOString()); nap(5000); }
  if (existsSync(join(opt.out, 'paused'))) unlinkSync(join(opt.out, 'paused'));
  const args = ['tools/dev/run.mjs', entry, `--seed=${seed}`, '--bot=average', '--pick=greedy', '--controls=wheel',
    `--waves=${to}`, `--result=${file(arm.name, seed)}`, ...arm.flags];
  const t0 = Date.now();
  const r = spawnSync('node', args, { encoding: 'utf8' });
  console.log(entry, seed, arm.name, r.status, `${Math.round((Date.now() - t0) / 1000)}s`,
    (r.stdout ?? '').trim().split('\n').at(-1));
}
