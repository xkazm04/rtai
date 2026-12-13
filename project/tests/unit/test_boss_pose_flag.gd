extends GutTest
## n39 bossart: --boss-poses=on, or the night's umbrella --n39=on unless --boss-poses=off.


func before_each() -> void:
	BossPoseFlag.forced = -1


func after_all() -> void:
	LaunchArgs.parse()  # the run's own flags again
	BossPoseFlag.forced = -1


func test_off_by_default() -> void:
	LaunchArgs.parse([])
	assert_false(BossPoseFlag.on())


func test_its_own_flag_switches_it_on() -> void:
	LaunchArgs.parse(["--boss-poses=on"])
	assert_true(BossPoseFlag.on())
	LaunchArgs.parse(["--boss-poses=off"])
	assert_false(BossPoseFlag.on())


func test_the_umbrella_switches_it_on_unless_it_says_off() -> void:
	LaunchArgs.parse(["--n39=on"])
	assert_true(BossPoseFlag.on())
	LaunchArgs.parse(["--n39=on", "--boss-poses=off"])
	assert_false(BossPoseFlag.on(), "an explicit off wins over the umbrella")
	LaunchArgs.parse(["--n39=off", "--boss-poses=on"])
	assert_true(BossPoseFlag.on())


func test_a_test_can_force_it() -> void:
	LaunchArgs.parse([])
	BossPoseFlag.forced = 1
	assert_true(BossPoseFlag.on())
	BossPoseFlag.forced = 0
	LaunchArgs.parse(["--boss-poses=on"])
	assert_false(BossPoseFlag.on())
