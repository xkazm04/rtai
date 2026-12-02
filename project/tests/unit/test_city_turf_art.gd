extends GutTest
## wk 05 (07's VC-14 ask): a faction's turf carries territory marks on about SHARE of its tiles,
## the same mark every call, none outside a turf, and off draws nothing (the before).

var _g: CityGen = null


func before_all() -> void:
	_g = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func after_each() -> void:
	CityTurfArt.mode = &""
	CityTurfArt._tags = null


## Tiles of the city (every 3rd, a sample) on a turf / off one.
func _tiles(turf: bool) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n: int = SimConst.CITY_CHUNKS * SimConst.CHUNK_TILES
	for y: int in range(0, n, 3):
		for x: int in range(0, n, 3):
			var c: Vector2 = (Vector2(x, y) + Vector2.ONE * 0.5) * SimConst.TILE_M
			if (_g.zones.faction_at(c) != &"") == turf:
				out.append(Vector2i(x, y))
	return out


func test_a_turf_is_marked_at_its_share_and_stably() -> void:
	var turf: Array[Vector2i] = _tiles(true)
	assert_gt(turf.size(), 50, "the district has a turf")
	var marked: int = 0
	for t: Vector2i in turf:
		var k: int = CityTurfArt.mark(_g, t)
		assert_eq(CityTurfArt.mark(_g, t), k, "stable")
		assert_between(k, -1, 5)
		marked += int(k >= 0)
	var share: float = float(marked) / turf.size()
	assert_almost_eq(share, CityTurfArt.SHARE, 0.1)


func test_no_mark_off_a_turf() -> void:
	for t: Vector2i in _tiles(false).slice(0, 400):
		assert_eq(CityTurfArt.mark(_g, t), -1)


func test_off_draws_nothing_and_on_loads_the_marks() -> void:
	var t: Vector2i = Vector2i(-1, -1)
	for c: Vector2i in _tiles(true):
		if CityTurfArt.mark(_g, c) >= 0:
			t = c
			break
	var pos: Vector2 = (Vector2(t) + Vector2.ONE * 0.5) * SimConst.TILE_M
	var item: RID = RenderingServer.canvas_item_create()
	CityTurfArt.mode = &"off"
	CityTurfArt.draw(_g, item, 13, pos)
	assert_null(CityTurfArt._tags)
	CityTurfArt.mode = &"on"
	CityTurfArt.draw(_g, item, 12, pos)
	assert_null(CityTurfArt._tags, "roof ground carries no mark")
	CityTurfArt.draw(_g, item, 13, pos)
	assert_not_null(CityTurfArt._tags)
	RenderingServer.free_rid(item)
