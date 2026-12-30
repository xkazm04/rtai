extends GutTest
## n43 light: the boss rooms' light (boss_rooms.json, BossRoom, RoomLamp).


func before_each() -> void:
	LightN43.forced = 1


func after_each() -> void:
	LightN43.forced = -1


func test_every_boss_arena_has_a_light_for_every_phase_of_its_boss() -> void:
	for id: StringName in [&"king", &"kronk", &"torque", &"krump", &"servo"]:
		var spec: BossSpec = BossSpec.shipped(id)
		var rows: Array[Dictionary] = BossRoom.phases_of(spec.arena.id)
		assert_eq(rows.size(), spec.phases.size(), "%s: one light a phase" % id)
		for i: int in mini(rows.size(), spec.phases.size()):
			assert_eq(str(rows[i]["id"]), String(spec.phases[i].id), "%s phase %d" % [id, i + 1])


func test_every_row_names_a_grade_a_kind_and_a_parked_car_that_exist() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	for id: StringName in [&"king", &"kronk", &"torque", &"krump", &"servo"]:
		var arena: BossSpec.Arena = BossSpec.shipped(id).arena
		for phase: Dictionary in BossRoom.phases_of(arena.id):
			assert_true(layer.grades.has(StringName(str(phase["grade"]))), "%s grade" % id)
			for row: Dictionary in phase["lights"]:
				var l: RoomLamp = RoomLamp.of(row)
				assert_true(layer.kinds.has(l.kind), "%s: kind %s" % [id, l.kind])
				assert_lt(l.car, arena.parked.size(), "%s: car %d is parked there" % [id, l.car])


func test_no_phase_leaves_the_fight_in_the_dark() -> void:
	for id: StringName in [&"king", &"kronk", &"torque", &"krump", &"servo"]:
		for phase: Dictionary in BossRoom.phases_of(BossSpec.shipped(id).arena.id):
			var on_them: int = 0
			for row: Dictionary in phase["lights"]:
				var l: RoomLamp = RoomLamp.of(row)
				on_them += int(l.follow != &"" and l.after == 0)
				var radius: float = _kinds()[l.kind]["radius_m"]
				if l.follow == &"mid":  # its swing never leaves a fighter 5 m off the middle dark
					assert_lt(l.sway_m.length() + 5.0, radius, "%s %s" % [id, phase["id"]])
			assert_gt(on_them, 0, "%s %s: a light stays on the fight" % [id, phase["id"]])


## The photosensitivity limit (WCAG 2.3.1): three flashes in any second; a muzzle light is one.
func test_every_phase_has_one_high_light_that_throws_the_shadows() -> void:
	for id: StringName in [&"king", &"kronk", &"torque", &"krump", &"servo"]:
		for phase: Dictionary in BossRoom.phases_of(BossSpec.shipped(id).arena.id):
			var kinds: PackedStringArray = PackedStringArray()
			var lights: Array = phase["lights"]
			for row: Dictionary in lights:
				@warning_ignore("return_value_discarded")
				kinds.append(str(row["kind"]))
			assert_true("room_source" in kinds, "%s %s" % [id, phase["id"]])


func test_no_room_flashes_more_than_once_a_second() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	for id: StringName in [&"king", &"kronk", &"torque", &"krump", &"servo"]:
		for phase: Dictionary in BossRoom.phases_of(BossSpec.shipped(id).arena.id):
			var periods: Dictionary[float, bool] = {}
			for row: Dictionary in phase["lights"]:
				var l: RoomLamp = RoomLamp.of(row)
				var hz: float = layer.kinds[l.kind]["flicker_hz"]
				assert_eq(hz, 0.0, "%s: %s does not strobe" % [id, l.kind])
				if l.blink_s > 0.0:
					periods[l.blink_s] = true
			assert_lte(periods.size(), 1, "%s %s: one alarm, all in step" % [id, phase["id"]])
			for s: float in periods:
				assert_gte(s, 1.0, "%s %s" % [id, phase["id"]])


func test_reduced_motion_holds_every_light_steady() -> void:
	var l: RoomLamp = RoomLamp.of(
		{"kind": "room_hazard", "at": [1.0, 0.0], "blink_s": 1.2, "sway_m": [3.0, 1.0]}
	)
	assert_false(l.lit(50), "an alarm goes off half the time")
	l.hold()
	for i: int in 120:
		l.step(1, Vector2.ZERO, {})
		assert_true(l.lit(i))
	assert_eq(l.spot(), Vector2(1, 0))


func test_a_following_light_lags_and_then_arrives() -> void:
	var l: RoomLamp = RoomLamp.of(
		{"kind": "room_key", "at": [0.0, 0.0], "follow": "boss", "speed_mps": 6.0}
	)
	var who: Dictionary[StringName, Vector2] = {&"boss": Vector2.ZERO}
	l.step(1, Vector2.ZERO, who)
	who[&"boss"] = Vector2(6, 0)
	l.step(1, Vector2.ZERO, who)
	assert_lte(l.spot().x, 6.0 * SimClock.TICK_DT + 0.001, "never faster than its speed")
	for i: int in 240:
		l.step(1, Vector2.ZERO, who)
	assert_almost_eq(l.spot(), Vector2(6, 0), Vector2.ONE * 0.05)


func test_a_searchlight_turns_no_faster_than_its_motor() -> void:
	var l: RoomLamp = RoomLamp.of(
		{"kind": "room_beam", "at": [0.0, 0.0], "deg": 0.0, "aim": "rivet", "turn_dps": 45.0}
	)
	var who: Dictionary[StringName, Vector2] = {&"rivet": Vector2(0, 10)}
	l.step(1, Vector2.ZERO, who)
	assert_lte(l.angle(), deg_to_rad(45.0) * SimClock.TICK_DT + 0.0001)
	for i: int in 300:
		l.step(1, Vector2.ZERO, who)
	assert_almost_eq(l.angle(), PI * 0.5, 0.02)


func test_a_room_tint_is_neutral_by_day_and_leaves_the_old_grades_alone() -> void:
	var layer: LightLayer = autofree(LightLayer.new())
	for id: StringName in [&"day", &"dusk", &"rain", &"night"]:
		layer.set_grade(id)
		var lean: float = layer.grade_material().get_shader_parameter(&"warmth")
		assert_eq(lean, 0.0, "%s" % id)
	layer.set_grade(&"room_cold")
	var warmth: float = layer.grade_material().get_shader_parameter(&"warmth")
	assert_lt(warmth, 0.0, "a cold room leans cool")


func test_a_phase_change_brings_the_next_light_up_and_keeps_the_one_that_followed() -> void:
	var room: BossRoom = _room(&"king", false)
	_run(room, 2)
	assert_eq(room.shown, 0)
	assert_eq(room.lights.grade, &"room_dusk")
	var spot: int = room.lamps[0].handle
	assert_gt(spot, -1, "the follow-spot is lit at once")
	room.hook.fight.state = BossFight.State.TRANSITION
	_run(room, 1)
	assert_eq(room.shown, 1, "the court's light comes up through the change")
	assert_eq(room.lamps[0].handle, spot, "the King's spot stays on him")


func test_the_street_gets_its_sky_back_after_he_falls() -> void:
	var room: BossRoom = _room(&"king", true)
	_run(room, 120)
	assert_eq(room.lights.grade, &"room_dusk")
	for l: RoomLamp in room.lamps:
		assert_ne(l.follow, &"", "no fixed light on a street")
	room.hook.fight.state = BossFight.State.DEFEATED
	_run(room, 180 + 100)
	assert_eq(room.lights.grade, &"day")
	assert_eq(room.lights.pool.used.count(1), 0, "every light is given back")


func test_the_flag_off_mounts_nothing() -> void:
	LightN43.forced = 0
	var page: PrintStage = autofree(PrintStage.new())
	var before: int = page.get_child_count()
	BossRoom.mount(null, page, null, BossHook.new())
	assert_eq(page.get_child_count(), before)


func _kinds() -> Dictionary[StringName, Dictionary]:
	var layer: LightLayer = autofree(LightLayer.new())
	return layer.kinds


func _room(id: StringName, street: bool) -> BossRoom:
	var spec: BossSpec = BossSpec.shipped(id)
	var hook: BossHook = BossHook.new()
	hook.embedded = street
	hook.fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(4, 0))
	hook.fight.start()
	var room: BossRoom = BossRoom.new()
	room.hook = hook
	room.lights = LightLayer.new()
	add_child_autofree(room.lights)
	room.phases = BossRoom.phases_of(spec.arena.id)
	add_child_autofree(room)
	return room


func _run(room: BossRoom, ticks: int) -> void:
	for i: int in ticks:
		room.hook.fight._tick += 1
		room._process(0.0)
		room.lights.step(room.hook.fight.now(), Vector2.ZERO)


func test_kronks_sedan_stands_in_no_planter() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = [Rect2(78.8, -27.4, 2.4, 0.8)]
	var at: Vector2 = Vector2(80.0, -26.0)
	assert_eq(BossFloor.clear_of(walls, at, Vector2.RIGHT), at, "off: where the table says")
	LaunchArgs.parse(PackedStringArray(["--free-spot-n45=on"]))
	var got: Vector2 = BossFloor.clear_of(walls, at, Vector2.RIGHT)
	assert_eq(got.y, at.y)
	assert_between(absf(got.x - at.x), 4.0, 5.0)
	assert_eq(BossFloor.clear_of(walls, Vector2(90.0, -26.0), Vector2.RIGHT), Vector2(90.0, -26.0))
	LaunchArgs.parse()
