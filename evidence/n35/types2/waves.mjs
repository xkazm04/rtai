#!/usr/bin/env node
// n35 types2 Y4 (copy of evidence/n35/types/waves.mjs + --entry=gauntlet|survival and a pause file):
// gauntlet or survival off vs on, paired seeds. Runs (one Godot at a time) or summarises.
// node evidence/n35/types2/waves.mjs run --out=<abs dir> --seeds=1-20 --bot=average --arms=off,on [--entry=survival] [--extra=--flag=v]
// node evidence/n35/types2/waves.mjs sum --out=<abs dir> --bot=average --arms=off,on [--entry=survival] [--from=6 --to=10]
// While <out>/pause exists the runner waits before its next run and writes <out>/paused (so a builder can use Godot).
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, unlinkSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const opt = Object.fromEntries(process.argv.slice(3).map((a) => a.replace(/^--/, '').split(/=(.*)/s).slice(0, 2)));
const mode = process.argv[2];
const [s0, s1] = (opt.seeds ?? '1-20').split('-').map(Number);
const arms = (opt.arms ?? 'off,on').split(',');
const bot = opt.bot ?? 'average';
const from = Number(opt.from ?? 6), to = Number(opt.to ?? 10);
const entry = opt.entry ?? 'gauntlet';
const file = (arm, seed) => join(opt.out, `${entry}-${bot}-${arm}-${seed}.json`);
const nap = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);

if (mode === 'run') {
  mkdirSync(opt.out, { recursive: true });
  for (let seed = s0; seed <= s1; seed++) for (const arm of arms) {
    if (existsSync(file(arm, seed))) continue;
    while (existsSync(join(opt.out, 'pause'))) { writeFileSync(join(opt.out, 'paused'), new Date().toISOString()); nap(5000); }
    if (existsSync(join(opt.out, 'paused'))) unlinkSync(join(opt.out, 'paused'));
    const args = ['tools/dev/run.mjs', entry, `--seed=${seed}`, `--bot=${bot}`, '--pick=greedy', '--controls=wheel',
      `--waves=${to}`, `--result=${file(arm, seed)}`, `--damage-types=${arm}`, ...(opt.extra ? opt.extra.split(' ') : [])];
    const r = spawnSync('node', args, { encoding: 'utf8' });
    console.log(seed, arm, r.status, (r.stdout ?? '').trim().split('\n').at(-1));
  }
} else {
  const med = (a) => { const s = [...a].sort((x, y) => x - y); const n = s.length; return n ? (n % 2 ? s[(n - 1) / 2] : (s[n / 2 - 1] + s[n / 2]) / 2) : NaN; };
  const mean = (a) => a.reduce((t, x) => t + x, 0) / (a.length || 1);
  const out = { entry, bot, arms, seeds: [s0, s1], waves: [from, to], per_arm: {}, paired: [] };
  const runs = {};
  for (const arm of arms) {
    runs[arm] = {};
    const reached = [], deaths = [];
    for (let seed = s0; seed <= s1; seed++) {
      if (!existsSync(file(arm, seed))) continue;
      const r = JSON.parse(readFileSync(file(arm, seed), 'utf8'));
      runs[arm][seed] = r;
      reached.push(r.wave_reached);
      if (r.death && r.death.by !== 'timeout') deaths.push(r.death.wave);
    }
    out.per_arm[arm] = { runs: reached.length, median_wave_reached: med(reached), deaths: deaths.length,
      median_death_wave: med(deaths) };
  }
  const [a, b] = arms;
  const dHp = [], dS = [], rows = [];
  for (let seed = s0; seed <= s1; seed++) {
    const ra = runs[a][seed], rb = runs[b][seed];
    if (!ra || !rb) continue;
    for (let w = from; w <= to; w++) {
      const wa = ra.waves.find((x) => x.n === w), wb = rb.waves.find((x) => x.n === w);
      const cleared = (r, wv) => wv && !(r.death && r.death.wave === w);
      if (!cleared(ra, wa) || !cleared(rb, wb)) continue;
      dHp.push(wb.damage_taken - wa.damage_taken); dS.push(wb.seconds - wa.seconds);
      rows.push({ seed, wave: w, hp: [wa.damage_taken, wb.damage_taken], s: [wa.seconds, wb.seconds] });
    }
  }
  const all = (arm, key) => Object.values(runs[arm]).flatMap((r) => r.waves.filter((x) => x.n >= from && x.n <= to
    && !(r.death && r.death.wave === x.n)).map((x) => x[key]));
  for (const arm of arms) Object.assign(out.per_arm[arm], { cleared_waves: all(arm, 'seconds').length,
    mean_damage_taken: mean(all(arm, 'damage_taken')), mean_clear_s: mean(all(arm, 'seconds')) });
  out.paired = { pairs: dHp.length, mean_d_damage: mean(dHp), mean_d_seconds: mean(dS), median_d_seconds: med(dS), rows };
  const path = join(opt.out, `summary-${entry}-${bot}-${arms.join('-')}-${from}-${to}.json`);
  writeFileSync(path, JSON.stringify(out, null, 2) + '\n');
  console.log(JSON.stringify({ ...out, paired: { ...out.paired, rows: undefined } }, null, 1));
}
