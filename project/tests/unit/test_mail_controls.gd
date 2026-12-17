extends GutTest


func test_pilot_flies_a_legal_stick_and_replays_identically() -> void:
	var f := MailFlight.new()
	var replay := MailFlight.new()
	var c := MailControls.new()
	var pilot := MailPilot.new()
	var limit := .0
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		pilot.steer(f, c)
		limit = maxf(limit, c.steer.length())
		f.advance(c)
		replay.advance(c)
	assert_lte(limit, 1.00001)
	assert_eq(f.outcome, &"win")
	assert_eq(f.report(), replay.report())
	assert_eq(f.p, replay.p)
	assert_gt(f.landed, 0)
	assert_gt(f.evaded, 0)
	assert_gte(f.tick, 3600)


func test_controller_can_finish_the_dogfight_with_sticks_and_buttons() -> void:
	var initial := TestStateGuard.snapshot(get_tree())
	var pad := MailPadRoute.new()
	var f := MailFlight.new()
	var c := MailControls.new()
	if not pad.install():
		initial.restore(get_tree())
		fail_test("Controller bindings are missing")
		return
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		pad.send(f)
		c.read()
		f.advance(c)
		if pad.wish.missile:
			await get_tree().process_frame
	pad.release()
	initial.restore(get_tree())
	assert_eq(f.outcome, &"win")
	assert_gte(f.kills, MailChart.QUOTA + 1)
	assert_gt(f.rockets, 0)
	assert_gt(f.roll.landed, 0)


func test_field_secondary_action_launches_a_missile_without_pressing_melee() -> void:
	var initial := TestStateGuard.snapshot(get_tree())
	PlayerActions.shipped(true).install()
	var c := MailControls.new()
	Input.action_press(&"guard")
	c.read()
	var launched := c.missile and not c.fire and not Input.is_action_pressed(&"melee")
	Input.action_release(&"guard")
	await get_tree().process_frame
	await get_tree().process_frame
	c.read()
	initial.restore(get_tree())
	assert_true(launched)
	assert_false(c.missile)


func test_slow_keyboard_corrections_with_no_missiles_can_still_clear() -> void:
	var f := MailFlight.new()
	var c := MailControls.new()
	var prey: MailInterceptor
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		if f.tick % 14 == 0:
			prey = _select(f, prey)
			c.steer = Vector2.ZERO
			if prey:
				var delta := MailChart.xy(prey.p - f.p)
				if absf(delta.x) > 3.6:
					c.steer.x = signf(delta.x)
				if absf(delta.y) > 3.6:
					c.steer.y = signf(delta.y)
			c.steer = c.steer.normalized()
		c.fire = f.tick > 90
		c.evade = f.salvo == 13 and f.shots % 4 != 0
		f.advance(c)
	_record(f, "keyboard")
	assert_eq(f.outcome, &"win")
	assert_gt(f.fired, f.landed)
	assert_eq(f.rockets, 0)
	assert_gt(f.shots, f.evaded)


func test_aggressive_flying_and_snap_aim_can_win_without_rolling() -> void:
	var f := MailFlight.new()
	var c := MailControls.new()
	var prey: MailInterceptor
	c.missile = true
	c.fire = true
	c.independent = true
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		c.steer = Vector2(cos(f.tick * .032), sin(f.tick * .032))
		# Keep the cursor direction for eight ticks while the chase origin moves.
		c.aim_from = f.p + Vector3(-1., 2.8, 10.7)
		if f.tick % 8 == 0:
			prey = _select(f, prey)
			if prey:
				c.aim_dir = c.aim_from.direction_to(prey.p)
		f.advance(c)
	_record(f, "aggressive")
	assert_eq(f.outcome, &"win")
	assert_gt(f.rockets, 0)
	assert_eq(f.roll.attempts, 0)
	assert_gt(f.evaded, 0)


func test_holding_fire_in_a_straight_line_is_not_enough() -> void:
	var f := MailFlight.new()
	var c := MailControls.new()
	c.fire = true
	c.missile = true
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		f.advance(c)
	_record(f, "straight")
	assert_eq(f.outcome, &"loss")
	assert_gt(f.kills, 0)


func test_right_stick_selects_a_camera_ray_and_recentres_after_release() -> void:
	var initial := TestStateGuard.snapshot(get_tree())
	var pad := MailPadRoute.new()
	var c := MailControls.new()
	if not pad.install():
		initial.restore(get_tree())
		fail_test("Controller bindings are missing")
		return
	var screen := SubViewport.new()
	screen.size = Vector2i(1280, 800)
	add_child_autofree(screen)
	var lens := Camera3D.new()
	screen.add_child(lens)
	lens.position = Vector3(-1., 2., 10.)
	lens.current = true
	pad.point(Vector2(.72, .49))
	c.read()
	for i: int in 10:
		c.target(lens, false, Vector3.ZERO)
	var heading := c.aim_dir
	var ray := lens.unproject_position(c.aim_from + heading * 42.)
	var offset := ray.distance_to(c.pointer)
	pad.release()
	c.read()
	c.target(lens, false, Vector3.ZERO)
	var tracking := c.independent
	for i: int in 60:
		c.target(lens, false, Vector3.ZERO)
	initial.restore(get_tree())
	assert_true(tracking)
	assert_gt(heading.x, .0)
	assert_gt(heading.y, .0)
	assert_lt(offset, .01)
	assert_false(c.independent)


func _record(f: MailFlight, style: String) -> void:
	Log.info("mail", "%s %d %s %s" % [style, f.tick, f.outcome, f.report()])


func _select(f: MailFlight, current: MailInterceptor) -> MailInterceptor:
	if f.captain:
		return f.captain
	if current and not current.down:
		return current
	var best := INF
	var prey: MailInterceptor
	for jet: MailInterceptor in f.squad:
		var separation := MailChart.xy(f.p - jet.p).length()
		if not jet.down and separation < best:
			prey = jet
			best = separation
	return prey
