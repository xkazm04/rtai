extends "res://tests/support/relay_fixture.gd"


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


func test_a_lethal_drop_can_lose_the_turn_when_the_first_body_settles() -> void:
	_charge()
	var first: Fighter = _foe(-1.5, 0)
	@warning_ignore("return_value_discarded")
	_foe(0, 2.0)
	_tick()
	var view: KerfChainView = _view()
	assert_true(view._idle)
	session.street.rest = GauntletRest.new(Rect2(0, -0.5, 26, 10), [])
	var before: Vector2 = first.pos
	var expected: Vector2 = session.street.rest.body_position(first)
	assert_ne(before, expected)
	var hash_before: String = session.world.loop().state_hash()
	view._process(0.0)
	assert_eq(session.world.loop().state_hash(), hash_before)
	assert_eq(first.pos, before)
	assert_false(view._idle)
	_tick(&"ghost_deploy_3")
	_run(19)
	assert_false(first.alive())
	assert_eq(first.pos, expected)
	assert_eq(chain.bent_index, -1)


func test_surviving_target_never_inherits_a_prone_landing() -> void:
	_charge()
	var first: Fighter = _foe(-1.5, 0)
	@warning_ignore("return_value_discarded")
	_foe(0, 2.0)
	session.street.rest = GauntletRest.new(Rect2(0, -0.5, 26, 10), [])
	assert_ne(first.pos, session.street.rest.body_position(first))
	_tick()
	first.hp_floor = 1.0
	var lead: RelayLead = RelayLead.new()
	assert_eq(lead.forecast(ghost, 12, first).point(first), first.pos)
	first.hp_floor = 0.0
	first.damage_k = 0.0
	assert_eq(lead.forecast(ghost, 12, first).point(first), first.pos)
	assert_true(_view()._idle)
	_tick(&"ghost_deploy_3")
	_run(19)
	assert_true(first.alive())
	assert_eq(chain.bent_index, 2)
