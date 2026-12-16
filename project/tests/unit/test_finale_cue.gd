extends GutTest
## Match the gameplay ids to motion families. An art alias may differ from the live id.
## No reading the arena's RNG and no animation progress from rendered frames.

const FAMILIES: Dictionary[StringName, Array] = {
	&"impact":
	[&"pistol", &"machine_pistol", &"assault-rifle", &"assault_rifle", &"gloria", &"gatling"],
	&"heavy": [&"hand_cannon", &"rocket_launcher", &"mini_nuke"],
	&"claw": [&"claw"],
	&"blade": [&"katana", &"plasma_sword", &"chainsaw"],
	&"electric": [&"electro_gun", &"electro_baton", &"claw_shock"],
	&"fire": [&"molotov", &"burn", &"flamethrower"],
	&"energy": [&"plasma_rifle", &"ray_gun", &"homing_shard"],
}


func _cue(actor: StringName, weapon: StringName, vel: Vector2 = Vector2.ZERO) -> FinaleCue:
	var e: KillEvent = KillEvent.make(9, Vector2(4, 5), Vector2.LEFT, weapon)
	e.archetype = actor
	return FinaleCue.capture(e, vel, 71)


func test_all_sources_resolve_by_actor_and_last_speed() -> void:
	var variants: Dictionary[StringName, bool] = {}
	for family: StringName in FAMILIES:
		for weapon: StringName in FAMILIES[family]:
			for actor: StringName in FinaleCue.HUMANS + FinaleCue.MACHINES:
				var stand: FinaleCue = _cue(actor, weapon)
				var run: FinaleCue = _cue(actor, weapon, Vector2.RIGHT * 3.2)
				assert_eq(stand.family, family, weapon)
				assert_false(stand.carried)
				assert_eq(run.carried, actor != &"sentry_turret")
				variants[stand.name_of()] = true
				variants[run.name_of()] = true
	assert_eq(variants.size(), 28 + 7)


func test_quest_boss_and_nonplayer_routes_are_unclaimed() -> void:
	for id: StringName in [&"appliance_warden", &"war_machine", &"sergeant_mulroney", &""]:
		assert_null(_cue(id, &"pistol"))
	for action: StringName in [&"car_ram", &"car_blast", &"deploy_dent", &"ohm_bolt", &""]:
		assert_null(_cue(&"contractor", action))


func test_vertical_contact_uses_the_last_facing_for_the_side() -> void:
	var e: KillEvent = KillEvent.make(3, Vector2.ZERO, Vector2.DOWN, &"claw")
	e.archetype = &"robot_gunner"
	for side: float in [-1.0, 1.0]:
		e.facing = Vector2(side, 0)
		var cue: FinaleCue = FinaleCue.capture(e, Vector2.ZERO, 37)
		assert_eq(cue.side, -side)
		assert_eq(cue.forward, Vector2.DOWN)
		assert_eq(cue.at_tick, 37)


func _trace(cue: FinaleCue) -> Array[float]:
	var track: Array[float] = []
	for t: int in FinaleMotion.SPAN + 1:
		var pose: FinaleMotion = FinaleMotion.sample(cue, t)
		track.append_array(
			[pose.turn, pose.shift.x, pose.shift.y, pose.dip, pose.fold, pose.heading]
		)
	return track


func test_repeat_and_rewind_are_absolute_and_settle() -> void:
	for family: StringName in FAMILIES:
		for action: StringName in FAMILIES[family]:
			for actor: StringName in [&"robot_gunner", &"patrol_cop", &"sentry_turret"]:
				var cue: FinaleCue = _cue(actor, action, Vector2.UP * 4.0)
				var first: FinaleMotion = FinaleMotion.sample(cue, 0)
				var end: FinaleMotion = FinaleMotion.sample(cue, 100)
				assert_eq(first.shift, Vector2.ZERO)
				assert_eq(first.turn, 0.0)
				assert_eq(first.dip, 0.0)
				assert_lt(first.fold, 0.0)
				assert_eq(end.fold, 1.0)
				assert_eq(end.turn, 0.0)
				assert_eq(end.dip, 0.0)
				assert_eq(_trace(cue), _trace(cue))


func test_twenty_eight_tracks_and_bolted_base() -> void:
	var all: Array[Array] = []
	for family: StringName in FAMILIES:
		var action: StringName = FAMILIES[family][0]
		var fixed: FinaleCue = _cue(&"sentry_turret", action, Vector2.UP)
		for t: int in FinaleMotion.SPAN + 1:
			var m: FinaleMotion = FinaleMotion.sample(fixed, t)
			assert_eq(m.shift, Vector2.ZERO)
			assert_eq(m.turn, 0.0)
			assert_eq(m.dip, 0.0)
		for actor: StringName in [&"robot_gunner", &"patrol_cop"]:
			for vel: Vector2 in [Vector2.ZERO, Vector2.RIGHT * 3.2]:
				var track: Array[float] = _trace(_cue(actor, action, vel))
				assert_false(all.has(track), "%s %s %s" % [actor, action, vel])
				all.append(track)
	assert_eq(all.size(), 28)


func test_all_twenty_falls_and_sixty_eight_signatures_are_measured() -> void:
	FinaleRegistration.warm()
	assert_eq(FinaleRegistration._sheets.size(), 88)
	for id: StringName in FinaleRegistration._sheets:
		var sheet: FinaleRegistration.Sheet = FinaleRegistration._sheets[id]
		assert_true(sheet.ink.size() in [15, 20, 25], id)
		assert_eq(sheet.ink.size(), sheet.boxes.size())
		for j: int in sheet.ink.size():
			var box: Rect2 = sheet.boxes[j]
			assert_true(box.has_area())
			assert_true(box.has_point(sheet.ink[j]), "%s row %d" % [id, j])


func test_registered_mid_fall_keeps_the_same_body_and_lands_exactly() -> void:
	FinaleRegistration.warm()
	var sheet: FinaleRegistration.Sheet = FinaleRegistration._sheets[&"riot_cop_p70"]
	var grid: Sprite2D = Sprite2D.new()
	grid.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/" + sheet.file)
	grid.hframes = 5
	grid.vframes = 5
	grid.scale = Vector2.ONE * 0.3
	var reg: FinaleRegistration = FinaleRegistration.new()
	reg._sheet = sheet
	reg._rect = grid.get_rect()
	reg._scale = grid.scale
	reg._standing = Vector2.UP * 30
	reg._last = 20
	for side: int in [0, 1]:
		var f: Vector2i = Vector2i(1, side)
		reg.orient(f)
		assert_true(reg.rest(f).has_point(reg._end))
		grid.flip_h = side == 1
		var prev: Vector2 = reg._standing
		for i: int in 21:
			var u: float = float(i) / 20
			grid.frame_coords = Vector2i(1, roundi(u * 4))
			reg.register_pose(grid, u)
			var ink: Vector2 = (
				grid.position + reg._local(sheet.ink[grid.frame], grid.flip_h) * grid.scale
			)
			assert_lt(ink.distance_to(prev), 14.0, "side %d step %d" % [side, i])
			prev = ink
		assert_lt(grid.position.length(), 0.01)
	grid.free()


func test_reach_is_mirrored_in_the_same_cell_as_the_final_live_drawing() -> void:
	FinaleRegistration.warm()
	var sheet: FinaleRegistration.Sheet = FinaleRegistration._sheets[&"robot_thug_p70"]
	var grid: Sprite2D = Sprite2D.new()
	grid.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/robot_thug_attack.png")
	grid.hframes = 5
	grid.vframes = 4
	grid.frame_coords = Vector2i(2, 2)
	var right: Vector2 = sheet.lead(grid, Vector2.ZERO)
	grid.flip_h = true
	var left: Vector2 = sheet.lead(grid, Vector2.ZERO)
	assert_gt(absf(right.x), 5.0)
	assert_eq(right.x, -left.x)
	assert_eq(right.y, left.y)
	grid.free()


func test_single_burst_and_sustained_hits_have_distinct_body_timing() -> void:
	for actor: StringName in [&"robot_thug", &"patrol_cop"]:
		for speed: Vector2 in [Vector2.ZERO, Vector2.LEFT * 2.0]:
			for family: StringName in [&"impact", &"heavy", &"electric", &"blade", &"energy"]:
				var unique: Array[Array] = []
				for id: StringName in FAMILIES[family]:
					var track: Array[float] = _trace(_cue(actor, id, speed))
					if not unique.has(track):
						unique.append(track)
				assert_gte(unique.size(), 3, "%s at %s %s" % [actor, speed, family])


func test_grounded_starts_and_limited_clearance_for_every_source() -> void:
	for family: StringName in FAMILIES:
		for id: StringName in FAMILIES[family]:
			for speed: Vector2 in [Vector2.ZERO, Vector2.RIGHT * 4.0]:
				var cue: FinaleCue = _cue(&"robot_gunner", id, speed)
				var first: FinaleMotion = FinaleMotion.sample(cue, 0)
				assert_eq(first.shift, Vector2.ZERO)
				assert_eq(first.turn, 0.0)
				assert_eq(first.dip, 0.0)
				var within: bool = true
				for age: int in FinaleMotion.SPAN + 1:
					var m: FinaleMotion = FinaleMotion.sample(cue, age)
					within = within and m.lift >= 0.0 and m.lift < 25.0 and absf(m.turn) < 0.8
				assert_true(within, id)
