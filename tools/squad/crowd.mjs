// node tools/squad/crowd.mjs <rows.json>...   one column a mode of a file, from walk_in_probe's rows.
// Shares are of ticks over all waves; the other numbers are over waves unless they say men.
import { readFileSync } from 'node:fs';

const sum = (a) => a.reduce((t, x) => t + x, 0);
const mean = (a) => (a.length ? sum(a) / a.length : NaN);
const median = (a) => [...a].sort((x, y) => x - y)[Math.floor(a.length / 2)] ?? NaN;
const known = (a) => a.filter((x) => x >= 0);
const f = (x, n = 2) => (Number.isFinite(x) ? x.toFixed(n) : '-');

const share = (w) => `${f((100 * sum(w.map((x) => x.trio))) / sum(w.map((x) => x.ticks)), 1)} %`;
const biggest = (s) => {
  const men = Object.values(s);
  return men.length ? Math.max(...men) / sum(men) : NaN;
};

// Seconds until one man, and until half of those who came at once, had Rivet in their own reach.
const opened = (r, part) => {
  const first = (r.crowd.men ?? []).filter((m) => m.came < 1);
  const at = known(first.map((m) => m.reach)).sort((x, y) => x - y);
  return at[Math.max(0, Math.ceil(first.length * part) - 1)] ?? NaN;
};
const spread = (a) => `${f(median(a))} / ${f(Math.max(...a))}`;

function column(rows) {
  const crowd = rows.map((r) => r.crowd);
  const start = crowd.map((c) => c.from_start);
  const seen = crowd.map((c) => c.from_seen).filter((w) => w.ticks > 0);
  const blows = known(crowd.map((c) => c.blow));
  const by = (key) => mean(crowd.map((c) => Object.keys(c[key]).length));
  const lost = rows.filter((r) => r.hp_end >= 0).map((r) => r.hp - r.hp_end);
  return {
    'waves / men': `${rows.length} / ${sum(rows.map((r) => r.came))}`,
    'arrivals in the picture': sum(rows.map((r) => r.popped)),
    'three within 2 m, first 3 s': share(start),
    'three within 2 m, 3 s from first seen': share(seen),
    'waves with such three, from first seen': seen.filter((w) => w.trio > 0).length,
    'nearest comrade m, first 3 s': f(median(known(start.map((w) => w.gap_m)))),
    'nearest comrade m, from first seen': f(median(known(seen.map((w) => w.gap_m)))),
    'closest tenth m, from first seen': f(median(known(seen.map((w) => w.gap_low_m)))),
    'sides they start from': f(by('sides')),
    'sides they come close from': f(by('near_sides')),
    'share from the biggest side': f(mean(crowd.map((c) => biggest(c.sides)).filter(Number.isFinite))),
    'first blow hits, mean / max': `${f(mean(blows))} / ${blows.length ? Math.max(...blows) : '-'}`,
    'first blow hits 3 or more': `${blows.filter((b) => b >= 3).length} of ${blows.length}`,
    'first man within 9 m, median s': f(median(crowd.map((c) => c.near_s[0]).filter(Number.isFinite))),
    'first man in his own reach, median / max s': spread(rows.map((r) => opened(r, 0)).filter(Number.isFinite)),
    'half the first group in reach, median / max s': spread(rows.map((r) => opened(r, 0.5)).filter(Number.isFinite)),
    'first shot, median / max s': spread(known(rows.map((r) => r.shot_s))),
    'first hurt, median s': f(median(known(rows.map((r) => r.hurt_s)))),
    'wave length, median s': f(median(known(rows.map((r) => r.seconds))), 1),
    'health lost a wave, mean': f(mean(lost), 1),
    'health at its end, median': f(median(known(rows.map((r) => r.hp_end))), 1),
  };
}

const files = process.argv.slice(2);
const tables = files.flatMap((name) => {
  const rows = JSON.parse(readFileSync(name, 'utf8'));
  const short = name.split(/[\\/]/).pop().replace('.json', '');
  const modes = [...new Set(rows.map((r) => r.mode ?? ''))];
  return modes.map((m) => [`${m} ${short}`.trim(), column(rows.filter((r) => (r.mode ?? '') === m))]);
});
tables.sort((a, b) => a[0].split(' ')[0].localeCompare(b[0].split(' ')[0]));
const lines = [['', ...tables.map((t) => t[0])]];
for (const key of Object.keys(tables[0]?.[1] ?? {})) lines.push([key, ...tables.map((t) => t[1][key])]);
process.stdout.write(`${lines.map((l) => `| ${l.join(' | ')} |`).join('\n')}\n`);
