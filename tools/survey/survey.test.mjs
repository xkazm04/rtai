// Survey capture (tools/survey): the tile grid and its pixel alignment, bounds snapping, the delivered size, zone
// pieces, the targets read off the real tables, the job and manifest rows, and the command with an injected Godot
// (what it writes, what it refuses, what it calls a failure).
// Run: node --test tools/survey/survey.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { CITY_DRAW_R_M, MARGIN_PX, PPM, TILE_PX, VIEW_PX, grid, itemOf, jobOf, minCityPpm, pieces, prologueBounds, runsOf, snapBounds, targets, webpSize } from './plan.mjs';
import { launchArgs, main, parseArgv, pick, readTables } from './survey.mjs';

const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

test('grid: the tiles cover the area exactly once, edge tiles cropped, every centre on a whole pixel', () => {
  const g = grid(88, 38, 32); // 2816 x 1216 px
  assert.deepEqual([g.image, g.cols, g.rows, g.tiles.length], [[2816, 1216], 3, 2, 6]);
  let area = 0;
  for (const t of g.tiles) {
    assert.deepEqual(t.at, [t.col * TILE_PX, t.row * TILE_PX]);
    assert.deepEqual(t.crop.slice(0, 2), [MARGIN_PX, MARGIN_PX], 'the frame border never reaches the stitch');
    assert.ok(t.crop[0] + t.crop[2] <= VIEW_PX - MARGIN_PX && t.crop[1] + t.crop[3] <= VIEW_PX - MARGIN_PX);
    assert.ok(t.at[0] + t.crop[2] <= 2816 && t.at[1] + t.crop[3] <= 1216, 'no tile writes past the image');
    for (const c of t.centre) assert.ok(Number.isInteger(c * 32), 'centre on a whole pixel');
    area += t.crop[2] * t.crop[3];
  }
  assert.equal(area, 2816 * 1216, 'no gap, no overlap');
  assert.deepEqual(g.tiles.at(-1).crop, [MARGIN_PX, MARGIN_PX, 2816 - 2 * TILE_PX, 1216 - TILE_PX]);
  assert.deepEqual(grid(30, 30, 32).tiles.map((t) => t.centre), [[15, 15]], 'one exact tile: the camera on the middle');
  assert.throws(() => grid(0, 10, 8), /empty area/);
});

test('snapBounds grows a rect outward to whole pixels; webpSize keeps the aspect under the cap', () => {
  assert.deepEqual(snapBounds({ x: -3.65, y: -19.65, w: 67.3, h: 72.3 }, 32), { x: -3.65625, y: -19.65625, w: 67.3125, h: 72.3125 });
  assert.deepEqual(snapBounds({ x: 0, y: 0, w: 2048, h: 2048 }, 4), { x: 0, y: 0, w: 2048, h: 2048 });
  assert.deepEqual(webpSize([2816, 1216]), [2048, 884]);
  assert.deepEqual(webpSize([8192, 8192]), [2048, 2048]);
  assert.deepEqual(webpSize([900, 400]), [900, 400], 'never upscaled');
});

test('pieces splits a long zone into near-equal parts no side over the limit; the city px/m keeps a tile inside the drawn ring', () => {
  assert.deepEqual(pieces({ x: 1664, y: 0, w: 384, h: 2048 }).map((p) => [p.x, p.y, p.w, p.h]),
    [[1664, 0, 384, 512], [1664, 512, 384, 512], [1664, 1024, 384, 512], [1664, 1536, 384, 512]]);
  assert.equal(pieces({ x: 768, y: 768, w: 640, h: 640 }).length, 1);
  assert.ok((VIEW_PX / 2) * Math.SQRT2 / minCityPpm() <= CITY_DRAW_R_M);
  assert.ok(PPM.city >= minCityPpm() && PPM.zone >= minCityPpm() && PPM.place >= minCityPpm());
  assert.throws(() => jobOf({ name: 'c', kind: 'city', ppm: minCityPpm() - 1, bounds: { x: 0, y: 0, w: 100, h: 100 } }, 'o'), /needs \d+ px\/m/);
});

test('targets from the real tables: the yard, one arena per bosses.json arena with its own boss, the city, zones, quest 1, places', () => {
  const t = readTables();
  const all = targets(t);
  const names = all.map((x) => x.name);
  assert.equal(new Set(names).size, names.length, 'names are unique');
  assert.equal(names[0], 'prologue-yard');
  for (const arena of Object.keys(t.bosses.arenas)) assert.ok(names.includes(`arena-${arena}`), arena);
  const flagsOf = (n) => all.find((x) => x.name === n).flags;
  assert.deepEqual(flagsOf('arena-depot'), ['--boss=servo', '--silent'], 'the depot is Servo\'s (Mulroney shares it)');
  assert.deepEqual(flagsOf('arena-king_boulevard'), ['--boss=king', '--silent']);
  const boulevard = t.arena.areas.find((a) => a.id === 'boulevard').rect;
  assert.deepEqual(all.find((x) => x.name === 'arena-king_boulevard').bounds, { x: boulevard[0] - 4, y: boulevard[1] - 4, w: boulevard[2] + 8, h: boulevard[3] + 8 });
  for (const p of t.places.places) assert.deepEqual(all.find((x) => x.name === `place-${p.id}`).anchor, { place: p.id });
  assert.ok(names.includes('city') && names.includes('zone-downtown') && names.includes('quest1-street'));
  const b = prologueBounds(t.prologue);
  const [yw, yh] = t.prologue.yard_size_m;
  assert.ok(b.x < 0 && b.x + b.w > yw && b.y < -10 && b.y + b.h > yh + t.prologue.yard.street_depth_m, 'the yard, the street and the factory front');
  const runs = runsOf(all);
  assert.equal(runs.filter((r) => !r.scene).length, 1, 'every city target in one run');
  assert.equal(runs.at(-1).targets.length, all.filter((x) => x.kind === 'city').length);
});

test('jobOf and itemOf: the job Godot reads, the manifest row with bounds in metres (boundsM) and the delivered px/m', () => {
  const target = { name: 'arena-x', kind: 'stage', scene: 'res://dev/arena/arena.tscn', flags: ['--boss=king'], ppm: 32, bounds: { x: 56, y: -34, w: 88, h: 38 }, note: 'n' };
  const job = jobOf(target, 'C:\\out');
  assert.deepEqual([job.origin, job.size, job.image, job.webp, job.tiles.length, job.png], [[56, -34], [88, 38], [2816, 1216], [2048, 884], 6, 'C:/out/arena-x.png']);
  const item = itemOf(target, job, { ok: true, origin: [56, -34] }, 1234, { capturedAt: 'T', commit: 'abc' });
  assert.deepEqual(item.boundsM, [56, -34, 144, 4]);
  assert.deepEqual([item.widthM, item.heightM, item.pxPerM, item.webp.pxPerM, item.webp.bytes, item.commit], [88, 38, 32, 23.2727, 1234, 'abc']);
  const place = jobOf({ name: 'place-p', kind: 'city', ppm: 16, anchor: { place: 'p' }, size: [128, 128] }, 'o');
  assert.equal(place.origin, null, 'a place is placed by the generator in Godot');
  assert.deepEqual(itemOf({ name: 'place-p', kind: 'city', ppm: 16, flags: [] }, place, { ok: true, origin: [100.5, 200] }, 1, {}).boundsM, [100.5, 200, 228.5, 328]);
});

test('parseArgv, pick and the launch line', () => {
  assert.deepEqual(parseArgv(['arena-', 'city', '--with-player', '--timeout=60', '--out=x']), { names: ['arena-', 'city'], out: 'x', withPlayer: true, list: false, dryRun: false, timeout: 60 });
  for (const bad of [['--bogus'], ['--timeout=0'], ['--out']]) assert.ok(parseArgv(bad).error, bad.join(' '));
  const all = [{ name: 'arena-a' }, { name: 'arena-b' }, { name: 'city' }];
  assert.deepEqual(pick(all, ['arena-']).map((x) => x.name), ['arena-a', 'arena-b']);
  assert.deepEqual(pick(all, []), all);
  assert.match(pick(all, ['nope']).error, /no target nope/);
  const args = launchArgs({ flags: ['--boss=king'] });
  assert.deepEqual(args.slice(0, 2), ['--resolution', `${VIEW_PX}x${VIEW_PX}`]);
  assert.deepEqual(args.slice(-4), ['res://dev/survey/survey.tscn', '--', '--boss=king', '--view=top']);
});

/** A Godot that does what dev/survey/survey.gd does with its job: a webp per target and the result file. */
function fakeGodot({ fail = [], big = [], out = 'Godot Engine\n', seen = [] } = {}) {
  return async (args, opts) => {
    seen.push({ args, opts });
    const job = JSON.parse(readFileSync(opts.env.GTAI_SURVEY_JOB, 'utf8'));
    const targets = {};
    for (const t of job.targets) {
      if (fail.includes(t.name)) { targets[t.name] = { ok: false, error: 'tile 0,0: no frame' }; continue; }
      writeFileSync(t.webpFile, big.includes(t.name) ? Buffer.alloc(job.max_bytes + 1) : 'webp');
      targets[t.name] = { ok: true, origin: t.origin ?? [1, 2], tiles: t.tiles.length };
    }
    writeFileSync(job.result, JSON.stringify({ schema: 'gtai.survey-result/1', targets }));
    return { status: 0, out, timedOut: false, durationMs: 10 };
  };
}

test('the command: one run per stage target and one for the city, a manifest of what was written, failures named', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-survey-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const seen = [];
  const log = say();
  const at = () => new Date('2026-12-21T10:00:00Z');
  const code = await main(['prologue-yard', 'arena-depot', 'place-dock_9', 'zone-turf_a', `--out=${dir}`], { ...log, runner: fakeGodot({ seen }), now: at });
  assert.equal(code, 0, log.lines.join('\n'));
  assert.equal(seen.length, 3);
  assert.deepEqual(seen.map((s) => s.opts.headless), [false, false, false]);
  assert.ok(seen[1].args.includes('--boss=servo'));
  const m = JSON.parse(readFileSync(join(dir, 'survey.json'), 'utf8'));
  assert.equal(m.schema, 'gtai.survey/1');
  assert.deepEqual(m.items.map((i) => i.name), ['prologue-yard', 'arena-depot', 'zone-turf_a', 'place-dock_9']);
  assert.deepEqual(m.items.find((i) => i.name === 'place-dock_9').boundsM, [1, 2, 129, 130]);
  assert.equal(m.capturedAt, '2026-12-21T10:00:00.000Z');
  assert.ok(existsSync(join(dir, 'run-0.log')));
  assert.match(log.lines.at(-1), /^survey: OK: 4 capture\(s\), 0 failed; /);

  const bad = say();
  assert.equal(await main(['arena-depot', 'zone-turf_a', `--out=${dir}`], { ...bad, runner: fakeGodot({ fail: ['arena-depot'], big: ['zone-turf_a'] }), now: at }), 1);
  assert.ok(bad.lines.some((l) => /^survey: FAIL arena-depot: tile 0,0: no frame$/.test(l)));
  assert.ok(bad.lines.some((l) => /^survey: FAIL zone-turf_a: webp \d+ bytes is over /.test(l)));
  const broken = say();
  assert.equal(await main(['arena-depot', `--out=${dir}`], { ...broken, runner: fakeGodot({ out: "SCRIPT ERROR: Invalid call.\n" }), now: at }), 1);
  assert.ok(broken.lines.some((l) => /FAIL arena-depot: SCRIPT ERROR/.test(l)));
});

test('the command: usage errors, --list and --dry-run launch nothing', async () => {
  const none = async () => { throw new Error('launched'); };
  assert.equal(await main(['--nope'], { ...say(), runner: none }), 2);
  assert.equal(await main(['no-such-target'], { ...say(), runner: none }), 2);
  const list = say();
  assert.equal(await main(['--list'], { ...list, runner: none }), 0);
  assert.ok(list.lines.some((l) => l.startsWith('prologue-yard')));
  const dry = say();
  assert.equal(await main(['arena-', '--dry-run'], { ...dry, runner: none }), 0);
  assert.ok(dry.lines.some((l) => l.includes('res://dev/survey/survey.tscn -- --boss=king --silent --view=top')));
});
