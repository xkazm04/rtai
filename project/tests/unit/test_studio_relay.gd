extends GutTest


func test_mounts_close_a_fixed_length_chain_on_both_sides() -> void:
	for side: float in [-1., 1.]:
		var shoulder := Vector3(.301 * side, -.331, -.143)
		var pole := Vector3(.45 * side, -1., -.47)
		for lift: float in [-.04, .0, .04]:
			var wrist := Vector3(.153 * side, -.173 + lift, -.514)
			var elbow := RelayArmature02.elbow(shoulder, wrist, pole)
			assert_almost_eq(shoulder.distance_to(elbow), RelayArmature02.UPPER, .00001)
			assert_almost_eq(wrist.distance_to(elbow), RelayArmature02.FOREARM, .00001)
			assert_lt(elbow.y, shoulder.y)


func test_hand_impulse_is_once_per_pulse_and_leaves_play_untouched() -> void:
	var d := RelayRun02.new()
	var c := RelayCommand02.new()
	var g := RelayGesture02.new()
	var calm := RelayGesture02.new()
	c.pulse = true
	d.advance(c)
	var before := d.report()
	g.advance(d, Vector2.ZERO, false, true)
	calm.advance(d, Vector2.ZERO, true, true)
	var pose := g.support
	g.advance(d, Vector2.ONE, false, true)
	assert_eq(g.support, pose)
	assert_eq(before, d.report())
	assert_gt(g.feedback, 1.)
	assert_lt(calm.support.origin.length(), pose.origin.length() * .2)
	c.pulse = false
	for i: int in RelayRun02.PULSE - 1:
		d.advance(c)
		g.advance(d, Vector2.ZERO, false, true)
	assert_lt(g.feedback, .03)
	c.pulse = true
	d.advance(c)
	g.advance(d, Vector2.ZERO, false, true)
	assert_eq(d.pulses, 2)
	assert_gt(g.feedback, 1.)


func test_support_opens_on_discharge_then_snaps_to_rewound_spool() -> void:
	var d := RelayRun02.new()
	var c := RelayCommand02.new()
	var g := RelayGesture02.new()
	c.pulse = true
	for i: int in RelayRun02.CELLS * RelayRun02.PULSE + 32:
		d.advance(c)
		g.advance(d, Vector2.ZERO, false, true)
		if d.vent == 42:
			break
	assert_gt(g.released, .92)
	c.pulse = false
	c.wind = true
	d.advance(c)
	g.advance(d, Vector2.ZERO, false, true)
	assert_true(d.rewind.armed)
	assert_eq(d.vent, 0)
	c.wind = false
	for i: int in 10:
		d.advance(c)
		g.advance(d, Vector2.ZERO, false, true)
	assert_lt(g.released, .12)
	c.pulse = true
	d.advance(c)
	g.advance(d, Vector2.ZERO, false, true)
	assert_true(d.rewind.amplified)
	assert_gt(g.feedback, 1.31)


func test_glancing_contacts_mirror_and_die_out_exactly_once() -> void:
	var unit := RelayRoute02.Flight.new(0, 0., &"shield")
	unit.position = Vector3.FORWARD * 5.
	unit.tag(Vector3.RIGHT, Vector3.FORWARD, 9, false)
	var right := unit.impact.flinch(12)
	assert_eq(unit.layers, 1)
	assert_eq(unit.impact.side, 1.)
	assert_almost_eq(unit.impact.relative.length(), .42, .00001)
	unit.tag(Vector3.LEFT, Vector3.FORWARD, 23, false)
	var left := unit.impact.flinch(26)
	assert_almost_eq(left.z, -right.z, .00001)
	assert_eq(unit.layers, 0)
	unit.tag(Vector3.ZERO, Vector3.FORWARD, 43, false)
	assert_eq(unit.impact.ordinal, 2)
	assert_eq(unit.impact.tick, 23)
	assert_eq(unit.impact.flinch(46), Vector3.ZERO)


func test_powered_tag_breaks_both_shield_layers() -> void:
	var unit := RelayRoute02.Flight.new(0, 0., &"shield")
	unit.tag(Vector3.ZERO, Vector3.FORWARD, 9, true)
	assert_true(unit.impact.amplified)
	assert_eq(unit.layers, 0)
	assert_eq(unit.impact.ordinal, 1)


func test_loose_hardware_bounces_on_deck_but_can_clear_the_belt() -> void:
	var inside := RelayFall02.new()
	var outside := RelayFall02.new()
	var deck := Transform3D(Basis.IDENTITY, Vector3(0., .328, -18.))
	inside.toss(deck, Vector3.DOWN * 4., Vector3.LEFT, .12)
	outside.toss(deck.translated(Vector3.RIGHT * 4.), Vector3.DOWN * 4., Vector3.LEFT, .12)
	for i: int in 4:
		inside.step(.1)
		outside.step(.1)
	assert_eq(inside.contacts, 1)
	assert_gt(inside.sparks, 0)
	assert_gt(inside.velocity.y, .0)
	assert_eq(outside.contacts, 0)
	assert_lt(outside.velocity.y, .0)
	assert_almost_eq(inside.pose.origin.z, -17.6, .00001)
	for i: int in RelayFall02.MAX_AGE:
		inside.step(.1)
		outside.step(.1)
	assert_false(inside.alive)
	assert_false(outside.alive)
	inside.toss(deck, Vector3.ZERO, Vector3.ZERO, .12)
	assert_eq(inside.contacts, 0)
	assert_eq(inside.previous, deck.origin)
	assert_eq(inside.sparks, 0)
	assert_true(inside.alive)


func test_player_and_pilot_share_a_winnable_minute_of_commands() -> void:
	var d := RelayRun02.new()
	var cmd := RelayCommand02.new()
	var runner := RelayPilot02.new()
	var g := RelayGesture02.new()
	var impacts := 0
	var used := 0
	while d.outcome == &"" and d.tick < 6000:
		runner.steer(d, cmd)
		d.advance(cmd)
		g.advance(d, cmd.aim, false, true)
		if d.cooldown == RelayRun02.PULSE:
			used += 1
			if g.feedback <= 0. or not g.support.is_finite():
				fail_test("Invalid pulse feedback")
				return
	for flight: RelayRoute02.Flight in d.course.flights:
		impacts += flight.impact.ordinal
	assert_eq(d.outcome, &"win")
	assert_gte(d.tick, 3600)
	assert_eq(used, d.pulses + d.opened)
	assert_eq(d.hits, impacts)
	assert_eq(d.link.progress, RelayRetrieval02.TICKS)
	assert_gt(g.dock.x, .96)
	assert_lt(g.dock.y, .49)


func test_pad_route_misses_first_rewind_then_pops_shield_and_wins() -> void:
	var initial := TestStateGuard.snapshot(get_tree())
	var pad := RelayPadRoute02.new()
	var d := RelayRun02.new()
	var c := RelayCommand02.new()
	var mistimed := false
	var split := false
	var errors := 0
	if not pad.install():
		initial.restore(get_tree())
		fail_test("Controller bindings are missing")
		return
	while d.outcome == &"" and d.tick < 5600:
		pad.send(d)
		c.sample(d.aim)
		d.advance(c)
		mistimed = mistimed or d.rewind.locked
		if d.cooldown == RelayRun02.PULSE and d.rewind.amplified and d.struck:
			split = d.struck.kind == &"shield" and d.struck.layers == 0
		if c.pulse != pad.wish.pulse or c.hop != pad.wish.hop or c.wind != pad.wish.wind:
			errors += 1
		if pad.wish.hop:
			await get_tree().process_frame
	pad.release()
	initial.restore(get_tree())
	assert_eq(errors, 0)
	assert_true(c.stick)
	assert_true(mistimed)
	assert_true(split)
	assert_eq(d.rewind.wins, 1)
	assert_eq(d.outcome, &"win")


func test_shock_is_a_single_hand_reaction_that_settings_can_disable() -> void:
	var d := RelayRun02.new()
	var g := RelayGesture02.new()
	var off := RelayGesture02.new()
	d.hurt = 36
	g.advance(d, Vector2.ZERO, false, true)
	off.advance(d, Vector2.ZERO, false, false)
	assert_gt(g.stagger, .93)
	assert_gt(g.released, off.released)
	assert_eq(off.stagger, .0)
