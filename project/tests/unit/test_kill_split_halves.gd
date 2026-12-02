extends GutTest
## wk03 CB-05: --execution-open parts the blade halves on the contact ticks and starts the topple
## linearly; off is the n36 split (upright through the hit-stop, the k * k ease-in).


func after_each() -> void:
	KillSplitHalves.open_mode = &""


func _topple(row: SignatureKill, hit: int) -> KillSplitHalves.Topple:
	var a: Node2D = autofree(Node2D.new())
	var b: Node2D = autofree(Node2D.new())
	var parts: Array[Node2D] = []
	@warning_ignore("return_value_discarded")
	parts.resize(SignatureKill.PIECE_IDS.size())
	parts[SignatureKill.HALF_A] = a
	parts[SignatureKill.HALF_B] = b
	var t: KillSplitHalves.Topple = KillSplitHalves.topple(
		parts, hit + row.hitstop_ticks, row.split_topple_deg, 1.0
	)
	t.open(row, hit, 32.0)
	return t


## Places the halves as KillView does (side by side, 20 px apart), poses, returns their gap (px).
func _gap(t: KillSplitHalves.Topple, tick: int) -> float:
	t.halves[0].position = Vector2(10, 0)
	t.halves[1].position = Vector2(-10, 0)
	t.pose(tick)
	return t.halves[0].position.distance_to(t.halves[1].position)


func test_the_blade_rows_carry_the_view_keys() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	for weapon: StringName in [&"katana", &"plasma_sword"]:
		var row: SignatureKill = table.for_human(weapon, &"patrol_cop")
		assert_gt(row.split_open_m, 0.07, String(weapon))
		assert_lt(row.split_open_m, 0.16, String(weapon))
		assert_gt(row.split_topple_linear, 0.0, String(weapon))


func test_on_the_halves_part_inside_the_hit_stop() -> void:
	KillSplitHalves.open_mode = &"on"
	var row: SignatureKill = SignatureKillTable.load_table().for_human(&"katana", &"patrol_cop")
	var t: KillSplitHalves.Topple = _topple(row, 100)
	assert_eq(_gap(t, 99), 20.0)
	assert_gt(_gap(t, 101), 20.0)
	assert_almost_eq(_gap(t, 102), 20.0 + row.split_open_m * 32.0, 1e-4)
	assert_lt(101, 100 + row.hitstop_ticks, "tick 1 is inside the hit-stop")


func test_off_keeps_the_n36_split() -> void:
	KillSplitHalves.open_mode = &"off"
	var row: SignatureKill = SignatureKillTable.load_table().for_human(&"katana", &"patrol_cop")
	var t: KillSplitHalves.Topple = _topple(row, 100)
	assert_eq(_gap(t, 101), 20.0)
	assert_almost_eq(t.turned(0.2), 0.2 * 0.2, 1e-9)


func test_the_linear_start_is_continuous_and_faster_early() -> void:
	KillSplitHalves.open_mode = &"on"
	var row: SignatureKill = SignatureKillTable.load_table().for_human(&"katana", &"patrol_cop")
	var t: KillSplitHalves.Topple = _topple(row, 0)
	var l: float = t.linear
	assert_almost_eq(t.turned(l - 1e-6), t.turned(l), 1e-5)
	assert_gt(t.turned(0.1), 0.1 * 0.1)
	assert_eq(t.turned(1.0), 1.0)


func test_the_baton_lock_opens_on_the_thug_and_gunner_only_with_the_flag() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	var kills: SignatureKills = SignatureKills.new(table, RngRegistry.new(3).stream(&"brutality"))
	for victim: StringName in [&"robot_thug", &"robot_gunner", &"sentry_turret"]:
		var row: SignatureKill = table.shutdown(victim)
		for arm: StringName in [&"on", &"off"]:
			KillSplitHalves.open_mode = arm
			var fx: RobotShutdownFx = autofree(ElectricWreckFx.for_row(row))
			@warning_ignore("return_value_discarded")
			fx.mount_body(Node2D.new(), row, kills, 64.0, Vector2.RIGHT)
			var want: bool = arm == &"on" and victim != &"sentry_turret"
			assert_eq(fx.opens, want, "%s %s" % [victim, arm])
