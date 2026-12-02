extends GutTest
## The roof overlay hook for area 05 (RoofOverlay): unset it does nothing; set it is called once a
## roof with the roof's north-west tile, its size in tiles, the exposed sides (a non-block
## neighbour inside the chunk) and the draw transform; a chunk's edge reads closed.

var _got: Array = []


func _chunk() -> CityChunk:
	var c: CityChunk = CityChunk.new(1, 2)
	c.tiles = CityChunk.zeros(CityChunk.TILES)
	c.tiles.fill(SimConst.T_BLOCK)
	return c


func _put(c: CityChunk, t: Vector2i, code: int) -> void:
	var l: Vector2i = t - Vector2i(c.cx, c.cy) * SimConst.CHUNK_TILES
	c.tiles[l.y * SimConst.CHUNK_TILES + l.x] = code


func _record(item: RID, roof: RoofOverlay) -> void:
	_got.append([item, roof.tile, roof.tiles, roof.sides_open, roof.xf, roof.tex])


func test_unset_does_nothing() -> void:
	var r: RoofOverlay = RoofOverlay.new()
	r.chunk = _chunk()
	r.after(RID(), 14, Vector2(140, 300), Vector2(8, 8), Transform2D())
	assert_eq(r.calls, 0)


func test_a_two_tile_roof_reports_its_tiles_and_open_sides() -> void:
	var c: CityChunk = _chunk()
	var nw: Vector2i = Vector2i(20, 36)  # inside chunk (1, 2): tiles 16-31 x 32-47
	_put(c, nw + Vector2i(0, -1), SimConst.T_CURB)  # a street north of the west tile
	_put(c, nw + Vector2i(2, 0), SimConst.T_PLAZA)  # an alley east of it
	var r: RoofOverlay = RoofOverlay.new()
	r.chunk = c
	r.callback = _record
	var xf: Transform2D = Transform2D(0.0, Vector2(5, 6))
	var centre: Vector2 = (Vector2(nw) + Vector2(1.0, 0.5)) * SimConst.TILE_M
	r.after(RID(), 22, centre, Vector2(16, 8), xf)
	assert_eq(r.calls, 1)
	assert_eq(_got.size(), 1)
	var got: Array = _got[0]
	var tile: Vector2i = got[1]
	var tiles: Vector2i = got[2]
	var sides: int = got[3]
	var got_xf: Transform2D = got[4]
	var tex: int = got[5]
	assert_eq(tile, nw, "north-west tile")
	assert_eq(tiles, Vector2i(2, 1), "a long roof: 2 x 1 tiles")
	assert_eq(sides, RoofOverlay.SIDE_N | RoofOverlay.SIDE_E, "street north, alley east")
	assert_eq(got_xf, xf)
	assert_eq(tex, 22)


func test_the_chunk_edge_reads_closed() -> void:
	var c: CityChunk = _chunk()
	assert_eq(
		RoofOverlay.sides(c, Vector2i(16, 32), Vector2i(1, 1)), 0, "west and north lie off it"
	)
	_put(c, Vector2i(17, 32), SimConst.T_ROAD_H)
	assert_eq(RoofOverlay.sides(c, Vector2i(16, 32), Vector2i(1, 1)), RoofOverlay.SIDE_E)
	assert_eq(RoofOverlay.sides(null, Vector2i(16, 32), Vector2i(1, 1)), 0)
