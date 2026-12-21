// The pure half of the survey capture (tools/survey/survey.mjs): which areas have a loadable layout, their
// bounds in metres (read from the game's own tables), the tile grid that covers them at a fixed px/m, the
// delivered webp size, and the manifest. No Godot, no file system: the tables come in as parsed JSON.
//
// A tile is one window frame: the camera sits on the tile's centre, and the frame's middle TILE_PX square is
// kept (MARGIN px a side is thrown away, so the print pass's edge ink at the window border never reaches the
// stitch). Bounds start on a whole pixel (origin * ppm is an integer) and every tile centre is a whole pixel
// from there, so neighbouring tiles meet pixel for pixel.

export const VIEW_PX = 1000; // the window, square: fits the 1920x1080 second screen with its title bar
export const MARGIN_PX = 20;
export const TILE_PX = VIEW_PX - MARGIN_PX * 2;
export const WEBP_MAX_PX = 2048;
export const WEBP_QUALITY = 0.82;
export const CITY_M = 2048; // SimConst: 16 chunks of 128 m
export const CHUNK_M = 128;
/** ChunkView.R_DRAW: a chunk farther than this from the city focus is not drawn. A city tile's corner (plus the
 *  margin) must stay inside it, which sets the lowest city px/m. */
export const CITY_DRAW_R_M = 190;
const PIECE_MAX_M = 640; // a zone longer than this is surveyed in pieces (the docks: 384 x 2048 m)
const ARENA_PAD_M = 4;
const PLACE_M = 128;
const PROLOGUE_FRONT_M = 16; // the factory front drawn north of the yard fence (prologue_yard_dressings.json)
const PROLOGUE_PAD_M = 3;
const QUEST1_PAD_M = 32;
export const PPM = { city: 4, zone: 8, place: 16, stage: 32 };
/** The boss that opens an arena no boss is named in (the depot: Servo's, Mulroney fights there too). Else the boss
 *  whose id is a word of the arena's id (king_boulevard: king), else the first boss on it. */
const ARENA_BOSS = { depot: 'servo' };

/** The lowest px/m at which a city tile still lies inside the drawn ring around its centre. */
export const minCityPpm = () => Math.ceil((VIEW_PX / 2) * Math.SQRT2 / CITY_DRAW_R_M);

/** Bounds snapped outward to whole pixels at `ppm`: {x, y, w, h} in metres. */
export function snapBounds({ x, y, w, h }, ppm) {
  const x0 = Math.floor(x * ppm);
  const y0 = Math.floor(y * ppm);
  const x1 = Math.ceil((x + w) * ppm);
  const y1 = Math.ceil((y + h) * ppm);
  return { x: x0 / ppm, y: y0 / ppm, w: (x1 - x0) / ppm, h: (y1 - y0) / ppm };
}

/** The tile grid over a w x h metre area at `ppm`: the stitched image size, and per tile its centre (m, from the
 *  area's north-west corner), where its kept square lands in the image, and the part of the frame kept. */
export function grid(wM, hM, ppm) {
  const W = Math.round(wM * ppm);
  const H = Math.round(hM * ppm);
  if (!(W > 0 && H > 0)) throw new Error(`survey: empty area ${wM} x ${hM} m`);
  const cols = Math.ceil(W / TILE_PX);
  const rows = Math.ceil(H / TILE_PX);
  const tiles = [];
  for (let row = 0; row < rows; row++) {
    for (let col = 0; col < cols; col++) {
      const at = [col * TILE_PX, row * TILE_PX];
      tiles.push({
        col, row, at,
        centre: [(at[0] + TILE_PX / 2) / ppm, (at[1] + TILE_PX / 2) / ppm],
        crop: [MARGIN_PX, MARGIN_PX, Math.min(TILE_PX, W - at[0]), Math.min(TILE_PX, H - at[1])],
      });
    }
  }
  return { image: [W, H], cols, rows, tiles };
}

/** The delivered copy: the longest side at most WEBP_MAX_PX, the same aspect. */
export function webpSize([W, H], max = WEBP_MAX_PX) {
  const k = Math.min(1, max / Math.max(W, H));
  return [Math.max(1, Math.round(W * k)), Math.max(1, Math.round(H * k))];
}

/** Splits a rect into near-equal pieces no side longer than `max` (row-major, north-west first). */
export function pieces({ x, y, w, h }, max = PIECE_MAX_M) {
  const nx = Math.ceil(w / max);
  const ny = Math.ceil(h / max);
  const out = [];
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) out.push({ x: x + (w * i) / nx, y: y + (h * j) / ny, w: w / nx, h: h / ny });
  return out;
}

const pad = ({ x, y, w, h }, m) => ({ x: x - m, y: y - m, w: w + 2 * m, h: h + 2 * m });

/** The prologue yard as PrologueYard draws it: the yard, the sidewalk, the street and the far sidewalk inside the
 *  fence, plus the factory front north of the fence. */
export function prologueBounds(stage) {
  const [yw, yh] = stage.yard_size_m;
  const { fence_depth_m: fence, sidewalk_depth_m: walk, street_depth_m: street } = stage.yard;
  const depth = yh + walk * 2 + street;
  return pad({ x: -fence, y: -fence - PROLOGUE_FRONT_M, w: yw + fence * 2, h: depth + fence * 2 + PROLOGUE_FRONT_M }, PROLOGUE_PAD_M);
}

/** Quest 1's stage on the city: every marker mapped by collect_call_city's origin and squash, padded. */
export function quest1Bounds(city, places) {
  const pts = Object.values(places.markers).map((m) => [city.origin[0] + m.at[0] * city.squash[0], city.origin[1] + m.at[1] * city.squash[1]]);
  const xs = pts.map((p) => p[0]);
  const ys = pts.map((p) => p[1]);
  const x = Math.min(...xs);
  const y = Math.min(...ys);
  return pad({ x, y, w: Math.max(...xs) - x, h: Math.max(...ys) - y }, QUEST1_PAD_M);
}

/** Every surveyable target, in a fixed order. `t` = the parsed tables {bosses, arena, district, prologue, places,
 *  ccCity, ccPlaces}. Each: {name, kind: stage|city, scene?, flags, ppm, bounds?|anchor+size, note}. */
export function targets(t) {
  const out = [{ name: 'prologue-yard', kind: 'stage', scene: 'res://boot/prologue/prologue.tscn', flags: [], ppm: PPM.stage,
    bounds: prologueBounds(t.prologue), note: 'the prologue factory yard, its street and the factory front' }];
  const areas = Object.fromEntries(t.arena.areas.map((a) => [a.id, a.rect]));
  const firstBoss = { ...ARENA_BOSS };
  for (const [id, b] of Object.entries(t.bosses.bosses)) if (b.arena.split('_').includes(id)) firstBoss[b.arena] ??= id;
  for (const [id, b] of Object.entries(t.bosses.bosses)) firstBoss[b.arena] ??= id;
  for (const [arena, row] of Object.entries(t.bosses.arenas).sort(([a], [b]) => a.localeCompare(b))) {
    const r = areas[row.area];
    if (!r || !firstBoss[arena]) continue;
    out.push({ name: `arena-${arena}`, kind: 'stage', scene: 'res://dev/arena/arena.tscn', flags: [`--boss=${firstBoss[arena]}`, '--silent'],
      ppm: PPM.stage, bounds: pad({ x: r[0], y: r[1], w: r[2], h: r[3] }, ARENA_PAD_M), note: `${firstBoss[arena]}'s arena: the dev arena's ${row.area}` });
  }
  out.push({ name: 'city', kind: 'city', flags: [], ppm: PPM.city, bounds: { x: 0, y: 0, w: CITY_M, h: CITY_M }, note: 'the whole generated city' });
  for (const z of t.district.zone_map.rects) {
    const [cx, cy, cw, ch] = z.chunks;
    const parts = pieces({ x: cx * CHUNK_M, y: cy * CHUNK_M, w: cw * CHUNK_M, h: ch * CHUNK_M });
    parts.forEach((b, i) => out.push({ name: parts.length > 1 ? `zone-${z.zone}-${i + 1}` : `zone-${z.zone}`, kind: 'city', flags: [], ppm: PPM.zone, bounds: b,
      note: parts.length > 1 ? `the ${z.zone} zone, piece ${i + 1} of ${parts.length} (north to south)` : `the ${z.zone} zone` }));
  }
  out.push({ name: 'quest1-street', kind: 'city', flags: [], ppm: PPM.place, bounds: quest1Bounds(t.ccCity, t.ccPlaces),
    note: `quest 1's stage on the city (${t.district.zone_map.default} zone): Factory Row to Dock 9's stage markers` });
  for (const p of t.places.places) {
    out.push({ name: `place-${p.id}`, kind: 'city', flags: [], ppm: PPM.place, anchor: { place: p.id }, size: [PLACE_M, PLACE_M],
      note: `places.json ${p.id} (${p.zone}): ${PLACE_M} m round its door` });
  }
  return out;
}

/** A target made ready for Godot: bounds snapped, the grid, the delivered size. A place's origin is resolved in
 *  Godot (the generator picks the block), so its job carries the size and the anchor; its grid is the same. */
export function jobOf(target, outDir) {
  if (target.kind === 'city' && target.ppm < minCityPpm()) throw new Error(`survey: ${target.name}: a city survey needs ${minCityPpm()} px/m or more`);
  const b = target.bounds ? snapBounds(target.bounds, target.ppm) : null;
  const [w, h] = b ? [b.w, b.h] : target.size;
  const g = grid(w, h, target.ppm);
  return {
    name: target.name, kind: target.kind, scene: target.scene ?? '', ppm: target.ppm,
    origin: b ? [b.x, b.y] : null, anchor: target.anchor ?? null, size: [w, h],
    image: g.image, webp: webpSize(g.image), tiles: g.tiles,
    png: `${outDir}/${target.name}.png`.replace(/\\/g, '/'), webpFile: `${outDir}/${target.name}.webp`.replace(/\\/g, '/'),
  };
}

/** One Godot run per stage target (each boots its own scene with its own flags), one for all city targets. */
export function runsOf(list) {
  const city = list.filter((x) => x.kind === 'city');
  return [...list.filter((x) => x.kind === 'stage').map((x) => ({ scene: x.scene, flags: x.flags, targets: [x] })),
    ...(city.length ? [{ scene: '', flags: [], targets: city }] : [])];
}

/** A manifest item from the job and what Godot reported (`result`: {ok, origin, tiles}). */
export function itemOf(target, job, result, bytes, { capturedAt, commit }) {
  const [x, y] = result.origin ?? job.origin;
  return {
    name: target.name, kind: target.kind, scene: target.scene ?? 'res://dev/survey/survey.tscn', flags: target.flags, note: target.note,
    bounds: { x, y, w: job.size[0], h: job.size[1] }, boundsM: [x, y, x + job.size[0], y + job.size[1]], widthM: job.size[0], heightM: job.size[1],
    pxPerM: target.ppm, png: { file: `${target.name}.png`, size: job.image },
    webp: { file: `${target.name}.webp`, size: job.webp, pxPerM: Number((job.webp[0] / job.size[0]).toFixed(4)), bytes },
    tiles: job.tiles.length, capturedAt, commit,
  };
}
