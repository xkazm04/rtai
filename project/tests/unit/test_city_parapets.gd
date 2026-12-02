extends GutTest
## wk 05 (07's VC-13 ask): through 07's roof hook a lifted roof gets one parapet band per exposed
## side (a corner roof two, a closed roof none); off attaches nothing (the before).


func before_each() -> void:
	var tex: CityTextures = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))
	CityParapets._edge = tex.textures[CityParapets.T_EDGE]
	CityParapets.drawn = 0


func after_each() -> void:
	CityParapets.mode = &""
	CityParapets._edge = null
	CityParapets.drawn = 0


func _roof(sides: int, tiles: Vector2i) -> RoofOverlay:
	var roof: RoofOverlay = RoofOverlay.new()
	roof.sides_open = sides
	roof.tiles = tiles
	roof.xf = Transform2D(0.0, Vector2(400, 400))
	return roof


func test_a_band_per_open_side() -> void:
	var item: RID = RenderingServer.canvas_item_create()
	CityParapets.draw(item, _roof(RoofOverlay.SIDE_N | RoofOverlay.SIDE_W, Vector2i.ONE))
	assert_eq(CityParapets.drawn, 2, "a block corner: north and west")
	CityParapets.draw(item, _roof(0, Vector2i(2, 2)))
	assert_eq(CityParapets.drawn, 2, "a closed roof: none")
	CityParapets.draw(item, _roof(15, Vector2i(2, 1)))
	assert_eq(CityParapets.drawn, 6, "a roof open all round: four")
	RenderingServer.free_rid(item)


func test_off_attaches_nothing() -> void:
	CityParapets.mode = &"off"
	CityParapets.attach(null, null)
	assert_false(CityParapets.on())
