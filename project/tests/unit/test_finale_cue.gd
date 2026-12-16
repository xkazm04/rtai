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


func test_repeat_and_rewind_are_absolute_and_settle() -> void:
	for family: StringName in FAMILIES:
		var action: StringName = FAMILIES[family][0]
		var cue: FinaleCue = _cue(&"robot_gunner", action, Vector2.UP)
		var start: Transform2D = FinaleAccent.pose(cue, 0)
		var first: Transform2D = FinaleAccent.pose(cue, 6)
		assert_eq(start, Transform2D.IDENTITY)
		assert_ne(start, first)
		assert_eq(FinaleAccent.pose(cue, 90), start)
		assert_eq(FinaleAccent.pose(cue, 6), first)
