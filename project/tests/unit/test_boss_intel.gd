extends GutTest
## wk 02 CL-04: BossIntel previews the next boss from the session's composer and rates weapons
## against it from the tables (TypeHint's rule).


func after_each() -> void:
	DamageResist.mode = &""


func _composer(seed_value: int = 7) -> GauntletComposer:
	return GauntletComposer.shipped(RngRegistry.new(seed_value))


func test_next_boss_is_the_war_machine_after_pick_wave_four_and_none_after_two() -> void:
	var composer: GauntletComposer = _composer()
	assert_eq(BossIntel.next_boss(composer, 5), GauntletComposer.BOSS)
	assert_eq(BossIntel.boss_wave(composer, 5), 5)
	assert_eq(BossIntel.next_boss(composer, 3), &"")
	assert_eq(BossIntel.boss_wave(composer, 3), 0)
	assert_eq(BossIntel.next_boss(composer, 4), &"", "lookahead 1 sees only wave 4")
	assert_eq(BossIntel.next_boss(composer, 4, 2), GauntletComposer.BOSS)
	assert_eq(BossIntel.boss_wave(composer, 4, 2), 5)
	assert_eq(BossIntel.next_boss(composer, 10), GauntletComposer.BOSS)
	assert_eq(BossIntel.next_boss(null, 5), &"")


func test_preview_reads_the_composer_without_moving_its_rosters() -> void:
	var composer: GauntletComposer = _composer()
	var before: Array[StringName] = composer.compose(5)
	@warning_ignore("return_value_discarded")
	BossIntel.next_boss(composer, 5)
	assert_eq(composer.compose(5), before)
	assert_eq(composer.compose(5)[0], GauntletComposer.BOSS)


func test_war_machine_reads_chainsaw_effective_and_pins_claw_and_pistol() -> void:
	DamageResist.mode = &"on"
	var boss: StringName = GauntletComposer.BOSS
	assert_eq(BossIntel.rate(boss, &"chainsaw"), TypeHint.EFFECTIVE, "rend skips the plate")
	assert_eq(BossIntel.rate(boss, MeleeTable.CLAW), TypeHint.POOR)
	assert_eq(BossIntel.rate(boss, &"pistol"), TypeHint.NORMAL, "the light floor holds it at 1")
	assert_eq(BossIntel.rate(boss, &"rocket_launcher"), TypeHint.NORMAL)
	assert_eq(
		BossIntel.rate(boss, MeleeTable.CLAW, BossIntel.REAR), TypeHint.EFFECTIVE, "1 x rear 1.5"
	)
	assert_eq(BossIntel.rate(boss, &"rocket_launcher", BossIntel.REAR), TypeHint.EFFECTIVE)
	assert_eq(BossIntel.rate(boss, &"rocket_launcher", BossIntel.ANY), TypeHint.EFFECTIVE)
	assert_eq(BossIntel.plate_k(boss, BossIntel.FRONT), 0.5)
	assert_eq(BossIntel.plate_k(boss, BossIntel.REAR), 1.5)
	assert_eq(BossIntel.rate(&"patrol_cop", &"chainsaw"), TypeHint.NORMAL, "a human has no read")


func test_counters_keep_pool_order_and_main_robot_counts_robots_only() -> void:
	DamageResist.mode = &"on"
	var pool: Array[StringName] = [&"pistol", &"chainsaw", MeleeTable.CLAW, &"plasma_rifle"]
	assert_eq(BossIntel.counters(GauntletComposer.BOSS, pool), [&"chainsaw"] as Array[StringName])
	var roster: Array[StringName] = [
		&"patrol_cop",
		&"patrol_cop",
		&"patrol_cop",
		&"shield_robot",
		&"war_machine",
		&"shield_robot"
	]
	assert_eq(BossIntel.main_robot(roster), &"shield_robot")
	assert_eq(BossIntel.main_robot([&"patrol_cop"] as Array[StringName]), &"")


func test_plates_only_on_spawned_robots_and_wall_signatures_and_wave_zero_clamps() -> void:
	assert_eq(BossIntel.plate_k(&"riot_cop", BossIntel.FRONT), 0.5, "wall signature plate")
	assert_eq(
		BossIntel.plate_k(&"robot_thug", BossIntel.FRONT), 1.0, "no plate: not spawned, no wall"
	)
	assert_eq(BossIntel.plate_k(&"shield_robot", BossIntel.FRONT), 0.2)
	assert_eq(BossIntel.plate_k(&"no_such_kind", BossIntel.FRONT), 1.0)
	var composer: GauntletComposer = _composer()
	assert_eq(BossIntel.boss_wave(composer, 0, 5), 5, "wave 0 previews from wave 1")
	assert_eq(BossIntel.boss_wave(composer, 6, 3), 0, "no boss in 6..8")
