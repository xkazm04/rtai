// CL-05: one MEASURE row per arm and mode from each arm's pacing.json (run pacing.mjs first).
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
const dir = new URL('.', import.meta.url).pathname.replace(/^\/(\w:)/, '$1');
const arms = ['A', 'A3', 'B', 'C', 'C2', 'D', 'E', 'F', 'G', 'H'];
const out = ['# CL-05 wave-5 diagnosis: per arm and mode', '',
  '| Arm | Mode | Median death wave | S(5) | Boss-1 clear of entrants | Boss-1 mean HP lost | Boss-1 killers | Waves 6-10 cleared (all runs) | Paired death-wave delta vs A | Boss-1 discordant up/down |',
  '|---|---|---|---|---|---|---|---|---|---|'];
for (const mode of ['gauntlet', 'survival']) for (const arm of arms) {
  const p = join(dir, arm + '-' + mode, 'pacing.json');
  if (!existsSync(p)) continue;
  const doc = JSON.parse(readFileSync(p, 'utf8'));
  const prof = doc.profiles.find((x) => x.profile === 'average');
  const row = (id) => prof.rows.find((r) => r.id === id);
  const runs = JSON.parse(readFileSync(join(dir, arm + '-' + mode, 'batch.json'), 'utf8')).results;
  const late = runs.reduce((s, r) => s + r.waves.filter((w) => w.n >= 6 && w.n <= 10 && (!r.death || w.n < r.death.wave)).length, 0);
  const pd = doc.paired?.average;
  out.push(`| ${arm} | ${mode} | ${row('death_wave').display} | ${row('s5').display} | ${row('boss1_clear').display} | ${row('boss1_hp').display} | ${row('boss1_killers').display} | ${late} | ${pd ? pd.death_wave.median + ' [' + pd.death_wave.ci95.join(', ') + ']' : '-'} | ${pd ? pd.boss1.up + '/' + pd.boss1.down : '-'} |`);
}
writeFileSync(join(dir, 'measure.md'), out.join('\n') + '\n');
console.log(out.join('\n'));
