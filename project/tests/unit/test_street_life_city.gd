extends GutTest
## n43 street: the city's fronts. Feet stand on pavement cells and nowhere else, openings lie on
## their own wall, and a district has people in it.

const KEYS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)]


func before_all() -> void:
	ViewMode.select("combo")


func after_all() -> void:
	ViewMode.select("top")


func _places(res: CityResidency, plan: StreetCityPlan) -> Array[StreetPlace]:
	var out: Array[StreetPlace] = []
	for key: Vector2i in KEYS:
		out.append_array(plan.places(res.chunk_at(key)))
	return out


func test_people_stand_on_the_pavement() -> void:
	var gen: CityGen = CityGen.from_tables(
		"res://data/tables/city_district.json", "res://data/tables/city_textures.json"
	)
	var sim: CitySimBackend = CitySimRef.new()
	sim.init(7)
	var res: CityResidency = CityResidency.new(ChunkSource.new(gen), sim, SimConst.CITY_CHUNKS)
	for key: Vector2i in KEYS:
		res.adopt(key, gen.gen_chunk(key.x, key.y))
	var tex: CityTextures = CityTextures.new(CityGen.read_json(CitySystem.TEXTURES))
	var building: Array[bool] = []
	for cls: String in tex.classes:
		building.append(cls == "building")
	var lift: ChunkLift = ChunkLift.make(tex, building)
	assert_not_null(lift, "the default view stands buildings up")
	var plan: StreetCityPlan = StreetCityPlan.new(StreetLifeTable.shared(), lift, res)
	var env: StreetEnv = StreetEnv.new()
	var people: int = 0
	var walls: int = 0
	var off: PackedStringArray = PackedStringArray()
	for place: StreetPlace in _places(res, plan):
		walls += 1 if not place.shutters.is_empty() else 0
		for r: Rect2 in place.shutters:
			assert_lt(r.end.y, place.strip.position.y, "an opening is above the pavement")
		people += place.people.size()
		for tick: int in range(0, 900, 9):
			env.tick = tick
			place.step(env)
			for p: StreetPerson in place.people:
				if plan.cell(p.pos / SimConst.PX_PER_M) != SimConst.C_WALK:
					@warning_ignore("return_value_discarded")
					off.append("%s %s" % [p.who, p.pos / SimConst.PX_PER_M])
	assert_eq(off.size(), 0, ", ".join(off.slice(0, 6)))
	assert_gt(people, 30, "a district has people in it")
	assert_gt(walls, 20, "its fronts have shutters to drop")
	Log.info("street_life", "%d people, %d fronts with shutters in 4 chunks" % [people, walls])
