extends GutTest

const BOX: Rect2 = Rect2(-1, -1, 2, 2)

var arena: CombatArena
var squad: ArenaSquad
var cop: Fighter
var mind: SquadMind
var e: EnemyAgent
var pit: EnemyPit
var map: GuardRouteMap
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
	e = mind.agent
	pit = squad.pit
	map = arena.guard_map
	pit.rivet_pos = arena.rivet.pos
	cop.pos = EnemySenses.cover_spot(BOX, arena.rivet.pos, e.radius())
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


func test_hidden_holder_steps_to_the_corner_with_sight_past_the_box_edge_facing_rivet() -> void:
	var hide: Vector2 = cop.pos
	assert_true(mind.sig is FoeSigPeek)
	assert_eq(e.arch.sig.hide_ticks, 36)
	assert_eq(e.arch.sig.peek_out_m, 0.9)
	for tick: int in e.arch.sig.hide_ticks:
		assert_null(_step())
		assert_eq(mind.motion, EnemyAgent.State.COVER)
		assert_eq(cop.pos, hide)
		assert_true(e.token)
		assert_false(arena.guard_map.sight_line(cop.pos, arena.rivet.pos))
		assert_false(mind.sig.may_fire(mind, arena.tick))
	assert_eq(cop.cooldown, 40 - e.arch.sig.hide_ticks)
	assert_null(_step())
	var corner: Vector2 = Vector2(-1, -e.strafe_sign)
	assert_true(e.goal.is_equal_approx(corner + corner.normalized() * (e.radius() + 0.9)))
	assert_true(arena.guard_map.sight_line(e.goal, arena.rivet.pos))
	assert_eq(e.gait.mode, FoeGait.Mode.FIGHT)
	assert_false(mind.sig.may_fire(mind, arena.tick))


func test_each_outing_releases_one_whole_burst_after_settling() -> void:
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
	assert_eq(bursts, 2)


func test_no_box_or_nearby_rivet_restores_normal_strafe() -> void:
	for near: bool in [false, true]:
		squad.set_route_map(map if near else _map([]))
		arena.rivet.pos = cop.pos + Vector2.RIGHT if near else pit.rivet_pos
		for tick: int in SquadMind.PLAN_TICKS:
			@warning_ignore("return_value_discarded")
			_step()
		assert_true(mind.strafing)
		assert_eq(mind.motion, EnemyAgent.State.ENGAGE)
		assert_true(mind.sig.may_fire(mind, arena.tick))


func test_lost_hide_is_replanned_when_rivet_crosses_the_box() -> void:
	assert_null(_step())
	var first: Vector2 = e.goal
	arena.rivet.pos = Vector2(9, 0)
	for tick: int in SquadMind.PLAN_TICKS:
		@warning_ignore("return_value_discarded")
		_step()
	assert_ne(e.goal, first)
	assert_true(arena.guard_map.sight_line(first, arena.rivet.pos))
	assert_false(arena.guard_map.sight_line(e.goal, arena.rivet.pos))


func _drive() -> Vector2:
	return mind.sig.velocity(mind, pit, map)


func _pick(route_map: GuardRouteMap) -> FoeSigPeekSite:
	return FoeSigPeek.pick(e, pit, route_map, e.arch.attack_m)


func test_claimed_hide_and_two_blind_sides_are_rejected() -> void:
	var other: EnemyAgent = EnemyAgent.make(e.id + 1, e.arch, cop.pos)
	other.state = EnemyAgent.State.COVER
	other.goal = cop.pos
	pit.agents.append(other)
	assert_null(_pick(map))
	pit.agents.clear()
	var left: Rect2 = Rect2(-4.5, -1.6, 0.5, 0.7)
	var right: Rect2 = Rect2(-4.5, 0.9, 0.5, 0.7)
	# The narrow walls cut the firing lanes. The bounds only admit the central box's hide.
	pit.bounds = Rect2(-2.5, -2.5, 5, 5)
	assert_null(_pick(_map([BOX, left, right])))
	var first: FoeSigPeekSite = _pick(map)
	assert_not_null(first)
	var obstacle: Rect2 = left if first.peek_spot.y < 0 else right
	var alternate: FoeSigPeekSite = _pick(_map([BOX, obstacle]))
	assert_not_null(alternate)
	assert_almost_eq(alternate.peek_spot.y, -first.peek_spot.y, 0.001)


func test_pick_and_recheck_use_pistol_projectile_reach() -> void:
	e.pos = Vector2(13, 0)  # Search reaches this box twelve metres from the cop.
	pit.rivet_pos = Vector2(-20, 0)
	mind.cover_ceiling = map.cover_searches + 3
	# The front corners are 18.2 m away, between attack_m (14) and pistol reach (20).
	assert_true(_drive().is_finite())
	assert_eq(e.goal, EnemySenses.cover_spot(BOX, pit.rivet_pos, e.radius()))
	var searches: int = map.cover_searches
	pit.tick += SquadMind.PLAN_TICKS
	assert_true(_drive().is_finite())
	assert_eq(map.cover_searches, searches)
	pit.rivet_pos = Vector2(-24, 0)
	pit.tick += SquadMind.PLAN_TICKS
	assert_eq(_drive(), Vector2.INF)


func test_skips_street_wall_with_hide_spot_outside_road() -> void:
	pit.bounds = Rect2(-16, -4, 32, 8)
	var wall: Rect2 = Rect2(-3, 3, 6, 1)
	var wall_hide: Vector2 = EnemySenses.cover_spot(wall, pit.rivet_pos, e.radius())
	e.pos = Vector2(wall_hide.x, 3.9)
	assert_false(pit.bounds.has_point(wall_hide))
	assert_lt(e.pos.distance_to(wall_hide), e.pos.distance_to(cop.pos))
	var site: FoeSigPeekSite = _pick(_map([wall, BOX]))
	assert_not_null(site)
	assert_eq(site.cover_box, BOX)
	assert_true(pit.bounds.has_point(site.hide_spot))


func test_denied_search_waits_for_staggered_retry_even_when_budget_opens() -> void:
	pit.tick = 20
	mind.cover_ceiling = map.cover_searches
	var searches: int = map.cover_searches
	assert_eq(_drive(), Vector2.INF)
	mind.cover_ceiling += 1
	var retry: int = pit.tick + SquadMind.PLAN_TICKS / 2 + e.id % 5
	while pit.tick + 1 < retry:
		pit.tick += 1
		assert_eq(_drive(), Vector2.INF)
		assert_eq(map.cover_searches, searches)
	pit.tick = retry
	assert_true(_drive().is_finite())
	assert_eq(map.cover_searches, searches + 1)


func test_new_claim_releases_existing_patrol_hide_on_recheck() -> void:
	mind.cover_ceiling = map.cover_searches + 2
	assert_true(_drive().is_finite())
	var other: EnemyAgent = EnemyAgent.make(e.id + 1, e.arch, e.pos)
	other.state = EnemyAgent.State.COVER
	other.goal = e.goal + Vector2.RIGHT * 0.5
	pit.agents.append(other)
	pit.tick += SquadMind.PLAN_TICKS
	assert_eq(_drive(), Vector2.INF)
