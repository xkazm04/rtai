import { readFileSync, readdirSync } from 'node:fs';
const sum = (d) => { const o = { sr: 0, sh: 0, mr: 0, mh: 0, w14: [] };
  for (let s = 1; s <= 10; s++) {
    const r = JSON.parse(readFileSync(`${d}/runs/novice-${s}.rockets.json`, 'utf8')).releases;
    for (const x of r) { const still = x.speed_mps < 0.5; if (still) { o.sr++; o.sh += x.hit; } else { o.mr++; o.mh += x.hit; } }
    const k = JSON.parse(readFileSync(`${d}/runs/novice-${s}.result.json`, 'utf8'));
    o.res ??= Object.keys(k).join(',');
  } return o; };
const a = sum('none'), b = sum('on');
const p = (h, n) => `${h}/${n} (${(100 * h / n).toFixed(2)}%)`;
console.log('still none', p(a.sh, a.sr), 'on', p(b.sh, b.sr));
console.log('moving none', p(a.mh, a.mr), 'on', p(b.mh, b.mr));
console.log(a.res);
const dm = (d, s) => JSON.parse(readFileSync(`${d}/runs/novice-${s}.result.json`, 'utf8')).waves.filter(w => w.n <= 4).reduce((t, w) => t + w.damage_taken, 0);
const diffs = []; for (let s = 1; s <= 10; s++) diffs.push(dm('on', s) - dm('none', s));
const m = diffs.reduce((x, y) => x + y) / 10, sd = Math.sqrt(diffs.reduce((x, y) => x + (y - m) ** 2, 0) / 9);
console.log('rail paired diff', m.toFixed(2), 'sd', sd.toFixed(2), diffs.join(','));
console.log('none mean', [1,2,3,4,5,6,7,8,9,10].map(s=>dm('none',s)).reduce((x,y)=>x+y)/10, 'on mean', [1,2,3,4,5,6,7,8,9,10].map(s=>dm('on',s)).reduce((x,y)=>x+y)/10);
