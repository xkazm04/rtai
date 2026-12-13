extends GutTest
## Night n39 handling (the `n39` preset, in force under --cars-n39=on / --n39=on): off is the
## shipped car bit for bit; on, the car holds a tighter arc at speed, a flat-out corner steps the
## tail out, a handbrake turn keeps the heading it swung to and swings past 90 degrees.

const DT: float = SimClock.TICK_DT


func after_each() -> void:
	VehicleTuning.override = ""
	CarsN39.override = ""


func _car(v: float) -> VehicleBody:
	var b: VehicleBody = VehicleBody.new(
		1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
	)
	b.vel = Vector2.RIGHT * v
	return b


## Degrees the nose turned over `ticks` of one stick.
func _swing(b: VehicleBody, ticks: int, gas: float, steer: float, hb: bool) -> float:
	var turned: float = 0.0
	for t: int in ticks:
		var was: Vector2 = b.head
		b.step(DT, gas, steer, hb)
		turned += rad_to_deg(was.angle_to(b.head))
	return turned


func test_the_switch_picks_the_preset_and_off_wins() -> void:
	assert_eq(VehicleTuning.active().id, "shipped", "no flag in the test run")
	CarsN39.override = "on"
	assert_eq(VehicleTuning.active().id, "n39")
	VehicleTuning.override = "tight"
	assert_eq(VehicleTuning.active().id, "tight", "a named preset wins over the night's")
	VehicleTuning.override = ""
	CarsN39.override = "off"
	assert_eq(VehicleTuning.active().id, "shipped")


func test_the_shipped_preset_reads_the_old_model() -> void:
	var t: VehicleTuning = VehicleTuning.load_preset(VehicleProfile.TABLE, "shipped")
	assert_eq(t.corner_grip, 1.0)
	assert_eq(t.power_yaw, 1.0)
	assert_eq(t.slide_visc, 0.0)
	assert_eq(t.restore_slide, -1.0)
	assert_false(t.hb_spin)


func test_the_arc_at_speed_is_tighter_and_still_grips() -> void:
	var off: VehicleBody = _car(20.0)
	var base: float = _swing(off, 60, 0.0, 1.0, false)
	CarsN39.override = "on"
	var on: VehicleBody = _car(20.0)
	var night: float = _swing(on, 60, 0.0, 1.0, false)
	assert_gt(night, base * 1.4, "one second of full lock at 20 m/s turns the nose further")
	assert_false(on.sliding, "off the throttle the tyres hold")
	assert_lt(on.slip_angle_deg(), 4.0)


func test_a_flat_out_corner_steps_the_tail_out_and_lifting_catches_it() -> void:
	CarsN39.override = "on"
	var b: VehicleBody = _car(20.0)
	@warning_ignore("return_value_discarded")
	_swing(b, 75, 1.0, 1.0, false)
	assert_true(b.sliding, "full lock with the throttle floored breaks the rear loose")
	assert_between(b.slip_angle_deg(), 8.0, 35.0)
	@warning_ignore("return_value_discarded")
	_swing(b, 45, 0.0, 0.0, false)
	assert_false(b.sliding, "wheel centred and off the throttle: gripping again within 0.75 s")


func test_a_handbrake_turn_keeps_the_heading_it_swung_to() -> void:
	var off: VehicleBody = _car(20.0)
	var swung_off: float = _swing(off, 21, 0.0, 1.0, true)
	var kept_off: float = swung_off + _swing(off, 150, 1.0, 0.0, false)
	CarsN39.override = "on"
	var on: VehicleBody = _car(20.0)
	var swung: float = _swing(on, 21, 0.0, 1.0, true)
	var kept: float = swung + _swing(on, 150, 1.0, 0.0, false)
	assert_lt(kept_off, swung_off * 0.6, "the shipped car snaps half the swing back")
	assert_gt(kept, swung * 0.85, "the night car goes where the nose points")
	assert_false(on.sliding, "and the slide is over")


func test_the_handbrake_swings_past_ninety_degrees() -> void:
	var off: VehicleBody = _car(20.0)
	assert_lt(
		_swing(off, 60, 0.0, 1.0, true), 90.0, "the shipped swing dies as the car goes sideways"
	)
	CarsN39.override = "on"
	var on: VehicleBody = _car(20.0)
	assert_gt(_swing(on, 60, 0.0, 1.0, true), 150.0, "a bootleg turn in a second")


func test_a_scripted_driver_lifts_in_a_corner_only_at_night() -> void:
	var pilot: VehicleAutopilot = VehicleAutopilot.new()
	var b: VehicleBody = _car(12.0)
	var off: Vector2 = pilot.steer_throttle(b, Vector2(5.0, 40.0), 99.0)
	assert_eq(off, Vector2(1.0, 1.0), "the shipped pilot floors it at full lock")
	CarsN39.override = "on"
	var on: Vector2 = pilot.steer_throttle(b, Vector2(5.0, 40.0), 99.0)
	assert_eq(
		on, Vector2(1.0, VehicleAutopilot.CORNER_GAS), "no power slide for arrivals and cruisers"
	)
	assert_eq(pilot.steer_throttle(b, Vector2(40.0, 1.0), 99.0).y, 1.0, "flat out on the straight")


func test_a_braked_turn_in_is_tighter_and_does_not_let_go() -> void:
	VehicleTuning.override = "n39"
	var n39: VehicleTuning = VehicleTuning.active()
	assert_gt(n39.brake_yaw, 1.0, "the night preset carries the weight transfer")
	var braked: VehicleBody = _car(24.0)
	var turned: float = _swing(braked, 30, -1.0, 1.0, false)
	assert_false(braked.sliding, "half a second of brake and full lock: the tyres still hold")
	var was: float = n39.brake_yaw
	n39.brake_yaw = 1.0
	var plain: VehicleBody = _car(24.0)
	var flat: float = _swing(plain, 30, -1.0, 1.0, false)
	n39.brake_yaw = was
	gut.p(
		"braked turn-in, 0.5 s from 24 m/s: %.1f deg with brake_yaw, %.1f without" % [turned, flat]
	)
	assert_gt(turned, flat * 1.04, "the nose turns in further under the brake")
	VehicleTuning.override = "shipped"
	assert_eq(VehicleTuning.active().brake_yaw, 1.0, "the shipped car has none of it")
