extends GutTest


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	return CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))


func _shot_ticks(arena: CombatArena, ticks: int, release: int = -1) -> Array[int]:
	var shots: Array[int] = []
	for tick: int in ticks:
		if tick != release and arena.rivet_fire(Vector2.RIGHT):
			shots.append(tick)
		arena.step(tick)
	return shots


func _quest_pistol(profile: String, bot: bool = false) -> CombatArena:
	LaunchArgs.parse(["--gun-cadence=" + profile])
	var arena: CombatArena = _arena()
	var guns: StageGuns = StageGuns.make(RngRegistry.new(9).stream(&"quest_guns"))
	if bot:
		guns.tap = true
	arena.rivet.weapon = &"pistol"
	guns.sync(arena)
	return arena


func test_quest_player_releases_to_fire_again_and_bot_keeps_tapping() -> void:
	assert_eq(_shot_ticks(_quest_pistol("old"), 52, 48), [0, 15, 30, 45])
	assert_eq(_shot_ticks(_quest_pistol("new"), 52, 48), [0, 49])
	assert_eq(_shot_ticks(_quest_pistol("new", true), 52), [0, 24, 48])


func test_rifle_held_shot_ticks_and_a_fresh_pickup() -> void:
	for profile: String in ["old", "new"]:
		LaunchArgs.parse(["--gun-cadence=" + profile])
		var arena: CombatArena = _arena()
		arena.rifle_drops.append(arena.rivet.pos)
		assert_true(arena.grab_rifle(1.0))
		var expected: Array = [0, 6, 12, 18, 55, 61]
		if profile == "old":
			expected = [0, 6, 12, 18, 24, 30, 36, 42, 48, 54, 60]
		assert_eq(_shot_ticks(arena, 62, 3), expected)
		arena.rifle_drops.append(arena.rivet.pos)
		assert_true(arena.grab_rifle(1.0))
		assert_eq(arena.rifle_ammo, 30)
		arena.rivet.cooldown = 0
		assert_eq(_shot_ticks(arena, 19), [0, 6, 12, 18])


func test_only_the_two_light_guns_change_their_table_intervals() -> void:
	var expected: Dictionary[StringName, Vector2i] = {
		&"pistol": Vector2i(15, 24), &"machine_pistol": Vector2i(4, 6)
	}
	LaunchArgs.parse(["--gun-cadence=old"])
	var old: WeaponTable = WeaponTable.shipped()
	LaunchArgs.parse(["--gun-cadence=new"])
	var fresh: WeaponTable = WeaponTable.shipped()
	for id: StringName in old.order:
		var pair: Vector2i = Vector2i(
			old.weapon(id).interval_ticks, fresh.weapon(id).interval_ticks
		)
		var want: Vector2i = expected.get(id, Vector2i(pair.x, pair.x))
		assert_eq(pair, want, String(id))
	assert_eq(fresh.weapon(&"gloria").interval_ticks, 24)
	assert_eq(fresh.weapon(&"ray_gun").interval_ticks, 6)
	assert_eq(fresh.weapon(&"homing_shard").interval_ticks, 8)
	assert_eq(fresh.weapon(&"hand_cannon").interval_ticks, 50)
