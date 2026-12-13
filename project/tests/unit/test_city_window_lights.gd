extends GutTest
## n39 gfx round 2: lit windows in the baked city at dusk (CityWindowLights).

const A: Rect2 = Rect2(0.0, 0.0, 8.0, 8.0)
const B: Rect2 = Rect2(8.0, 0.0, 8.0, 8.0)


func after_each() -> void:
	LookN39.forced = -1


func test_nothing_is_made_with_the_look_off() -> void:
	LookN39.forced = 0
	var layer: LightLayer = autofree(LightLayer.new())
	assert_null(CityWindowLights.make(layer, CityGen.read_json(CitySystem.TEXTURES)))
	assert_true(layer.kinds.has(CityWindowLights.KIND), "the pool is a lights.json row")


func test_only_walls_that_face_open_ground_can_be_lit_and_never_all_of_them() -> void:
	var rects: Array[Rect2] = [A, B]
	var spots: PackedVector2Array = CityWindowLights.spots_of(rects)
	for p: Vector2 in spots:
		assert_false(A.has_point(p) or B.has_point(p), "a pool lies outside the walls")
		assert_false(is_equal_approx(p.x, 8.0 - CityWindowLights.OUT_M), "not the shared wall")
		assert_false(is_equal_approx(p.x, 8.0 + CityWindowLights.OUT_M), "not the shared wall")
	assert_lt(spots.size(), 6, "six walls face open ground; about one in two is lit")
	var many: Array[Rect2] = []
	for i: int in 40:
		many.append(Rect2(i * 30.0, 0.0, 8.0, 8.0))
	var lit_walls: int = CityWindowLights.spots_of(many).size()
	assert_gt(lit_walls, 40, "of 160 free walls")
	assert_lt(lit_walls, 120)


func test_the_same_wall_is_lit_every_time() -> void:
	var rects: Array[Rect2] = [A, B]
	assert_eq(CityWindowLights.spots_of(rects), CityWindowLights.spots_of(rects))


func test_a_building_command_gives_its_ground_rectangle_and_its_shadow_none() -> void:
	var chunk: CityChunk = CityChunk.new(0, 0)
	var sizes: Dictionary[int, Vector2] = {7: Vector2(16.4, 8.4)}
	for cmd: Array in [
		[7, 20.0, 10.0, 0.0, 0.0], [7, 20.4, 10.4, 0.0, 1.0], [3, 5.0, 5.0, 0.0, 0.0]
	]:
		var t: int = cmd[0]
		@warning_ignore("return_value_discarded")
		chunk.tex.push_back(t)
		for k: int in 4:
			var v: float = cmd[1 + k]
			@warning_ignore("return_value_discarded")
			chunk.xf.push_back(v)
	var rects: Array[Rect2] = CityWindowLights.footprints(chunk, sizes)
	assert_eq(rects.size(), 1)
	assert_almost_eq(rects[0].position, Vector2(11.8, 5.8), Vector2(0.01, 0.01))
	assert_almost_eq(rects[0].size, Vector2(16.4, 8.4), Vector2(0.01, 0.01))


func test_windows_hold_nothing_by_day_and_at_most_the_cap_at_dusk() -> void:
	LookN39.forced = 1
	var layer: LightLayer = autofree(LightLayer.new())
	var w: CityWindowLights = CityWindowLights.make(layer, CityGen.read_json(CitySystem.TEXTURES))
	assert_not_null(w)
	var spots: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		@warning_ignore("return_value_discarded")
		spots.append(Vector2(i * 1.5, 3.0))
	w._spots[Vector2i(0, 0)] = spots
	var sim: CitySimRef = CitySimRef.new()
	var res: CityResidency = CityResidency.new(null, sim, SimConst.CITY_CHUNKS)
	var chunk: CityChunk = CityChunk.new(0, 0)
	chunk.tiles = CityChunk.zeros(SimConst.CHUNK_TILES * SimConst.CHUNK_TILES)
	chunk.cells = CityChunk.zeros(SimConst.CHUNK_CELLS * SimConst.CHUNK_CELLS)
	res.adopt(Vector2i(0, 0), chunk)
	w.update(res, Vector2(10.0, 3.0), 0)
	assert_eq(w.held, 0, "day")
	layer.set_grade(&"dusk")
	w.update(res, Vector2(10.0, 3.0), 0)
	assert_eq(w.held, CityWindowLights.MAX)
	layer.set_grade(&"day")
	w.update(res, Vector2(10.0, 3.0), 0)
	assert_eq(w.held, 0, "day releases them")


func test_a_long_front_has_several_windows_and_not_all_of_them_lit() -> void:
	var rects: Array[Rect2] = []
	for i: int in 20:
		rects.append(Rect2(i * 40.0, 0.0, 24.0, 8.0))
	var north: int = 0
	for p: Vector2 in CityWindowLights.spots_of(rects):
		if is_equal_approx(p.y, -CityWindowLights.OUT_M):
			north += 1
	assert_gt(north, 20, "four windows on each 24 m front, about half lit: more than one a front")
	assert_lt(north, 80, "never every window")
