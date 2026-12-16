extends "res://tests/support/relay_fixture.gd"


func _view() -> KerfChainView:
	var host: GhostDeployView = GhostDeployView.new()
	host.stage = session.stage
	add_child_autofree(host)
	for node: Node in host.get_children():
		if node is KerfChainView:
			var view: KerfChainView = node
			view._process(0.0)
			return view
	return null


func test_a_crossing_without_a_body_beyond_the_corner_never_shows_a_turn() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.5, 0)
	_tick()
	var view: KerfChainView = _view()
	assert_true(view.visible)
	assert_false(view._idle)
	_tick(&"ghost_deploy_3")
	view._process(0.0)
	assert_true(relay.reserved)
	assert_false(view._ready_turn)
	_run(30)
	assert_eq(chain.cut_ticks.size(), 1)
	assert_eq(chain.bent_index, -1)


func test_preview_and_cut_share_the_clearance_between_two_outgoing_bodies() -> void:
	_charge()
	var first: Fighter = _foe(-1.0, 0)
	var next: Fighter = _foe(0.5, 1.3)
	var far: Fighter = _foe(-0.5, 2.4)
	arena.walls.boxes.append(Rect2(POINT + Vector2(-0.09, 1.8), Vector2(0.18, 0.1)))
	assert_true(GhostDeploySpot.clear(session.stage, POINT, far.pos))
	assert_false(GhostDeploySpot.clear(session.stage, next.pos, far.pos))
	_tick()
	var view: KerfChainView = _view()
	assert_true(view._idle)
	assert_eq(view._route.targets, [next] as Array[Fighter])
	_tick(&"ghost_deploy_3")
	_run(30)
	assert_false(first.alive() or next.alive())
	assert_true(far.alive())
	assert_eq(chain.cut_ticks.size(), 2)


func test_last_frame_does_not_offer_an_already_expiring_press() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.5, 0)
	@warning_ignore("return_value_discarded")
	_foe(0, 2.0)
	_run(relay.left - 2)
	var view: KerfChainView = _view()
	assert_true(view._idle)
	_tick()
	view._process(0.0)
	assert_eq(relay.left, 1)
	assert_false(view._idle)
	_tick(&"ghost_deploy_3")
	_run(30)
	assert_eq(chain.bent_index, -1)


func test_approaching_file_lights_early_without_mutating_or_retargeting_a_body() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.0, 0)
	var crossing: Fighter = _foe(2.7, 2.0)
	_tick()
	var view: KerfChainView = _view()
	assert_false(view._idle)
	for i: int in 4:
		crossing.pos.x -= 0.075
		_tick()
		view._process(0.0)
	assert_true(view._idle)
	var original: Vector2 = crossing.pos
	var before: String = session.world.loop().state_hash()
	for i: int in 3:
		view._process(0.0)
	assert_eq(session.world.loop().state_hash(), before)
	assert_eq(crossing.pos, original)
	assert_true(chain.queue.is_empty())
	_tick(&"ghost_deploy_3")
	for i: int in 12:
		crossing.pos.x -= 0.075
		_tick()
	_run(7)
	assert_false(crossing.alive())
	assert_eq(chain.bent_index, 2)


func test_prediction_stops_at_a_wall_and_forgets_a_stale_sample() -> void:
	_tick()
	var track: RelayLead = RelayLead.new()
	var foe: Fighter = _foe(0.0, 1.0)
	track.watch(arena, 100)
	foe.pos.y += 0.15
	track.watch(arena, 102)
	arena.walls.boxes.append(Rect2(POINT + Vector2(-0.2, 1.5), Vector2(0.4, 0.1)))
	var guess: Vector2 = track.forecast(ghost, 12).point(foe)
	assert_gt(guess.y, foe.pos.y)
	assert_lt(guess.y, POINT.y + 1.51)
	track.watch(arena, 125)
	assert_eq(track.forecast(ghost, 12).point(foe), foe.pos)


func test_short_aim_leaves_a_visible_gap_even_when_kerf_can_snap_straight() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.5, 0)
	@warning_ignore("return_value_discarded")
	_foe(0, 2.0)
	_tick(&"", 4.2)
	var view: KerfChainView = _view()
	assert_true(view._stroke.short)
	assert_false(view._idle)
	assert_eq(view._stroke.to, START + Vector2.RIGHT * relay.view_input.aim_m)
	assert_gt(POINT.distance_to(view._stroke.to), SoulsN39.shipped().circuit_half_m)
	_tick(&"ghost_deploy_3", 4.2)
	view._process(0.0)
	assert_false(view._stroke.short)
	assert_false(view._stroke.pending)
	_run(30)
	assert_eq(chain.bent_index, -1)


func test_bridge_uses_only_the_gap_and_waits_until_impact_to_show_the_cut() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.0, 0)
	var other: Fighter = _foe(0, 2.0)
	_tick(&"ghost_deploy_3")
	_run(12)
	var view: KerfChainView = _view()
	for i: int in 7:
		view._process(0.0)
		assert_true(view._stroke.pending)
		assert_almost_eq(view._stroke.built, float(i + 1) / 7.0, 0.001)
		assert_eq(view._bend, -1)
		assert_true(other.alive())
		_tick()
	view._process(0.0)
	assert_false(view._stroke.pending)
	assert_eq(view._bend, 2)
	assert_false(other.alive())


func test_pending_bridge_stops_on_a_block_or_death_and_keeps_still_when_reduced() -> void:
	_charge()
	@warning_ignore("return_value_discarded")
	_foe(-1.0, 0)
	@warning_ignore("return_value_discarded")
	_foe(0, 2.0)
	_tick(&"ghost_deploy_3")
	_run(12)
	var stroke: RelayStroke = RelayStroke.new()
	stroke.wait_for(ghost, true)
	assert_true(stroke.pending)
	assert_eq(stroke.built, 1.0)
	arena.walls.boxes.append(Rect2(POINT + Vector2(-0.2, 0.8), Vector2(0.4, 0.1)))
	stroke.reset()
	stroke.wait_for(ghost, false)
	assert_false(stroke.pending)
	arena.walls.boxes.remove_at(arena.walls.boxes.size() - 1)
	arena.rivet.hp = 0
	stroke.wait_for(ghost, false)
	assert_false(stroke.pending)
