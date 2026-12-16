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
