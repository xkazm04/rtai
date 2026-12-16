extends GutTest
## Steering feel checks in SI units. Bounds cover ordinary tuning variation.


func test_digital_turn_builds_then_self_centres() -> void:
	var g := ExitGrip04.new()
	g.speed = 40.
	var x: float = .0
	for tick: int in 24:
		g.advance(Vector3(1., 1., 0.), 0., false, false)
		x += g.slide / 60.
		if tick == 0:
			assert_gt(g.steering, .1)
			assert_lt(g.steering, .3)
	assert_gt(x, 1.9)
	assert_lt(x, 2.65)
	var release: float = x
	for tick: int in 60:
		g.advance(Vector3(0., 1., 0.), 0., false, false)
		x += g.slide / 60.
	assert_between(x - release, .9, 1.92)
	assert_between(x, 3.35, 4.23)
	assert_almost_eq(g.slide, 0., .04)
	assert_almost_eq(g.yaw, 0., .005)


func test_stick_is_proportional_and_left_right_are_mirrored() -> void:
	var left := ExitGrip04.new()
	var half := ExitGrip04.new()
	var full := ExitGrip04.new()
	for i: int in 38:
		left.advance(Vector3(-.5, 1., 0.), -.45, false, false)
		half.advance(Vector3(.5, 1., 0.), .45, false, false)
		full.advance(Vector3(1., 1., 0.), .45, false, false)
	assert_almost_eq(half.steering, .5, .005)
	assert_almost_eq(left.slide, -half.slide, .002)
	assert_almost_eq(left.yaw, -half.yaw, .002)
	assert_gt(half.slide, 1.)
	assert_gt(full.slide, 1.5 * half.slide)


func test_braking_loads_front_and_speed_reduces_steering_lock() -> void:
	var high := ExitGrip04.new()
	var low := ExitGrip04.new()
	high.speed = 45.
	low.speed = 23.
	for i: int in 9:
		high.advance(Vector3(1., -1., 0.), 0., false, false)
		low.advance(Vector3(1., 1., 0.), 0., false, false)
	assert_gt(high.front_load, .59)
	assert_lt(low.front_load, .46)
	assert_lt(high.wheel, low.wheel)
	assert_between(high.traction, 0., 1.)
	assert_between(low.traction, 0., 1.)


func test_handbrake_breaks_rear_grip_until_release() -> void:
	var slide := ExitGrip04.new()
	var grip := ExitGrip04.new()
	for i: int in 18:
		slide.advance(Vector3.ONE, 0., false, false)
		grip.advance(Vector3(1., 1., 0.), 0., false, false)
	assert_gt(slide.rear_slip, grip.rear_slip + .15)
	assert_gt(slide.scrub, .8)
	assert_lt(slide.speed, grip.speed)
	for i: int in 46:
		slide.advance(Vector3(0., 1., 0.), .0, false, false)
	assert_almost_eq(slide.hand, 0., .01)
	assert_almost_eq(slide.slip, 0., .01)


func test_release_rewards_a_charge_only_once() -> void:
	var chase := ExitChase04.new()
	for i: int in 22:
		assert_eq(chase.advance(Vector3.ONE), &"")
	assert_gt(chase.charge, .28)
	assert_eq(chase.advance(Vector3(0., 1., 0.)), &"")
	assert_eq(chase.boosts, 1)
	assert_gt(chase.dash, 24)
	assert_eq(chase.advance(Vector3(0., 1., 0.)), &"")
	assert_eq(chase.boosts, 1)
	assert_almost_eq(chase.charge, 0., .001)


func test_air_control_cannot_start_a_drift() -> void:
	var race := ExitChase04.new()
	race.airborne = 25
	for i: int in 12:
		assert_eq(race.advance(Vector3.ONE), &"")
	assert_eq(race.grip.hand, 0.)
	assert_eq(race.charge, 0.)
	assert_eq(race.grip.wheel, 0.)
	assert_false(race.drifting)
	assert_gt(race.lift, 0.)


func test_tug_head_on_costs_speed_while_glance_deflects() -> void:
	var square: ExitChase04 = _at_tug(.1)
	var graze: ExitChase04 = _at_tug(2.84)
	var clear: ExitChase04 = _at_tug(3.43)
	assert_eq(square.contact, &"tug")
	assert_gt(square.smashed, 0)
	assert_lt(square.speed, graze.speed - 6.)
	assert_gt(graze.slide, square.slide)
	assert_gt(graze.grip.spin, .0)
	assert_eq(clear.struck, 0)
	assert_eq(clear.passes, 1)
	assert_gt(clear.dash, 0)


func test_rail_rebounds_and_protects_against_double_counting() -> void:
	var race := ExitChase04.new()
	race.x = race.RAIL + .14
	race.grip.slide = 10.1
	race.contacts.rails(race)
	assert_eq(race.scuffs, 1)
	assert_lt(race.x, race.RAIL)
	assert_lt(race.slide, 0.)
	race.x += .13
	race.grip.slide = .8
	race.contacts.rails(race)
	assert_eq(race.scuffs, 1)
	assert_lt(race.slide, 0.)


func test_high_road_is_a_second_viable_route() -> void:
	var race := ExitChase04.new()
	var outcome: StringName
	while outcome.is_empty() and race.tick < race.TIME:
		var command: Vector3 = race.pilot()
		if race.s > ExitRoad04.FORK - 72. and race.s < ExitRoad04.FORK:
			command.x = clampf((-3.1 - race.x - race.slide * .18) * .39, -1., 1.)
		outcome = race.advance(command)
	assert_eq(outcome, &"win")
	assert_eq(race.bridge, &"overpass")
	assert_gte(race.jumps, 4)
	assert_gte(race.tick, 3600)


func test_braking_or_losing_contact_cancels_the_bank_without_free_boost() -> void:
	for mode: StringName in [&"brake", &"jump", &"slow"]:
		var race := ExitChase04.new()
		race.drifting = true
		race.charge = .713
		var command := Vector3(0., 1., 1.)
		if mode == &"brake":
			command = Vector3(0., -1., 0.)
		elif mode == &"jump":
			race.airborne = 24
		else:
			race.grip.speed = ExitGrip04.MIN_DRIFT_SPEED - .1
		assert_eq(race.advance(command), &"")
		assert_false(race.charged())
		assert_eq(race.dash, 0)
		assert_eq(race.slides, 0)


func test_piecewise_controls_replay_deterministically() -> void:
	var a := ExitChase04.new()
	var b := ExitChase04.new()
	for i: int in 805:
		var steer: float = sin(i * .088)
		var drift: float = float(i % 133 < 38)
		var command := Vector3(steer, 1., drift)
		var done: StringName = a.advance(command)
		assert_eq(b.advance(command), done)
		if done != &"":
			break
	assert_eq(a.s, b.s)
	assert_eq(a.x, b.x)
	assert_eq(a.charge, b.charge)
	assert_eq(a.struck, b.struck)
	assert_eq(a.grip.rear_slip, b.grip.rear_slip)


func test_merge_rechecks_the_new_shoulder_width_on_the_crossing_tick() -> void:
	for side: int in [-1, 1]:
		var race := ExitChase04.new()
		race.route = side
		race.x = 4.52 * side
		race.s = ExitRoad04.JOIN - .12
		race.truck = race.s + 21.
		race.freight.next = race.freight.items.size()
		assert_eq(race.advance(Vector3.ZERO), &"")
		assert_eq(race.route, 0)
		assert_lte(absf(race.x), race.RAIL)


func _at_tug(offset: float) -> ExitChase04:
	var race := ExitChase04.new()
	for drop: ExitFreight04.Drop in race.freight.items:
		if drop.kind == ExitFreight04.Kind.TUG:
			race.s = drop.s - .75
			race.x = drop.x + offset
			break
		race.freight.next += 1
	race.contacts.check(race)
	return race
