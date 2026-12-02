extends GutTest
## wk 05 (07's VC-16 asks, --props-break): a knocked prop's offset shadow command counts as
## knocked (so it is not drawn), another prop's shadow does not; every breakable has drawn fallen
## art and a non-breakable keeps the placeholder; a knocked lamp gives no light at night.

var _tex: CityTextures = null


func before_all() -> void:
	_tex = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))


func after_each() -> void:
	CityFallenArt._shadows.clear()
	CityFallenArt._knocks = -1


func _id(tex_name: String) -> int:
	return _tex.names.find(tex_name)


## Two lamps, each with its baked shadow command 0.18 m down-right (ChunkBuild.add).
func _chunk() -> CityChunk:
	var chunk: CityChunk = CityChunk.new(0, 0)
	chunk.tiles = CityChunk.zeros(SimConst.CHUNK_TILES * SimConst.CHUNK_TILES)
	chunk.cells = CityChunk.zeros(SimConst.CHUNK_CELLS * SimConst.CHUNK_CELLS)
	var lamp: int = _id("lamp_post")
	for cmd: Array in [
		[10.0, 10.0, 0.0], [10.18, 10.18, 1.0], [14.0, 10.0, 0.0], [14.18, 10.18, 1.0]
	]:
		@warning_ignore("return_value_discarded")
		chunk.tex.push_back(lamp)
		for v: float in [cmd[0], cmd[1], 0.0, cmd[2]]:
			@warning_ignore("return_value_discarded")
			chunk.xf.push_back(v)
	return chunk


func test_a_knocked_props_shadow_goes_with_it() -> void:
	var chunk: CityChunk = _chunk()
	var edits: CityEdits = CityEdits.new(null)
	assert_false(CityFallenArt.knocked(edits, chunk, 1), "nothing knocked yet")
	assert_true(edits.knock(chunk, 0))
	assert_true(CityFallenArt.knocked(edits, chunk, 0), "the prop")
	assert_true(CityFallenArt.knocked(edits, chunk, 1), "its offset shadow")
	assert_false(CityFallenArt.knocked(edits, chunk, 2), "the other lamp")
	assert_false(CityFallenArt.knocked(edits, chunk, 3), "the other lamp's shadow")
	assert_false(CityFallenArt.knocked(null, chunk, 0), "no ledger (flag off)")


func test_every_breakable_has_fallen_art() -> void:
	var item: RID = RenderingServer.canvas_item_create()
	var table: Dictionary = CityGen.read_json(CitySystem.TEXTURES)
	var rows: Array = table["textures"]
	var n: int = 0
	for row: Dictionary in rows:
		if row.get("breakable", false) == true:
			var name: String = row["name"]
			assert_true(CityFallenArt.draw(item, _tex, _id(name), 0.0, Vector2.ZERO), name)
			n += 1
	assert_eq(n, CityFallenArt.CELLS.size(), "a cell per breakable")
	assert_false(CityFallenArt.draw(item, _tex, _id("road_box_plain"), 0.0, Vector2.ZERO))
	RenderingServer.free_rid(item)


func test_a_knocked_lamp_is_dark() -> void:
	var sim: CitySimRef = CitySimRef.new()
	var res: CityResidency = CityResidency.new(null, sim, SimConst.CITY_CHUNKS)
	var chunk: CityChunk = _chunk()
	res.adopt(Vector2i(0, 0), chunk)
	res.edits = CityEdits.new(null)
	var layer: LightLayer = autofree(LightLayer.new())
	var lamps: CityPropLights = CityPropLights.new(layer, CityGen.read_json(CitySystem.TEXTURES))
	layer.set_grade(&"night")
	lamps.update(res, Vector2(12, 10), 1)
	assert_eq(lamps.held, 2, "both lamps lit")
	assert_true(res.edits.knock(chunk, 0))
	lamps.update(res, Vector2(12, 10), 2)
	assert_eq(lamps.held, 1, "the knocked lamp is out")
