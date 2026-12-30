extends GutTest
## n45 city-cost: a block worked out a building a frame ends as the same fronts, people and small
## things as one planned in a single go.

const KEYS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)]


func before_all() -> void:
	ViewMode.select("combo")


func after_all() -> void:
	ViewMode.select("top")


func _residency() -> CityResidency:
	var gen: CityGen = CityGen.from_tables(
		"res://data/tables/city_district.json", "res://data/tables/city_textures.json"
	)
	var sim: CitySimBackend = CitySimRef.new()
	sim.init(7)
	var res: CityResidency = CityResidency.new(ChunkSource.new(gen), sim, SimConst.CITY_CHUNKS)
	for key: Vector2i in KEYS:
		res.adopt(key, gen.gen_chunk(key.x, key.y))
	return res


func _plan(res: CityResidency) -> StreetCityPlan:
	var tex: CityTextures = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))
	var building: Array[bool] = []
	for cls: String in tex.classes:
		building.append(cls == "building")
	return StreetCityPlan.new(StreetLifeTable.shared(), ChunkLift.make(tex, building), res)


## Everything a plan decides about its fronts, as text.
func _told(places: Array[StreetPlace]) -> String:
	var out: PackedStringArray = PackedStringArray()
	for p: StreetPlace in places:
		var row: Array = [p.key, p.centre, p.strip, p.south, p.shutters, p.doors, p.awnings]
		row.append_array([p.vent, p.fixed, p.exits.corners, p.exits.kerb_y, p.flock != null])
		for f: StreetFace in p.faces:
			row.append_array([f.rect, f.who])
		for b: StreetPerson in p.people:
			row.append_array([b.who, b.pos, b.door, b.salt, b.sheltered])
		for s: StreetPlace.Prop in p.props:
			row.append_array([s.art, s.foot])
		@warning_ignore("return_value_discarded")
		out.append(str(row))
	return "\n".join(out)


func test_a_block_in_pieces_is_the_same_block() -> void:
	var res: CityResidency = _residency()
	var plan: StreetCityPlan = _plan(res)
	var most: int = 0
	for key: Vector2i in KEYS:
		var draft: StreetCityDraft = plan.begin(res.chunk_at(key))
		var pieces: int = 0
		while not draft.done():
			plan.work(draft)
			pieces += 1
		most = maxi(most, pieces)
		assert_eq(_told(draft.out), _told(plan.places(res.chunk_at(key))), "block %s" % key)
	assert_gt(most, 5, "a block really is cut into pieces")


func test_a_draft_left_half_way_is_finished_on_the_spot() -> void:
	var res: CityResidency = _residency()
	var plan: StreetCityPlan = _plan(res)
	var chunk: CityChunk = res.chunk_at(KEYS[0])
	var draft: StreetCityDraft = plan.begin(chunk)
	for _i: int in 3:
		plan.work(draft)
	assert_false(draft.done())
	assert_eq(_told(plan.finish(draft)), _told(plan.places(chunk)))
	assert_null(plan.begin(null), "nothing to plan where no chunk is")
