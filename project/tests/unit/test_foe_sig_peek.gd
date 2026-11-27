extends GutTest

const BOX: Rect2 = Rect2(-1, -1, 2, 2)

var arena: CombatArena
var squad: ArenaSquad
var cop: Fighter
var mind: SquadMind
var rng: RandomNumberGenerator


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=patrol_cop"])
	rng = RngRegistry.new(17).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = _map([BOX])
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.rivet.pos = Vector2(-8, 0)
	cop = squad.spawn_member(arena, Vector2(2, 0), &"patrol_cop")
	mind = squad.mind_for(cop)
	mind.sig = FoeSig.make(mind.agent.arch, cop)
	cop.pos = EnemySenses.cover_spot(BOX, arena.rivet.pos, mind.agent.radius())
	cop.cooldown = 40


func after_each() -> void:
	LaunchArgs.parse()


func _map(boxes: Array[Rect2]) -> GuardRouteMap:
	return GuardRouteMap.new(Rect2(-24, -24, 48, 48), boxes, null, 0.45)


func _step() -> Shot:
	arena.tick += 1
	@warning_ignore("return_value_discarded")
	squad.assign(arena)
	return squad.step(cop, arena, rng)


func test_hidden_token_holder_cools_then_steps_to_a_clear_side() -> void:
	var e: EnemyAgent = mind.agent
	var hide: Vector2 = cop.pos
	assert_true(mind.sig is FoeSigPeek)
	assert_eq(e.arch.sig.hide_ticks, 72)
	assert_eq(e.arch.sig.peek_out_m, 0.9)
	for tick: int in e.arch.sig.hide_ticks:
		assert_null(_step())
		assert_eq(mind.motion, EnemyAgent.State.COVER)
		assert_eq(cop.pos, hide)
		assert_true(e.token)
		assert_false(arena.guard_map.sight_line(cop.pos, arena.rivet.pos))
		assert_false(mind.sig.may_fire(mind, arena.tick))
	assert_eq(cop.cooldown, 0)
	assert_null(_step())
	assert_eq(e.goal, hide + Vector2.RIGHT.orthogonal() * (1.0 + e.radius() + 0.9) * e.strafe_sign)
	assert_true(arena.guard_map.sight_line(e.goal, arena.rivet.pos))
	assert_eq(e.gait.mode, FoeGait.Mode.FIGHT)
	assert_false(mind.sig.may_fire(mind, arena.tick))


func test_each_outing_releases_one_whole_burst_after_settling() -> void:
	var e: EnemyAgent = mind.agent
	var rounds: int = 0
	var bursts: int = 0
	var reached: int = -1
	for tick: int in 1000:
		var shot: Shot = _step()
		if mind.motion == EnemyAgent.State.COVER:
			if rounds > 0:
				assert_eq(rounds, e.arch.weapon.burst)
				rounds = 0
				bursts += 1
			reached = -1
		elif cop.pos.distance_to(e.goal) <= 0.3 and reached < 0:
			reached = arena.tick
		if shot != null:
			assert_true(e.sees)
			assert_eq(shot.weapon, &"pistol")
			assert_gt(reached, 0)
			assert_gte(arena.tick - reached, squad.pit.roster.gait_settle_ticks)
			assert_lte(cop.pos.distance_to(e.goal), 0.3)
			rounds += 1
		if bursts == 2:
			break
	assert_eq(
		bursts,
		2,
		(
			"position %s, goal %s, sight %s, token %s, gait %s, rounds %s, last shot %s"
			% [cop.pos, e.goal, e.sees, e.token, e.gait.mode, rounds, e.shot_tick]
		)
	)


func test_no_box_or_nearby_rivet_restores_normal_strafe() -> void:
	for near: bool in [false, true]:
		if near:
			squad.set_route_map(_map([BOX]))
			arena.rivet.pos = cop.pos + Vector2.RIGHT
		else:
			squad.set_route_map(_map([]))
		for tick: int in SquadMind.PLAN_TICKS:
			@warning_ignore("return_value_discarded")
			_step()
		assert_true(mind.strafing)
		assert_eq(mind.motion, EnemyAgent.State.ENGAGE)
		assert_true(mind.sig.may_fire(mind, arena.tick))


func test_lost_hide_is_replanned_when_rivet_crosses_the_box() -> void:
	assert_null(_step())
	var first: Vector2 = mind.agent.goal
	arena.rivet.pos = Vector2(9, 0)
	for tick: int in SquadMind.PLAN_TICKS:
		@warning_ignore("return_value_discarded")
		_step()
	assert_ne(mind.agent.goal, first)
	assert_true(arena.guard_map.sight_line(first, arena.rivet.pos))
	assert_false(arena.guard_map.sight_line(mind.agent.goal, arena.rivet.pos))


func test_claimed_hide_and_two_blind_sides_are_rejected() -> void:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = squad.pit
	pit.rivet_pos = arena.rivet.pos
	var other: EnemyAgent = EnemyAgent.make(e.id + 1, e.arch, cop.pos)
	other.state = EnemyAgent.State.COVER
	other.goal = cop.pos
	pit.agents.append(other)
	assert_null(FoeSigPeek.pick(e, pit, arena.guard_map, SquadMind.COVER_RADIUS_M))
	pit.agents.clear()
	var left: Rect2 = Rect2(-0.5, -3, 1, 1)
	var right: Rect2 = Rect2(-0.5, 2, 1, 1)
	# The narrow walls cut the firing lanes. The bounds only admit the central box's hide.
	pit.bounds = Rect2(1.5, -2.5, 1.0, 5)
	var blocked: GuardRouteMap = _map([BOX, left, right])
	assert_null(FoeSigPeek.pick(e, pit, blocked, SquadMind.COVER_RADIUS_M))
	var first: FoeSigPeekSite = FoeSigPeek.pick(e, pit, arena.guard_map, SquadMind.COVER_RADIUS_M)
	assert_not_null(first)
	if first == null:
		return
	var obstacle: Rect2 = left if first.peek_spot.y < 0 else right
	var alternate: FoeSigPeekSite = FoeSigPeek.pick(
		e, pit, _map([BOX, obstacle]), SquadMind.COVER_RADIUS_M
	)
	assert_not_null(alternate)
	if alternate != null:
		assert_almost_eq(alternate.peek_spot.y, -first.peek_spot.y, 0.001)


func test_skips_street_wall_with_hide_spot_outside_road() -> void:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = squad.pit
	pit.rivet_pos = Vector2(-8, 0)
	pit.bounds = Rect2(-16, -4, 32, 8)
	var wall: Rect2 = Rect2(-3, 3, 6, 1)
	var wall_hide: Vector2 = EnemySenses.cover_spot(wall, pit.rivet_pos, e.radius())
	e.pos = Vector2(wall_hide.x, 3.9)
	assert_false(pit.bounds.has_point(wall_hide))
	assert_lt(e.pos.distance_to(wall_hide), e.pos.distance_to(cop.pos))
	var site: FoeSigPeekSite = FoeSigPeek.pick(e, pit, _map([wall, BOX]), e.arch.attack_m)
	assert_not_null(site)
	if site != null:
		assert_eq(site.cover_box, BOX)
		assert_true(pit.bounds.has_point(site.hide_spot))


func test_patrol_plans_for_a_box_twelve_metres_away() -> void:
	cop.pos = Vector2(13, 0)
	assert_eq(mind.agent.arch.attack_m, 14.0)
	assert_eq(cop.pos.distance_to(cop.pos.clamp(BOX.position, BOX.end)), 12.0)
	assert_null(_step())
	assert_eq(mind.motion, EnemyAgent.State.COVER)
	assert_eq(mind.agent.goal, EnemySenses.cover_spot(BOX, arena.rivet.pos, mind.agent.radius()))
	assert_false(mind.sig.may_fire(mind, arena.tick))


func test_denied_search_waits_for_staggered_retry_even_when_budget_opens() -> void:
	var pit: EnemyPit = squad.pit
	var map: GuardRouteMap = arena.guard_map
	pit.rivet_pos = arena.rivet.pos
	pit.tick = 20
	mind.cover_ceiling = map.cover_searches
	var searches: int = map.cover_searches
	assert_eq(mind.sig.velocity(mind, pit, map), Vector2.INF)
	mind.cover_ceiling += 1
	var retry: int = pit.tick + SquadMind.PLAN_TICKS / 2 + mind.agent.id % 5
	while pit.tick + 1 < retry:
		pit.tick += 1
		assert_eq(mind.sig.velocity(mind, pit, map), Vector2.INF)
		assert_eq(map.cover_searches, searches)
	pit.tick = retry
	assert_true(mind.sig.velocity(mind, pit, map).is_finite())
	assert_eq(map.cover_searches, searches + 1)
