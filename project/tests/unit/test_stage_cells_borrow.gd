extends GutTest
## n45 chase-hitch: Rivet on foot in free roam takes the city's chunks from the residency that holds
## them already instead of generating each again in the frame he first stands in it. The borrowed
## chunk is the generated one to the byte, so walls, props and vaults stay as they were.

const AT: Vector2 = Vector2(290.5, 300.5)
const KEYS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(0, 0), Vector2i(15, 1)]


func _gen() -> CityGen:
	return CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func test_what_the_city_holds_is_what_the_stage_would_generate() -> void:
	var gen: CityGen = _gen()
	var source: ChunkSource = ChunkSource.new(gen)
	for key: Vector2i in KEYS:
		var held: CityChunk = source.take(key)
		var made: CityChunk = gen.gen_chunk(key.x, key.y)
		assert_eq(held.cells, made.cells, "cells of %s" % key)
		assert_eq(held.tex, made.tex, "sprites of %s" % key)
		assert_eq(held.xf, made.xf, "where they stand in %s" % key)


func test_a_chunk_somebody_holds_is_borrowed_and_a_missing_one_is_generated() -> void:
	var held: CityChunk = CityChunk.new(2, 2)
	held.cells = CityChunk.zeros(CityChunk.CELLS)
	held.cells.fill(SimConst.C_BUILD)
	var cells: StageCells = StageCells.shipped()
	cells.borrow(func(key: Vector2i) -> CityChunk: return held if key == held.key() else null)
	assert_same(cells.chunk(held.key()), held)
	assert_eq(cells.code_at(260, 260), SimConst.C_BUILD, "read from the borrowed one")
	assert_eq(cells.code_at(400, 260), StageCells.shipped().code_at(400, 260), "its neighbour")


func test_the_roam_stage_borrows_from_the_city_it_follows() -> void:
	var sim: CitySimRef = CitySimRef.new()
	CityWallMap.paint(sim, true)
	var city: CitySystem = CitySystem.new(false)
	city.sim = sim
	city.target = AT
	var stage: RoamStage = RoamWorld.stage_for(city, null)
	var key: Vector2i = Vector2i(2, 2)
	assert_not_null(stage.cells.chunk(key), "no residency yet: generated")
	city.residency = CityResidency.new(ChunkSource.new(_gen()), sim, SimConst.CITY_CHUNKS)
	city.residency.update(AT)
	assert_same(stage.cells.chunk(key), city.residency.chunk_at(key))
