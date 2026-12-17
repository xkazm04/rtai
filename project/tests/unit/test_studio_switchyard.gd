extends GutTest
## Compare movement envelopes and events. Route lengths are intentionally
## left free to change as the piers and the recording pilot evolve.


func test_hold_reaches_the_high_arc_and_does_not_repeat() -> void:
	var tap: Vector2 = _jump(1)
	var full: Vector2 = _jump(99)
	assert_between(tap.x, 33., 64.)
	assert_between(full.x, 152., 189.)
	assert_gt(full.y, tap.y + 13.)


func _jump(hold: int) -> Vector2:
	var f := YardRunner.new()
	var c := YardControl.new()
	var start := f.p.y
	var height := .0
	var airtime := .0
	for i: int in 79:
		c.jump = i < hold
		f.advance(c)
		height = maxf(height, start - f.p.y)
		if f.floor_id < 0:
			airtime += 1.
	assert_eq(f.jumps, 1)
	assert_eq(f.floor_id, 0)
	return Vector2(height, airtime)


func test_half_stick_stops_and_reverses_without_crossing_the_ledge() -> void:
	var f := YardRunner.new()
	var c := YardControl.new()
	c.dir = .5
	for i: int in 10:
		f.advance(c)
	assert_almost_eq(f.v.x, .5 * f.SPEED, .01)
	c.dir = 1.
	for i: int in 6:
		f.advance(c)
	c.dir = -1.
	f.advance(c)
	assert_gt(f.motor.skid, 0)
	for i: int in 9:
		f.advance(c)
	assert_lt(f.v.x, 0.)
	c.dir = 0.
	for i: int in 6:
		f.advance(c)
	assert_eq(f.v.x, 0.)
	assert_eq(f.floor_id, 0)


func test_last_grace_tick_is_free_but_the_next_one_is_not() -> void:
	for wait: int in [YardRunner.COYOTE, YardRunner.COYOTE + 1]:
		var f := YardRunner.new()
		var c := YardControl.new()
		c.dir = 1.
		f.coins.charge = 3
		while f.floor_id == 0 and f.tick < 62:
			f.advance(c)
		assert_eq(f.floor_id, -1)
		for i: int in wait - 1:
			f.advance(c)
		c.jump = true
		f.advance(c)
		assert_eq(f.jumps, 1)
		assert_eq(f.spent, 0 if wait == f.COYOTE else 1)


func _on_pier(id: int) -> YardRunner:
	var f := YardRunner.new()
	f.latest = id
	f.floor_id = id
	f.p = f.map.at(id).place(f.tick) + Vector2(102., 0.)
	return f


func test_lift_carry_survives_walk_off_and_expires_at_takeoff() -> void:
	var f := _on_pier(6)
	var c := YardControl.new()
	var deck := f.map.at(6)
	f.p.x = deck.origin.x + deck.width + f.BOOTS - 1.
	f.v.x = f.SPEED
	c.dir = 1.
	f.advance(c)
	assert_eq(f.floor_id, -1)
	assert_lt(f.motor.carry.y, -50.)
	c.jump = true
	f.advance(c)
	assert_lt(f.v.y, -f.JUMP)
	assert_eq(f.motor.carry, Vector2.ZERO)
	assert_eq(f.spent, 0)


func test_drop_rebounds_and_stamps_a_train_exactly_once() -> void:
	var f := _on_pier(4)
	var c := YardControl.new()
	f.floor_id = -1
	f.p = f.map.at(4).lower() + Vector2.UP * 14.
	f.v.y = 335.
	c.down = true
	f.advance(c)
	assert_true(f.motor.diving)
	f.advance(c)
	assert_false(f.motor.diving)
	assert_lt(f.v.y, -1100.)
	assert_gt(f.v.x, 450.)
	assert_eq(f.motor.slams, 1)
	assert_eq(f.coins.sealed.size(), 1)
	var bank := f.coins.charge
	f.coins.freight(f, 4)
	assert_eq(f.coins.sealed.size(), 1)
	assert_eq(f.coins.charge, bank)


func test_timed_cable_throw_beats_auto_release_without_eating_charge() -> void:
	var assisted := _throw(false)
	var timed := _throw(true)
	assert_gt(timed.x, assisted.x)
	assert_lt(timed.y, assisted.y)


func _throw(kick: bool) -> Vector2:
	var f := _on_pier(7)
	var c := YardControl.new()
	f.p.x = f.map.at(7).origin.x + f.map.at(7).width - 101.
	f.coins.charge = 3
	f.v.x = f.SPEED
	c.hook = true
	c.dir = 1.
	while f.thrust == 0 and f.tick < 92:
		c.jump = kick and f.line.enabled and f.line.angle >= f.line.SNAP
		f.advance(c)
	assert_false(f.line.enabled)
	assert_eq(f.line.swings, 1)
	assert_eq(f.line.snaps, int(kick))
	assert_eq(f.spent, 0)
	return f.v


func test_lift_fall_restores_the_safe_pier_and_clears_a_dive() -> void:
	var f := _on_pier(6)
	f.checkpoint = 5
	f.motor.diving = true
	f.wipe(false)
	var c := YardControl.new()
	for i: int in f.respawn:
		f.advance(c)
	assert_eq(f.latest, 5)
	assert_eq(f.floor_id, 5)
	assert_eq(f.hearts, 2)
	assert_false(f.motor.diving)
	assert_eq(f.motor.carry, Vector2.ZERO)


func test_showcase_wins_with_both_routes_and_skill_inputs() -> void:
	var f := YardRunner.new()
	var c := YardControl.new()
	var pilot := YardPilot.new()
	while f.tick < f.LIMIT and f.outcome.is_empty():
		pilot.command(f, c)
		f.advance(c)
	assert_eq(f.outcome, &"win")
	assert_gte(f.tick, 3600)
	assert_eq(f.deaths, 0)
	assert_gt(f.motor.slams, 0)
	assert_gt(f.line.snaps, 0)
	assert_gt(f.spent, 0)
	assert_gt(f.coins.sealed.size(), 0)
	assert_lt(f.coins.sealed.size(), f.coins.trains)
	assert_eq(f.rescue.count(), f.coins.trains + 1)
	assert_eq(f.rescue.remote + f.coins.sealed.size(), f.coins.trains)
	assert_true(f.rescue.isolated(33, f.tick))
	assert_gt(f.rescue.remote, 0)
	assert_gt(f.rescue.key, f.rescue.first)


func test_stick_emerges_smoothly_and_reaches_speed_before_full_deflection() -> void:
	assert_eq(YardControl.response(.199, .2), 0.)
	assert_between(YardControl.response(.21, .2), .001, .035)
	assert_between(YardControl.response(.53, .2), .54, .72)
	assert_almost_eq(YardControl.response(.89, .2), 1., .001)
	assert_almost_eq(YardControl.response(-.89, .2), -1., .001)


func test_partial_stick_holds_enough_spring_momentum_for_the_last_gap() -> void:
	var f := _on_pier(29)
	var c := YardControl.new()
	c.dir = .8
	f.v.x = f.SPEED * c.dir
	f.p.x = f.map.at(29).takeoff() - 40.
	for i: int in 65:
		f.advance(c)
		if f.floor_id == 30:
			break
	assert_eq(f.springs, 1)
	assert_eq(f.floor_id, 30)
	assert_eq(f.deaths, 0)
