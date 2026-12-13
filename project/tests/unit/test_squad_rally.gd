extends GutTest
## n39 --squad-tactics, round 2: the fallback (SquadRally): half the wave down, the gunmen near
## Rivet go back to one spot together, the token holders cover, then they come again.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.squad_ai.pit.bounds = Rect2(-40, -30, 80, 60)
	arena.rivet.pos = Vector2.ZERO
	arena.squad_ai.pit.rivet_pos = Vector2.ZERO
	return arena


func _member(arena: CombatArena, at: Vector2, id: StringName = &"patrol_cop") -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	mind.agent.sees = true
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func _line(arena: CombatArena, n: int, id: StringName = &"patrol_cop") -> Array[SquadMind]:
	var out: Array[SquadMind] = []
	for i: int in n:
		out.append(_member(arena, Vector2(7.0, -3.0 + 2.0 * i), id))
	return out


func test_half_the_wave_down_orders_the_near_gunmen_back_to_one_line() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 4)
	var rally: SquadRally = SquadRally.new()
	rally.note(pit, map, 0.4, 0)
	assert_false(rally.active(), "not yet")
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active())
	assert_eq(rally.calls, 1)
	assert_almost_eq(rally.spot.distance_to(pit.rivet_pos), SquadRally.BACK_M, 0.01)
	assert_gt(rally.spot.x, 0.0, "on the side they hold")
	for mind: SquadMind in cops:
		assert_true(rally.ordered(mind.agent.id))
		assert_true(mind.agent.broke, "this is the wave's morale break: no panic run after it")


func test_too_few_and_the_kinds_that_do_not_break_are_not_ordered() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var rally: SquadRally = SquadRally.new()
	var two: Array[SquadMind] = _line(arena, 2)
	var thug: SquadMind = _member(arena, Vector2(3, 0), &"robot_thug")
	var gunner: SquadMind = _member(arena, Vector2(8, 3), &"robot_gunner")
	var swat: SquadMind = _member(arena, Vector2(8, -5), &"swat")
	rally.note(pit, map, 0.6, 0)
	assert_false(rally.active(), "two cops fight on")
	assert_false(two[0].agent.broke)
	var third: SquadMind = _member(arena, Vector2(7, 5))
	var again: SquadRally = SquadRally.new()
	again.note(pit, map, 0.6, 0)
	assert_true(again.ordered(third.agent.id))
	for mind: SquadMind in [thug, gunner, swat]:
		assert_false(again.ordered(mind.agent.id), String(mind.agent.arch.id))


func test_the_token_holder_covers_and_the_rest_run() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 3)
	var rally: SquadRally = SquadRally.new()
	rally.note(pit, map, 0.5, 0)
	pit.tick = SquadCall.SIGNAL_TICKS  # round 4: after the call
	rally.note(pit, map, 0.5, 0)
	cops[0].agent.token = true
	var cover: Vector2 = rally.velocity(cops[0], map)
	assert_eq(cops[0].motion, EnemyAgent.State.ENGAGE, "gun up: the gait may fire")
	assert_gt(cover.x, 0.0, "backing off")
	var run: Vector2 = rally.velocity(cops[1], map)
	assert_eq(cops[1].motion, EnemyAgent.State.FLANK, "the squad's gun-low run")
	assert_gt(run.x, 0.0)
	var other: SquadMind = _member(arena, Vector2(30, 0))
	assert_eq(rally.velocity(other, map), Vector2.INF, "a far member carries on")


func test_they_hold_the_line_a_second_and_are_released_together() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 3)
	var rally: SquadRally = SquadRally.new()
	pit.tick = 100
	rally.note(pit, map, 0.5, 0)
	for mind: SquadMind in cops:
		mind.agent.pos = rally.place(mind.agent.id)
	pit.tick = 100 + SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active(), "arrived: the hold begins")
	assert_eq(rally.velocity(cops[0], map), Vector2.ZERO, "standing on the line")
	pit.tick = 100 + SquadCall.SIGNAL_TICKS + SquadRally.HOLD_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.active(), "released")
	assert_true(rally.push.active(), "released as a line that comes again (SquadPush)")
	assert_ne(rally.velocity(cops[0], map), Vector2.INF)


func test_a_fallback_that_never_arrives_ends_by_itself_and_only_one_a_wave() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 3)
	var rally: SquadRally = SquadRally.new()
	pit.tick = 10
	rally.note(pit, map, 0.5, 0)
	pit.tick = 10 + SquadRally.MAX_TICKS + SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.active())
	pit.tick += 1
	rally.note(pit, map, 0.7, 0)
	assert_false(rally.active(), "once a wave")
	rally.note(pit, map, 0.0, 0)
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active(), "the next wave has its own")
	assert_eq(rally.calls, 2)
	assert_true(rally.ordered(cops[0].agent.id))


func test_a_soul_that_routs_two_brings_the_regroup_and_not_twice_in_a_row() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 4)
	var rally: SquadRally = SquadRally.new()
	pit.tick = SquadRally.AGAIN_TICKS
	rally.note(pit, map, 0.0, 1)
	assert_false(rally.active(), "one frightened cop is not a rout")
	rally.note(pit, map, 0.0, 2)
	assert_true(rally.active())
	pit.tick += SquadRally.MAX_TICKS + SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.0, 0)
	assert_false(rally.active())
	pit.tick += 1
	rally.note(pit, map, 0.0, 3)
	assert_false(rally.active(), "not again within AGAIN_TICKS")
	pit.tick += SquadRally.AGAIN_TICKS
	rally.note(pit, map, 0.0, 3)
	assert_true(rally.active())
	assert_true(rally.ordered(cops[0].agent.id))


func test_nobody_is_ordered_to_run_past_rivet() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var east: Array[SquadMind] = _line(arena, 4)
	var west: SquadMind = _member(arena, Vector2(-3, 0))
	var rally: SquadRally = SquadRally.new()
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.ordered(east[0].agent.id))
	assert_false(rally.ordered(west.agent.id), "the man behind Rivet fights on from there")
	assert_false(west.agent.broke)


func test_the_spot_is_at_the_next_arrivals_when_some_are_still_walking_in() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 3)
	assert_eq(cops.size(), 3)
	var late: SquadMind = _member(arena, Vector2(0, 25))
	assert_not_null(late)
	var rally: SquadRally = SquadRally.new()
	rally.note(pit, map, 0.5, 0)
	assert_gt(rally.spot.y, 10.0, "toward the cop still walking in from the south")
	assert_almost_eq(rally.spot.x, 0.0, 0.5)
