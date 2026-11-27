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


func test_pair_runs_one_flank_and_keeps_one_live_rifle() -> void:
	var origin: Vector2 = first.pos
	for tick: int in range(1, 31):
		_step(tick)
	_roles(first, second)
	assert_eq(first.pos, origin)
	var holder: EnemyAgent = squad.mind_for(first).agent
	var mover: EnemyAgent = squad.mind_for(second).agent
	assert_almost_eq(mover.vel.length(), mover.arch.speed_mps, 0.0001)
	assert_almost_eq(mover.goal.length(), mover.arch.preferred_m, 0.0001)
	assert_gt(absf(rad_to_deg(origin.angle_to(mover.goal))), 60.0)
	assert_gt(holder.shot_tick, 0)
	assert_lt(mover.shot_tick, 0)


func test_swap_at_row_period_and_at_one_metre_arrival() -> void:
	_step(1)
	_roles(first, second)
	var period: int = squad.mind_for(first).agent.arch.sig.swap_ticks
	assert_eq(period, 150)
	_step(period - 1)
	_roles(first, second)
	_step(period)
	_roles(second, first)
	_step(period + 1)
	_roles(second, first)
	first.pos = squad.mind_for(first).agent.goal + Vector2(0, 0.9)
	_step(period + 2)
	_roles(first, second)
	_step(period + 3)
	_roles(first, second)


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
	_roles(first, second)
	_roles(fourth, third)
	assert_null(squad.mind_for(patrol).sig)
	assert_false(squad.mind_for(odd).agent.gait is FoeSigPairGait)
	second.hp = 0
	_step(2)
	_roles(fourth, third)
	var survivor: SquadMind = squad.mind_for(first)
	assert_eq(survivor.sig.velocity(survivor, squad.pit, arena.guard_map), Vector2.INF)
	assert_true(survivor.sig.may_fire(survivor, arena.tick))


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


func test_either_member_in_danger_or_holder_behind_wall_releases_both() -> void:
	_step(1)
	second.pos = Vector2(0, 3)
	_step(2)
	_assert_released()
	second.pos = Vector2(11, 2)
	first.pos = Vector2(0, -3)
	_step(3)
	_assert_released()
	first.pos = Vector2(12, 0)
	squad.set_route_map(
		GuardRouteMap.new(Rect2(-30, -30, 60, 60), [Rect2(5, -0.4, 1, 0.8)], null, 0.45)
	)
	_step(4)
	_assert_released()


func _assert_released() -> void:
	for h: Fighter in [first, second]:
		var mind: SquadMind = squad.mind_for(h)
		assert_eq(mind.sig.velocity(mind, squad.pit, arena.guard_map), Vector2.INF)
		assert_true(mind.sig.may_fire(mind, arena.tick))
