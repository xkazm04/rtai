// Render a gtai.foes-tracks/1 recording as a blind behaviour test.
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { crc32, deflateSync } from 'node:zlib';

const WIDTH = 640, HEIGHT = 400, PPM = 32;
const HZ = 60, STEP = 6, TICKS = 240, FPS = HZ / STEP;
const GROUND = 0x2a, PROP = 0x5a;
const SUBJECT = [184, 192, 64], RING = [144, 144, 144], FLASH = [240, 160, 48];
const PARTNER = [150, 170, 200], PARTNER_M = 12;

function randomSource(seed) {
  return () => {
    seed = (seed + 0x6d2b79f5) | 0;
    let n = Math.imul(seed ^ (seed >>> 15), seed | 1);
    n ^= n + Math.imul(n ^ (n >>> 7), n | 61);
    return ((n ^ (n >>> 14)) >>> 0) / 0x100000000;
  };
}

function shuffle(items, random) {
  for (let i = items.length - 1; i > 0; --i) {
    const j = Math.floor(random() * (i + 1));
    [items[i], items[j]] = [items[j], items[i]];
  }
  return items;
}

// Last sample at or before tick. The last recorded step can be held until its end.
function sampleIndex(samples, tick) {
  let lo = 0, hi = samples.length;
  while (lo < hi) {
    const mid = Math.floor((lo + hi) / 2);
    if (samples[mid][0] <= tick) lo = mid + 1;
    else hi = mid;
  }
  return lo - 1;
}

export function positionAt(samples, tick, step = STEP) {
  const i = sampleIndex(samples, tick);
  if (i < 0) return null;
  const [start, x, y] = samples[i];
  const next = samples[i + 1];
  if (!next) return tick < start + step ? [x, y] : null;
  const f = (tick - start) / (next[0] - start);
  return [x + (next[1] - x) * f, y + (next[2] - y) * f];
}

function eligibleStarts(tracks, foe, ticks, nearM) {
  if (!foe.s.length || !tracks.rivet.length) return [];
  // Windows and lifetimes are half-open: dying at t0 + ticks is eligible.
  const end = Math.min(foe.death ?? Infinity, foe.s.at(-1)[0] + tracks.step,
    tracks.rivet.at(-1)[0] + tracks.step);
  const starts = [];
  for (const [t0, x, y] of foe.s) {
    if (t0 + ticks > end) break;
    if (t0 < foe.spawn) continue;
    const rivet = positionAt(tracks.rivet, t0, tracks.step);
    if (rivet && Math.hypot(x - rivet[0], y - rivet[1]) <= nearM) starts.push(t0);
  }
  return starts;
}

function chooseKind(pool, count, ticks) {
  const selected = [], uses = new Map();
  while (selected.length < count) {
    let best;
    for (const actor of pool) {
      if (!actor.starts.length) continue;
      const seedUses = uses.get(actor.tracks.seed) ?? 0;
      if (!best || actor.previous.length < best.previous.length ||
          (actor.previous.length === best.previous.length && seedUses < (uses.get(best.tracks.seed) ?? 0))) best = actor;
    }
    if (!best) break;
    // Prefer disjoint encounters when reusing a subject. Keep shorter recordings eligible.
    const fresh = best.starts.findLastIndex(t => best.previous.every(start => Math.abs(t - start) >= ticks));
    const [t0] = best.starts.splice(fresh, 1); // -1 falls back to the last shuffled start.
    selected.push({ tracks: best.tracks, foe: best.foe, t0 });
    best.previous.push(t0);
    uses.set(best.tracks.seed, (uses.get(best.tracks.seed) ?? 0) + 1);
  }
  return selected;
}

/** A recording may name its `subjects` (n35: the prologue tracks offer only the two prologue-only kinds;
 *  its cops stay grey rings). Without the field every foe kind is a subject, as before. */
export const isSubject = (tracks, kind) => !tracks.subjects || tracks.subjects.includes(kind);

/** Select distinct encounters, then deal one clip of each kind per shuffled round. */
export function pickWindows(recordings, { perKind = 2, ticks = TICKS, nearM = 14, seed = 1, kinds } = {}) {
  const random = randomSource(seed), pools = new Map();
  for (const tracks of recordings) {
    for (const foe of tracks.foes) {
      if ((kinds && !kinds.includes(foe.kind)) || !isSubject(tracks, foe.kind)) continue;
      const starts = eligibleStarts(tracks, foe, ticks, nearM);
      if (!starts.length) continue;
      if (!pools.has(foe.kind)) pools.set(foe.kind, []);
      pools.get(foe.kind).push({ tracks, foe, starts: shuffle(starts, random), previous: [] });
    }
  }
  const groups = [...pools.values()].map(pool => chooseKind(shuffle(pool, random), perKind, ticks));
  const chosen = [];
  for (let i = 0; i < perKind; i++) {
    const round = shuffle(groups.filter(group => i < group.length).map(group => group[i]), random);
    if (!round.length) break;
    if (round.length > 1 && round[0].foe.kind === chosen.at(-1)?.foe.kind) {
      [round[0], round[1]] = [round[1], round[0]];
    }
    chosen.push(...round);
  }
  return chosen;
}

// Rasterise at pixel centres. Clip bounds before walking pixels, including offscreen trails.
function paint(frame, bounds, colour, coverage) {
  const [left, top, right, bottom] = bounds;
  for (let y = Math.max(0, Math.ceil(top)); y <= Math.min(HEIGHT - 1, bottom); y++) {
    for (let x = Math.max(0, Math.ceil(left)); x <= Math.min(WIDTH - 1, right); x++) {
      const alpha = coverage(x, y);
      if (!alpha) continue;
      const i = (y * WIDTH + x) * 3;
      for (let c = 0; c < 3; c++) frame[i + c] = Math.round(frame[i + c] * (1 - alpha) + colour[c] * alpha);
    }
  }
}

function circle(frame, [x, y], radius, colour, inner = 0) {
  paint(frame, [x - radius, y - radius, x + radius, y + radius], colour, (px, py) => {
    const d2 = (px - x) ** 2 + (py - y) ** 2;
    return Number(d2 <= radius ** 2 && d2 >= inner ** 2);
  });
}

function trailSegment(frame, a, b, age, colour = SUBJECT, span = HZ) {
  const dx = b[0] - a[0], dy = b[1] - a[1], length2 = dx * dx + dy * dy;
  if (!length2) return;
  const bounds = [Math.min(a[0], b[0]) - 2, Math.min(a[1], b[1]) - 2,
    Math.max(a[0], b[0]) + 2, Math.max(a[1], b[1]) + 2];
  paint(frame, bounds, colour, (x, y) => {
    const f = Math.max(0, Math.min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / length2));
    if ((x - a[0] - f * dx) ** 2 + (y - a[1] - f * dy) ** 2 > 4) return 0;
    return 1 - 0.7 * (age - f * STEP) / span;
  });
}

function background(props, project) {
  const frame = Buffer.alloc(WIDTH * HEIGHT * 3, GROUND);
  for (const [cx, cy, w, h] of props) {
    const [left, top] = project([cx - w / 2, cy - h / 2]).map(Math.ceil);
    const [right, bottom] = project([cx + w / 2, cy + h / 2]).map(Math.ceil);
    const start = Math.max(0, left), stop = Math.min(WIDTH, right);
    if (start >= stop) continue;
    for (let y = Math.max(0, top); y < Math.min(bottom, HEIGHT); y++) {
      frame.fill(PROP, (y * WIDTH + start) * 3, (y * WIDTH + stop) * 3);
    }
  }
  return frame;
}

/**
 * A window of up to `ticks` containing the original 4 s one [t0, t0 + TICKS), centred on it where the data allows.
 * It slides to stay inside the subject's life and both tracks, and is cut short only when they are shorter than that.
 */
export function widenWindow(tracks, foe, t0, ticks) {
  if (ticks <= TICKS) return { start: t0, ticks: TICKS };
  const first = Math.max(foe.spawn, foe.s[0][0], tracks.rivet[0][0]);
  const end = Math.min(foe.death ?? Infinity, foe.s.at(-1)[0] + tracks.step, tracks.rivet.at(-1)[0] + tracks.step);
  const length = Math.min(ticks, Math.floor((end - first) / STEP) * STEP);
  const start = Math.max(first, Math.min(t0 - (ticks - TICKS) / 2, end - length));
  return { start, ticks: length };
}

/** A same-kind enemy alive and within PARTNER_M metres of the subject at this tick. */
export function isPartner(foe, other, subject, otherPos, tick) {
  return other.kind === foe.kind && tick >= other.spawn && tick < (other.death ?? Infinity) &&
    Math.hypot(otherPos[0] - subject[0], otherPos[1] - subject[1]) <= PARTNER_M;
}

function partnerTrail(frame, other, tick, project, span) {
  let last = null;
  for (let t = tick - Math.min(span, 2 * HZ); t <= tick; t += STEP) {
    const pos = t >= other.spawn && positionAt(other.s, t);
    if (!pos) continue;
    const point = project(pos);
    if (last) trailSegment(frame, last, point, tick - t + STEP, PARTNER, Math.min(span, 2 * HZ));
    last = point;
  }
}

/** One independent, tightly packed RGB24 buffer per step. +y on the street maps to +y on screen. */
export function renderWindow(tracks, foe, t0, { ticks = TICKS, partners = false, trail = 1, marks = false } = {}) {
  const span = Math.round(trail * HZ);
  const steps = [];
  let cx = 0, cy = 0;
  for (let tick = t0; tick < t0 + ticks; tick += STEP) {
    const subject = positionAt(foe.s, tick), rivet = positionAt(tracks.rivet, tick);
    if (!subject || !rivet) throw new Error(`recording does not cover tick ${tick}`);
    steps.push({ tick, subject, rivet });
    cx += (subject[0] + rivet[0]) / 2;
    cy += (subject[1] + rivet[1]) / 2;
  }
  cx /= steps.length;
  cy /= steps.length;
  const project = ([x, y]) => [WIDTH / 2 + (x - cx) * PPM, HEIGHT / 2 + (y - cy) * PPM];
  const ground = background(tracks.props, project);
  return steps.map(({ tick, subject, rivet }) => {
    const frame = Buffer.from(ground);
    let last = null;
    for (let t = tick - span; t <= tick; t += STEP) {
      const pos = t >= foe.spawn && positionAt(foe.s, t);
      if (!pos) continue;
      const point = project(pos);
      if (last) trailSegment(frame, last, point, tick - t + STEP, SUBJECT, span);
      // A bright tick every half second along the trail: their spacing is the speed (a charge is
      // wide apart, a plant is a pile).
      if (marks && (tick - t) % (HZ / 2) === 0) circle(frame, point, 3.5, [255, 255, 255]);
      last = point;
    }
    for (const other of tracks.foes) {
      if (other.uid === foe.uid || tick < other.spawn || tick >= (other.death ?? Infinity)) continue;
      const pos = positionAt(other.s, tick);
      if (!pos) continue;
      if (partners && isPartner(foe, other, subject, pos, tick)) {
        if (marks) partnerTrail(frame, other, tick, project, span);
        circle(frame, project(pos), 0.3 * PPM, PARTNER);
      }
      else circle(frame, project(pos), 0.35 * PPM, RING, 0.35 * PPM - 2);
    }
    circle(frame, project(rivet), 0.6 * PPM, [24, 24, 24]);
    circle(frame, project(rivet), 0.6 * PPM - 1, [255, 255, 255]);
    const point = project(subject);
    circle(frame, point, 0.45 * PPM, SUBJECT);
    if (foe.s[sampleIndex(foe.s, tick)][4] === 1) {
      const angle = Math.atan2(rivet[1] - subject[1], rivet[0] - subject[0]);
      circle(frame, [point[0] + 0.6 * PPM * Math.cos(angle), point[1] + 0.6 * PPM * Math.sin(angle)],
        0.25 * PPM, FLASH);
    }
    return frame;
  });
}

function chunk(type, data) {
  const result = Buffer.alloc(12 + data.length);
  result.writeUInt32BE(data.length);
  result.write(type, 4, 4, 'ascii');
  data.copy(result, 8);
  result.writeUInt32BE(crc32(result.subarray(4, -4)), result.length - 4);
  return result;
}

export function encodePng(width, height, rgb) {
  const stride = width * 3;
  if (rgb.length !== height * stride) throw new Error('RGB buffer does not match PNG dimensions');
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 2; // 8-bit truecolour, no interlace. Each scanline starts with filter 0.
  const raw = Buffer.alloc(height * (stride + 1));
  for (let y = 0; y < height; y++) rgb.copy(raw, y * (stride + 1) + 1, y * stride, (y + 1) * stride);
  return Buffer.concat([Buffer.from('89504e470d0a1a0a', 'hex'), chunk('IHDR', header),
    chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}

export function contactSheet(frames) {
  // 8 panels in 2 rows for a 4 s clip; 16 in a 4x4 grid once the clip is 8 s or longer (still 0.5 s apart).
  const w = WIDTH / 2, h = HEIGHT / 2, gap = 4, panels = frames.length >= FPS * 8 ? 16 : 8;
  const width = w * 4 + gap * 3, height = h * (panels / 4) + gap * (panels / 4 - 1);
  const sheet = Buffer.alloc(width * height * 3);
  for (let panel = 0; panel < panels; panel++) {
    const src = frames[Math.floor(panel * frames.length / panels)];
    const left = panel % 4 * (w + gap), top = Math.floor(panel / 4) * (h + gap);
    for (let y = 0; y < h; y++) {
      for (let x = 0; x < w; x++) {
        const from = (2 * y * WIDTH + 2 * x) * 3, to = ((top + y) * width + left + x) * 3;
        sheet[to] = src[from];
        sheet[to + 1] = src[from + 1];
        sheet[to + 2] = src[from + 2];
      }
    }
  }
  return encodePng(width, height, sheet);
}

export function scoreAnswers(key, answers) {
  const guesses = new Map(answers.map(({ clip, kind }) => [clip, kind]));
  if (guesses.size !== answers.length) throw new Error('duplicate clip in answers');
  const byKind = {}, overall = { named: 0, total: 0 };
  for (const { clip, kind } of key) {
    const count = byKind[kind] ??= { named: 0, total: 0 };
    const named = Number(guesses.get(clip) === kind);
    count.named += named;
    count.total++;
    overall.named += named;
    overall.total++;
  }
  return { byKind, overall };
}

const readJson = file => JSON.parse(readFileSync(file, 'utf8').replace(/^\uFEFF/, ''));

function readTracks(path) {
  const files = statSync(path).isDirectory() ? readdirSync(path, { withFileTypes: true })
    .filter(f => f.isFile() && f.name.endsWith('.json')).map(f => join(path, f.name)).sort() : [path];
  if (!files.length) throw new Error(`no JSON tracks in ${path}`);
  return files.map(file => {
    const tracks = readJson(file);
    if (tracks.schema !== 'gtai.foes-tracks/1' || tracks.tick_hz !== HZ || tracks.step !== STEP) {
      throw new Error(`${file}: expected gtai.foes-tracks/1 at 60 Hz, step 6`);
    }
    return tracks;
  });
}

function findFfmpeg() {
  for (const file of ['C:/ffmpeg/bin/ffmpeg.exe', 'C:/ffmpeg/bin/ffmpeg']) if (existsSync(file)) return file;
  return spawnSync('ffmpeg', ['-version'], { windowsHide: true }).status === 0 ? 'ffmpeg' : null;
}

function writeClips(windows, out, kinds, { ticks = TICKS, partners = false, trail = 1, marks = false } = {}) {
  mkdirSync(out, { recursive: true });
  const key = [], lines = ['# Enemy blind test', '', `Candidate kinds: ${kinds.join(', ')}`, ''];
  const ffmpeg = findFfmpeg();
  if (!ffmpeg) console.error('ffmpeg missing; writing PNG sheets only.');
  for (const [i, { tracks, foe, t0 }] of windows.entries()) {
    const clip = `clip_${String(i + 1).padStart(2, '0')}`;
    const { start, ticks: length } = widenWindow(tracks, foe, t0, ticks);
    const frames = renderWindow(tracks, foe, start, { ticks: length, partners, trail, marks });
    const links = [`[contact sheet](${clip}.png)`];
    if (ffmpeg) {
      const result = spawnSync(ffmpeg, ['-hide_banner', '-loglevel', 'error', '-y', '-f', 'rawvideo',
        '-pix_fmt', 'rgb24', '-s', `${WIDTH}x${HEIGHT}`, '-r', String(FPS), '-i', '-',
        '-pix_fmt', 'yuv420p', join(out, `${clip}.mp4`)], { input: Buffer.concat(frames), windowsHide: true });
      if (result.status !== 0) throw new Error(`ffmpeg ${clip}: ${result.error ?? result.stderr}`);
      links.unshift(`[video](${clip}.mp4)`);
    }
    writeFileSync(join(out, `${clip}.png`), contactSheet(frames));
    lines.push(`- ${clip} · ${links.join(' · ')} · Answer: __________`);
    key.push({ clip, kind: foe.kind, seed: tracks.seed, uid: foe.uid, t0, ...(start === t0 ? {} : { start }) });
  }
  writeFileSync(join(out, 'key.json'), JSON.stringify(key, null, 2) + '\n');
  writeFileSync(join(out, 'judge_sheet.md'), lines.join('\n') + '\n');
  console.log(`Wrote ${key.length} clip${key.length === 1 ? '' : 's'} in ${out}`);
}

function main() {
  const options = Object.fromEntries(['tracks', 'out', 'per-kind', 'seed', 'kinds', 'score', 'key', 'seconds', 'shuffle-seed', 'trail']
    .map(name => [name, { type: 'string' }]));
  const { values } = parseArgs({ options: { ...options, partners: { type: 'boolean' }, marks: { type: 'boolean' } } });
  if (values.score || values.key) {
    if (!values.score || !values.key) throw new Error('supply both --score=<answers.json> and --key=<key.json>');
    const { byKind, overall } = scoreAnswers(readJson(values.key), readJson(values.score));
    for (const [kind, { named, total }] of Object.entries(byKind)) console.log(`${kind}: ${named}/${total}`);
    console.log(`overall: ${overall.named}/${overall.total}`);
    return;
  }
  if (!values.tracks || !values.out) throw new Error('supply --tracks=<file or directory> and --out=<directory>');
  const perKind = Number(values['per-kind'] ?? 2), seed = Number(values.seed ?? 1);
  if (!Number.isSafeInteger(perKind) || perKind < 0 || !Number.isSafeInteger(seed)) {
    throw new Error('--per-kind must be a nonnegative integer and --seed must be an integer');
  }
  const tracks = readTracks(values.tracks);
  const kinds = [...new Set(tracks.flatMap(track => track.foes.map(foe => foe.kind)
    .filter(kind => isSubject(track, kind))))].sort();
  // Picks always use the 4 s eligibility, so a longer --seconds clip keeps the original subjects.
  const seconds = Number(values.seconds ?? 4), shuffleSeed = values['shuffle-seed'];
  if (!(seconds >= 4) || seconds * HZ % STEP) throw new Error('--seconds must be a number of at least 4');
  const windows = pickWindows(tracks, { perKind, seed, kinds: values.kinds?.split(',') });
  if (shuffleSeed !== undefined) shuffle(windows, randomSource(Number(shuffleSeed)));
  const trail = Number(values.trail ?? 1);
  if (!(trail >= 1 && trail <= 8)) throw new Error('--trail must be 1 to 8 seconds');
  writeClips(windows, values.out, kinds,
    { ticks: seconds * HZ, partners: values.partners ?? false, trail, marks: values.marks ?? false });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try { main(); } catch (error) { console.error(error.message); process.exitCode = 1; }
}
