extends GutTest
## n39 gfx round 2: the driven car's tyre wake on the wet road.


func after_each() -> void:
	LookN39.forced = -1
	SkyN39.forced = &""


func _car(at: Vector2, speed: float) -> VehicleBody:
	var car: VehicleBody = VehicleBody.new(1, VehicleProfile.new(), at, Vector2.RIGHT)
	car.vel = Vector2.RIGHT * speed
	return car


func test_no_wake_is_made_under_a_dry_sky_or_with_the_look_off() -> void:
	var parent: Node = autofree(Node.new())
	LookN39.forced = 1
	SkyN39.forced = SkyN39.DUSK
	assert_null(CarWake.attach(parent, null))
	SkyN39.forced = SkyN39.RAIN
	LookN39.forced = 0
	assert_null(CarWake.attach(parent, null))
	assert_eq(parent.get_child_count(), 0)


func test_a_moving_car_lays_a_point_per_step_behind_both_rear_tyres() -> void:
	var w: CarWake = autofree(CarWake.new())
	var car: VehicleBody = _car(Vector2(10.0, 0.0), 8.0)
	w.step(car)
	assert_eq(w.left.size(), 1)
	assert_almost_eq(w.left[0].x, 10.0 - CarWake.AXLE_M, 0.001, "at the rear axle")
	assert_almost_eq(absf(w.left[0].y - w.right[0].y), 2.0 * CarWake.HALF_TRACK_M, 0.001)
	car.pos.x += CarWake.STEP_M * 0.5
	w.step(car)
	assert_eq(w.left.size(), 1, "not yet a step further")
	car.pos.x += CarWake.STEP_M
	w.step(car)
	assert_eq(w.left.size(), 2)


func test_a_crawling_car_and_a_man_on_foot_leave_none() -> void:
	var w: CarWake = autofree(CarWake.new())
	w.step(_car(Vector2.ZERO, CarWake.MIN_SPEED * 0.5))
	w.step(null)
	assert_eq(w.left.size(), 0)


func test_the_track_fades_and_is_gone_after_its_life_and_never_outgrows_the_shader() -> void:
	var w: CarWake = autofree(CarWake.new())
	var car: VehicleBody = _car(Vector2.ZERO, 10.0)
	for i: int in StreetWear.WAKE_MAX + 5:
		car.pos.x += CarWake.STEP_M * 1.1
		w.step(car)
	assert_eq(w.left.size(), StreetWear.WAKE_MAX)
	var rows: Array[PackedVector4Array] = w.rows_now()
	assert_gt(rows[0][rows[0].size() - 1].z, rows[0][0].z, "the newest point is the strongest")
	for i: int in CarWake.LIFE:
		w.step(null)
	assert_eq(w.left.size(), 0)


func test_the_wear_layer_takes_the_rows() -> void:
	LookN39.forced = 1
	var host: Node = Node.new()
	add_child_autofree(host)
	var wear: StreetWear = StreetWear.mount(host)
	var two: PackedVector4Array = PackedVector4Array([Vector4(0, 0, 1, 0), Vector4(1, 0, 0.5, 0)])
	wear.set_wake(two, two)
	assert_eq(wear.wake, 2)
	wear.set_wake(PackedVector4Array(), PackedVector4Array())
	var n: int = wear._mat.get_shader_parameter(&"wake_n")
	assert_eq(n, 0)
