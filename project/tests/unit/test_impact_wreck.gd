extends GutTest
## n39 impact, round 2: a robot's wreck goes on for a second after the kill, by its kind
## (WreckBeats, fx_wreck_beats.json): booked on the kill, landed when due, never for a human, a
## boss or a body blown apart, the same every time.

var _got: Array[StringName] = []
var _at: Array[Vector2] = []


func before_each() -> void:
	_got.clear()
	_at.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), bus, rng)


func _beats(arena: CombatArena) -> WreckBeats:
	var w: WreckBeats = WreckBeats.attach(arena, WreckTable.shipped())
	@warning_ignore("return_value_discarded")
	w.beat.connect(
		func(kind: StringName, at: Vector2, _dir: Vector2) -> void:
			_got.append(kind)
			_at.append(at)
	)
	return w


func _robot(arena: CombatArena, archetype: StringName) -> Fighter:
	var h: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(3.0, 0.0))
	h.machine = true
	h.archetype = archetype
	return h


func _kill(arena: CombatArena, h: Fighter, kind: StringName = &"shot") -> void:
	arena.kill_landed.emit(h, &"pistol", Vector2.RIGHT, h.pos, kind)


func test_the_table_loads_and_every_beat_names_a_row_of_the_impact_table() -> void:
	var t: WreckTable = WreckTable.shipped()
	assert_true(t.errors.is_empty(), ", ".join(t.errors))
	var rows: ImpactTable = ImpactTable.shipped()
	for kind: StringName in t.rows:
		var last: int = -1
		for b: WreckTable.Beat in t.plan(kind):
			assert_true(rows.rows.has(b.row), "%s names %s" % [kind, b.row])
			assert_gt(b.at_ticks, last, "%s: beats in order" % kind)
			last = b.at_ticks
			var row: ImpactTable.Row = rows.rows[b.row]
			assert_eq(row.stop_ticks, 0, "a wreck never holds the frame")
			assert_eq(row.feel_class, &"", "and never moves the camera")
			assert_lte(row.cues.size(), 1, "one quiet cue at most")


func test_a_robot_s_kill_books_its_kind_s_beats_and_they_land_when_due() -> void:
	var arena: CombatArena = _arena()
	var w: WreckBeats = _beats(arena)
	var h: Fighter = _robot(arena, &"robot_gunner")
	var plan: Array[WreckTable.Beat] = w.table.plan(&"robot_gunner")
	arena.tick = 100
	_kill(arena, h)
	assert_eq(w.due.size(), plan.size())
	w.step(100 + plan[0].at_ticks - 1)
	assert_eq(_got.size(), 0, "not before its tick")
	w.step(100 + plan[0].at_ticks)
	assert_eq(_got, [plan[0].row] as Array[StringName])
	assert_almost_eq(_at[0].x, h.pos.x + plan[0].along_m, 1e-5, "along the killing blow")
	var across: float = Vector2.RIGHT.orthogonal().y * plan[0].side_m
	assert_almost_eq(_at[0].y, h.pos.y + across, 1e-5, "and across it")
	w.step(100 + 600)
	assert_eq(_got.size(), plan.size())
	assert_true(w.due.is_empty())
	assert_eq(w.booked[&"robot_gunner"], 1)


func test_the_gunner_spins_down_in_growing_gaps() -> void:
	var gaps: Array[int] = []
	var last: int = 0
	for b: WreckTable.Beat in WreckTable.shipped().plan(&"robot_gunner"):
		if b.row == &"wreck_sputter":
			gaps.append(b.at_ticks - last)
			last = b.at_ticks
	assert_gt(gaps.size(), 3)
	for i: int in range(2, gaps.size()):
		assert_gt(gaps[i], gaps[i - 1], "each cough later than the one before")


func test_each_street_kind_dies_its_own_way() -> void:
	var t: WreckTable = WreckTable.shipped()
	var seen: Dictionary[String, StringName] = {}
	var kinds: Array[StringName] = [
		&"robot_thug", &"robot_gunner", &"shield_robot", &"pouncer", &"winch", &"lobber"
	]
	for kind: StringName in kinds:
		var key: String = ""
		for b: WreckTable.Beat in t.plan(kind):
			key += "%s@%d " % [b.row, b.at_ticks]
		assert_false(seen.has(key), "%s dies like %s" % [kind, seen.get(key, &"")])
		seen[key] = kind
	assert_eq(t.plan(&"shield_robot")[0].row, &"wreck_plate", "the shield drops first")
	assert_eq(t.plan(&"some_new_robot").size(), t.plan(WreckTable.DEFAULT).size())


func test_nothing_for_a_human_a_boss_or_a_body_blown_apart() -> void:
	var arena: CombatArena = _arena()
	var w: WreckBeats = _beats(arena)
	var cop: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	_kill(arena, cop)
	var blown: Fighter = _robot(arena, &"robot_thug")
	_kill(arena, blown, &"blown")
	var boss: Fighter = _robot(arena, &"robot_thug")
	boss.kind = Fighter.Kind.BOSS
	boss.brain_owned = true
	_kill(arena, boss)
	_kill(arena, _robot(arena, &"war_machine"))
	assert_true(w.due.is_empty())


func test_a_shock_wave_s_kills_never_book_past_the_cap() -> void:
	var arena: CombatArena = _arena()
	var w: WreckBeats = _beats(arena)
	for n: int in 30:
		_kill(arena, _robot(arena, &"pouncer"))
	assert_eq(w.due.size(), w.table.max_due)


func test_the_same_kill_plays_the_same_beats() -> void:
	var runs: Array[PackedVector2Array] = []
	for run: int in 2:
		var arena: CombatArena = _arena()
		var w: WreckBeats = _beats(arena)
		_kill(arena, _robot(arena, &"pouncer"))
		var dirs: PackedVector2Array = PackedVector2Array()
		for d: WreckBeats.Due in w.due:
			@warning_ignore("return_value_discarded")
			dirs.append(d.dir)
		runs.append(dirs)
	var first: PackedVector2Array = runs[0]
	var second: PackedVector2Array = runs[1]
	assert_gt(first.size(), 3)
	assert_true(first == second, "no RNG: a film is repeatable")


func test_the_layer_lands_a_wreck_s_beats() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	arena.tick = 10
	_kill(arena, _robot(arena, &"shield_robot"))
	arena.tick = 14
	fx.wrecks.step(arena.tick)
	assert_eq(fx.answered[&"wreck_plate"], 1)
	assert_gt(fx.bursts[0].row.chip_size_k, 1.0, "the dropped plate is one big piece")


func test_a_beat_that_would_sit_on_rivet_s_card_is_dropped() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	var r: Fighter = arena.rivet
	assert_true(RivetCard.on_rivet(r, r.pos + Vector2(0.0, -1.2)), "his chest")
	assert_false(RivetCard.on_rivet(r, r.pos + Vector2(1.0, -1.2)), "beside him")
	assert_false(RivetCard.on_rivet(r, r.pos + Vector2(0.0, 0.5)), "in front of his boots")
	fx._on_wreck(&"wreck_short", r.pos + Vector2(0.1, -0.6), Vector2.UP)  # he stands on it
	assert_eq(fx.bursts.size(), 0)
	fx._on_wreck(&"wreck_short", r.pos + Vector2(1.4, 0.2), Vector2.UP)
	assert_eq(fx.bursts.size(), 1)
