extends GutTest
## wk03 CB-12: --boss-tune=on applies bosses.json boss_tune over King's attacks; off is the rows.


func after_each() -> void:
	BossTune.mode = &""


func test_off_is_the_rows_and_on_applies_the_block() -> void:
	BossTune.mode = &"off"
	var plain: BossSpec = BossSpec.shipped(&"king")
	assert_almost_eq(plain.attacks[&"press_slam"].leap_m, 6.0, 1e-6)
	assert_almost_eq(plain.attacks[&"charge"].width_m, 2.0, 1e-6)
	BossTune.mode = &"on"
	var tuned: BossSpec = BossSpec.shipped(&"king")
	assert_almost_eq(tuned.attacks[&"press_slam"].leap_m, 8.0, 1e-6)
	assert_almost_eq(tuned.attacks[&"press_slam"].radius_m, 3.8, 1e-6)
	assert_almost_eq(tuned.attacks[&"charge"].width_m, 2.8, 1e-6)
	assert_almost_eq(tuned.attacks[&"ram"].width_m, plain.attacks[&"ram"].width_m, 1e-6)


func test_servo_has_no_block_and_is_untouched() -> void:
	BossTune.mode = &"on"
	var s: BossSpec = BossSpec.shipped(&"servo")
	BossTune.mode = &"off"
	var p: BossSpec = BossSpec.shipped(&"servo")
	for id: StringName in p.attacks:
		assert_eq(s.attacks[id].width_m, p.attacks[id].width_m, String(id))


func test_the_flag_reads_the_launch_args() -> void:
	LaunchArgs.parse(["--boss-tune=on"])
	assert_true(BossTune.on())
	LaunchArgs.parse([])
	assert_false(BossTune.on())
	LaunchArgs.parse()
