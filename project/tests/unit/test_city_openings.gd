extends GutTest
## Alleys and courts (w07 VC-13, CityOpenings + OpeningPainter): with the downtown keys an alley
## block opens tile row 6 end to end as walk cells onto both streets, with a parapet facing it; a
## court block opens its 3 x 3 interior and the mouth onto the south street; kerb tiles in front
## of an opening keep their props off; places find the openings; `off` (and absent keys) paint
## the v35 chunk.

const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"

var _g: CityGen = null
var _chunks: Dictionary[Vector2i, PackedByteArray] = {}


func before_each() -> void:
	CityOpenings.off = false
	_chunks.clear()
	_g = CityGen.from_tables(DISTRICT, TEXTURES)
	for z: CityZone in _g.zones.rows:
		if z.id == &"downtown":
			z.alley_share = 0.6
			z.court_share = 0.45
			z.alley_props = [26, 50, 42, 46]
			z.court_props = [26, 42, 26, 50]


func after_each() -> void:
	CityOpenings.off = false


## The first block of `kind` in downtown (its block coordinates), or (-1, -1).
func _find(kind: int) -> Vector2i:
	for by: int in 32:
		for bx: int in 32:
			if CityOpenings.block_kind(_g, bx, by) == kind:
				return Vector2i(bx, by)
	return Vector2i(-1, -1)


func _cell(at: Vector2i) -> int:
	var key: Vector2i = Vector2i(floori(at.x / 128.0), floori(at.y / 128.0))
	if not _chunks.has(key):
		_chunks[key] = _g.gen_chunk(key.x, key.y).cells
	return _chunks[key][posmod(at.y, 128) * 128 + posmod(at.x, 128)]


func test_an_alley_runs_through_the_block_onto_both_streets() -> void:
	var bk: Vector2i = _find(CityOpenings.ALLEY)
	assert_ne(bk, Vector2i(-1, -1), "downtown has an alley block")
	var y: int = (bk.y * 8 + CityOpenings.ALLEY_ROW) * 8 + 4
	var x0: int = (bk.x * 8 + 3) * 8
	for x: int in range(x0 - 1, x0 + 41):
		var c: int = _cell(Vector2i(x, y))
		assert_true(
			c == SimConst.C_WALK or c == SimConst.C_PROP or c == SimConst.C_PARK,
			"open at x %d (code %d)" % [x, c]
		)
	var walk: int = 0
	for yy: int in range(y - 4, y + 4):
		walk += 1 if _cell(Vector2i(x0 + 20, yy)) == SimConst.C_WALK else 0
	assert_gte(walk, 5, "a 5 m lane stays open past the props")
	assert_eq(_cell(Vector2i(x0 + 20, y - 6)), SimConst.C_BUILD, "buildings beside it")
	assert_eq(CityOpenings.parapet(_g, Vector2i(bk.x * 8 + 4, bk.y * 8 + 5)), 180.0)


func test_a_court_opens_its_interior_and_a_mouth() -> void:
	var bk: Vector2i = _find(CityOpenings.COURT)
	assert_ne(bk, Vector2i(-1, -1), "downtown has a court block")
	var o: Vector2i = Vector2i(bk.x * 64, bk.y * 64)
	assert_eq(CityOpenings.of_tile(_g, Vector2i(bk.x * 8 + 5, bk.y * 8 + 5)), CityOpenings.COURT)
	assert_eq(CityOpenings.of_tile(_g, Vector2i(bk.x * 8 + 5, bk.y * 8 + 7)), CityOpenings.COURT)
	assert_eq(CityOpenings.of_tile(_g, Vector2i(bk.x * 8 + 3, bk.y * 8 + 5)), CityOpenings.NONE)
	var mouth: Vector2i = o + Vector2i(44, 63)
	assert_eq(_cell(mouth), SimConst.C_WALK, "the mouth reaches the sidewalk")
	assert_eq(_cell(o + Vector2i(28, 44)), SimConst.C_BUILD, "walls round it")


func test_the_kerb_in_front_of_a_mouth_stays_clear() -> void:
	var bk: Vector2i = _find(CityOpenings.COURT)
	var kerb: Vector2i = Vector2i(bk.x * 8 + 5, bk.y * 8 + 8)
	var c: CityChunk = _g.gen_chunk(floori(kerb.x / 16.0), floori(kerb.y / 16.0))
	var props: int = 0
	var lo: Vector2 = Vector2(kerb.x * 8.0, kerb.y * 8.0)
	for k: int in c.tex.size():
		var at: Vector2 = Vector2(c.xf[k * 4], c.xf[k * 4 + 1])
		var on: bool = Rect2(lo, Vector2(8, 8)).has_point(at)
		if on and c.xf[k * 4 + 3] == 0.0 and _g.solid[c.tex[k]]:
			props += 1
	assert_eq(props, 0, "no solid prop or parked car on the kerb tile before the mouth")


func test_places_find_the_openings() -> void:
	var places: CityPlaces = (
		CityPlaces
		. new(
			_g,
			{
				"places":
				[
					{"id": "a", "rule": "alley_nearest", "zone": "downtown", "near": [0.5, 0.5]},
					{"id": "c", "rule": "court_nearest", "zone": "downtown", "near": [0.5, 0.5]},
				]
			}
		)
	)
	for id: String in ["a", "c"]:
		var p: Dictionary = places.place(id)
		assert_false(p.is_empty(), id)
		var cell: Vector2i = p["cell"]
		assert_eq(_cell(cell), SimConst.C_WALK, "%s stands in its opening" % id)


func test_off_and_zero_shares_paint_the_v35_chunk() -> void:
	var bk: Vector2i = _find(CityOpenings.ALLEY)
	var cx: int = floori(bk.x / 2.0)
	var cy: int = floori(bk.y / 2.0)
	var plain: CityGen = CityGen.from_tables(DISTRICT, TEXTURES)
	for z: CityZone in plain.zones.rows:
		z.alley_share = 0.0
		z.court_share = 0.0
	var before: PackedByteArray = plain.gen_chunk(cx, cy).cells
	assert_ne(_g.gen_chunk(cx, cy).cells, before, "the keys open the block")
	CityOpenings.off = true
	assert_eq(_g.gen_chunk(cx, cy).cells, before, "off = the v35 cells")


func test_court_cover_breaks_every_line_to_18_m() -> void:
	var bk: Vector2i = _find(CityOpenings.COURT)
	var nw: Vector2i = Vector2i(bk.x * 64 + 32, bk.y * 64 + 32)
	var longest: int = 0
	for k: int in 2:  # rows across the court, then columns down through the mouth to the kerb
		for a: int in 24:
			var run: int = 0
			for s: int in 24 if k == 0 else 32:
				var c: int = _cell(nw + (Vector2i(s, a) if k == 0 else Vector2i(a, s)))
				run = run + 1 if c == SimConst.C_WALK else 0
				longest = maxi(longest, run)
	assert_lte(longest, 18, "no open line longer than 18 m in the court")
	assert_eq(_cell(nw + Vector2i(12, 20)), SimConst.C_PROP, "the screen inside the mouth")
	assert_eq(_cell(nw + Vector2i(3, 28)), SimConst.C_BUILD, "walls beside the mouth")
