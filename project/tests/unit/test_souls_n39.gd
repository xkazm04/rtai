extends GutTest
## n39 ghosts: the lane's flag (off by default, on with --souls-n39=on or under --n39=on, an
## explicit --souls-n39=off wins) and its table.


func after_each() -> void:
	SoulsN39.forced = -1
	LaunchArgs.parse()


func test_off_by_default() -> void:
	LaunchArgs.parse([])
	assert_false(SoulsN39.on())


func test_its_own_flag_turns_it_on() -> void:
	LaunchArgs.parse(["--souls-n39=on"])
	assert_true(SoulsN39.on())


func test_the_umbrella_turns_it_on_and_an_explicit_off_wins() -> void:
	LaunchArgs.parse(["--n39=on"])
	assert_true(SoulsN39.on(), "the owner's morning run")
	LaunchArgs.parse(["--n39=on", "--souls-n39=off"])
	assert_false(SoulsN39.on(), "the lane can be taken out of the umbrella")
	LaunchArgs.parse(["--n39=off", "--souls-n39=on"])
	assert_true(SoulsN39.on())


func test_tests_can_force_it_either_way() -> void:
	LaunchArgs.parse(["--souls-n39=on"])
	SoulsN39.forced = 0
	assert_false(SoulsN39.on())
	SoulsN39.forced = 1
	LaunchArgs.parse([])
	assert_true(SoulsN39.on())


func test_the_shipped_table_reads_clean_and_every_block_has_values() -> void:
	var t: SoulsN39 = SoulsN39.from_table(DataTable.open(SoulsN39.PATH, SoulsN39.SCHEMA))
	assert_true(t.ok())
	assert_gt(t.chain_cuts, 0)
	assert_gt(t.chain_reach_m, 0.0)
	assert_gt(t.dread_flee_ticks, 0)
	assert_gt(t.bowl_reach_m, 0.0)
	assert_gt(t.answer_window_ticks, 0)
	assert_gt(t.answer_gap_ticks, t.answer_window_ticks, "one pay per gap")
	assert_gt(t.answer_rearm_ticks, 4, "a mashed guard never rearms")


func test_the_registry_row_is_a_sim_experiment_off_by_default() -> void:
	var row: FlagRegistry.Row = LaunchArgs.row(SoulsN39.FLAG)
	assert_not_null(row)
	assert_true(row.sim, "the chain, the dread and the answer change what a replay hashes")
