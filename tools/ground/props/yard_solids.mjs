// n32-g04: a yard cover row's solid rects against the drawing. The bounding-box audit (audit.mjs) passes
// any art whose opaque pixels reach the box edges, so a thin diagonal machine (toppled_arm, the forklift)
// reads "ok" while Rivet stops in empty floor. Here each solid rect is walked in from every side until a
// line across it is at least FILL drawn: that depth (m) is the empty floor the solid blocks on that side.
import { ALPHA, mismatch, r3, verdict } from './audit.mjs';

export const FILL = 0.4;

/** The row's solid rects in yard metres: `solid` ([x, y, w, h] from the box's NW corner) or the box itself. */
export function solidRects(c) {
  const x0 = c.at[0] - c.size_m[0] / 2;
  const y0 = c.at[1] - c.size_m[1] / 2;
  const list = c.solid ?? [[0, 0, c.size_m[0], c.size_m[1]]];
  return list.map(([x, y, w, h]) => ({ x0: x0 + x, y0: y0 + y, x1: x0 + x + w, y1: y0 + y + h }));
}

/** Alpha at yard point (m) of art stretched into `box` through `region` (px), 0 outside the art. */
function alphaAt(png, region, box, x, y) {
  const u = Math.floor(region.x + ((x - box.x0) / (box.x1 - box.x0)) * region.w);
  const v = Math.floor(region.y + ((y - box.y0) / (box.y1 - box.y0)) * region.h);
  if (u < 0 || v < 0 || u >= png.width || v >= png.height) return 0;
  return png.channels === 4 ? png.data[(v * png.width + u) * 4 + 3] : 255;
}

/** Drawn extent inside `rect`: the first line from each side whose drawn fraction reaches `fill`. */
export function drawnIn(png, region, box, rect, fill = FILL, step = 0.02) {
  const filled = (fixed, horizontal) => {
    let on = 0;
    let n = 0;
    const [a, b] = horizontal ? [rect.x0, rect.x1] : [rect.y0, rect.y1];
    for (let t = a + step / 2; t < b; t += step, n++) {
      const [x, y] = horizontal ? [t, fixed] : [fixed, t];
      if (alphaAt(png, region, box, x, y) >= ALPHA) on++;
    }
    return n && on / n >= fill;
  };
  const walk = (from, to, horizontal) => {
    const dir = Math.sign(to - from);
    for (let p = from + (dir * step) / 2; dir * (to - p) > 0; p += dir * step) if (filled(p, horizontal)) return p - (dir * step) / 2;
    return null;
  };
  const x0 = walk(rect.x0, rect.x1, false);
  if (x0 === null) return null;
  return { x0, x1: walk(rect.x1, rect.x0, false), y0: walk(rect.y0, rect.y1, true), y1: walk(rect.y1, rect.y0, true) };
}

/** Drawn share of `rect` (alpha >= ALPHA), sampled every `step` m. */
export function drawnShare(png, region, box, rect, step = 0.02) {
  let on = 0;
  let n = 0;
  for (let y = rect.y0 + step / 2; y < rect.y1; y += step) {
    for (let x = rect.x0 + step / 2; x < rect.x1; x += step, n++) if (alphaAt(png, region, box, x, y) >= ALPHA) on++;
  }
  return n ? r3(on / n) : 0;
}

/** One audit row per solid rect of cover row `c` (art already loaded as `png`, crop region in px). */
export function solidRows(c, png, region, box) {
  return solidRects(c).map((rect, i) => {
    const id = c.solid ? `${c.id}#${i}` : c.id;
    const row = { arena: 'yard', id, kind: 'cover_low', class: 'blocks movement + shots', art: c.art.split('/').pop(), footprint_m: [r3(rect.x1 - rect.x0), r3(rect.y1 - rect.y0)], solid_m: [r3(rect.x0), r3(rect.y0), r3(rect.x1), r3(rect.y1)], opaque_fraction: drawnShare(png, region, box, rect) };
    const d = drawnIn(png, region, box, rect);
    if (!d) return { ...row, verdict: 'invisible wall', worst_m: Math.max(...row.footprint_m), note: `no line ${FILL} drawn` };
    const mm = mismatch(rect, d);
    return { ...row, drawn_base_m: [r3(d.x1 - d.x0), r3(d.y1 - d.y0)], mismatch_m: mm, ...verdict(mm, ['west', 'east', 'north', 'south']), note: `fill ${FILL}: depth of empty floor inside the solid per side` };
  });
}
