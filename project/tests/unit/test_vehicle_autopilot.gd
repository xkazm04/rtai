extends GutTest
## VehicleAutopilot (w07 VC-10): steers toward the next point by the sign of the cross product,
## full lock when the point is behind, brakes to the entry speed, advances and counts laps.

var _car: VehicleBody = null


func before_each() -> void:
	_car = VehicleBody.new(1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT)


func test_a_point_ahead_right_steers_right_and_drives() -> void:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	var s: Vector2 = p.steer_throttle(_car, Vector2(20, 5), 10.0)
	assert_gt(s.x, 0.0, "y is down: a point south of an east-bound car is a right turn")
	assert_eq(s.y, 1.0, "standing still far from the point: full throttle")


func test_a_point_behind_is_full_lock() -> void:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	assert_eq(p.steer_throttle(_car, Vector2(-10, 1), 5.0).x, 1.0)
	assert_eq(p.steer_throttle(_car, Vector2(-10, -1), 5.0).x, -1.0)


func test_brakes_to_the_entry_speed_near_the_point() -> void:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	_car.vel = Vector2(25, 0)
	var s: Vector2 = p.steer_throttle(_car, Vector2(6, 0), 8.0)
	assert_eq(s.y, -1.0, "25 m/s, 6 m before an 8 m/s point: full brake")


func test_input_quantises_to_the_stick() -> void:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	p.add(Vector2(100, 0), 10.0)
	var i: TickInput = p.input_for(_car)
	assert_eq(i.move_y, -TickInput.AXIS_MAX, "throttle is stick up")
	assert_eq(i.move_x, 0)


func test_passing_points_records_speed_and_counts_laps() -> void:
	var p: VehicleAutopilot = VehicleAutopilot.new()
	p.add(Vector2(2, 0), 10.0)
	p.add(Vector2(50, 0), 10.0)
	_car.vel = Vector2(7, 0)
	@warning_ignore("return_value_discarded")
	p.input_for(_car)
	assert_eq(p.index, 1)
	assert_almost_eq(p.passed_at[0], 7.0, 1e-6)
	_car.pos = Vector2(49, 0)
	@warning_ignore("return_value_discarded")
	p.input_for(_car)
	assert_eq(p.index, 0)
	assert_eq(p.laps, 1)


func test_same_inputs_same_outputs() -> void:
	var a: VehicleAutopilot = VehicleAutopilot.new()
	var b: VehicleAutopilot = VehicleAutopilot.new()
	for p: VehicleAutopilot in [a, b]:
		p.add(Vector2(30, 12), 9.0)
	_car.vel = Vector2(13.3, 0.7)
	assert_eq(a.input_for(_car).pack(), b.input_for(_car).pack())
