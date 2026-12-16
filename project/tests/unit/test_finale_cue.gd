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
