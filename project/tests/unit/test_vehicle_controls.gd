extends GutTest
## VehicleControls (w07 VC-01): today's car-relative mapping, pinned. Stick up (move_y < 0) is the
## throttle, stick x the steer, BIT_HANDBRAKE the handbrake; every car Rivet does not drive holds
## still on its handbrake.

var _car: VehicleBody = null
var _world: VehicleWorld = VehicleWorld.new()


func before_each() -> void:
	_car = VehicleBody.new(1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT)


func _read(input: TickInput, mine: bool = true) -> VehicleControls:
	var c: VehicleControls = VehicleControls.new()
	c.read(input, _car, _world, mine)
	return c


func test_stick_up_is_forward_throttle() -> void:
	var c: VehicleControls = _read(TickInput.new(0, 0, -TickInput.AXIS_MAX))
	assert_eq(c.throttle, 1.0, "full stick up = full throttle")
	assert_eq(c.steer, 0.0)
	assert_false(c.handbrake, "the handbrake is off without its bit")


func test_stick_down_is_brake_and_reverse() -> void:
	var c: VehicleControls = _read(TickInput.new(0, 0, TickInput.AXIS_MAX))
	assert_eq(c.throttle, -1.0)


func test_stick_x_is_the_steer_unscaled() -> void:
	var c: VehicleControls = _read(TickInput.new(0, 64, 0))
	assert_almost_eq(c.steer, 64.0 / TickInput.AXIS_MAX, 1e-6, "Vector2 precision")
	c = _read(TickInput.new(0, -TickInput.AXIS_MAX, 0))
	assert_eq(c.steer, -1.0)


func test_handbrake_follows_its_bit() -> void:
	var c: VehicleControls = _read(TickInput.new(1 << VehicleService.BIT_HANDBRAKE, 0, 0))
	assert_true(c.handbrake)
	c = _read(TickInput.new(1 << VehicleService.BIT_USE, 0, 0))
	assert_false(c.handbrake, "the use bit is not the handbrake")


func test_a_car_rivet_does_not_drive_holds_on_its_handbrake() -> void:
	var c: VehicleControls = _read(TickInput.new(0, TickInput.AXIS_MAX, -TickInput.AXIS_MAX), false)
	assert_eq(c.throttle, 0.0)
	assert_eq(c.steer, 0.0)
	assert_true(c.handbrake)


func test_after_step_changes_nothing() -> void:
	var at: Vector2 = _car.pos
	_car.vel = Vector2(10, 0)
	VehicleControls.new().after_step(_car, _world)
	assert_eq(_car.pos, at)
	assert_eq(_car.vel, Vector2(10, 0))


func _screen(mx: int, my: int) -> VehicleControls:
	VehicleControls.override = "screen"
	var c: VehicleControls = _read(TickInput.new(0, mx, my))
	VehicleControls.override = ""
	return c


func test_screen_stick_ahead_is_throttle_straight() -> void:
	var c: VehicleControls = _screen(TickInput.AXIS_MAX, 0)
	assert_almost_eq(c.throttle, 1.0, 1e-6, "the car faces east, the stick points east")
	assert_almost_eq(c.steer, 0.0, 1e-6)


func test_screen_stick_south_steers_clockwise() -> void:
	var c: VehicleControls = _screen(90, 90)
	assert_gt(c.steer, 0.5, "south-east of an east-bound car: a right turn (y down)")
	assert_gt(c.throttle, 0.9)


func test_screen_stick_behind_brakes_then_reverses() -> void:
	var c: VehicleControls = _screen(-TickInput.AXIS_MAX, 0)
	assert_almost_eq(c.throttle, -1.0, 1e-6)
	assert_eq(c.steer, 0.0)
	c = _screen(-30, TickInput.AXIS_MAX)
	assert_gt(c.throttle, 0.0, "100 degrees off: still a turn, not a brake")
	assert_eq(c.steer, 1.0, "past 90 degrees: full lock")


func test_screen_dead_zone_releases() -> void:
	var c: VehicleControls = _screen(20, 10)
	assert_eq(c.throttle, 0.0)
	assert_eq(c.steer, 0.0)


func test_tight_bumps_on_the_kerb() -> void:
	VehicleTuning.override = "tight"
	var w: KerbWorld = KerbWorld.new()
	var c: VehicleControls = VehicleControls.new()
	_car.vel = Vector2(10, 0)
	c.after_step(_car, w)
	_car.pos = Vector2(6.5, 0)
	c.after_step(_car, w)
	VehicleTuning.override = ""
	assert_eq(c.bumps, 1)
	assert_almost_eq(_car.vel.x, 9.4, 1e-4)


class KerbWorld:
	extends VehicleWorld

	func surface(x: float, _y: float) -> int:
		return SimConst.C_WALK if x > 6.0 else SimConst.C_PARK
