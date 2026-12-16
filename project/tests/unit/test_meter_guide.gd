extends GutTest
## Roll the real taxi through a clean approach. The reaction delay is in ticks.
## These timings concern the display only, not the clock that earns and banks fare.

var trip: CabMeter
var car: VehicleBody
var guide: MeterGuide


func before_each() -> void:
	trip = CabMeter.new()
	car = VehicleBody.new(1, VehicleProfile.load_all()[&"taxi"], trip.origin, Vector2.LEFT)
	trip.cab = car
	guide = MeterGuide.new()


func test_clean_approach_can_stop_inside_either_gate_across_reaction_times() -> void:
	for second: bool in [false, true]:
		for throttle: float in [0.25, 0.5, 0.75, 1.0]:
			for delay: int in [6, 18, 30, 42]:
				var error: float = _trial(second, throttle, delay)
				var leg: String = "second" if second else "first"
				assert_lte(error, trip.gate_m, "%s throttle %.2f delay %d" % [leg, throttle, delay])


func _trial(second: bool, throttle: float, delay: int) -> float:
	var initial: Vector2 = trip.origin
	if second:
		initial.x = trip.first.x - trip.gate_m
	car.pos = initial
	car.vel = Vector2.LEFT * car.profile.vmax * throttle if second else Vector2.ZERO
	guide = MeterGuide.new()
	trip.doubled = second
	trip.reached = false
	var press: int = -1
	for tick: int in 1200:
		trip.left = 2100 - tick
		guide.update(trip, true)
		if guide.cue == MeterGuide.Cue.BRAKE and press < 0:
			press = tick + delay
		var braking: bool = press >= 0 and tick >= press
		car.step(SimClock.TICK_DT, -1.0 if braking else throttle, 0, false)
		if braking and car.speed() == 0:
			return car.pos.distance_to(trip.stop())
	return INF


func test_choice_appears_before_passage_and_holds_while_braking() -> void:
	car.pos.x = trip.first.x + 23.0
	car.vel = Vector2.LEFT * 24.0
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.BRAKE)
	assert_false(trip.reached)
	car.vel = Vector2.LEFT * 7.5
	car.pos.x = trip.first.x + 13.0
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.BRAKE)
	car.pos.x = trip.first.x
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.EXIT)
	car.pos.x -= trip.gate_m + 1
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)


func test_no_brake_instruction_for_cross_traffic_or_wrong_direction() -> void:
	car.pos = trip.first + Vector2(25.0, 0)
	car.vel = Vector2.UP * car.profile.vmax
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)
	car.pos = trip.first + Vector2(-14, 14)
	car.vel = Vector2.LEFT * car.profile.vmax
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.MISSED)


func test_brake_key_is_not_offered_while_reversing() -> void:
	car.pos = trip.first + Vector2(-13.0, 0)
	car.vel = Vector2.RIGHT * 18
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)


func test_stall_requires_damage_and_time_then_clears_on_departure() -> void:
	for i: int in 2 * MeterGuide.STALLED_TICKS:
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)
	car.hp_lost = 10
	for i: int in MeterGuide.STALLED_TICKS:
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.JAM)
	car.vel = Vector2.LEFT * 4
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)


func test_slow_push_without_damage_is_still_a_jam() -> void:
	car.vel = Vector2.LEFT * 0.1
	for i: int in MeterGuide.STALLED_TICKS:
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.JAM)


func test_travelling_too_wide_for_the_gate_needs_steering_first() -> void:
	car.pos = trip.first + Vector2(32, 13)
	car.vel = Vector2.LEFT * 25
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.WIDE)
	car.pos = trip.first + Vector2(4, 13)
	car.vel = Vector2.ZERO
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.WIDE)


func test_view_only_hints_do_not_modify_the_route() -> void:
	car.fire_t = 0.2
	var before: StreamPeerBuffer = StreamPeerBuffer.new()
	trip.write_state(before)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.FUSE)
	var after: StreamPeerBuffer = StreamPeerBuffer.new()
	trip.write_state(after)
	assert_eq(after.data_array, before.data_array)


func test_small_collision_rebound_does_not_flash_the_stuck_hint() -> void:
	car.hp_lost = 12.0
	for i: int in MeterGuide.STALLED_TICKS:
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
	for i: int in 18:
		car.vel = Vector2.RIGHT * (0.76 if i % 2 == 0 else 0.9)
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
		assert_eq(guide.cue, MeterGuide.Cue.JAM)
	car.vel = Vector2.RIGHT * 4.5
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.DRIVE)


func test_sideways_motion_far_from_the_stop_does_not_flash_get_closer() -> void:
	car.pos = trip.first + Vector2(45, 5)
	for i: int in 32:
		car.vel = Vector2(-0.2 if i % 2 == 0 else -0.5, -1.7)
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
		assert_eq(guide.cue, MeterGuide.Cue.DRIVE)


func test_screen_brake_hint_really_brakes_across_headings() -> void:
	var direction: Dictionary[StringName, Vector2] = {
		&"move_left": Vector2.LEFT,
		&"move_right": Vector2.RIGHT,
		&"move_up": Vector2.UP,
		&"move_down": Vector2.DOWN
	}
	var saved: String = VehicleControls.override
	VehicleControls.override = "screen"
	var controls: VehicleControls = VehicleControls.new()
	for i: int in 72:
		car.head = Vector2.from_angle(TAU * i / 72.0)
		var axis: Vector2 = direction[MeterGuide.screen_brake(car.head)] * TickInput.AXIS_MAX
		controls.read(TickInput.new(0, roundi(axis.x), roundi(axis.y)), car, null, true)
		assert_eq(controls.throttle, -1.0, str(car.head))
		assert_eq(controls.steer, 0.0, str(car.head))
	VehicleControls.override = saved


func test_slow_queue_close_to_the_phone_keeps_one_hint_through_small_rebounds() -> void:
	car.pos = trip.first + Vector2(17, 4)
	for i: int in 70:
		car.vel = Vector2.LEFT * (0.72 if i % 2 == 0 else 0.94)
		car.pos += car.vel * SimClock.TICK_DT
		trip.advance(car, car.pos, true)
		guide.update(trip, true)
		assert_eq(guide.cue, MeterGuide.Cue.WIDE)
	car.vel = Vector2.RIGHT * 4.0
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.WIDE)
	car.vel = Vector2.LEFT * 22.0
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.BRAKE)
	car.pos = trip.first + Vector2(11, 0)
	trip.advance(car, car.pos, true)
	guide.update(trip, true)
	assert_eq(guide.cue, MeterGuide.Cue.EXIT)
