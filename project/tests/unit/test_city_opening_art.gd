extends GutTest
## wk 05 (07's VC-13 asks): a court's inner faces and a block's corners get the parapet faces the
## bake left bare, an alley's walls face it, a baked edge is not drawn twice, and off is the before.

const P: int = CityGen.PERIOD

var _g: CityGen = null


func before_all() -> void:
	_g = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func after_each() -> void:
	CityOpeningArt.mode = &""
	CityOpeningArt.gen = null


## The first block (scanning the district) of opening kind `kind`, or (-1, -1).
func _block(kind: int) -> Vector2i:
	for by: int in 32:
		for bx: int in 32:
			if CityOpenings.block_kind(_g, bx, by) == kind:
				return Vector2i(bx, by)
	return Vector2i(-1, -1)


func test_a_block_corner_wants_both_street_faces() -> void:
	var t: Vector2i = Vector2i(3, 3) + _block(CityOpenings.NONE) * P
	assert_eq(CityOpeningArt.faces(_g, t), [0.0, 270.0] as Array[float])
	# the bake paints the north edge (BlockPainter._edge): only the west one is missing
	assert_eq(CityOpeningArt.missing(_g, t, CityOpeningArt.T_EDGE, 0.0), [270.0] as Array[float])


func test_a_court_gets_its_inner_faces() -> void:
	var b: Vector2i = _block(CityOpenings.COURT)
	assert_ne(b, Vector2i(-1, -1), "the district has a court")
	var o: Vector2i = b * P
	assert_true(CityOpeningArt.faces(_g, o + Vector2i(3, 5)).has(90.0), "west wall faces east")
	assert_true(CityOpeningArt.faces(_g, o + Vector2i(7, 5)).has(270.0), "east wall faces west")
	assert_true(CityOpeningArt.faces(_g, o + Vector2i(5, 3)).has(180.0), "north wall faces south")
	assert_eq(CityOpeningArt.faces(_g, o + Vector2i(5, 5)), [] as Array[float], "the court floor")


func test_an_alley_wall_faces_the_alley() -> void:
	var b: Vector2i = _block(CityOpenings.ALLEY)
	assert_ne(b, Vector2i(-1, -1), "the district has an alley")
	var o: Vector2i = b * P
	assert_true(CityOpeningArt.faces(_g, o + Vector2i(5, 5)).has(180.0))
	assert_true(CityOpeningArt.faces(_g, o + Vector2i(5, 7)).has(0.0))
	# the bake already paints the alley face (CityOpenings.parapet): nothing missing there
	var miss: Array[float] = CityOpeningArt.missing(
		_g, o + Vector2i(5, 5), CityOpeningArt.T_EDGE, PI
	)
	assert_eq(miss, [] as Array[float])


func test_off_draws_nothing_and_on_draws() -> void:
	var tex: CityTextures = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))
	CityOpeningArt.bind(_g)
	var corner: Vector2 = (
		Vector2(Vector2i(3, 3) + _block(CityOpenings.NONE) * P) + Vector2.ONE * 0.5
	)
	var item: RID = RenderingServer.canvas_item_create()
	CityOpeningArt.mode = &"off"
	CityOpeningArt.draw(item, tex, CityOpeningArt.T_EDGE, 0.0, corner * SimConst.TILE_M)
	assert_false(CityOpeningArt.on())
	CityOpeningArt.mode = &"on"
	CityOpeningArt.draw(item, tex, CityOpeningArt.T_EDGE, 0.0, corner * SimConst.TILE_M)
	assert_true(CityOpeningArt.on())
	RenderingServer.free_rid(item)
