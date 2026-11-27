extends GutTest

var arena: CombatArena
var squad: ArenaSquad
var map: GuardRouteMap
var rng: RandomNumberGenerator


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=riot_cop"])
	rng = RngRegistry.new(22).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(map)
	arena.squad_ai = squad
	arena.rivet.pos = Vector2(10, 0)


func after_each() -> void:
	LaunchArgs.parse()


func _spawn(at: Vector2, id: StringName = &"riot_cop") -> Fighter:
	var h: Fighter = squad.spawn_member(arena, at, id)
	h.pos = at
	h.facing = Vector2.RIGHT
	return h


func _assign() -> void:
	arena.tick += 1
	var ordered: Array[Fighter] = squad.assign(arena)
	assert_gt(ordered.size(), 0)


func _want(h: Fighter) -> Vector2:
	var mind: SquadMind = squad.minds[h.id]
	return mind.sig.velocity(mind, squad.pit, map)


func test_slots_follow_the_slowest_depth_and_lateral_order_across_ticks() -> void:
	var upper: Fighter = _spawn(Vector2(-2, 2))
	var lower: Fighter = _spawn(Vector2(1, -2))
	var middle: Fighter = _spawn(Vector2(1, 0))
	var outward: Vector2 = Vector2(3, 4).normalized()
	var side: Vector2 = outward.orthogonal()
	for h: Fighter in [upper, lower, middle]:
		h.pos = outward * h.pos.x + side * h.pos.y
		h.facing = outward
	arena.rivet.pos = outward * 10.0
	for tick: int in 3:
		_assign()
		var arch: EnemyRoster.Archetype = squad.minds[upper.id].agent.arch
		assert_eq(arch.sig.wall_gap_m, 1.1)
		var step: float = arch.speed_mps * SimClock.TICK_DT
		var depth: float = upper.pos.distance_to(arena.rivet.pos) - step * arch.reaction_ticks
		var centre: Vector2 = arena.rivet.pos - outward * depth
		var index: int = -1
		for h: Fighter in [lower, middle, upper]:
			var goal: Vector2 = centre + index * side * 1.1
			var want: Vector2 = _want(h)
			assert_almost_eq(squad.minds[h.id].agent.goal, goal, Vector2.ONE * 0.001)
			assert_almost_eq(want, h.pos.direction_to(goal) * arch.speed_mps, Vector2.ONE * 0.001)
			index += 1
		for h: Fighter in [upper, lower, middle]:
			h.pos += outward * step


func test_equal_lateral_offsets_break_by_id_and_share_one_tick_snapshot() -> void:
	var first: Fighter = _spawn(Vector2(-1, 0))
	var second: Fighter = _spawn(Vector2(1, 0))
	_assign()
	squad.pit.agents.reverse()
	assert_true(_want(second).is_finite())
	var second_slot: Vector2 = squad.minds[second.id].agent.goal
	squad.minds[second.id].agent.pos += Vector2(3, 2)
	assert_true(_want(first).is_finite())
	var first_slot: Vector2 = squad.minds[first.id].agent.goal
	assert_almost_eq(
		second_slot - first_slot, Vector2.RIGHT.orthogonal() * 1.1, Vector2.ONE * 0.001
	)


func test_an_already_formed_rank_advances_together_inside_six_metres() -> void:
	var rank: Array[Fighter] = [
		_spawn(Vector2(4.5, -1.1)), _spawn(Vector2(4.5, 0)), _spawn(Vector2(4.5, 1.1))
	]
	for tick: int in 20:
		_assign()
		for h: Fighter in rank:
			assert_null(squad.step(h, arena, rng))
	for i: int in rank.size():
		assert_gt(rank[i].pos.x, 5.0)
		assert_almost_eq(rank[i].pos.y, (i - 1) * 1.1, 0.001)
		assert_almost_eq(rank[i].pos.x, rank[0].pos.x, 0.001)


func test_solo_releases_the_slot_after_its_only_partner_dies() -> void:
	var h: Fighter = _spawn(Vector2.ZERO)
	var partner: Fighter = _spawn(Vector2(0, 2))
	var other: Fighter = _spawn(Vector2(0, -2), &"patrol_cop")
	_assign()
	assert_null(squad.minds[other.id].sig)
	assert_true(_want(h).is_finite())
	partner.hp = 0.0
	_assign()
	assert_eq(_want(h), Vector2.INF)
	assert_false(squad.minds[h.id].destination().is_finite())


func test_rear_target_turns_at_row_rate_even_inside_baton_reach() -> void:
	var h: Fighter = _spawn(Vector2.ZERO)
	var partner: Fighter = _spawn(Vector2(0, -2))
	arena.rivet.pos = Vector2.LEFT
	_assign()
	var mind: SquadMind = squad.minds[h.id]
	assert_true(mind.sig is FoeSigWall)
	assert_true(partner.alive())
	mind.agent.token = true
	assert_eq(_want(h), Vector2.INF)
	assert_null(squad.step(h, arena, rng))
	assert_eq(h.swing_left, 0)
	assert_almost_eq(
		absf(Vector2.RIGHT.angle_to(h.facing)), mind.agent.arch.turn_rad_per_tick, 0.001
	)


func test_danger_yields_and_front_token_holder_can_swing() -> void:
	var h: Fighter = _spawn(Vector2.ZERO)
	var partner: Fighter = _spawn(Vector2(0, 2))
	arena.rivet.pos = Vector2.RIGHT
	_assign()
	var mind: SquadMind = squad.minds[h.id]
	mind.agent.arch.danger_m = 1.25
	assert_eq(_want(h), Vector2.INF)
	mind.agent.arch.danger_m = 0.0
	mind.agent.token = true
	mind.agent.sees = true
	assert_eq(_want(h), Vector2.ZERO)
	assert_null(squad.step(h, arena, rng))
	assert_eq(h.swing_left, mind.agent.arch.telegraph_ticks)
	assert_eq(partner.swing_left, 0)
