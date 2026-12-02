import { readFileSync, writeFileSync } from 'node:fs';
const [before, after, out] = process.argv.slice(2);
const load = (p) => JSON.parse(readFileSync(p, 'utf8')).rows;
const med = (a) => { const s = [...a].sort((x, y) => x - y); const m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; };
const cell = (rows, script, level, key) => {
  const r = rows.filter((x) => x.script === script && x.level === level);
  const v = r.map((x) => x[key] ?? 180);
  return { med: med(v), capped: r.filter((x) => x[key] == null).length, n: r.length };
};
const b = load(before), a = load(after);
const L = ['# CL-16 escape probe: before (both flags off) | after (--heat-ladder=on --heat-zone=on)', '',
  'Median over seeds 1-5; seconds to heat 0 (capped runs count as 180 s), re-sightings while fleeing, most cops engaged.', '',
  '| Script | Level | Seconds to 0, before | after | Re-sightings, before | after | Cops engaged, before | after |', '|---|---|---|---|---|---|---|---|'];
const rowsOut = [];
for (const s of ['hide', 'walk', 'drive', 'dash']) for (const lv of [1, 2, 3]) {
  const sb = cell(b, s, lv, 'seconds_to_zero'), sa = cell(a, s, lv, 'seconds_to_zero');
  const rb = cell(b, s, lv, 'resights'), ra = cell(a, s, lv, 'resights');
  const cb = cell(b, s, lv, 'cops_engaged_max'), ca = cell(a, s, lv, 'cops_engaged_max');
  const f = (c) => c.med.toFixed(1) + (c.capped ? ' (' + c.capped + ' capped)' : '');
  L.push(`| ${s} | ${lv} | ${f(sb)} | ${f(sa)} | ${rb.med} | ${ra.med} | ${cb.med} | ${ca.med} |`);
  rowsOut.push({ script: s, level: lv, before: sb.med, after: sa.med, resight_before: rb.med, resight_after: ra.med });
}
const g = (s, lv, k) => rowsOut.find((r) => r.script === s && r.level === lv)[k];
const bars = [
  ['hide cools >= 2x slower than drive, heat 2 (after)', g('hide', 2, 'after') >= 2 * g('drive', 2, 'after')],
  ['hide cools >= 2x slower than drive, heat 3 (after)', g('hide', 3, 'after') >= 2 * g('drive', 3, 'after')],
  ['drive from heat 3 reaches 0 in <= 60 s (after)', g('drive', 3, 'after') <= 60],
  ['re-sightings while fleeing not lower (walk+drive, all levels)', ['walk', 'drive', 'dash'].every((s) => [1, 2, 3].every((lv) => g(s, lv, 'resight_after') >= g(s, lv, 'resight_before')))],
];
L.push('', '## Bars', '', ...bars.map(([t, ok]) => `- ${ok ? 'PASS' : 'MISS'}: ${t}`), '');
writeFileSync(out, L.join('\n'));
console.log(L.join('\n'));
