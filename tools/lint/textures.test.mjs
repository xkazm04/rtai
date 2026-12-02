import assert from 'node:assert/strict';
import { test } from 'node:test';
import { gpuBytes, parseImport, pngSize, formatOf, MB } from '../perf/textures.mjs';
import { check, judge, pruned, violations } from './textures.mjs';

const POLICY = {
  bc7_dirs: ['features/characters/art'],
  lossless_dirs: ['features/hud/art'],
  no_mips_dirs: ['features/hud/art'],
  max_side: 4096,
  max_gpu_mb: 32,
  exceptions: [{ path: 'features/city/art/sheet.png', rules: ['ast05-side'], decision: 'docs/decisions.md test' }],
};

const IMPORT = (mode, hq = false, mips = false, compressTo = 0) => `[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

dest_files=["res://.godot/imported/x.ctex"]

[params]

compress/mode=${mode}
compress/high_quality=${hq}
mipmaps/generate=${mips}
process/size_limit=0
detect_3d/compress_to=${compressTo}
`;

function png(w, h) {
  const b = Buffer.alloc(24);
  b.writeUInt32BE(0x89504e47, 0);
  b.writeUInt32BE(w, 16);
  b.writeUInt32BE(h, 20);
  return b;
}

const rec = (path, text, w = 64, h = 64) => {
  const p = parseImport(text);
  const size = pngSize(png(w, h));
  return { path, ...p, format: formatOf(p), size, gpu: gpuBytes(p, size), disk: 0 };
};

test('png header and gpu estimate', () => {
  assert.deepEqual(pngSize(png(3690, 2410)), { w: 3690, h: 2410 });
  assert.equal(pngSize(Buffer.from('not a png at all, really')), null);
  assert.equal(gpuBytes(parseImport(IMPORT(0)), { w: 100, h: 100 }), 40000);
  assert.equal(gpuBytes(parseImport(IMPORT(2, true)), { w: 98, h: 98 }), 100 * 100);
  assert.equal(gpuBytes(parseImport(IMPORT(0, false, true)), { w: 30, h: 30 }), 4800);
});

test('a lossless import under a BC7 folder fails, naming the file and the rule', () => {
  const r = rec('features/characters/art/cop/new.png', IMPORT(0));
  const { issues } = judge([r], POLICY, { files: {} });
  assert.equal(issues.length, 1);
  assert.match(issues[0], /^features\/characters\/art\/cop\/new\.png: bc7 /);
  assert.deepEqual(violations(rec('features/characters/art/a.png', IMPORT(2, true)), POLICY), []);
});

test('a 5000 px import fails AST-05 side and size', () => {
  const r = rec('features/combat/big.png', IMPORT(0), 5000, 2000);
  assert.deepEqual(violations(r, POLICY), ['ast05-side', 'ast05-mb']);
  assert.equal(judge([r], POLICY, { files: {} }).issues.length, 2);
});

test('HUD stays lossless without mips; compress_to must be 0', () => {
  assert.deepEqual(violations(rec('features/hud/art/bar.png', IMPORT(2, true, true)), POLICY), ['lossless', 'no-mips']);
  assert.deepEqual(violations(rec('features/quest/a.png', IMPORT(0, false, false, 1)), POLICY), ['compress-to']);
});

test('an exception exempts only its rules', () => {
  const r = rec('features/city/art/sheet.png', IMPORT(0), 4500, 1000);
  assert.deepEqual(judge([r], POLICY, { files: {} }).issues, []);
  const big = rec('features/city/art/sheet.png', IMPORT(0), 4500, 3000);
  assert.equal(judge([big], POLICY, { files: {} }).issues.length, 1);
  assert.ok(big.gpu > 32 * MB);
});

test('the baseline holds old violations, fails new ones, and only shrinks', () => {
  const old = rec('features/characters/art/old.png', IMPORT(0));
  const fixed = rec('features/characters/art/fixed.png', IMPORT(2, true));
  const base = { files: { 'features/characters/art/old.png': ['bc7'], 'features/characters/art/fixed.png': ['bc7'] } };
  const j = judge([old, fixed], POLICY, base);
  assert.deepEqual(j.issues, []);
  assert.ok(j.warnings.some((w) => w.startsWith('tighten: features/characters/art/fixed.png')));
  assert.deepEqual(pruned(base, j.found).files, { 'features/characters/art/old.png': ['bc7'] });
  const worse = rec('features/characters/art/old.png', IMPORT(0), 5000, 100);
  assert.deepEqual(judge([worse], POLICY, base).issues.map((i) => i.split(': ')[1].split(' ')[0]), ['ast05-side']);
});

test('the check passes on this tree with its baseline', () => {
  const c = check();
  assert.equal(c.name, 'textures');
  assert.deepEqual(c.issues, []);
});

test('outside a git checkout (the pre-commit snapshot) the imports come from a walk', async () => {
  const { trackedImports, walkImports, ROOT } = await import('../perf/textures.mjs');
  const viaGit = trackedImports(ROOT).length;
  const viaWalk = walkImports(`${ROOT}/project`).length;
  assert.ok(viaWalk >= viaGit && viaGit > 1000);
});
