extends GutTest
## n43 street: the pavement's life. The sim cannot tell it is there, places hold people clear of
## walls and road, shots empty them behind shutters, quiet brings them back.

const TICKS: int = 1900

var _actions: Array[StringName] = []


func before_all() -> void:
	_actions = InputMap.get_actions()


## A street session adds its actions to the InputMap: take them out again (no leak).
func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)


func _table() -> StreetLifeTable:
	return StreetLifeTable.shared()


## A bot's street run, recorded; `watched` steps a StreetLife beside it every tick.
func _run(watched: bool, counts: Dictionary) -> ReplayLog:
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 1
	var pilot: GauntletTestPlayer = GauntletTestPlayer.new()
	pilot.configure(&"average", &"greedy", 1)
	var session: GauntletSession = GauntletSession.open_street(bus, data, run, pilot)
	pilot.bind(run, session)
	var waves: GauntletWaves = GauntletWaves.attach(session, run, pilot, 1)
	session.world.loop().start_recording()
	var life: StreetLife = null
	if watched:
		life = StreetLife.new()
		life.tick_of = func() -> int: return session.tick()
		life.rivet_of = func() -> Vector2: return session.stage.arena.rivet.pos * 32.0
		life.ears.listen(session.stage.arena)
		life.set_meta(&"blocks", StreetBlocks.new(life, session.street))
	for tick: int in TICKS:
		session.step()
		if life != null:
			@warning_ignore("return_value_discarded")
			life.advance()
			_count(life, counts)
	var log_of: ReplayLog = session.world.loop().finish_recording()
	counts["kills"] = session.stage.arena.kills
	counts["done"] = waves.done
	session.close()
	if life != null:
		life.cast.free()
		life.free()
	bus.free()
	data.free()
	return log_of


static func _count(life: StreetLife, counts: Dictionary) -> void:
	var out: int = 0
	var shut: int = 0
	for p: StreetPlace in life.places:
		for who: StreetPerson in p.people:
			out += 1 if not who.hidden() else 0
		shut += 1 if p.alarm.shut >= 1.0 else 0
	var most: int = counts.get("most_out", 0)
	counts["most_out"] = maxi(most, out)
	var shuts: int = counts.get("most_shut", 0)
	counts["most_shut"] = maxi(shuts, shut)
	counts["out"] = out
	counts["shut"] = shut
	var line: Array = counts.get_or_add("line", [])
	if life.env.tick % 60 == 0:
		line.append("%d:%d/%d" % [life.env.tick / 60, out, shut])


func test_a_replay_is_the_same_with_the_street_alive() -> void:
	var counts: Dictionary = {}
	var with_life: ReplayLog = _run(true, counts)
	var without: ReplayLog = _run(false, {})
	assert_eq(with_life.first_divergence(without), "")
	var out: int = counts.get("most_out", 0)
	assert_gt(out, 6, "people were out")
	var shut: int = counts.get("most_shut", 0)
	assert_gt(shut, 0, "a front shut during the fight")
	var back: int = counts["out"]
	assert_gt(back * 2, out, "they came back after the last kill")
	var still_shut: int = counts["shut"]
	assert_eq(still_shut, 0, "and the fronts opened")
	Log.info("street_life", str(counts))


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
