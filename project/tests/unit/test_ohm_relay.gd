extends "res://tests/support/relay_fixture.gd"


func test_discharge_and_earliest_kerf_keep_the_existing_clocks() -> void:
	assert_true(LaunchArgs.row("--relay-n41").sim)
	_tick(&"ghost_deploy_4", 3.6)
	_run(17)
	assert_eq(relay.left, 0)
	_tick()
	assert_almost_eq(relay.at, POINT, Vector2.ONE * 0.01)
	assert_almost_eq(relay.direction, Vector2.DOWN, Vector2.ONE * 0.01)
	_run(47)
	assert_eq(ghost.phase, GhostDeploy.Phase.ACTIVE)
	arena.rivet.pos = START
	var first: Fighter = _foe(-1.5, 0)
	var second: Fighter = _foe(0, 2)
	var third: Fighter = _foe(0, 3.2)
	var extra: Fighter = _foe(0, 3.4)
	_tick(&"ghost_deploy_3")
	assert_true(relay.reserved)
	assert_eq(ghost.cooldowns[&"ohm"], 480 - 66)
	assert_eq(ghost.cooldowns[&"kerf"], 600)
	var plan: Array[Fighter] = chain.plan(ghost, ghost.origin, first)
	assert_eq(plan, [second, third] as Array[Fighter])
	_run(12)
	assert_eq(chain.queue, plan)
	assert_eq(relay.left, 0)
	assert_false(first.alive())
	_run(7)
	assert_false(second.alive())
	assert_true(third.alive())
	_run(7)
	assert_false(third.alive())
	assert_true(extra.alive())
	assert_eq(chain.bent_index, 2)
	assert_eq(chain.cut_ticks, PackedInt32Array([79, 86, 93]))


func test_missed_cursor_stays_straight_even_if_target_lock_would_cross() -> void:
	_charge()
	var first: Fighter = _foe(-1.5, 0)
	var across: Fighter = _foe(0, 2.5)
	var straight: Fighter = _foe(2, 0)
	_tick(&"ghost_deploy_3", 4.5)
	assert_eq(relay.left, 0)
	_run(30)
	assert_false(first.alive() or straight.alive())
	assert_true(across.alive())
	assert_eq(chain.bent_index, -1)


func test_refused_press_leaves_the_contact_then_expiry_returns_straight() -> void:
	_charge()
	_tick(&"ghost_deploy_3")
	assert_eq(ghost.last_refusal, &"no_target")
	assert_eq(relay.left, 180)
	var first: Fighter = _foe(-1.5, 0)
	var across: Fighter = _foe(0, 2.5)
	_run(179)
	assert_eq(relay.left, 1)
	_tick(&"ghost_deploy_3")
	assert_eq(relay.left, 0)
	_run(30)
	assert_false(first.alive())
	assert_true(across.alive())


func test_last_legal_press_holds_the_contact_through_the_windup() -> void:
	_charge()
	_run(relay.left - 2)
	var first: Fighter = _foe(-1.5, 0)
	var across: Fighter = _foe(0, 2.5)
	_tick(&"ghost_deploy_3")
	_run(30)
	assert_false(first.alive() or across.alive())
	assert_eq(relay.left, 0)


func test_contact_position_direction_and_lifetime_are_hashed() -> void:
	_charge()
	var before: String = session.world.loop().state_hash()
	relay.at.x += 1.0
	assert_ne(session.world.loop().state_hash(), before)
	relay.at.x -= 1.0
	relay.direction *= -1.0
	assert_ne(session.world.loop().state_hash(), before)
	relay.direction *= -1.0
	assert_eq(session.world.loop().state_hash(), before)
	relay.left -= 1
	assert_ne(session.world.loop().state_hash(), before)


func test_ohm_without_kerf_leaves_no_contact() -> void:
	session.pilot.ghosts.forms.apply_locks([&"ohm"])
	_charge()
	assert_eq(relay.left, 0)


func test_hidden_boss_and_far_targets_leave_an_empty_corner() -> void:
	_charge()
	var first: Fighter = _foe(-1.5, 0)
	var hidden: Fighter = _foe(0, 2)
	hidden.exposed = false
	var boss: Fighter = _foe(0, 3)
	boss.kind = Fighter.Kind.BOSS
	var far: Fighter = _foe(0, 4)
	_tick(&"ghost_deploy_3")
	_run(30)
	assert_false(first.alive())
	assert_true(hidden.alive() and boss.alive() and far.alive())
	assert_false(chain.pending())
	assert_eq(relay.left, 0)


func test_a_first_leg_body_shares_the_budget_with_the_turn() -> void:
	_charge()
	var first: Fighter = _foe(-1.5, 0)
	var lead: Fighter = _foe(-0.2, 0)
	var across: Fighter = _foe(0, 2)
	var far: Fighter = _foe(0, 3.2)
	_tick(&"ghost_deploy_3", 8.4)
	_run(30)
	assert_false(first.alive() or lead.alive() or across.alive())
	assert_true(far.alive())
	assert_eq(chain.bent_index, 3)
