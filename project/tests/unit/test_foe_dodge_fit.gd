extends GutTest
## wk03 CB-14: --foe-dodge=fit gives the warden's pole (the shove row) a drawn half-width; off keeps
## the legacy cone; the shield robot's slab never reads the row's width.


func after_each() -> void:
	FoeDodgeFit.mode = &""


func _shove(mode: StringName) -> EnemyRoster.Weapon:
	FoeDodgeFit.mode = mode
	return EnemyRoster.shipped(EnemyRoster.TABLE, true).weapons[&"shove"]


func test_off_is_the_row_as_written() -> void:
	assert_eq(_shove(&"off").hit_half_width_m, 0.0)


func test_fit_draws_the_pole() -> void:
	var w: EnemyRoster.Weapon = _shove(&"fit")
	assert_almost_eq(w.hit_half_width_m, 0.2, 1e-6)
	var aim: Vector2 = Vector2.RIGHT
	assert_true(w.strikes(aim, Vector2(1.2, 0.3), 0.45), "body overlapping the pole")
	assert_false(w.strikes(aim, Vector2(1.0, 0.9), 0.45), "inside the old cone, off the pole")
	FoeDodgeFit.mode = &"off"
	var legacy: EnemyRoster.Weapon = _shove(&"off")
	assert_true(legacy.strikes(aim, Vector2(1.0, 0.9), 0.45), "the legacy cone hit it")


func test_the_flag_reads_the_launch_args() -> void:
	LaunchArgs.parse(["--foe-dodge=fit"])
	assert_true(FoeDodgeFit.on())
	LaunchArgs.parse([])
	assert_false(FoeDodgeFit.on())
	LaunchArgs.parse()
