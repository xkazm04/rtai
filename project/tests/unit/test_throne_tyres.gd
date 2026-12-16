extends GutTest
## Visible wheel motion is independent of camera scale, sprite shake and frame repeats.

const R: float = KingCarStack.TYRE_M.x


func test_forward_reverse_and_lateral_slide() -> void:
	for heading: float in [0.0, -0.5, 2.4]:
		var car: ThroneTyres = ThroneTyres.new()
		var travel: Vector2 = Vector2.from_angle(heading) * R
		car.track(Vector2.ZERO, heading, 12)
		car.track(travel, heading, 13)
		car.track(travel, heading, 13)
		_check_all(car, -1.0)
		car.track(travel + travel.orthogonal(), heading, 14)
		_check_all(car, -1.0)
		car.track(travel.orthogonal(), heading, 15)
		_check_all(car, 0.0)


func _check_all(car: ThroneTyres, value: float) -> void:
	for i: int in 4:
		assert_almost_eq(car.roll[i], value, 0.0001, str(i))
		assert_almost_eq(car.steer[i], 0.0, 0.0001, str(i))


func test_twist_and_wrap_roll_the_two_sides_in_opposite_directions() -> void:
	var car: ThroneTyres = ThroneTyres.new()
	car.track(Vector2.ZERO, PI - 0.1, 0)
	car.track(Vector2.ZERO, -PI + 0.1, 1)
	for i: int in 4:
		var hub: Vector2 = KingCarSway.wheel(Vector2.ZERO, Vector2.RIGHT, i)
		assert_almost_eq(car.roll[i], hub.y * 0.2 / R, 0.0001, str(i))
		assert_almost_eq(car.steer[i], 0.0, 0.0001)


func test_only_fronts_steer_and_the_outside_wheel_runs_further() -> void:
	var car: ThroneTyres = ThroneTyres.new()
	var at: Vector2 = Vector2.ZERO
	car.track(at, 0.0, 0)
	for t: int in range(1, 10):
		at += Vector2.from_angle((float(t) - 0.5) * 0.03) * 0.12
		car.track(at, float(t) * 0.03, t)
		assert_gte(car.steer[2], 0.0)
		assert_lte(car.steer[2], ThroneTyres.LIMIT)
		assert_almost_eq(car.steer[1], 0.0, 0.0001)
	assert_gt(car.steer[3], 0.0)
	assert_lt(absf(car.roll[0]), absf(car.roll[1]))
	assert_lt(absf(car.roll[2]), absf(car.roll[3]))


func test_wreck_snap_skipped_frames_and_restart_do_not_spin_the_hubs() -> void:
	var car: ThroneTyres = ThroneTyres.new()
	car.track(Vector2.ZERO, 0.0, 48)
	car.track(Vector2.RIGHT * 0.24, 0.0, 49)
	car.track(Vector2(7, 0), 0.0, 50)
	car.track(Vector2(7, 0), PI, 51)
	car.track(Vector2(7.5, 0), PI, 61)
	car.track(Vector2(7.9, 0), PI, 1)
	_check_all(car, -0.5)
	car.stop()
	car.track(Vector2(8, 0), PI, 2)
	_check_all(car, -0.5)
