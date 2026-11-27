// n32 foes: pools the travel_cause of gtai.foes-waiting/1 run files (waves 1-4) per profile, plus the per-seed
// damage noise numbers, into the baseline markdown. Pure; the CLI at the bottom reads <dir>/runs/*.json.
//   node tools/gauntlet/waiting_cause_pool.mjs <dir> [--out=<file.md>]   (dir holds runs/<profile>-<seed>.json)
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { aggregate, SCHEMA } from './waiting_agg.mjs';

export const CAUSES = ['urgent_panic', 'urgent_near', 'far_unseen', 'escort', 'cover', 'cover_short', 'flank', 'route', 'hold'];
export const CAUSE_WAVES = [1, 2, 3, 4];
// two-sided 95 % t quantiles by degrees of freedom (1..30), then the normal 1.96
const T95 = [12.706, 4.303, 3.182, 2.776, 2.571, 2.447, 2.365, 2.306, 2.262, 2.228, 2.201, 2.179, 2.16, 2.145, 2.131, 2.12, 2.11,
  2.101, 2.093, 2.086, 2.08, 2.074, 2.069, 2.064, 2.06, 2.056, 2.052, 2.048, 2.045, 2.042];
const tq = (df) => (df < 1 ? NaN : (T95[df - 1] ?? 1.96));
const r = (x, d = 1) => (Number.isFinite(x) ? Math.round(x * 10 ** d) / 10 ** d : null);

/** Per-cause TRAVEL ticks pooled over `docs` and `waves`; `escort_short` counts as escort. */
export function poolCause(docs, waves = CAUSE_WAVES) {
  const ticks = Object.fromEntries(CAUSES.map((c) => [c, 0]));
  let fight = 0;
  for (const doc of docs)
    for (const w of waves)
      for (const [k, n] of Object.entries(doc.travel_cause?.[w] ?? {})) {
        if (k === 'fight') fight += n;
        else ticks[k === 'escort_short' ? 'escort' : k] += n;
      }
  const travel = CAUSES.reduce((a, c) => a + ticks[c], 0);
  const cw = ticks.cover + ticks.cover_short;
  return { ticks, fight, travel, travel_share_of_clear_in_range: travel + fight ? travel / (travel + fight) : null,
    cover_walk_share: travel ? cw / travel : null, long_walk_share: cw ? ticks.cover / cw : null };
}

/** Per-seed damage over `waves` (waves not reached count nothing): mean, sd, n and the 95 % t interval. */
export function damageStats(docs, waves = CAUSE_WAVES) {
  const per = docs.map((d) => d.waves.filter((w) => waves.includes(w.n)).reduce((a, w) => a + w.damage_taken, 0));
  const n = per.length;
  const mean = n ? per.reduce((a, b) => a + b, 0) / n : null;
  const sd = n > 1 ? Math.sqrt(per.reduce((a, x) => a + (x - mean) ** 2, 0) / (n - 1)) : null;
  const half = sd == null ? null : (tq(n - 1) * sd) / Math.sqrt(n);
  return { n, mean, sd, lo: half == null ? null : mean - half, hi: half == null ? null : mean + half };
}

const pc = (x) => (x == null ? '-' : r(x * 100) + ' %');
const f2 = (a, b) => `${a ?? '-'} / ${b ?? '-'}`;

function headline(p, docs) {
  const t = p.totals;
  const a = t.all_ranged;
  const d = damageStats(docs);
  const deaths = docs.filter((x) => x.death_wave != null && x.death_wave > 0).length;
  return { 'damage w1-4 (mean per seed)': r(d.mean), 'per-seed damage w1-4 sd': r(d.sd),
    '95 % interval of the mean (t)': d.sd == null ? '-' : `${r(d.lo)}..${r(d.hi)}`, 'deaths (runs)': `${deaths} (${docs.length})`,
    'waves 6 / 7 reached': f2(p.waves[6].reached, p.waves[7].reached), 'idle share': pc(a.idle_share),
    'react in range p50 / p90 s': f2(a.react_p50, a.react_p90), 'firing / s': t.firing_per_s_mean,
    'never fired / ranged foes': `${a.never_fired} / ${a.n}` };
}

function waveRow(name, w, x) {
  if (!x.reached) return `| ${name} | ${w} | 0/${x.runs} | - | - | - | - | - |`;
  const a = x.all_ranged;
  return `| ${name} | ${w} | ${x.reached}/${x.runs} | ${pc(a.idle_share)} | ${f2(a.react_p50, a.react_p90)} | ${x.firing_per_s_mean} | ${x.damage_taken_mean} | ${x.deaths} |`;
}

function causeRows(names, pools) {
  const out = ['| cause | ' + names.join(' | ') + ' |', '|' + ' --- |'.repeat(names.length + 1)];
  for (const c of CAUSES) out.push(`| ${c} | ${pools.map((p) => `${p.ticks[c]} (${pc(p.travel ? p.ticks[c] / p.travel : null)})`).join(' | ')} |`);
  out.push(`| **TRAVEL total** | ${pools.map((p) => `${p.travel} (${pc(p.travel_share_of_clear_in_range)} of clear-line in-range ticks)`).join(' | ')} |`,
    `| FIGHT | ${pools.map((p) => p.fight).join(' | ')} |`,
    `| **cover-walk share of TRAVEL** = (cover + cover_short) / TRAVEL | ${pools.map((p) => pc(p.cover_walk_share)).join(' | ')} |`,
    `| long-walk share = cover / (cover + cover_short) | ${pools.map((p) => pc(p.long_walk_share)).join(' | ')} |`);
  return out;
}

/** The baseline markdown: noise-form table, per-wave 6/7 rows, cause table. */
export function baselineMarkdown(docs, { title = 'Foes baseline', note = '' } = {}) {
  const summary = aggregate(docs);
  const names = Object.keys(summary.profiles);
  const by = (n) => docs.filter((d) => d.profile === n);
  const heads = names.map((n) => headline(summary.profiles[n], by(n)));
  const out = ['# ' + title, ''];
  if (note) out.push(note, '');
  out.push('| metric | ' + names.join(' | ') + ' |', '|' + ' --- |'.repeat(names.length + 1));
  for (const k of Object.keys(heads[0])) out.push(`| ${k} | ${heads.map((h) => h[k]).join(' | ')} |`);
  out.push('', 'Per wave (all ranged archetypes):', '', '| profile | wave | reached | idle share | react p50 / p90 s | firing / s | dmg taken mean | deaths |', '|' + ' --- |'.repeat(8));
  for (const n of names) for (const w of [6, 7]) out.push(waveRow(n, w, summary.profiles[n].waves[w]));
  out.push('', `TRAVEL by cause, ranged foes with a clear line inside attack_m, waves ${CAUSE_WAVES[0]}-${CAUSE_WAVES.at(-1)}, pooled over seeds (ticks, share of TRAVEL):`, '',
    ...causeRows(names, names.map((n) => poolCause(by(n)))), '');
  return out.join('\n');
}

export function readRunDocs(dir) {
  return readdirSync(join(dir, 'runs')).filter((n) => /^[a-z]+-\d+\.json$/.test(n)).sort()
    .map((n) => JSON.parse(readFileSync(join(dir, 'runs', n), 'utf8'))).filter((d) => d.schema === SCHEMA);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const args = process.argv.slice(2);
  const dir = resolve(args.find((a) => !a.startsWith('--')) ?? '.');
  const out = args.find((a) => a.startsWith('--out='))?.slice(6);
  const md = baselineMarkdown(readRunDocs(dir));
  if (out) writeFileSync(resolve(out), md + '\n'); else console.log(md);
}
