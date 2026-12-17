extends GutTest
## Regressions for missing the nose, losing a runner at the back bumper and
## the old 85-tick ghost period after a spin.


func test_sweep_catches_a_crossing_at_the_front_corner_with_both_ends_clear() -> void:
	var car := ExitHull04.new()
	car.half = ExitHull04.PLAYER
	car.right = Vector2.RIGHT
	car.snapshot()
	car.center = Vector2(0., .76)
	var a := Vector2(1.89, 3.04)
	var b := Vector2(2.07, 3.04)
	var contact := car.person(a, b)
	assert_between(contact.x, .13, .16)
	assert_gt(contact.y, 1.89)
	assert_eq(car.person(Vector2(2.11, 3.04), b).x, ExitHull04.NO_CONTACT)
	assert_eq(car.person(Vector2.ZERO, Vector2.ZERO).x, 0.)


func test_sweep_uses_the_vertical_window_during_a_landing() -> void:
	var car := ExitHull04.new()
	car.right = Vector2.RIGHT
	car.half = ExitHull04.PLAYER
	car.rise = 1.92
	car.snapshot()
	var point := Vector2(.2, 1.2)
	assert_eq(car.person(point, point).x, ExitHull04.NO_CONTACT)
	car.rise = 1.6
	assert_almost_eq(car.person(point, point).x, .5, .001)


func test_rear_corner_and_drifting_front_wheel_hit_only_once() -> void:
	for offset: Vector2 in [Vector2(1.47, -2.57), Vector2(2.19, 1.62)]:
		var race := ExitChase04.new()
		race.grip.yaw = .446 if offset.x > 2. else .0
		var crowd := race.crowd
		crowd.step(race)
		crowd.count = 1
		crowd.x[0] = race.x + offset.x
		crowd.s[0] = race.s + offset.y
		crowd.step(race)
		assert_eq(crowd.hits, 1, str(offset))
		crowd.step(race)
		assert_eq(crowd.hits, 1, str(offset))


func test_spinning_opponent_and_spare_racer_are_solid_to_each_other() -> void:
	var race := ExitChase04.new()
	var f := race.rivals
	f.pink = f.cyan
	f.nudge(0, Vector2(-2.87, 0.))
	f.nudge(1, Vector2(2.81, 0.))
	f.roll[0] = 77
	f.launch[0] = 1.
	f.step(race)
	assert_true(f.roll[0] > 0)
	assert_eq(f.pack.bodies[1].push(f.pack.bodies[2]), Vector2.ZERO)
	assert_eq(race.struck, 0)


func test_spinning_rival_still_hits_a_runner_without_billing_the_player() -> void:
	var race := ExitChase04.new()
	var f := race.rivals
	var crowd := race.crowd
	f.roll[0] = 57
	f.launch[0] = 1.
	crowd.step(race)
	crowd.count = 1
	crowd.s[0] = f.pink + .57
	crowd.x[0] = f.lane(0)
	crowd.step(race)
	assert_eq(crowd.rival_hits, 1)
	assert_eq(crowd.hits, 0)


func test_tug_does_not_wait_for_the_lap_counter_to_cross_its_origin() -> void:
	var race := ExitChase04.new()
	for drop: ExitFreight04.Drop in race.freight.items:
		if drop.kind == ExitFreight04.Kind.TUG:
			race.x = drop.x
			race.s = drop.s - 4.12
			race.contacts.check(race)
			assert_eq(race.smashed, 1)
			assert_eq(drop.hit, 0)
			assert_eq(drop.spot(race.s), drop.from)
			race.contacts.check(race)
			assert_eq(race.smashed, 1)
			return
		race.freight.next += 1
	fail_test("No tug on course")


func test_inner_shoulder_appears_over_the_open_section_of_the_split() -> void:
	for side: int in [-1, 1]:
		var race := ExitChase04.new()
		race.s = ExitRoad04.FORK - .08
		race.x = .024 * side
		race.rivals.pink = race.s + 31.
		race.rivals.cyan = race.s + 45.
		race.freight.next = race.freight.items.size()
		assert_eq(race.advance(Vector3.ZERO), &"")
		var body := race.rivals.pack.bodies[0]
		assert_eq(race.route, side)
		assert_lt(body.center.distance_to(body.start), .85)


func test_sideswipe_into_a_cleared_barrier_revokes_the_near_miss() -> void:
	var race := ExitChase04.new()
	var gate := _first_barrier(race)
	race.s = gate.s + .47
	race.x = gate.x + 4.31
	race.tick = 78
	race.contacts.check(race)
	assert_true(gate.bonus)
	assert_eq(race.passes, 1)
	assert_eq(gate.hit, -1)
	race.x -= .677
	race.rivals.pack.refresh(race)
	race.contacts.after_pack(race)
	assert_eq(gate.hit, race.tick)
	assert_eq(race.passes, 0)
	assert_eq(race.dodged, 0)
	assert_eq(race.dash, 0)
	assert_eq(race.struck, 1)
	race.contacts.after_pack(race)
	assert_eq(race.struck, 1)


func test_trailing_driver_can_still_break_a_barrier_rivet_missed() -> void:
	var race := ExitChase04.new()
	var gate := _first_barrier(race)
	race.tick = 300
	race.s = gate.s + 27.
	race.x = 3.4
	var field := race.rivals
	field.pink = gate.s - 2.45
	field.nudge(0, Vector2(gate.x - field.lane(0), .0))
	race.contacts.check(race)
	assert_eq(gate.hit, race.tick)
	assert_eq(race.struck, 0)
	assert_eq(gate.from, gate.spot(race.s))


func test_horn_cue_precedes_the_pilot_and_ignores_the_other_branch() -> void:
	var race := ExitChase04.new()
	var crowd := race.crowd
	crowd.step(race)
	race.collected = ExitChase04.PACKETS
	crowd.count = 1
	crowd.s[0] = race.s + 32.
	crowd.x[0] = race.x
	assert_true(crowd.horn_window(race, 36.))
	assert_false(race.drivers.horn(race))
	crowd.s[0] -= 14.
	assert_true(race.drivers.horn(race))
	crowd.route[0] = 1
	assert_false(crowd.horn_window(race, 36.))
	crowd.route[0] = 0
	crowd.impact[0] = 1
	assert_false(crowd.horn_window(race, 36.))
	crowd.impact[0] = 0
	crowd.horn = 5
	assert_false(crowd.horn_window(race, 36.))


func _first_barrier(race: ExitChase04) -> ExitFreight04.Drop:
	for drop: ExitFreight04.Drop in race.freight.items:
		if drop.kind == ExitFreight04.Kind.BLOCK:
			return drop
		race.freight.next += 1
	return null
