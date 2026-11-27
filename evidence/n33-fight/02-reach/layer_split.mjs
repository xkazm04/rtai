// 02e: which layer owns blade_volume's reach_rig_p95 per facing: the tool's own read() mask (clean + body cut),
// split by cleanMask's layers: `layer` = k vs k_nw (held view + swoosh band), the rest = the drawn strip cell.
// Usage: node build/n33/02e/layer_split.mjs <raw label> [weapon] [facings]
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { read } from '../../../tools/melee/blade_volume_run.mjs';
import { hurtRadius } from '../../../tools/melee/blade_volume_body.mjs';
import { cleanMask } from '../../../tools/melee/blade_volume_clean.mjs';
import { maskPoints, polar } from '../../../tools/melee/blade_volume_pixels.mjs';
const ROOT = 'C:/Users/kazda/kiro/gtai-wt/n33f-02c';
const [label, weapon = 'katana', fl = ''] = process.argv.slice(2);
const scratch = join(ROOT, 'build/n31/01d/raw', label, weapon);
const px = read(scratch, hurtRadius(ROOT));
const raw = (f, n) => readFileSync(join(scratch, `${f}_${n}.rgb`));
for (const [f, d] of Object.entries(px.facings)) {
  if (fl && !fl.split(',').includes(f)) continue;
  const rows = [];
  for (const k of d.meta.cut_ks) {
    const mask = d.masks[k];
    if (!mask) continue;
    const idle = raw(f, 'idle');
    const c = cleanMask(raw(f, `k${k}`), raw(f, `k${k}_nw`), idle, d.body, d.meta, k);
    const band = mask.map((v, i) => v & c.layer[i]);
    const cell = mask.map((v, i) => v & (c.layer[i] ? 0 : 1));
    const pose = d.meta.poses?.[String(k)];
    const at = pose ? [pose[0], pose[1]] : [0, 0];
    const p = (m) => polar(maskPoints(m, d.meta), Number(f), 0.3, at);
    const all = p(mask), b = p(band), s = p(cell);
    rows.push({ k, all: all?.reach_rig_p95 ?? null, band: b?.reach_rig_p95 ?? null, cell: s?.reach_rig_p95 ?? null,
      band_px: band.reduce((a, v) => a + v, 0), cell_px: cell.reduce((a, v) => a + v, 0) });
  }
  const best = rows.reduce((a, r) => (r.all !== null && (a === null || r.all > a.all) ? r : a), null);
  console.log(`facing ${f}: drawn reach ${best?.all} at k${best?.k} (band ${best?.band}, cell ${best?.cell}; band px ${best?.band_px}, cell px ${best?.cell_px})`);
  for (const r of rows) console.log(`   k${r.k} all ${r.all} band ${r.band} cell ${r.cell} px ${r.band_px}/${r.cell_px}`);
}
