// n32 melee 01a: the pure parts of round_clips.mjs (plan, crops, pixel and audio measures).

export const SHOOTERS = ['cop', 'swat', 'gunner'];
export const TPS = 60;
/** The blind mix: at least 3 cop and 3 swat, the rest gunner. */
export const BLIND_MIX = { cop: 3, swat: 3, gunner: 4 };
/** Crop (px from the screen centre, where the rounds fly; Rivet's sprite is up-left of it) that holds rounds
 *  mid-path and neither body, per px/m. Tuned on the movie's real size (1280x800 on this machine, not the 1920x1080
 *  asked for: the window is clamped), so `cropFilter` takes the avi's own width and height. */
export const CROPS = {
  64: { x0: 90, x1: 560, y: 80 },
  32: { x0: 45, x1: 280, y: 40 },
};

/** The wider box the drawn round is measured in (lossless stills, no clip to keep the shooter out of). */
export const LOOK_BOX = {
  64: { x0: 110, x1: 700, y: 230 },
  32: { x0: 55, x1: 350, y: 120 },
};

export function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** `round_probe shot tick=N size=S weapon=W` lines of a log -> [{tick, size, weapon}]. */
export function parseShots(out) {
  return [...out.matchAll(/round_probe: shot tick=(\d+) size=(\S+) weapon=(\S+)/g)]
    .map((m) => ({ tick: Number(m[1]), size: m[2], weapon: m[3] }));
}

/** First-round ticks of each burst (rounds closer than `gap` ticks belong to one burst). */
export function burstStarts(shots, gap = 40) {
  const out = [];
  let last = -Infinity;
  for (const s of shots) {
    if (s.tick - last > gap) out.push(s.tick);
    last = s.tick;
  }
  return out;
}

/** NN (zero padded) -> {shooter, burst}: the mix shuffled with a fixed seed; the k-th clip of a
 *  shooter takes that shooter's k-th burst. */
export function blindPlan(seed, mix = BLIND_MIX) {
  const list = Object.entries(mix).flatMap(([s, n]) => Array(n).fill(s));
  const rnd = mulberry32(seed);
  for (let i = list.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    [list[i], list[j]] = [list[j], list[i]];
  }
  const seen = {};
  return list.map((shooter, i) => {
    const burst = (seen[shooter] = (seen[shooter] ?? -1) + 1);
    return { nn: String(i + 1).padStart(2, '0'), shooter, burst };
  });
}

/** The clip's start second: `lead` s before the burst's first round. */
export const clipStart = (tick, lead = 0.3) => Math.max(0, tick / TPS - lead);

/** ffmpeg crop for a 1920x1080 frame, Rivet at the centre. */
export function cropFilter(ppm, w = 1920, h = 1080) {
  const c = CROPS[ppm];
  return `crop=${c.x1 - c.x0}:${2 * c.y}:${w / 2 + c.x0}:${h / 2 - c.y}`;
}

const neighbours = (p, w) => [p - 1, p + 1, p - w, p + w];

/** Connected components (4-neighbour) of the pixels where `mask` is 1: [[idx...]]. */
export function components(mask, w, h) {
  const seen = new Uint8Array(w * h);
  const out = [];
  for (let s = 0; s < w * h; s++) {
    if (!mask[s] || seen[s]) continue;
    const px = [s];
    seen[s] = 1;
    for (let k = 0; k < px.length; k++) {
      const p = px[k];
      const x = p % w;
      for (const q of [x > 0 ? p - 1 : -1, x < w - 1 ? p + 1 : -1, p - w, p + w]) {
        if (q >= 0 && q < w * h && mask[q] && !seen[q]) { seen[q] = 1; px.push(q); }
      }
    }
    out.push(px);
  }
  return out;
}

/** Length and width (px) of a pixel set along its principal axis, and the colour at its core (the deepest
 *  pixels) and at its rim (the outermost layer). `rgb` is the frame, 3 bytes a pixel. */
export function measureBlob(px, w, rgb) {
  const set = new Set(px);
  const n = px.length;
  const xs = px.map((p) => p % w);
  const ys = px.map((p) => Math.floor(p / w));
  const mx = xs.reduce((a, b) => a + b, 0) / n;
  const my = ys.reduce((a, b) => a + b, 0) / n;
  let sxx = 0, syy = 0, sxy = 0;
  for (let i = 0; i < n; i++) {
    sxx += (xs[i] - mx) ** 2; syy += (ys[i] - my) ** 2; sxy += (xs[i] - mx) * (ys[i] - my);
  }
  const ang = 0.5 * Math.atan2(2 * sxy, sxx - syy);
  const [ux, uy] = [Math.cos(ang), Math.sin(ang)];
  let [a0, a1, b0, b1] = [Infinity, -Infinity, Infinity, -Infinity];
  for (let i = 0; i < n; i++) {
    const a = (xs[i] - mx) * ux + (ys[i] - my) * uy;
    const b = -(xs[i] - mx) * uy + (ys[i] - my) * ux;
    a0 = Math.min(a0, a); a1 = Math.max(a1, a); b0 = Math.min(b0, b); b1 = Math.max(b1, b);
  }
  const depth = new Map();
  let layer = px.filter((p) => !neighbours(p, w).every((q) => set.has(q)));
  let d = 1;
  for (const p of layer) depth.set(p, d);
  while (layer.length) {
    d++;
    layer = px.filter((p) => !depth.has(p) && neighbours(p, w).some((q) => depth.get(q) === d - 1));
    for (const p of layer) depth.set(p, d);
  }
  const mean = (list) => [0, 1, 2].map((c) => Math.round(list.reduce((a, p) => a + rgb[p * 3 + c], 0) / list.length));
  const deepest = Math.max(...depth.values());
  return {
    size: n, length_px: Math.round(a1 - a0 + 1), width_px: Math.round(b1 - b0 + 1),
    core: mean(px.filter((p) => depth.get(p) === deepest)), rim: mean(px.filter((p) => depth.get(p) === 1)),
  };
}

/** The round blobs of `cur` against `ref` (both rgb, w x h) inside the crop box (px from the centre): the
 *  pixels that changed and glow (bright or saturated; ground marks that moved are dark and grey), in
 *  4-connected blobs of at least `minPx` pixels. */
export function roundBlobs(ref, cur, w, h, box, thresh = 28, minPx = 60) {
  const mask = new Uint8Array(w * h);
  const [cx, cy] = [w / 2, h / 2];
  for (let y = cy - box.y; y < cy + box.y; y++) {
    for (let x = cx + box.x0; x < cx + box.x1; x++) {
      const i = y * w + x;
      const px = [cur[i * 3], cur[i * 3 + 1], cur[i * 3 + 2]];
      const changed = Math.max(...px.map((v, c) => Math.abs(v - ref[i * 3 + c]))) > thresh;
      const lum = 0.3 * px[0] + 0.59 * px[1] + 0.11 * px[2];
      if (changed && (lum > 165 || Math.max(...px) - Math.min(...px) > 70)) mask[i] = 1;
    }
  }
  return components(mask, w, h).filter((p) => p.length >= minPx).map((p) => measureBlob(p, w, cur));
}

export const median = (v) => [...v].sort((a, b) => a - b)[Math.floor(v.length / 2)];

/** Many blobs -> one row: medians of length, width and each colour channel. */
export function summarise(blobs) {
  if (!blobs.length) return { blobs: 0 };
  const ch = (key, c) => median(blobs.map((b) => b[key][c]));
  return {
    blobs: blobs.length, length_px: median(blobs.map((b) => b.length_px)), width_px: median(blobs.map((b) => b.width_px)),
    core_rgb: [0, 1, 2].map((c) => ch('core', c)), rim_rgb: [0, 1, 2].map((c) => ch('rim', c)),
  };
}

/** Radix-2 FFT magnitude spectrum (first half) of a real signal whose length is a power of two. */
export function spectrum(sig) {
  const n = sig.length;
  const re = Float64Array.from(sig), im = new Float64Array(n);
  for (let i = 1, j = 0; i < n; i++) {
    let bit = n >> 1;
    for (; j & bit; bit >>= 1) j ^= bit;
    j ^= bit;
    if (i < j) [re[i], re[j]] = [re[j], re[i]];
  }
  for (let len = 2; len <= n; len <<= 1) {
    const ang = (-2 * Math.PI) / len;
    for (let i = 0; i < n; i += len) {
      for (let k = 0; k < len / 2; k++) {
        const [wr, wi] = [Math.cos(ang * k), Math.sin(ang * k)];
        const [a, b] = [i + k, i + k + len / 2];
        const tr = re[b] * wr - im[b] * wi, ti = re[b] * wi + im[b] * wr;
        re[b] = re[a] - tr; im[b] = im[a] - ti; re[a] += tr; im[a] += ti;
      }
    }
  }
  return Array.from({ length: n / 2 }, (_, i) => Math.hypot(re[i], im[i]));
}

function centroid(seg, rate) {
  let n = 1;
  while (n * 2 <= Math.min(seg.length, 8192)) n *= 2;
  if (n < 64) return 0;
  const win = Array.from({ length: n }, (_, i) => seg[i] * (0.5 - 0.5 * Math.cos((2 * Math.PI * i) / (n - 1))));
  const mag = spectrum(win);
  let [num, den] = [0, 0];
  mag.forEach((m, i) => { num += ((i * rate) / n) * m; den += m; });
  return den ? Math.round(num / den) : 0;
}

/** Sound events of a mono float signal: a run of 5 ms windows above `floorDb` dBFS RMS, runs closer than
 *  `gapMs` merged. -> [{onset_s, duration_ms, peak_db, centroid_hz}]. */
export function audioEvents(sig, rate, floorDb = -30, gapMs = 40) {
  const win = Math.round(rate * 0.005);
  const loud = [];
  for (let i = 0; i + win <= sig.length; i += win) {
    let s = 0;
    for (let k = i; k < i + win; k++) s += sig[k] * sig[k];
    loud.push(20 * Math.log10(Math.sqrt(s / win) + 1e-12) > floorDb);
  }
  const runs = [];
  loud.forEach((on, i) => {
    if (!on) return;
    const last = runs[runs.length - 1];
    if (last && (i - last[1]) * 5 <= gapMs) last[1] = i + 1; else runs.push([i, i + 1]);
  });
  return runs.map(([a, b]) => {
    const seg = sig.slice(a * win, b * win);
    const peak = seg.reduce((m, v) => Math.max(m, Math.abs(v)), 0);
    return {
      onset_s: +((a * win) / rate).toFixed(3), duration_ms: (b - a) * 5, peak_db: +(20 * Math.log10(peak + 1e-12)).toFixed(1),
      centroid_hz: centroid(seg, rate),
    };
  });
}
