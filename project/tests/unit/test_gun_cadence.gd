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
	var flags: PackedStringArray = ["--gun-cadence=" + profile]
	if bot:
		@warning_ignore("return_value_discarded")
		flags.append("--bot=average")
	LaunchArgs.parse(flags)
	var arena: CombatArena = _arena()
	var guns: StageGuns = StageGuns.make(RngRegistry.new(9).stream(&"quest_guns"))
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


func test_last_partial_burst_finishes_the_magazine_and_returns_gloria() -> void:
	LaunchArgs.parse(["--gun-cadence=new"])
	var arena: CombatArena = _arena()
	arena.rifle_drops.append(arena.rivet.pos)
	assert_true(arena.grab_rifle(1.0))
	var shots: Array[int] = _shot_ticks(arena, 392)
	assert_eq(shots.size(), 30)
	assert_eq(shots.slice(-2), [385, 391])
	assert_eq(arena.rifle_ammo, 0)
	assert_eq(arena.rivet.weapon, &"gloria")


func test_rifle_bursts_count_from_full_even_with_an_odd_capacity() -> void:
	var w: CombatTuning.Weapon = CombatTuning.shipped().weapon(&"assault-rifle")
	w.magazine = 7
	for remaining: int in [6, 5, 4, 2, 1, 0]:
		assert_eq(GunCadence.rifle_delay(w, remaining, false), 6)
	assert_eq(GunCadence.rifle_delay(w, 3, false), 37)


func test_a_single_round_burst_always_uses_the_full_recovery() -> void:
	var w: CombatTuning.Weapon = CombatTuning.shipped().weapon(&"assault-rifle")
	w.burst = 1
	assert_eq(GunCadence.rifle_delay(w, 29, false), 37)
	assert_eq(GunCadence.rifle_delay(w, 29, true), 37)


func test_machine_pistol_keeps_firing_while_held_at_its_selected_rate() -> void:
	for profile: String in ["old", "new"]:
		LaunchArgs.parse(["--gun-cadence=" + profile])
		var arena: CombatArena = _arena()
		arena.gun = GunHand.make(WeaponTable.shipped(), &"machine_pistol", arena._rng)
		assert_eq(_shot_ticks(arena, 60).size(), 15 if profile == "old" else 10)


func test_default_arena_rifle_waits_after_four_rounds() -> void:
	LaunchArgs.parse([])
	var arena: CombatArena = _arena()
	arena.rifle_drops.append(arena.rivet.pos)
	assert_true(arena.grab_rifle(1.0))
	assert_eq(_shot_ticks(arena, 56), [0, 6, 12, 18, 55])


func test_default_uses_the_measured_light_rates() -> void:
	LaunchArgs.parse([])
	var table: WeaponTable = WeaponTable.shipped()
	assert_eq(table.weapon(&"pistol").interval_ticks, 24)
	assert_eq(table.weapon(&"machine_pistol").interval_ticks, 6)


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
