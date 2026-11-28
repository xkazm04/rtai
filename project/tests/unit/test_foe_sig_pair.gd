extends "res://tests/unit/test_foe_sig.gd".PairArena


func test_first_step_is_at_run_speed_on_the_holders_first_round() -> void:
	first.cooldown = 15
	_assert_launch(first, second, 1)
	var mover: EnemyAgent = squad.mind_for(second).agent
	assert_eq(mover.run_k, 1.6)
	mover.vel = Vector2.ZERO
	for tick: int in 60:
		EnemyMotor.steer(mover, Vector2.RIGHT * 20.0, Vector2.INF, squad.pit)
	assert_almost_eq(mover.vel.length(), 1.6 * mover.arch.speed_mps, 0.0001)


func test_street_offset_crosses_rivets_x_inside_an_eight_metre_street() -> void:
	_angular_pair(0.0)
	squad.pit.bounds = Rect2(-30, -4, 60, 8)
	arena.rivet.pos = Vector2(4, 1)
	_assert_launch(first, second, 1)
	var goal: Vector2 = squad.mind_for(second).agent.goal
	assert_true(squad.pit.bounds.has_point(goal))
	assert_lt(goal.x, arena.rivet.pos.x)
	var to_holder: Vector2 = first.pos - arena.rivet.pos
	var to_goal: Vector2 = goal - arena.rivet.pos
	assert_gte(absf(rad_to_deg(to_holder.angle_to(to_goal))), 60.0)


func test_period_handoff_launches_on_the_new_holders_round() -> void:
	var period: int = squad.mind_for(first).agent.arch.sig.swap_ticks
	_assert_launch(first, second, 1)
	_step(1 + period)
	_roles(first, second)
	second.cooldown = 8
	_assert_launch(second, first, 2 + period)


func test_pair_without_run_factor_walks_and_hands_off_on_arrival() -> void:
	var arch: EnemyRoster.Archetype = squad.mind_for(second).agent.arch
	arch.sig = FoeSigRow.from_row(DataTable.new(), {"kind": "pair", "swap_s": 2.5})
	assert_eq(arch.sig.run_k, 1.0)
	_assert_launch(first, second, 1)
	second.pos = squad.mind_for(second).agent.goal + Vector2(0, 0.9)
	_assert_launch(second, first, 3)


func test_id_pairs_survive_an_interleaved_kind_and_a_death() -> void:
	var patrol: Fighter = squad.spawn_member(arena, Vector2(-15, -15), &"patrol_cop")
	var third: Fighter = _spawn(Vector2(-12, 0))
	var fourth: Fighter = _spawn(Vector2(-11, -2))
	var odd: Fighter = _spawn(Vector2(5, 12))
	_assert_launch(first, second, 1)
	_roles(fourth, third)
	assert_null(squad.mind_for(patrol).sig)
	var solo: SquadMind = squad.mind_for(odd)
	assert_false(solo.agent.gait is FoeSigPairGait)
	assert_eq(solo.sig.velocity(solo, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(solo.sig.may_fire(solo, arena.tick))
	assert_eq(solo.sig.separation(Vector2.LEFT, Vector2.UP), Vector2.LEFT)
	var fallen: EnemyAgent = squad.mind_for(second).agent
	second.hp = 0
	_step(3)
	assert_eq(fallen.run_k, 1.0)
	_roles(fourth, third)
	var survivor: SquadMind = squad.mind_for(first)
	assert_eq(survivor.sig.velocity(survivor, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(survivor.sig.may_fire(survivor, arena.tick))


func test_survivor_can_pair_with_a_nearby_spare() -> void:
	var spare: Fighter = _spawn(Vector2(13, 3))
	_assert_launch(first, second, 1)
	second.hp = 0
	_step(3)
	var survivor: FoeSigPairGait = squad.mind_for(first).agent.gait as FoeSigPairGait
	var replacement: FoeSigPairGait = squad.mind_for(spare).agent.gait as FoeSigPairGait
	assert_eq(survivor.partner_id, spare.id)
	assert_eq(replacement.partner_id, first.id)


func test_mover_abandons_its_flank_as_soon_as_the_holder_dies() -> void:
	_assert_launch(first, second, 1)
	var mover: SquadMind = squad.mind_for(second)
	first.hp = 0
	# Between ordinary plan slots the survivor still drops the pair's goal immediately.
	var tick: int = 3 if (3 + second.id) % SquadMind.PLAN_TICKS != 0 else 4
	_step(tick)
	assert_eq(mover.agent.run_k, 1.0)
	assert_eq(mover.motion, EnemyAgent.State.ENGAGE)
	assert_true(mover.strafing)
	assert_true(mover.sig.may_fire(mover, tick))


func test_runner_drops_to_walk_top_inside_danger_range() -> void:
	_assert_launch(first, second, 1)
	second.pos = Vector2(1, 3)
	_step(3)
	assert_eq(squad.mind_for(second).agent.run_k, 1.0)
	assert_eq((squad.mind_for(first).agent.gait as FoeSigPairGait).run_tick, FoeGait.NEVER)


func test_blocked_holder_hands_off_to_the_member_with_sight() -> void:
	second.pos = Vector2(11, 3)
	squad.set_route_map(
		GuardRouteMap.new(Rect2(-30, -30, 60, 60), [Rect2(5, -0.4, 1, 0.8)], null, 0.45)
	)
	second.cooldown = 4
	_assert_launch(second, first, 1)
	second.pos = Vector2(10, 0)
	_step(arena.tick + 1)
	for h: Fighter in [first, second]:
		var mind: SquadMind = squad.mind_for(h)
		assert_eq(mind.agent.run_k, 1.0)
		assert_eq(mind.sig.velocity(mind, squad.pit, arena.guard_map), Vector2.INF)
		assert_true(mind.sig.may_fire(mind, arena.tick))


func _angular_pair(degrees: float) -> void:
	var arch: EnemyRoster.Archetype = squad.mind_for(second).agent.arch
	arch.sig = FoeSigRow.from_row(
		DataTable.new(), {"kind": "pair", "swap_s": 2.5, "run_k": 1.6, "flank_deg": degrees}
	)


func _planned_goal() -> Vector2:
	_step(1)
	var gait: FoeSigPairGait = squad.mind_for(first).agent.gait as FoeSigPairGait
	return gait.flank


func test_angular_flank_rotates_from_the_runner_away_from_its_holder() -> void:
	_angular_pair(75.0)
	second.pos = Vector2(0, 10)
	var goal: Vector2 = _planned_goal()
	var expected: Vector2 = Vector2.DOWN.rotated(deg_to_rad(75.0)) * 12.0
	assert_almost_eq(goal, expected, Vector2.ONE * 0.001)


func test_angular_flank_fits_a_narrow_street_without_losing_bearing() -> void:
	_angular_pair(60.0)
	second.pos = Vector2(10, 0)
	squad.pit.bounds = Rect2(-30, -6, 60, 12)
	var goal: Vector2 = _planned_goal()
	assert_true(squad.pit.bounds.has_point(goal))
	assert_almost_eq(rad_to_deg(Vector2.RIGHT.angle_to(goal)), 60.0, 0.001)
	assert_gt(goal.length(), 4.0)


func test_angular_flank_checks_the_other_side_of_a_blocked_lane() -> void:
	_angular_pair(75.0)
	second.pos = Vector2(10, 0)
	squad.set_route_map(
		GuardRouteMap.new(Rect2(-30, -30, 60, 60), [Rect2(-20, 2, 40, 1)], null, 0.45)
	)
	var goal: Vector2 = _planned_goal()
	assert_almost_eq(goal, Vector2.RIGHT.rotated(deg_to_rad(-75.0)) * 12.0, Vector2.ONE * 0.001)


func test_angular_flank_releases_the_pair_when_both_lanes_are_blocked() -> void:
	_angular_pair(75.0)
	second.pos = Vector2(10, 0)
	var walls: Array[Rect2] = [Rect2(-20, 2, 40, 1), Rect2(-20, -3, 40, 1)]
	squad.set_route_map(GuardRouteMap.new(Rect2(-30, -30, 60, 60), walls, null, 0.45))
	assert_eq(_planned_goal(), Vector2.INF)


func test_angular_runner_follows_the_checked_segment_on_its_first_stride() -> void:
	_angular_pair(75.0)
	var origin: Vector2 = Vector2(5, 10)
	second.pos = origin
	_assert_launch(first, second, 1)
	var mover: EnemyAgent = squad.mind_for(second).agent
	assert_lt(mover.goal.x, 0.0)
	assert_almost_eq(mover.vel.normalized(), origin.direction_to(mover.goal), Vector2.ONE * 0.001)


func test_blocked_outer_turn_cannot_fold_back_toward_the_holder() -> void:
	_angular_pair(75.0)
	second.pos = Vector2(0, 10)
	var walls: Array[Rect2] = [Rect2(-2, -18, 1, 36)]
	squad.set_route_map(GuardRouteMap.new(Rect2(-30, -30, 60, 60), walls, null, 0.45))
	assert_eq(_planned_goal(), Vector2.INF)
