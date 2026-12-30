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
		for p: StreetPerson in place.people:
			assert_ne(p.door, StreetEnv.NOWHERE, "everybody has somewhere to run to")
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


## `n` crowd records in the snapshot's layout, a metre apart, all in mode `mode`.
static func _crowd(n: int, mode: int) -> PackedFloat64Array:
	var snap: PackedFloat64Array = PackedFloat64Array()
	for i: int in n:
		var row: PackedFloat64Array = PackedFloat64Array()
		@warning_ignore("return_value_discarded")
		row.resize(SimConst.SNAP_STRIDE)
		row[0] = i
		row[1] = SimConst.K_PED
		row[2] = mode
		row[4] = float(i)
		snap.append_array(row)
	return snap


func test_the_crowd_opens_umbrellas_in_the_rain_and_drops_them_to_run() -> void:
	var over: StreetUmbrellas = autofree(StreetUmbrellas.new())
	var env: StreetEnv = StreetEnv.new()
	var view: Rect2 = Rect2(-100.0, -100.0, 4000.0, 400.0)
	over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	assert_eq(over.open.size(), 0, "dry")
	env.rain = 1.0
	for i: int in 40:
		over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	assert_between(over.open.size(), 24, 54)
	env.rivet = Vector2(320.0, 0.0)
	for i: int in 10:
		over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	for slot: int in over.open:
		assert_gt(absf(slot * 32.0 - 320.0), StreetUmbrellas.CLEAR_PX, "none by Rivet")
	for i: int in 10:
		over.step(_crowd(60, SimConst.M_FLEE), env, view, 1)
	assert_eq(over.open.size(), 0, "nobody runs with one up")


## n45: an open umbrella is carried, not drawn anew: one drawing a walker, over his head, and the
## drawings of walkers who left are used again.
func test_an_open_umbrella_is_carried_over_its_walker() -> void:
	var over: StreetUmbrellas = add_child_autofree(StreetUmbrellas.new())
	var env: StreetEnv = StreetEnv.new()
	env.rain = 1.0
	var view: Rect2 = Rect2(-100.0, -100.0, 4000.0, 400.0)
	for i: int in 40:
		over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	await wait_process_frames(2)
	var drawn: Array[int] = [0]
	for art: StreetUmbrellaArt in over.get_children():
		@warning_ignore("return_value_discarded")
		art.draw.connect(func() -> void: drawn[0] += 1)
	var had: int = over.get_child_count()
	over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	await wait_process_frames(2)
	assert_eq(drawn[0], 0, "carried")
	var heads: Array[Vector2] = []
	for art: StreetUmbrellaArt in over.get_children():
		if art.visible:
			heads.append(art.position)
	assert_eq(heads.size(), over.open.size(), "one each")
	for slot: int in over.open:
		assert_has(heads, Vector2(slot * 32.0, -StreetUmbrellas.HEAD_PX))
	over.step(_crowd(30, SimConst.M_WALK), env, view, 1)
	over.step(_crowd(60, SimConst.M_WALK), env, view, 1)
	assert_eq(over.get_child_count(), had, "used again")


## n45: an umbrella lies over its walker as he is drawn: upright over a full rig and above its
## parts, along the crowd figure's heading otherwise, and shut behind a building.
func test_an_umbrella_follows_how_its_walker_is_drawn() -> void:
	var over: StreetUmbrellas = add_child_autofree(StreetUmbrellas.new())
	var rig: Node2D = autofree(Node2D.new())
	rig.z_index = RigDepthSort.STEP
	over.rig_of = func(slot: int) -> Object: return rig if slot % 2 == 0 else null
	var env: StreetEnv = StreetEnv.new()
	env.rain = 1.0
	var view: Rect2 = Rect2(-100.0, -100.0, 4000.0, 400.0)
	var snap: PackedFloat64Array = _crowd(60, SimConst.M_WALK)
	for i: int in 60:
		snap[i * SimConst.SNAP_STRIDE + 7] = 1.0  # all walking south
	for i: int in 40:
		over.step(snap, env, view, 1)
	for slot: int in over.open:
		var at: Vector2 = Vector2(slot * 32.0, 0.0)
		var lies: Vector2 = at + Vector2(StreetUmbrellas.CROWD_HEAD_PX, 0.0)
		if slot % 2 == 0 or not ViewMode.shared().cards:
			lies = at - Vector2(0.0, StreetUmbrellas.HEAD_PX)
		assert_eq(over.over(slot, at), lies)
	for art: StreetUmbrellaArt in over.get_children():
		if art.visible and art.position.y < 0.0:
			assert_eq(art.z_index, rig.z_index + StreetUmbrellas.OVER_PARTS, "over his parts")
	over.roofed = func(_feet: Vector2, _point: Vector2) -> bool: return true
	for i: int in 10:
		over.step(snap, env, view, 1)
	assert_eq(over.open.size(), 0, "shut behind a building")
