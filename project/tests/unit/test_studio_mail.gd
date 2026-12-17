extends GutTest


func test_a_wreck_cannot_take_a_second_hit_or_complete_a_strafe() -> void:
	var jet := MailInterceptor.new(2)
	jet.prepare(Vector3.ZERO)
	jet.shoot(jet.PLATING)
	assert_eq(jet.down, 1)
	assert_eq(jet.hp, 0)
	assert_eq(jet.tell, 0)
	var released := false
	for i: int in jet.TELL + 1:
		jet.advance(Vector3.ZERO, i, 0.)
		released = released or jet.release
	assert_false(released)
	assert_lt(jet.p.y, 0.)


func test_stick_input_is_bounded_and_releasing_levels_the_wings() -> void:
	var f := MailFlight.new()
	var c := MailControls.new()
	c.steer = Vector2(1., 1.)
	for i: int in 120:
		f.advance(c)
	assert_eq(MailChart.xy(f.p), MailChart.BOUNDS.end)
	c.steer = Vector2.ZERO
	for i: int in 60:
		f.advance(c)
	assert_lt(f.bank.length(), .004)
	assert_eq(f.velocity, Vector2.ZERO)


func test_held_roll_spends_one_charge_and_requires_release() -> void:
	var roll := MailRoll.new()
	var c := MailControls.new()
	c.evade = true
	for i: int in roll.RELOAD * 3:
		roll.advance(c, .0)
	assert_eq(roll.attempts, 1)
	assert_false(roll.active())
	c.evade = false
	roll.advance(c, .0)
	c.evade = true
	roll.advance(c, .0)
	assert_true(roll.active())
	assert_eq(roll.attempts, 2)


func test_lock_needs_a_continuous_track_and_missiles_cannot_spam() -> void:
	var f := MailFlight.new()
	var c := MailControls.new()
	c.independent = true
	c.missile = true
	for i: int in f.LOCK - 1:
		_point(f, c, 1)
		f.advance(c)
	assert_eq(f.rockets, 0)
	_point(f, c, 4)
	f.advance(c)
	assert_eq(f.lock, 1)
	for i: int in f.LOCK * 2:
		_point(f, c, 4)
		f.advance(c)
	assert_eq(f.rockets, 1)
	assert_eq(f.squad[4].hp, MailInterceptor.PLATING - 6)
	assert_gt(f.rack, 0)


func test_four_downs_without_damage_repair_one_hull_section() -> void:
	var f := MailFlight.new()
	f.hull -= 2
	var c := MailControls.new()
	c.fire = true
	c.independent = true
	for shot: int in 4:
		var jet := f.squad[shot + 1]
		jet.shoot(jet.PLATING - 1)
		_point(f, c, jet.slot)
		f.advance(c)
		c.fire = false
		for i: int in f.CYCLE:
			f.advance(c)
		c.fire = true
	assert_eq(f.kills, 4)
	assert_eq(f.repaired, 1)
	assert_eq(f.hull, f.MAX_HULL - 1)


func test_squadron_leader_needs_both_quota_and_arrival_time() -> void:
	var f := MailFlight.new()
	f.tick = MailChart.ACE_TIME - 2
	f.kills = MailChart.QUOTA
	f.advance(MailControls.new())
	assert_null(f.captain)
	f.kills -= 1
	f.advance(MailControls.new())
	assert_null(f.captain)
	f.kills += 1
	for tick: int in 60:
		f.advance(MailControls.new())
	assert_not_null(f.captain)
	assert_true(f.captain.ace)
	assert_gt(f.captain.hp, MailInterceptor.PLATING)


func test_timing_out_ends_the_sortie_even_with_hull_left() -> void:
	var f := MailFlight.new()
	f.tick = f.DEADLINE - 1
	f.advance(MailControls.new())
	assert_eq(f.outcome, &"loss")
	assert_gt(f.hull, 0)
	var snap := f.report()
	f.advance(MailControls.new())
	assert_eq(f.report(), snap)
	assert_eq(f.tick, f.DEADLINE)


func _point(f: MailFlight, c: MailControls, slot: int) -> void:
	c.aim_from = f.p
	c.aim_dir = f.p.direction_to(f.squad[slot].p)
