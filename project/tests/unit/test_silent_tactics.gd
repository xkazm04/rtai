extends GutTest


func _lane() -> SilentRun06:
	var s := SilentRun06.new()
	s.runner.spawn(Vector2(1.33, 6.52))
	s.watch.guards.remove_at(1)
	var g: SilentWarden06 = s.watch.guards[0]
	g.at = Vector2(1.33, 2.52)
	g.bearing = -PI * .5
	return s


func test_planning_never_moves_the_patrol_or_advances_report_clocks() -> void:
	var s := _lane()
	var old: Vector2 = s.watch.guards[0].at
	var cmd := SilentIntent06.new()
	s.watch.charge = 212
	s.watch.danger = 148
	for i: int in 360:
		s.advance(cmd)
	assert_eq(s.watch.charge, 212)
	assert_eq(s.watch.danger, 148)
	assert_eq(s.watch.guards[0].at, old)
	assert_eq(s.orders.turn, 1)


func test_walking_reaches_cover_faster_and_resumes_after_patrol() -> void:
	var s := SilentRun06.new()
	s.runner.spawn(Vector2(8.7, 8.48))
	var cmd := SilentIntent06.new()
	cmd.walk_to = Vector2(8.7, -2.)
	s.advance(cmd)
	cmd.walk_to = Vector2.INF
	for i: int in 59:
		s.advance(cmd)
	assert_almost_eq(s.runner.travelled, 4.78, .01)
	for i: int in 60:
		s.advance(cmd)
	assert_true(s.orders.busy())
	assert_almost_eq(s.runner.travelled, s.orders.STEP * 2., .01)
	assert_false(s.runner.route.is_empty())
	for i: int in 160:
		s.advance(cmd)
	assert_eq(s.orders.turn, 2)
	assert_true(s.runner.route.is_empty())
	assert_almost_eq(s.runner.at.y, -2., .01)


func test_dash_is_a_noisier_longer_move_for_the_same_point() -> void:
	var s := SilentRun06.new()
	var cmd := SilentIntent06.new()
	s.runner.spawn(Vector2(8.7, 8.48))
	cmd.move = Vector2.UP
	cmd.quick = true
	for i: int in 60:
		s.advance(cmd)
	assert_almost_eq(s.runner.travelled, 8.15, .01)
	assert_gt(s.noise, 54)
	assert_gt(s.orders.available, 3.)


func test_only_a_clear_line_spends_a_round() -> void:
	var s := _lane()
	var cmd := SilentIntent06.new()
	s.runner.spawn(Vector2(8.28, 4.23))
	cmd.fire = true
	cmd.aim = 0
	s.advance(cmd)
	assert_eq(s.orders.rounds, s.orders.CLIP)
	assert_eq(s.orders.available, s.orders.STEP * 2.)
	s.runner.spawn(Vector2(1.33, 6.52))
	s.advance(cmd)
	assert_eq(s.orders.rounds, 1)
	assert_eq(s.orders.available, s.orders.STEP)
	assert_true(s.orders.shot.active())
	assert_false(s.watch.guards[0].scrapped)
	cmd.fire = false
	for i: int in s.orders.shot.HIT:
		s.advance(cmd)
	assert_true(s.watch.guards[0].scrapped)
	assert_eq(s.orders.victims, 1)


func test_front_plating_needs_two_rounds_but_close_cut_uses_none() -> void:
	var s := _lane()
	var cmd := SilentIntent06.new()
	var g: SilentWarden06 = s.watch.guards[0]
	g.bearing = PI * .5
	cmd.fire = true
	s.advance(cmd)
	cmd.fire = false
	for i: int in s.orders.shot.END:
		s.advance(cmd)
	assert_eq(g.armour, 1)
	assert_false(g.scrapped)
	s.runner.spawn(Vector2(1.33, 3.93))
	s.orders.rounds = 0
	assert_eq(s.orders.shot.nearest(s), 0)
	cmd.fire = true
	s.advance(cmd)
	assert_true(s.orders.shot.blade)
	assert_eq(s.orders.strikes, 1)
	assert_eq(s.orders.rounds, 0)
	assert_eq(s.orders.available, .0)


func test_overwatch_spends_the_rest_of_the_turn_and_intercepts_once() -> void:
	var s := _lane()
	var cmd := SilentIntent06.new()
	cmd.ambush = true
	s.advance(cmd)
	assert_eq(s.orders.patrol, s.orders.PHASE)
	assert_eq(s.orders.rounds, 2)
	cmd.ambush = false
	for i: int in 156:
		s.advance(cmd)
	assert_eq(s.orders.counters, 1)
	assert_eq(s.orders.rounds, 1)
	assert_eq(s.orders.turn, 2)
	assert_eq(s.orders.available, s.orders.STEP * 2.)


func test_cover_halves_return_fire_and_a_sentry_cannot_double_tap() -> void:
	for protected: bool in [true, false]:
		var s := _lane()
		var cmd := SilentIntent06.new()
		s.runner.spawn(Vector2(2.66, 6.11))
		s.watch.guards[0].at = Vector2(2.66, 2.61)
		s.watch.guards[0].bearing = PI * .5
		s.watch.guards[0].certainty = .36
		s.runner.tucked = protected
		cmd.end_turn = true
		s.advance(cmd)
		cmd.end_turn = false
		for i: int in 159:
			s.advance(cmd)
		assert_eq(s.orders.received, 1)
		assert_eq(s.orders.hp, s.orders.MAX_HP - (1 if protected else 2))
		assert_eq(s.orders.saves, 1 if protected else 0)


func test_an_action_and_its_release_still_count_as_one_command() -> void:
	var hud := SilentHUD06.new()
	var control := preload("res://dev/field/silent/controls.gd").new()
	hud.state = _lane()
	add_child_autofree(hud)
	var fire := InputEventAction.new()
	fire.action = &"reload"
	for pressed: bool in [true, false]:
		fire.pressed = pressed
		control.feed(fire)
	var first := SilentIntent06.new()
	control.consume(hud, first)
	assert_true(first.fire)
	var again := SilentIntent06.new()
	control.consume(hud, again)
	assert_false(again.fire)


func test_a_crate_does_not_cover_a_flank() -> void:
	var roof: SilentDeck06 = SilentRun06.new().roof
	var p := Vector2(2.66, 6.11)
	assert_true(roof.screened(p))
	assert_true(roof.screened(p, Vector2(2.66, 2.61)))
	assert_false(roof.screened(p, Vector2(2.66, 9.12)))
