extends GutTest
## Docks alleys (w07 VC-13, owner call 9 a; CityOpenings.dock_row): a docks long block with the
## docks row's alley_share opens one warehouse row (v 1-3, never its yard row) end to end as walk
## cells onto both kept north-south streets; whole-yard blocks and blocks meeting the quay get
## none, so Dock 9's block stays shut (--quest1-places must not move); the kerb before each end
## stays clear; the dock_alley place stands in the alley.

const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"

var _g: CityGen = null
var _docks: CityZone = null
var _chunks: Dictionary[Vector2i, PackedByteArray] = {}


func before_all() -> void:
	CityOpenings.off = false
	_g = CityGen.from_tables(DISTRICT, TEXTURES)
	for z: CityZone in _g.zones.rows:
		if z.id == &"docks":
			_docks = z


func _cell(at: Vector2i) -> int:
	var key: Vector2i = Vector2i(floori(at.x / 128.0), floori(at.y / 128.0))
	if not _chunks.has(key):
		_chunks[key] = _g.gen_chunk(key.x, key.y).cells
	return _chunks[key][posmod(at.y, 128) * 128 + posmod(at.x, 128)]


## Every docks long block's first tile (u 0, v 0) whose alley row is not -1.
func _alley_blocks() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for by: int in 32:
		for lx: int in 16:
			var t: Vector2i = Vector2i(lx * 16 + 3, by * 8 + 3)
			if _g.zones.of_tile(t) == _docks and CityOpenings.dock_row(_g, _docks, t) >= 0:
				out.append(t)
	return out


func test_the_docks_have_alleys_and_never_on_the_yard_row() -> void:
	var blocks: Array[Vector2i] = _alley_blocks()
	assert_gt(blocks.size(), 4, "the docks have alleys")
	for t: Vector2i in blocks:
		var v: int = CityOpenings.dock_row(_g, _docks, t)
		assert_between(v, 1, 3)
		assert_false(DockPainter.is_yard(_g, _docks, t + Vector2i(0, v)), "not the yard row")
		var wx: int = DockPainter.water_x(_docks)
		assert_lt(t.x + 12, wx - 1, "never a block that meets the quay")


func test_an_alley_runs_from_street_to_street() -> void:
	var t: Vector2i = Vector2i(-1, -1)
	var v: int = -1
	for b: Vector2i in _alley_blocks():  # one with a warehouse row (not the yard) north of it
		v = CityOpenings.dock_row(_g, _docks, b)
		if not DockPainter.is_yard(_g, _docks, b + Vector2i(0, v - 1)):
			t = b
			break
	assert_ne(t, Vector2i(-1, -1))
	var y: int = (t.y + v) * 8 + 4
	for x: int in range(t.x * 8 - 1, (t.x + 13) * 8 + 1):
		var c: int = _cell(Vector2i(x, y))
		assert_true(
			c == SimConst.C_WALK or c == SimConst.C_PROP or c == SimConst.C_PARK,
			"open at x %d (code %d)" % [x, c]
		)
	var walk: int = 0
	for yy: int in range(y - 4, y + 4):
		walk += 1 if _cell(Vector2i(t.x * 8 + 50, yy)) == SimConst.C_WALK else 0
	assert_gte(walk, 5, "a 5 m lane stays open past the props")
	var beside: int = (t.y + v - 1) * 8 + 4
	assert_eq(_cell(Vector2i(t.x * 8 + 50, beside)), SimConst.C_BUILD, "warehouses beside it")
	assert_eq(CityOpenings.parapet(_g, t + Vector2i(4, v - 1)), 180.0, "a face on the alley")


func test_the_kerb_before_each_end_stays_clear() -> void:
	var t: Vector2i = _alley_blocks()[0]
	var v: int = CityOpenings.dock_row(_g, _docks, t)
	for kerb: Vector2i in [Vector2i(t.x - 1, t.y + v), Vector2i(t.x + 13, t.y + v)]:
		var c: CityChunk = _g.gen_chunk(floori(kerb.x / 16.0), floori(kerb.y / 16.0))
		var lo: Rect2 = Rect2(Vector2(kerb) * 8.0, Vector2(8, 8))
		var props: int = 0
		for k: int in c.tex.size():
			var at: Vector2 = Vector2(c.xf[k * 4], c.xf[k * 4 + 1])
			if lo.has_point(at) and c.xf[k * 4 + 3] == 0.0 and _g.solid[c.tex[k]]:
				props += 1
		assert_eq(props, 0, "no solid prop on the kerb at %s" % kerb)


func test_dock_9_keeps_its_block_shut() -> void:
	var p: Dictionary = CityPlaces.shipped(_g).place("dock_9")
	var block: Rect2i = p["block"]
	assert_eq(CityOpenings.dock_row(_g, _docks, block.position), -1)
	for x: int in range(block.position.x, block.end.x):
		for y: int in range(block.position.y, block.end.y):
			assert_eq(CityOpenings.of_tile(_g, Vector2i(x, y)), CityOpenings.NONE)


func test_the_dock_alley_place_stands_in_an_alley() -> void:
	var p: Dictionary = CityPlaces.shipped(_g).place("dock_alley")
	assert_false(p.is_empty())
	var cell: Vector2i = p["cell"]
	assert_eq(_cell(cell), SimConst.C_WALK)
	var tile: Vector2i = Vector2i(floori(cell.x / 8.0), floori(cell.y / 8.0))
	assert_eq(CityOpenings.of_tile(_g, tile), CityOpenings.ALLEY)


func test_off_shuts_every_docks_alley() -> void:
	var t: Vector2i = _alley_blocks()[0]
	CityOpenings.off = true
	assert_eq(CityOpenings.dock_row(_g, _docks, t), -1)
	CityOpenings.off = false
