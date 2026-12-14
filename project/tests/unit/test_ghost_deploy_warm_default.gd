extends GutTest
## d40 frames: the souls' deploy warm and rig cache run by default with the kill warm; an explicit
## --souls-n40=off (or a forced SoulsN40) is the before.


func after_each() -> void:
	SoulsN40.forced = -1
	LaunchArgs.parse()


func test_on_by_default_off_when_asked() -> void:
	SoulsN40.forced = -1
	LaunchArgs.parse([])
	assert_true(GhostDeployWarm.on(), "d40: the first soul press builds nothing")
	assert_false(SoulsN40.on(), "the rest of the souls pass stays behind its flag")
	LaunchArgs.parse(["--souls-n40=off"])
	assert_false(GhostDeployWarm.on())
	LaunchArgs.parse(["--warm-kills=off"])
	assert_false(GhostDeployWarm.on())


func test_a_forced_souls_flag_wins() -> void:
	LaunchArgs.parse([])
	SoulsN40.forced = 0
	assert_false(GhostDeployWarm.on())
	SoulsN40.forced = 1
	assert_true(GhostDeployWarm.on())
