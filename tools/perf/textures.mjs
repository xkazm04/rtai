#!/usr/bin/env node
// Texture inventory (PF-10): what every `*.png.import` under project/ would take on the GPU if resident,
// per folder and format, the largest files, and the imported `.ctex` bytes on disk. The lint check
// `textures` (tools/lint/textures.mjs) reads the same records.
//   node tools/perf/textures.mjs [--top=30] [--depth=3] [--json]
// GPU bytes are an estimate from the import params and the PNG header: lossless/lossy/VRAM-uncompressed
// = 4 B/px (RGBA8), VRAM-compressed (BC7, DXT5) and Basis = 1 B/px on 4-px blocks, x4/3 with mipmaps,
// after `process/size_limit`. Disk bytes are the files `dest_files` names under project/.godot (0 when
// this tree has not imported them).
import { execFileSync } from 'node:child_process';
import { closeSync, existsSync, openSync, readdirSync, readFileSync, readSync, statSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
export const MB = 1024 * 1024;
const MODES = { 0: 'lossless', 1: 'lossy', 2: 'vram', 3: 'vram-raw', 4: 'basis' };

/** Width and height from a PNG's IHDR (null when the bytes are not a PNG). */
export function pngSize(head) {
  if (!head || head.length < 24 || head.readUInt32BE(0) !== 0x89504e47) return null;
  return { w: head.readUInt32BE(16), h: head.readUInt32BE(20) };
}

function readHead(file) {
  try {
    const fd = openSync(file, 'r');
    const buf = Buffer.alloc(24);
    readSync(fd, buf, 0, 24, 0);
    closeSync(fd);
    return buf;
  } catch { return null; }
}

/** The `[params]` and `[deps]` keys of an import file that this inventory and the lint read. */
export function parseImport(text) {
  const get = (k) => (text.match(new RegExp(`^${k.replace(/\//g, '\\/')}=(.*)$`, 'm')) || [])[1];
  const num = (k, d) => (get(k) === undefined ? d : Number(get(k)));
  const dest = get('dest_files');
  return {
    texture: /^importer="texture"/m.test(text),
    mode: num('compress/mode', 0),
    hq: get('compress/high_quality') === 'true',
    mips: get('mipmaps/generate') === 'true',
    sizeLimit: num('process/size_limit', 0),
    compressTo: num('detect_3d/compress_to', 0),
    fixAlpha: get('process/fix_alpha_border') !== 'false',
    dest: dest ? [...dest.matchAll(/"res:\/\/([^"]+)"/g)].map((m) => m[1]) : [],
  };
}

/** The format name a record is shown under: lossless, lossy, bc7, dxt, vram-raw, basis. */
export const formatOf = (p) => (p.mode === 2 ? (p.hq ? 'bc7' : 'dxt') : MODES[p.mode] ?? `mode${p.mode}`);

/** Estimated GPU bytes of one texture as imported. */
export function gpuBytes(p, size) {
  if (!size) return 0;
  let { w, h } = size;
  if (p.sizeLimit > 0 && Math.max(w, h) > p.sizeLimit) {
    const k = p.sizeLimit / Math.max(w, h);
    w = Math.max(1, Math.round(w * k));
    h = Math.max(1, Math.round(h * k));
  }
  const block = p.mode === 2 || p.mode === 4;
  const px = block ? Math.ceil(w / 4) * 4 * Math.ceil(h / 4) * 4 : w * h;
  const base = px * (block ? 1 : 4);
  return Math.round(p.mips ? (base * 4) / 3 : base);
}

/** Every `*.png.import` under project/ (repo-relative, forward slashes): the tracked files, or, where
 *  `root` is no git checkout (the pre-commit lint's snapshot copy), a walk that skips dot folders. */
export function trackedImports(root = ROOT) {
  try {
    const out = execFileSync('git', ['-C', root, 'ls-files', '-z', '--', 'project/*.png.import'],
      { encoding: 'utf8', maxBuffer: 64 * MB, stdio: ['ignore', 'pipe', 'ignore'] });
    return out.split('\0').filter(Boolean);
  } catch {
    return existsSync(join(root, 'project')) ? walkImports(join(root, 'project')).map((f) => `project/${f}`) : [];
  }
}

/** `*.png.import` files under `dir`, relative to it, sorted. */
export function walkImports(dir, rel = '') {
  const out = [];
  for (const e of readdirSync(join(dir, rel), { withFileTypes: true })) {
    const r = rel ? `${rel}/${e.name}` : e.name;
    if (e.isDirectory()) {
      if (!e.name.startsWith('.')) out.push(...walkImports(dir, r));
    } else if (e.name.endsWith('.png.import')) out.push(r);
  }
  return out.sort();
}

/** One record per import: path (project-relative, the .png), params, size, gpu bytes, disk bytes. */
export function inventory(root = ROOT, files = trackedImports(root)) {
  const proj = join(root, 'project');
  return files.map((f) => {
    const rel = f.replace(/^project\//, '').replace(/\.import$/, '');
    const p = parseImport(readFileSync(join(root, f), 'utf8'));
    const size = pngSize(readHead(join(proj, rel)));
    const disk = p.dest.reduce((s, d) => s + (existsSync(join(proj, d)) ? statSync(join(proj, d)).size : 0), 0);
    return { path: rel, ...p, format: formatOf(p), size, gpu: gpuBytes(p, size), disk };
  });
}

/** Sums by the first `depth` path parts and format. */
export function byFolder(records, depth = 3) {
  const rows = new Map();
  for (const r of records) {
    const key = `${r.path.split('/').slice(0, depth).join('/')}\t${r.format}`;
    const row = rows.get(key) ?? { folder: key.split('\t')[0], format: r.format, files: 0, gpu: 0, disk: 0 };
    row.files += 1;
    row.gpu += r.gpu;
    row.disk += r.disk;
    rows.set(key, row);
  }
  return [...rows.values()].sort((a, b) => b.gpu - a.gpu);
}

export function summary(records) {
  const fmt = {};
  for (const r of records) {
    const f = (fmt[r.format] ??= { files: 0, gpu: 0, disk: 0 });
    f.files += 1;
    f.gpu += r.gpu;
    f.disk += r.disk;
  }
  return { files: records.length, gpu: records.reduce((s, r) => s + r.gpu, 0), disk: records.reduce((s, r) => s + r.disk, 0), formats: fmt };
}

const mb = (b) => (b / MB).toFixed(1);

function main(argv) {
  const opt = (k, d) => Number((argv.find((a) => a.startsWith(`--${k}=`)) || '').split('=')[1] || d);
  const recs = inventory();
  const sum = summary(recs);
  const top = [...recs].sort((a, b) => b.gpu - a.gpu).slice(0, opt('top', 30));
  if (argv.includes('--json')) {
    console.log(JSON.stringify({ schema: 'gtai.texture-inventory/1', ...sum, folders: byFolder(recs, opt('depth', 3)), top }, null, 1));
    return;
  }
  console.log(`textures: ${sum.files} imports, ${mb(sum.gpu)} MB GPU if all resident, ${mb(sum.disk)} MB .ctex on disk`);
  for (const [f, v] of Object.entries(sum.formats)) console.log(`  ${f.padEnd(9)} ${String(v.files).padStart(5)} files  ${mb(v.gpu).padStart(8)} MB GPU  ${mb(v.disk).padStart(7)} MB disk`);
  console.log('by folder (GPU MB if resident):');
  for (const r of byFolder(recs, opt('depth', 3))) console.log(`  ${mb(r.gpu).padStart(8)}  ${String(r.files).padStart(4)}  ${r.format.padEnd(9)} ${r.folder}`);
  console.log(`largest ${top.length}:`);
  for (const r of top) console.log(`  ${mb(r.gpu).padStart(6)} MB  ${r.size ? `${r.size.w}x${r.size.h}` : '?'}  ${r.format}${r.mips ? '+mips' : ''}  ${r.path}`);
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main(process.argv.slice(2));
