class_name CityAuditMap
extends RefCounted
## The city as one flat grid for the arena audit (w07 VC-12): 1 m cell codes, 8 m tile codes, a
## zone index per tile, an open-space tag per tile (0 none, 1 alley, 2 court; set by the generator
## once VC-13 paints them) and the parked cars' positions. Built from generated chunks or by hand
## (the unit test's 3 x 3-tile map).

const SPACE_NONE: int = 0
const SPACE_ALLEY: int = 1
const SPACE_COURT: int = 2
## Parked-car art on the kerb strip (KerbDresser.PARKED) and the burnt wreck card.
const PARKED_TEX: Array[int] = [44, 45, 46, 47, 48, 49, 50, 52, 53]

var w: int = 0  ## cells per side (x)
var h: int = 0
var cells: PackedByteArray = PackedByteArray()
var tiles: PackedByteArray = PackedByteArray()
var zone_of_tile: PackedByteArray = PackedByteArray()
var space_of_tile: PackedByteArray = PackedByteArray()
var zone_ids: Array[StringName] = [&"mixed"]
var parked: PackedVector2Array = PackedVector2Array()


func _init(p_w: int, p_h: int) -> void:
	w = p_w
	h = p_h
	@warning_ignore("return_value_discarded")
	cells.resize(w * h)
	var tn: int = tiles_w() * tiles_h()
	for a: PackedByteArray in [tiles, zone_of_tile, space_of_tile]:
		@warning_ignore("return_value_discarded")
		a.resize(tn)


func tiles_w() -> int:
	return ceili(w / SimConst.TILE_M)


func tiles_h() -> int:
	return ceili(h / SimConst.TILE_M)


func cell(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= w or y >= h:
		return SimConst.C_VOID
	return cells[y * w + x]


func set_cell(x: int, y: int, code: int) -> void:
	cells[y * w + x] = code


## The tile code under cell (x, y).
func tile_at(x: int, y: int) -> int:
	return tiles[floori(y / SimConst.TILE_M) * tiles_w() + floori(x / SimConst.TILE_M)]


func set_tile(tx: int, ty: int, code: int) -> void:
	tiles[ty * tiles_w() + tx] = code


func zone_at(x: int, y: int) -> StringName:
	var i: int = floori(y / SimConst.TILE_M) * tiles_w() + floori(x / SimConst.TILE_M)
	return zone_ids[zone_of_tile[i]]


func space_at(x: int, y: int) -> int:
	return space_of_tile[floori(y / SimConst.TILE_M) * tiles_w() + floori(x / SimConst.TILE_M)]


static func open(code: int) -> bool:
	return code == SimConst.C_LANE or code == SimConst.C_PARK or code == SimConst.C_WALK


## The generator's open-space tag of tile t (0 until VC-13 paints alleys and courts).
static func _space(g: CityGen, t: Vector2i) -> int:
	if not g.has_method(&"space_of_tile"):
		return SPACE_NONE
	var v: int = g.call(&"space_of_tile", t)
	return v


## The whole city from a generator: every chunk generated in memory (no bake, no cache).
static func from_gen(g: CityGen) -> CityAuditMap:
	var n: int = SimConst.CITY_CHUNKS
	var cn: int = SimConst.CHUNK_CELLS
	var tn: int = SimConst.CHUNK_TILES
	var m: CityAuditMap = CityAuditMap.new(n * cn, n * cn)
	m.zone_ids.clear()
	for row: CityZone in g.zones.rows:
		m.zone_ids.append(row.id)
	for cy: int in n:
		for cx: int in n:
			var c: CityChunk = g.gen_chunk(cx, cy)
			for y: int in cn:
				for x: int in cn:
					m.cells[(cy * cn + y) * m.w + cx * cn + x] = c.cells[y * cn + x]
			for ty: int in tn:
				for tx: int in tn:
					var t: Vector2i = Vector2i(cx * tn + tx, cy * tn + ty)
					var i: int = t.y * m.tiles_w() + t.x
					m.tiles[i] = c.tiles[ty * tn + tx]
					m.zone_of_tile[i] = g.zones.index_of(g.zones.of_tile(t).id)
					m.space_of_tile[i] = _space(g, t)
			m._add_parked(c)
	return m


func _add_parked(c: CityChunk) -> void:
	for k: int in c.tex.size():
		var flag: float = c.xf[k * CityChunk.XF_STRIDE + 3]
		if flag == 0.0 and PARKED_TEX.has(c.tex[k]):
			@warning_ignore("return_value_discarded")
			parked.append(Vector2(c.xf[k * CityChunk.XF_STRIDE], c.xf[k * CityChunk.XF_STRIDE + 1]))
