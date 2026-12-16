extends GutTest


func test_hatch_is_a_choice_below_the_deck_with_an_accurate_aperture() -> void:
	for gate: int in MailChart.VIOLET:
		var low := MailChart.under(gate)
		var upper := MailChart.target(gate)
		assert_eq(MailChart.offset(gate, low), Vector2.ZERO)
		assert_eq(MailChart.offset(gate, upper), Vector2.ZERO)
		assert_eq(MailChart.aperture(gate, low), MailChart.HATCH)
		assert_eq(MailChart.aperture(gate, upper), MailChart.radius(gate))
		var slot := MailChart.rails(gate, low)
		assert_lt(low.y + MailChart.HATCH, slot.end.y)
		assert_gt(low.y - MailChart.HATCH, slot.position.y)
		var entry := _crossing(gate, low + Vector3.RIGHT * (MailChart.HATCH - .03))
		var miss := _crossing(gate, low + Vector3.RIGHT * (MailChart.HATCH + .03))
		assert_true(entry.parcel.aboard)
		assert_eq(miss.missed, 1)
		assert_false(miss.parcel.aboard)
		var normal := _crossing(gate, upper)
		assert_eq(normal.hits, 1)
		assert_false(normal.parcel.aboard)


func test_clean_pickup_allows_an_immediate_braked_climb_through_the_exit() -> void:
	var command := MailControls.new()
	command.steer = Vector2(0, 1)
	command.brake = true
	for gate: int in MailChart.VIOLET:
		for height: float in [-4., .0, 5.6]:
			var f := _crossing(gate, MailChart.under(gate) + Vector3.UP * height)
			while MailChart.target(gate).z - f.p.z < 35.:
				f.advance(command)
			assert_true(f.parcel.aboard)
			assert_eq(f.hull, f.MAX_HULL)
			assert_gt(f.velocity.y, f.RATE.y * .95)


func test_wingtips_and_camera_fit_through_a_legal_off_center_pass() -> void:
	var radius := MailChart.HATCH
	var offset := radius - .05
	var enter := MailCourse.aperture(offset, 0., radius)
	var exit := MailCourse.aperture(offset, -5., radius)
	assert_gte((1. + enter) * radius - offset, MailAirframe.TIP.x)
	assert_gt((1. + exit) * radius - offset, 6.)
	assert_eq(MailCourse.aperture(.0, 24., radius), .0)


func test_roll_failure_loses_the_fare_even_on_a_clean_stamp() -> void:
	var plain := _finish(-1)
	var early := _finish(MailRoll.CLOSE + 1)
	var late := _finish(MailRoll.OPEN - 1)
	var on_time := _finish(MailRoll.OPEN)
	assert_eq(plain.parcel.bonus, MailParcel.CASH)
	assert_eq(on_time.parcel.bonus, MailParcel.DOUBLE)
	assert_eq(on_time.score - plain.score, MailRoll.BONUS + MailParcel.CASH)
	for lost: MailFlight in [early, late]:
		assert_eq(lost.parcel.bonus, 0)
		assert_eq(lost.parcel.dropped, 1)
		assert_eq(lost.score, plain.score - MailParcel.CASH)
		assert_eq(lost.hits, plain.hits)
		assert_eq(lost.bullseyes, plain.bullseyes)


func test_damage_prevents_a_later_fare_claim_and_a_double_spill() -> void:
	var f := _crossing(7, MailChart.under(7))
	var next := MailChart.target(8)
	f.p = next + Vector3(23., 0, .1)
	f.advance(MailControls.new())
	assert_eq(f.parcel.dropped, 1)
	assert_eq(f.parcel.arrive(f.tick, true, true), 0)
	f.parcel.spill(f.tick)
	assert_eq(f.parcel.dropped, 1)
	assert_eq(f.parcel.delivered, 0)


func test_pilot_flies_a_legal_stick_and_reaches_the_gold_roll() -> void:
	var f := MailFlight.new()
	var command := MailControls.new()
	var pilot := MailPilot.new()
	var limit := .0
	while f.outcome == &"" and f.tick < f.DEADLINE:
		pilot.steer(f, command)
		limit = maxf(limit, command.steer.length())
		f.advance(command)
	assert_lte(limit, 1.00001)
	assert_eq(f.outcome, &"win")
	assert_eq(f.parcel.bonus, MailParcel.DOUBLE)
	assert_eq(f.parcel.dropped, 0)
	assert_eq(f.roll.landed, 1)
	assert_eq(f.hull, f.MAX_HULL)
	assert_gte(f.tick, 3600)


func test_controller_can_miss_double_and_then_play_safe() -> void:
	var initial := TestStateGuard.snapshot(get_tree())
	var pad := MailPadRoute.new()
	var f := MailFlight.new()
	var input := MailControls.new()
	if not pad.install():
		initial.restore(get_tree())
		fail_test("Controller bindings are missing")
		return
	var arrivals: Array[int] = []
	while f.outcome == &"" and f.tick < f.DEADLINE:
		pad.send(f)
		input.read()
		f.advance(input)
		if f.parcel.stamp == f.tick and not f.parcel.aboard:
			arrivals.append(f.parcel.bonus)
		if pad.wish.roll:
			await get_tree().process_frame
	pad.release()
	initial.restore(get_tree())
	assert_eq(f.outcome, &"win")
	assert_eq(f.hits, MailChart.STOPS.size())
	assert_eq(f.parcel.picked, 3)
	assert_eq(f.parcel.dropped, 1)
	assert_eq(f.roll.landed, 1)
	assert_eq(arrivals, [0, MailParcel.DOUBLE, MailParcel.DOUBLE + MailParcel.CASH])


func test_rider_springs_are_visual_only_and_reduced_motion_softens_the_wave() -> void:
	var f := MailFlight.new()
	var rider := MailRide.new()
	var calm := MailRide.new()
	var before := f.report()
	rider.advance(f, Vector2.ZERO, .0, .0, false)
	calm.advance(f, Vector2.ZERO, .0, .0, true)
	assert_gt(rider.wrist(1.).y, calm.wrist(1.).y)
	assert_gt(rider.wrist(1.).y, rider.hand(1.).y)
	assert_eq(f.report(), before)


func _crossing(index: int, marker: Vector3) -> MailFlight:
	var f := MailFlight.new()
	f.index = index
	f.p = marker + Vector3.BACK * .14
	f.advance(MailControls.new())
	return f


func _finish(age: int) -> MailFlight:
	var f := _crossing(7, MailChart.under(7))
	var c := MailControls.new()
	if age >= 0:
		f.roll.age = age - 1
		f.roll.gate = f.index
	f.p = MailChart.target(8) + Vector3.BACK * .2
	f.advance(c)
	return f
