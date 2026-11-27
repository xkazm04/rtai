extends GutTest


func after_each() -> void:
	LaunchArgs.parse()


func test_flag_overrides_the_squad_default() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped()
	assert_eq(roster.signature, "none")
	LaunchArgs.parse([])
	assert_false(FoeSig.on(roster, &"robot_thug"))
	roster.signature = "all"
	assert_true(FoeSig.on(roster, &"swat"))
	LaunchArgs.parse(["--foe-sig=none"])
	assert_false(FoeSig.on(roster, &"swat"))
	roster.signature = "none"
	LaunchArgs.parse(["--foe-sig=all"])
	assert_true(FoeSig.on(roster, &"swat"))


func test_flag_selects_exact_kind_ids() -> void:
	var roster: EnemyRoster = EnemyRoster.new()
	LaunchArgs.parse(["--foe-sig=robot_thug+swat"])
	assert_true(FoeSig.on(roster, &"robot_thug"))
	assert_true(FoeSig.on(roster, &"swat"))
	assert_false(FoeSig.on(roster, &"robot"))
	assert_false(FoeSig.on(roster, &"riot_cop"))


func test_unsigned_rows_and_default_hooks_leave_the_squad_in_control() -> void:
	assert_null(FoeSig.make(EnemyRoster.shipped().archetype(&"patrol_cop")))
	var sig: FoeSig = FoeSig.new()
	assert_eq(sig.velocity(null, null, null), Vector2.INF)
	assert_true(sig.may_fire(null, 0))
	assert_eq(sig.turn_cap(null), -1.0)
