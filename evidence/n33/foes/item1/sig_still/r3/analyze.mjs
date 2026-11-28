import { readFileSync } from 'node:fs';
const med = (a) => { if (!a.length) return NaN; const s = [...a].sort((x, y) => x - y); const m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; };
const sum = (d) => { const o = { sr: 0, sh: 0, mr: 0, mh: 0, tell: [], reach: [], dmg: [] };
  for (let s = 1; s <= 10; s++) {
    const r = JSON.parse(readFileSync(`${d}/runs/average-${s}.rockets.json`, 'utf8')).releases;
    for (const x of r) { if (x.speed_mps < 0.5) { o.sr++; o.sh += x.hit; if (x.tell_start >= 0) o.tell.push((x.tick - x.tell_start) / 60); } else { o.mr++; o.mh += x.hit; } }
    const k = JSON.parse(readFileSync(`${d}/runs/average-${s}.json`, 'utf8')); o.reach.push(k.wave_reached);
  } return o; };
const a = sum('none'), b = sum('rocket_trooper');
const p = (h, n) => `${h}/${n} (${(100 * h / n).toFixed(2)}%)`;
console.log('still none', p(a.sh, a.sr), 'on', p(b.sh, b.sr), 'ratio', ((b.sh / b.sr) / (a.sh / a.sr)).toFixed(2));
console.log('moving none', p(a.mh, a.mr), 'on', p(b.mh, b.mr), 'rel', (((b.mh / b.mr) / (a.mh / a.mr) - 1) * 100).toFixed(1) + '%');
console.log('median tell->launch still (s) none', med(a.tell), 'n', a.tell.length, 'on', med(b.tell), 'n', b.tell.length);
console.log('waves reached none', a.reach.join(','), 'on', b.reach.join(','));
