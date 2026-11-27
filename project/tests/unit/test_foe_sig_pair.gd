extends GutTest

var rng: RandomNumberGenerator
var arena: CombatArena
var squad: ArenaSquad
var first: Fighter
var second: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=swat"])
	rng = RngRegistry.new(33).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.rivet.pos = Vector2.ZERO
	first = _spawn(Vector2(12, 0))
	second = _spawn(Vector2(11, 2))


func after_each() -> void:
	LaunchArgs.parse()


func _spawn(at: Vector2) -> Fighter:
	var h: Fighter = squad.spawn_member(arena, at, &"swat")
	h.pos = at
	h.cooldown = 0
	return h


func _step(tick: int) -> void:
	arena.tick = tick
	var ordered: Array[Fighter] = squad.assign(arena)
	for h: Fighter in ordered:
		if h.alive() and squad.owns(h):
			@warning_ignore("return_value_discarded")
			squad.step(h, arena, rng)


func _roles(holds: Fighter, moves: Fighter) -> void:
	var holder: SquadMind = squad.mind_for(holds)
	var mover: SquadMind = squad.mind_for(moves)
	assert_eq(holder.agent.vel, Vector2.ZERO)
	assert_eq(holder.agent.gait.mode, FoeGait.Mode.FIGHT)
	assert_true(holder.agent.gait.may_fire(arena.tick))
	assert_true(holder.sig.may_fire(holder, arena.tick))
	assert_eq(mover.motion, EnemyAgent.State.FLANK)
	assert_eq(mover.agent.gait.mode, FoeGait.Mode.TRAVEL)
	assert_false(mover.sig.may_fire(mover, arena.tick))
	assert_gt(mover.agent.vel.length(), 0.0)


func test_first_step_is_at_travel_speed_on_the_holders_first_round() -> void:
	first.cooldown = 15
	_assert_launch(first, second, 1)


func _assert_launch(holds: Fighter, moves: Fighter, start: int) -> void:
	var origin: Vector2 = moves.pos
	var cover_at: Vector2 = holds.pos
	var holder: EnemyAgent = squad.mind_for(holds).agent
	var mover: EnemyAgent = squad.mind_for(moves).agent
	for tick: int in range(start, start + 40):
		_step(tick)
		assert_eq(holds.pos, cover_at)
		if holder.shot_tick != tick:
			assert_eq(moves.pos, origin, "runner waits through the holder's cooldown and windup")
			continue
		_roles(holds, moves)
		assert_almost_eq(mover.vel.length(), mover.gait.speed_cap(mover.arch), 0.0001)
		assert_almost_eq(moves.pos.distance_to(origin) / SimClock.TICK_DT, 3.4, 0.001)
		assert_ne(mover.shot_tick, tick)
		return
	fail_test("the holder never released its opening round")


func test_flank_crosses_rivets_x_inside_an_eight_metre_street() -> void:
	squad.pit.bounds = Rect2(-30, -4, 60, 8)
	arena.rivet.pos = Vector2(4, 1)
	_step(1)
	_step(2)
	var goal: Vector2 = squad.mind_for(second).agent.goal
	assert_true(squad.pit.bounds.has_point(goal))
	assert_lt(goal.x, arena.rivet.pos.x)
	var to_holder: Vector2 = first.pos - arena.rivet.pos
	var to_goal: Vector2 = goal - arena.rivet.pos
	assert_gte(absf(rad_to_deg(to_holder.angle_to(to_goal))), 60.0)


func test_period_handoff_launches_on_the_new_holders_round() -> void:
	var period: int = squad.mind_for(first).agent.arch.sig.swap_ticks
	_step(1)
	_step(2)
	_step(1 + period)
	_roles(first, second)
	second.cooldown = 8
	_assert_launch(second, first, 2 + period)


func test_arrival_hands_off_before_the_period() -> void:
	_step(1)
	_step(2)
	second.pos = squad.mind_for(second).agent.goal + Vector2(0, 0.9)
	_assert_launch(second, first, 3)


func test_holder_uses_the_pairs_only_token() -> void:
	arena.tick = 1
	@warning_ignore("return_value_discarded")
	squad.assign(arena)
	var holder: SquadMind = squad.mind_for(first)
	var mover: SquadMind = squad.mind_for(second)
	holder.agent.token = false
	mover.agent.token = true
	@warning_ignore("return_value_discarded")
	squad.step(first, arena, rng)
	assert_true(holder.agent.token)
	assert_false(mover.agent.token)


func test_id_pairs_survive_an_interleaved_kind_and_a_death() -> void:
	var patrol: Fighter = squad.spawn_member(arena, Vector2(-15, -15), &"patrol_cop")
	var third: Fighter = _spawn(Vector2(-12, 0))
	var fourth: Fighter = _spawn(Vector2(-11, -2))
	var odd: Fighter = _spawn(Vector2(5, 12))
	_step(1)
	_step(2)
	_roles(first, second)
	_roles(fourth, third)
	assert_null(squad.mind_for(patrol).sig)
	assert_false(squad.mind_for(odd).agent.gait is FoeSigPairGait)
	second.hp = 0
	_step(3)
	_roles(fourth, third)
	var survivor: SquadMind = squad.mind_for(first)
	assert_eq(survivor.sig.velocity(survivor, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(survivor.sig.may_fire(survivor, arena.tick))


func test_survivor_can_pair_with_a_nearby_spare() -> void:
	var spare: Fighter = _spawn(Vector2(13, 3))
	_step(1)
	_step(2)
	second.hp = 0
	_step(3)
	var survivor: FoeSigPairGait = squad.mind_for(first).agent.gait as FoeSigPairGait
	var replacement: FoeSigPairGait = squad.mind_for(spare).agent.gait as FoeSigPairGait
	assert_not_null(replacement)
	assert_eq(survivor.partner_id, spare.id)
	assert_eq(replacement.partner_id, first.id)


func test_lone_member_has_no_override() -> void:
	second.hp = 0
	_step(1)
	var solo: SquadMind = squad.mind_for(first)
	assert_eq(solo.sig.velocity(solo, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(solo.sig.may_fire(solo, arena.tick))
	assert_eq(solo.sig.separation(Vector2.LEFT, Vector2.UP), Vector2.LEFT)


func test_mover_abandons_its_flank_as_soon_as_the_holder_dies() -> void:
	_step(1)
	var mover: SquadMind = squad.mind_for(second)
	assert_eq(mover.motion, EnemyAgent.State.FLANK)
	first.hp = 0
	# Between ordinary plan slots the survivor still drops the pair's goal immediately.
	var tick: int = 2 if (2 + second.id) % SquadMind.PLAN_TICKS != 0 else 3
	_step(tick)
	assert_eq(mover.motion, EnemyAgent.State.ENGAGE)
	assert_true(mover.strafing)
	assert_true(mover.sig.may_fire(mover, tick))


func test_runner_can_pass_close_to_rivet_while_its_holder_has_sight() -> void:
	_step(1)
	_step(2)
	second.pos = Vector2(1, 3)
	_step(3)
	_roles(first, second)
	assert_lt(squad.mind_for(second).agent.goal.x, arena.rivet.pos.x)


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
		assert_eq(mind.sig.velocity(mind, squad.pit, arena.guard_map), Vector2.INF)
		assert_true(mind.sig.may_fire(mind, arena.tick))
