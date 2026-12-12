#!/usr/bin/env node
// n38 king: per-bot means of a numbers.mjs out dir, with King's own gauges (KingTrack, KingStagger, ...).
//   node sum.mjs <out dir> [<out dir> ...]
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
for (const dir of process.argv.slice(2)) {
  const rows = {};
  for (const f of readdirSync(dir).filter((n) => /-s\d+\.json$/.test(n))) {
    const bot = f.replace(/-s\d+\.json$/, '');
    const t = JSON.parse(readFileSync(join(dir, f), 'utf8'));
    const bf = t.boss_fight;
    (rows[bot] ??= []).push({ ttk: bf.defeated_tick >= 0 ? bf.defeated_tick / 60 : null, taken: bf.dealt, deaths: t.deaths,
      idle: bf.brain?.idle_share, ...(bf.moves || {}), landed: bf.landed, tries: bf.tries });
  }
  console.log(`## ${dir}`);
  for (const [bot, rs] of Object.entries(rows)) {
    const mean = (k) => { const v = rs.map((r) => r[k]).filter((x) => typeof x === 'number'); return v.length ? +(v.reduce((a, b) => a + b, 0) / v.length).toFixed(2) : '-'; };
    const sum = (k) => rs.map((r) => r[k]).filter((x) => typeof x === 'number').reduce((a, b) => a + b, 0);
    const downed = rs.filter((r) => r.ttk !== null).length;
    console.log(`${bot}: n ${rs.length} downed ${downed} ttk ${mean('ttk')} taken ${mean('taken')} deaths ${sum('deaths')} idle ${mean('idle')}`
      + ` | tracked ${sum('tracked')} turned ${sum('turned')} dropped ${sum('dropped')} stand_reach ${mean('stand_reach')}t stand_away ${mean('stand_away')}t`
      + ` | staggers ${sum('staggers')} breakouts ${sum('breakouts')} memory ${JSON.stringify(rs.map((r) => r.memory?.parried ?? '-'))}`);
  }
}
