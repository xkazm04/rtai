extends GutTest
## n43 street: the pavement's life. Places hold people clear of walls and road, shots empty them
## behind shutters, quiet brings them back (the replay: test_street_life_replay).


func _table() -> StreetLifeTable:
	return StreetLifeTable.shared()


func test_the_table_names_only_what_exists() -> void:
	var t: StreetLifeTable = _table()
	for id: StringName in t.fronts:
		var f: StreetLifeTable.Front = t.fronts[id]
		assert_true(t.sheets.has(f.sheet), "%s names a sheet" % id)
		for s: StringName in f.scenes:
			assert_true(t.scenes.has(s), "%s: scene %s" % [id, s])
	for id: StringName in t.sheets:
		var sheet: StreetLifeTable.Sheet = t.sheets[id]
		assert_true(ResourceLoader.exists(sheet.path), sheet.path)
		var size: Vector2 = (load(sheet.path) as Texture2D).get_size()
		for o: StreetLifeTable.Opening in sheet.openings:
			assert_true(Rect2(Vector2.ZERO, size).encloses(o.rect), "%s %s" % [id, o.rect])
	for id: StringName in t.scenes:
		for role: StreetLifeTable.Role in t.scenes[id].roles:
			for who: String in role.who:
				assert_true(ResourceLoader.exists(StreetCast.DIR % [who, StreetCast.WALK]), who)


func test_an_alarm_shuts_then_opens_after_quiet() -> void:
	var alarm: StreetAlarm = StreetAlarm.new(_table(), 0.5)
	alarm.hear(0, Vector2.ZERO, 10.0)
	var shut_at: int = -1
	var calm_at: int = -1
	for tick: int in 1200:
		alarm.step(tick)
		if alarm.shut >= 1.0 and shut_at < 0:
			shut_at = tick
		if shut_at >= 0 and alarm.calm() and calm_at < 0:
			calm_at = tick
	assert_between(shut_at, 30, 150)
	assert_gt(calm_at, shut_at + _table().ticks(&"quiet_s"))
	assert_eq(alarm.shut, 0.0)


func test_a_second_shot_keeps_it_shut() -> void:
	var alarm: StreetAlarm = StreetAlarm.new(_table(), 0.0)
	for tick: int in 900:
		if tick % 100 == 0:
			alarm.hear(tick, Vector2.ZERO, 10.0)
		alarm.step(tick)
	assert_eq(alarm.phase, StreetAlarm.Phase.SHUT)


func test_people_run_in_and_come_back() -> void:
	var place: StreetPlace = StreetPlace.new(
		_table(), 41, Vector2(200.0, 20.0), Rect2(0.0, 0.0, 400.0, 40.0)
	)
	place.open_wall(&"door", Rect2(300.0, -60.0, 24.0, 60.0))
	assert_true(place.stage(_table().scenes[&"argument"], 1))
	var env: StreetEnv = StreetEnv.new()
	var hidden_at: int = -1
	for tick: int in 1500:
		env.tick = tick
		if tick == 100:
			place.hear(tick, Vector2(200.0, 200.0))
		place.step(env)
		var gone: bool = place.people.all(func(p: StreetPerson) -> bool: return p.hidden())
		if gone and hidden_at < 0:
			hidden_at = tick
	assert_between(hidden_at, 110, 420)
	for p: StreetPerson in place.people:
		assert_false(p.hidden())
		assert_eq(p.state, StreetPerson.State.LOOP)


func test_some_stop_to_look_where_it_happened() -> void:
	var lookers: int = 0
	for key: int in 6:
		var place: StreetPlace = StreetPlace.new(
			_table(), 41 + key * 7, Vector2(200.0, 20.0), Rect2(0.0, 0.0, 400.0, 40.0)
		)
		place.open_wall(&"door", Rect2(200.0, -60.0, 24.0, 60.0))
		assert_true(place.stage(_table().scenes[&"argument"], 1))
		var env: StreetEnv = StreetEnv.new()
		var looked: Dictionary[StreetPerson, bool] = {}
		for tick: int in 1500:
			env.tick = tick
			if tick == 100:
				place.hear(tick, Vector2(200.0, 500.0))
			place.step(env)
			for p: StreetPerson in place.people:
				if p.state == StreetPerson.State.GAPE and p.pose == &"hush":
					looked[p] = p.face == 2
		assert_false(looked.values().has(false), "toward the shots, south")
		lookers += looked.size()
	assert_between(lookers, 3, 11)


func test_a_gun_on_the_pavement_empties_it_before_any_shot() -> void:
	for open_street: bool in [true, false]:
		var place: StreetPlace = StreetPlace.new(
			_table(), 41, Vector2(200.0, 20.0), Rect2(0.0, 0.0, 400.0, 40.0)
		)
		place.open_wall(&"door", Rect2(300.0, -60.0, 24.0, 60.0))
		assert_true(place.stage(_table().scenes[&"argument"], 1))
		var life: StreetLife = autofree(StreetLife.new())
		life.places = [place] as Array[StreetPlace]
		life.env.open_street = open_street
		life.ears.threats = PackedVector2Array([Vector2(200.0, 120.0)])
		life.env.foes = life.ears.threats
		for tick: int in 200:
			life.env.tick = tick
			life.step()
		for p: StreetPerson in place.people:
			assert_eq(p.hidden(), open_street, "behind the gauntlet's parapet they wait")


func test_nobody_stays_within_rivets_reach() -> void:
	var place: StreetPlace = StreetPlace.new(
		_table(), 41, Vector2(300.0, 20.0), Rect2(0.0, 0.0, 600.0, 40.0)
	)
	assert_true(place.stage(_table().scenes[&"argument"], 1, 300.0))
	var env: StreetEnv = StreetEnv.new()
	env.rivet = Vector2(300.0, 24.0)
	for tick: int in 180:
		env.tick = tick
		place.step(env)
	for p: StreetPerson in place.people:
		assert_gt(p.pos.distance_to(env.rivet), 2.0 * SimConst.PX_PER_M)


func test_pigeons_go_up_at_a_shot_and_come_down_after() -> void:
	var alarm: StreetAlarm = StreetAlarm.new(_table(), 0.5)
	var flock: StreetFlock = StreetFlock.new(Vector2(100.0, 100.0), 7)
	var env: StreetEnv = StreetEnv.new()
	var highest: float = 0.0
	for tick: int in 1500:
		env.tick = tick
		if tick == 60:
			assert_eq(flock.state, StreetFlock.State.DOWN)
			alarm.hear(tick, Vector2(300.0, 100.0), 8.0)
		alarm.step(tick)
		flock.step(env, alarm)
		highest = maxf(highest, flock.birds[0].z)
	assert_gt(highest, 80.0)
	assert_eq(flock.state, StreetFlock.State.DOWN)
	for b: StreetFlock.Bird in flock.birds:
		assert_eq(b.z, 0.0)
		assert_lt(b.pos.distance_to(Vector2(100.0, 100.0)), 60.0)


func test_gauntlet_people_keep_off_the_road_and_the_parapets() -> void:
	var data: DataTable = DataTable.open("res://data/tables/gauntlet.json", "gtai.gauntlet/1")
	assert_true(data.ok(), "; ".join(data.errors()))
	var rng: RngRegistry = RngRegistry.new(3)
	var street: GauntletStreet = GauntletStreet.new(rng)
	var env: StreetEnv = StreetEnv.new()
	for block: GauntletSegment in street.window:
		var road: Rect2 = block.road_bounds(0.0)
		for place: StreetPlace in StreetGauntletPlan.places(_table(), block):
			for tick: int in range(0, 600, 5):
				env.tick = tick
				place.step(env)
				for p: StreetPerson in place.people:
					var y: float = p.pos.y / 32.0
					assert_true(y < road.position.y - 1.0 or y > road.end.y + 1.0)


func test_the_flag_is_off_by_default() -> void:
	assert_false(StreetLife.on())
	assert_null(StreetLife.mount_street(null, null, null))
