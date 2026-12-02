class_name CityOpenings
extends RefCounted
## Alleys and courts inside building blocks (w07 VC-13, owner call 9 a), a pure function of the
## district seed and the zone rows: a block of a zone with `alley_share` / `court_share` may get
## an 8 m service alley across tile row 6 (open at both ends onto the north-south streets) or,
## when it has no 2 x 2 big building, a 3 x 3 court (rows and columns 4-6) with one 8 m mouth at
## (5, 7) onto the south street. Opening tiles are T_PLAZA with C_WALK cells: traffic never
## routes there and the sim does not change. Plaza blocks get none. A docks long block (two
## periods, DockPainter) with the docks row's alley_share may get one alley along a warehouse
## row (dock_row: v 1-3, never the yard row), open at both ends onto the kept north-south
## streets; whole-yard blocks and blocks that meet the quay (Dock 9's among them) get none.
## `off` is the A/B switch for dev tools: the v35 city with every opening gone (the zone keys
## absent bake byte-identical anyway).

const NONE: int = 0
const ALLEY: int = 1
const COURT: int = 2
const PERIOD: int = CityGen.PERIOD
const ALLEY_ROW: int = 6
const MOUTH: Vector2i = Vector2i(5, 7)

## Dev A/B: true paints no opening anywhere (city_audit --openings=off).
static var off: bool = false


## The opening of block (bx, by) (block = one street period), NONE, ALLEY or COURT.
static func block_kind(g: CityGen, bx: int, by: int) -> int:
	if off:
		return NONE
	var z: CityZone = g.zones.of_tile(Vector2i(bx * PERIOD + 5, by * PERIOD + 5))
	if z.street_keep_x > 1 or (z.alley_share <= 0.0 and z.court_share <= 0.0):
		return NONE
	if g.rnd(bx, by, 0, 5) < z.plaza_share:
		return NONE
	var big: bool = g.rnd(bx, by, 0, 6) < z.big_share
	if not big and z.court_share > 0.0 and g.rnd(bx, by, 0, 91) < z.court_share:
		return COURT
	if z.alley_share > 0.0 and g.rnd(bx, by, 0, 92) < z.alley_share:
		return ALLEY
	return NONE


## The opening tile t belongs to (NONE for a building tile, a street or a plaza).
static func of_tile(g: CityGen, t: Vector2i) -> int:
	var z: CityZone = g.zones.of_tile(t)
	if z.street_keep_x > 1:
		return _dock_tile(g, z, t)
	var mx: int = posmod(t.x, PERIOD)
	var my: int = posmod(t.y, PERIOD)
	if mx < 3 or my < 3:
		return NONE
	var kind: int = block_kind(g, floori(float(t.x) / PERIOD), floori(float(t.y) / PERIOD))
	if kind == ALLEY and my == ALLEY_ROW:
		return ALLEY
	if (
		kind == COURT
		and ((mx >= 4 and mx <= 6 and my >= 4 and my <= 6) or Vector2i(mx, my) == MOUTH)
	):
		return COURT
	return NONE


## A building tile's parapet toward an opening (degrees, as BlockPainter._edge), or -1.
static func parapet(g: CityGen, t: Vector2i) -> float:
	if of_tile(g, t + Vector2i.DOWN) == ALLEY:
		return 180.0
	if of_tile(g, t + Vector2i.UP) == ALLEY:
		return 0.0
	return -1.0


## A building tile's face: `edge` when it has one (>= 0), else its parapet toward an opening.
static func face(g: CityGen, t: Vector2i, edge: float) -> float:
	return edge if edge >= 0.0 else parapet(g, t)


## The opening's middle (metres) of block (bx, by): the alley's middle tile or the court's centre.
static func centre(bx: int, by: int, kind: int) -> Vector2:
	var row: int = ALLEY_ROW if kind == ALLEY else 5
	return Vector2(
		(bx * PERIOD + 5) * SimConst.TILE_M + 4.0, (by * PERIOD + row) * SimConst.TILE_M + 4.0
	)


## The warehouse row v (1-3) of the docks long block holding tile t that an alley runs along, or
## -1: none (off, no alley_share, a whole-yard block, a block meeting the quay, a block whose
## two ends are not both in the zone, or the share roll). Never the block's yard row.
static func dock_row(g: CityGen, z: CityZone, t: Vector2i) -> int:
	if off or z.alley_share <= 0.0 or z.street_keep_x <= 1:
		return -1
	var w: int = PERIOD * z.street_keep_x
	var mb: Vector2i = Vector2i(floori(float(t.x) / w), floori(float(t.y) / PERIOD))
	var x0: int = mb.x * w + 3
	var wx: int = DockPainter.water_x(z)
	if wx >= 0 and x0 + w - 4 >= wx - 1:
		return -1
	var y0: int = mb.y * PERIOD + 3
	for x: int in [x0, x0 + w - 4]:
		if g.zones.of_tile(Vector2i(x, y0)) != z:
			return -1
	if g.rnd(mb.x, mb.y, 0, 5) < z.plaza_share or g.rnd(mb.x, mb.y, 0, 92) >= z.alley_share:
		return -1
	var yard: int = int(g.rnd(mb.x, mb.y, 0, 71) * 5.0)
	var rows: Array[int] = []
	for v: int in [1, 2, 3]:
		if v != yard:
			rows.append(v)
	return rows[int(g.rnd(mb.x, mb.y, 0, 98) * rows.size())]


## The alley's middle (metres) of the docks long block whose tile rect is `block`.
static func dock_centre(g: CityGen, block: Rect2i) -> Vector2:
	var z: CityZone = g.zones.of_tile(block.position)
	var t: Vector2i = block.position + Vector2i(6, dock_row(g, z, block.position))
	return Vector2(t.x * SimConst.TILE_M + 4.0, t.y * SimConst.TILE_M + 4.0)


static func _dock_tile(g: CityGen, z: CityZone, t: Vector2i) -> int:
	var u: int = posmod(t.x, PERIOD * z.street_keep_x) - 3
	var v: int = posmod(t.y, PERIOD) - 3
	if u < 0 or v < 0:
		return NONE
	return ALLEY if v == dock_row(g, z, t) else NONE
